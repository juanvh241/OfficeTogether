extends Node
## Prueba de los modos y mecánicas nuevas: esponja, cables, servidor de a dos, corte de luz,
## sabotaje y 1v1 a pantalla dividida (incluye teclas al azar en los dos modos de duelo):
##   godot --headless --fixed-fps 60 res://scenes/dev/modes_test.tscn

const ACTIONS: Array[String] = ["left", "right", "up", "down", "interact", "cancel"]

var failures: int = 0
var game: Node
var office: Office
var p1: Player
var p2: Player


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func pulse(action: String) -> void:
	Input.action_press(action)
	await get_tree().process_frame
	await get_tree().physics_frame
	Input.action_release(action)
	await get_tree().process_frame


func release_all() -> void:
	for pid in [1, 2]:
		for a in ACTIONS:
			Input.action_release("p%d_%s" % [pid, a])


func _ready() -> void:
	_run.call_deferred()


func quiet(o: Office) -> void:
	for c in o.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	for e in o.employees:
		e._timer = 9999.0


func new_office() -> void:
	if is_instance_valid(office):
		office.free()
	get_tree().paused = false
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	quiet(office)
	await frames(3)
	p1 = office.players[0]
	p2 = office.players[1]


## Resuelve el minijuego de `p` con lo que apretaría un bot. Devuelve los segundos que tardó (o -1).
func solve(p: Player, limit: int = 900) -> float:
	var held: String = ""
	for n in limit:
		if held != "":
			Input.action_release(held)
			held = ""
		if p.state != Player.State.BUSY:
			return n / 60.0
		if p.minigame._grace <= 0.0 and p.minigame._cooldown_left <= 0.0:
			var act: String = p.minigame.call("bot_action")
			if act != "":
				held = "p%d_%s" % [p.id, act]
				Input.action_press(held)
		await get_tree().process_frame
	return -1.0


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	Lang.set_language("es")
	game.play_infinite()
	await new_office()
	await _test_cables()
	await _test_sponge()
	await _test_coop()
	await _test_blackout()
	await _test_sabotage()
	await _test_versus()
	release_all()
	game.play_infinite()
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)


func _test_cables() -> void:
	var printer: Machine = office.machines[0]
	Machine.force_variant = 2
	for round in 5:
		printer.break_down()
		p1.global_position = printer.use_point
		p1.start_task(printer)
		check(p1.minigame is RepairCablesMinigame, "cables: ronda %d" % (round + 1))
		var time: float = await solve(p1)
		check(time > 0.0 and printer.state == Machine.State.OK, "cables: se repara uniendo los colores (%.1f s)" % time)
	printer.break_down()
	p1.start_task(printer)
	await frames(20)
	var mg: RepairCablesMinigame = p1.minigame as RepairCablesMinigame
	while mg.bot_action() == "interact":
		await pulse("p1_down")
	var before: int = p1.mistakes
	await pulse("p1_interact")
	check(p1.mistakes == before + 1 and mg._cooldown_left > 0.0, "cables: unir otro color es un error")
	await frames(75)
	check(mg._used.is_empty() and mg._cooldown_left <= 0.0, "cables: después del error se empieza de nuevo")
	p1.cancel_task()
	printer.on_task_success()


func _test_sponge() -> void:
	Mess.force_variant = 2
	for round in 5:
		var mess := Mess.new()
		mess.office = office
		office.add_child(mess)
		mess.global_position = p1.global_position
		p1.start_task(mess)
		check(p1.minigame is CleanSpongeMinigame, "esponja: ronda %d" % (round + 1))
		var time: float = await solve(p1)
		await frames(2)
		check(time > 0.8 and not is_instance_valid(mess), "esponja: se limpian las 3 manchas frotando (%.1f s)" % time)
	var idle := Mess.new()
	idle.office = office
	office.add_child(idle)
	p1.start_task(idle)
	var before: int = p1.mistakes
	await frames(int((game.tuning.clean_sponge_time + 0.6) * 60.0))
	check(p1.mistakes == before + 1, "esponja: si no se frota, se acaba el tiempo")
	p1.cancel_task()
	idle.on_task_success()
	await frames(2)
	Mess.force_variant = -1


func _test_coop() -> void:
	var server: Machine = office.machines[4]
	check(server.needs_two, "servidor: hay una máquina de a dos en el infinito")
	server.break_down()
	p1.global_position = server.use_point + Vector2(-30, 0)
	p2.global_position = server.use_point + Vector2(30, 0)
	await frames(3)
	await pulse("p1_interact")
	check(p1.minigame is RepairCoopMinigame and not server.has_crew(), "servidor: el primero espera a su compañero")
	for i in 15:
		await pulse("p1_interact")
	check(server.state == Machine.State.BROKEN and server.coop_count == 0, "servidor: uno solo no lo puede arreglar")
	await frames(3)
	check(p2.hint == server and server.can_join(p2), "servidor: el otro se puede sumar")
	await pulse("p2_interact")
	check(server.has_crew() and p2.state == Player.State.BUSY, "servidor: trabajan los dos")
	await frames(25)
	await pulse("p1_interact")
	check(server.coop_count == 1 and server.coop_turn == 2, "servidor: después de J1 le toca a J2")
	var before: int = p1.mistakes
	await pulse("p1_interact")
	check(server.coop_count == 0 and p1.mistakes == before + 1, "servidor: apretar fuera de turno retrocede")
	p1.cancel_task()
	await frames(2)
	check(server.occupant == p2 and server.helper == null, "servidor: si uno cancela, el otro queda esperando")
	p1.start_task(server)
	await frames(20)
	var done1: int = p1.repairs
	var done2: int = p2.repairs
	for i in 60:
		if server.state == Machine.State.OK:
			break
		await pulse("p%d_interact" % server.coop_turn)
	check(server.state == Machine.State.OK, "servidor: por turnos se arregla")
	check(p1.repairs == done1 + 1 and p2.repairs == done2 + 1, "servidor: el arreglo cuenta para los dos")
	check(p1.state == Player.State.FREE and p2.state == Player.State.FREE and server.occupant == null and server.helper == null, "servidor: quedan los dos libres")
	server.break_down()
	p1.start_task(server)
	p2.start_task(server)
	await frames(int((game.tuning.repair_coop_time + 0.5) * 60.0))
	check(p1.minigame._cooldown_left > 0.0 and p2.minigame._cooldown_left > 0.0, "servidor: si se acaba el tiempo fallan los dos")
	await frames(80)
	check(server.coop_time > 0.0 and server.has_crew(), "servidor: y pueden volver a intentarlo")
	p1.cancel_task()
	p2.cancel_task()
	server.on_task_success()


func _test_blackout() -> void:
	Modifiers.force_key = "mod.blackout"
	office.modifiers.set_process(true)
	office.modifiers.countdown = 0.05
	await frames(40)
	var dark: Blackout = office.find_children("*", "Blackout", true, false)[0] as Blackout
	check(game.blackout and dark.visible and dark._strength >= 1.0, "corte de luz: la oficina queda a oscuras")
	var lights: PackedVector2Array = (dark.material as ShaderMaterial).get_shader_parameter("lights")
	check(lights[0].distance_to(p1.global_position) < 5.0 and lights[1].distance_to(p2.global_position) < 5.0, "corte de luz: cada jugador tiene su luz")
	check(dark.z_index < 25 and dark.z_index > p1.z_index, "corte de luz: tapa el mapa pero no los paneles de los minijuegos")
	office.modifiers.active_left = 0.05
	await frames(40)
	check(not game.blackout and not dark.visible, "corte de luz: vuelve la luz sola")
	Modifiers.force_key = ""


func _test_sabotage() -> void:
	game.play_sabotage()
	await new_office()
	check(not office.machines.any(func(m: Machine) -> bool: return m.needs_two), "sabotaje: no hay máquinas que necesiten ayuda del rival")
	Machine.force_variant = 2
	var printer: Machine = office.machines[0]
	Sabotage.force_key = "sab.stapler"
	for i in game.tuning.sabotage_tasks:
		printer.break_down()
		p1.global_position = printer.use_point
		p1.start_task(printer)
		await solve(p1)
	check(p1.trap == "sab.stapler" and p1.score() == game.tuning.sabotage_tasks, "sabotaje: cada %d tareas se gana una trampa" % game.tuning.sabotage_tasks)
	printer.break_down()
	p2.global_position = printer.use_point
	p2.start_task(printer)
	p1.global_position = Vector2(450, 383)
	await frames(3)
	await pulse("p1_cancel")
	check(p1.trap == "", "sabotaje: cancelar sin tarea tira la trampa")
	await frames(40)
	check(p2.affliction == "sab.stapler" and p2.state == Player.State.FREE, "sabotaje: la abrochadora frena al rival y le corta la tarea")
	var stuck: Vector2 = p2.global_position
	Input.action_press("p2_right")
	await frames(30)
	check(p2.global_position.distance_to(stuck) < 2.0, "sabotaje: abrochado no se puede mover")
	await frames(int(game.tuning.sabotage_stapler_time * 60.0))
	check(p2.global_position.x > stuck.x + 10.0 and p2.affliction == "", "sabotaje: el efecto se pasa solo")
	Input.action_release("p2_right")
	p2.suffer("sab.glue")
	check(p2.affliction == "", "sabotaje: hay un respiro después de cada trampa")
	p2.shield_left = 0.0
	var walked: Dictionary = {}
	for key in ["", "sab.glue", "sab.dizzy", "sab.banana"]:
		p2.affliction = key
		p2.affliction_left = 5.0
		p2.velocity = Vector2.ZERO
		p2.global_position = Vector2(640, 500)
		await frames(3)
		Input.action_press("p2_right")
		await frames(30)
		walked[key] = p2.global_position.x - 640.0
		Input.action_release("p2_right")
		await frames(5)
	check(walked["sab.glue"] < walked[""] * 0.6 and walked["sab.glue"] > 5.0, "sabotaje: el pegamento frena (%.0f contra %.0f px)" % [walked["sab.glue"], walked[""]])
	check(walked["sab.dizzy"] < -20.0, "sabotaje: el mareo invierte el movimiento")
	check(walked["sab.banana"] < walked[""] * 0.9, "sabotaje: la banana hace patinar")
	p2.affliction = ""
	Sabotage.force_key = ""
	# Fin: gana el que tiene más puntos y no toca el récord del infinito
	var record: float = game.best_time
	game.survived = record + 500.0
	game.patience = 1.0
	game.register_anger()
	await frames(5)
	check(game.state == 2 and game.best_time == record, "sabotaje: no pisa el récord del infinito")
	check(has_label("¡Gana Jugador 1!"), "sabotaje: gana el que hizo más tareas")
	await _fuzz(office, "sabotaje", func() -> void:
		game.play_sabotage()
		await new_office()
		for c in office.get_children():
			if c is Director or c is Modifiers:
				c.set_process(true))
	office.free()
	Machine.force_variant = -1


func has_label(text: String) -> bool:
	return find_children("*", "Label", true, false).any(func(l: Node) -> bool: return (l as Label).text == text)


var versus: Versus


func new_versus() -> void:
	if is_instance_valid(versus):
		versus.free()
	get_tree().paused = false
	game.play_versus()
	versus = (load("res://scenes/versus.tscn") as PackedScene).instantiate() as Versus
	add_child(versus)
	await frames(3)


func _test_versus() -> void:
	await new_versus()
	for o in versus.offices:
		quiet(o)
	versus.modifiers.set_process(false)
	var a: Office = versus.offices[0]
	var b: Office = versus.offices[1]
	check(a.players.size() == 1 and b.players.size() == 1 and a.players[0].id == 1 and b.players[0].id == 2, "1v1: cada oficina tiene a su jugador")
	check(a.get_world_2d() != b.get_world_2d(), "1v1: cada oficina tiene su propio mundo físico")
	check(not a.machines.any(func(m: Machine) -> bool: return m.needs_two), "1v1: no hay máquinas de a dos")
	var b_before: Vector2 = b.players[0].global_position
	Input.action_press("p1_right")
	await frames(120)
	Input.action_release("p1_right")
	check(a.players[0].global_position.x > 520.0 and b.players[0].global_position == b_before, "1v1: cada uno mueve solo a su jugador")
	a.players[0].global_position = Vector2(1200, 300)
	await frames(90)
	check(a.view_rect().has_point(a.players[0].global_position) and a.view_rect().end.x <= 1281.0, "1v1: la cámara sigue al jugador sin salirse del mapa")
	# La avería de una oficina no existe para la otra
	a.machines[1].break_down()
	b.players[0].global_position = b.machines[1].use_point
	await frames(3)
	check(b.players[0].hint == null and b.count_problems() == 0 and a.count_problems() == 1, "1v1: los problemas de una oficina no pasan a la otra")
	a.machines[1].broken_age = 999.0
	await frames(60)
	check(game.side_patience[0] < 100.0 and game.side_patience[1] == 100.0, "1v1: el descuido baja solo la paciencia propia")
	game.register_anger(1)
	check(game.side_patience[1] < 91.0 and game.state == 1, "1v1: el enojo baja la paciencia de esa oficina")
	Modifiers.force_key = "mod.blackout"
	versus.modifiers.set_process(true)
	versus.modifiers.countdown = 0.05
	await frames(40)
	check(a.find_children("*", "Blackout", true, false)[0].visible and b.find_children("*", "Blackout", true, false)[0].visible, "1v1: los eventos les tocan a los dos")
	Modifiers.force_key = ""
	game.side_patience[1] = 1.0
	game.register_anger(1)
	await frames(5)
	check(game.state == 2 and game.winner == 1 and get_tree().paused, "1v1: pierde el primero que se queda sin paciencia")
	check(has_label("¡Gana Jugador 1!") and has_label("Jugador 2 se quedó sin paciencia"), "1v1: la pantalla final dice quién ganó y por qué")
	check(not game.blackout, "1v1: al terminar vuelve la luz")
	await new_versus()
	await _fuzz(versus, "1v1", new_versus)
	versus.free()


## Teclas al azar de los dos jugadores hasta que termine la partida.
func _fuzz(_scene: Node, label: String, restart: Callable) -> void:
	Engine.time_scale = 4.0
	for round in 2:
		await restart.call()
		var n: int = 0
		while game.state == 1 and n < 6000:
			n += 1
			for pid in [1, 2]:
				var act: String = "p%d_%s" % [pid, ACTIONS.pick_random()]
				if randf() < 0.5:
					Input.action_press(act)
				else:
					Input.action_release(act)
			await get_tree().process_frame
		check(game.state == 2, "%s: con teclas al azar la partida termina sola (%d s)" % [label, int(game.survived)])
		release_all()
	Engine.time_scale = 1.0
	get_tree().paused = false
