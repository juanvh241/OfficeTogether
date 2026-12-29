extends Node
## Prueba de las mecánicas nuevas: esponja, cables, servidor de a dos y corte de luz:
##   godot --headless --fixed-fps 60 res://scenes/dev/modes_test.tscn

const ACTIONS: Array[String] = ["left", "right", "up", "down", "interact", "cancel"]

## Desde qué distancia (px) se acerca la punta al enchufe en la prueba.
const PLUG_START: float = 30.0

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
	check(mg._index == 0, "cables: empieza por el de arriba")
	var before: int = p1.mistakes
	var start: Vector2 = mg._tip
	await pulse("p1_interact")
	check(mg._tip == start and mg._used.is_empty() and p1.mistakes == before, "cables: apretar interactuar no hace falta ni molesta")
	# Lleva la punta a un enchufe de otro color: no se conecta ni cuenta como error
	var wrong: int = (mg._right.find(mg._left[0]) + 2) % 4
	mg._tip = mg._socket(wrong)
	await frames(5)
	check(mg._used.is_empty() and p1.mistakes == before, "cables: el enchufe de otro color no hace nada")
	mg._tip = mg._socket(mg._right.find(mg._left[0])) - Vector2(PLUG_START, 0)
	Input.action_press("p1_right")
	await frames(20)
	Input.action_release("p1_right")
	check(mg._used.size() == 1 and mg._index == 1, "cables: al llegar a su enchufe se conecta solo y viene el siguiente")
	p1.cancel_task()
	printer.on_task_success()
	Machine.force_variant = -1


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
