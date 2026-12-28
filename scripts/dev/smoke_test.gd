extends Node
## Prueba de humo headless:
##   godot --headless --fixed-fps 60 res://scenes/dev/smoke_test.tscn

var failures: int = 0
var game: Node
var office: Office
var p1: Player
var p2: Player
var max_trips_early: int = 0


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
		if game.survived < 40.0:
			max_trips_early = maxi(max_trips_early, office._active_trips)


func pulse(action: String) -> void:
	Input.action_press(action)
	await get_tree().process_frame
	await get_tree().physics_frame
	Input.action_release(action)
	await get_tree().process_frame


func _ready() -> void:
	_run.call_deferred()


## Distancia que sigue deslizando el jugador 1 después de soltar la tecla.
func slide_distance() -> float:
	p1.global_position = Vector2(640, 640)
	p1.velocity = Vector2.ZERO
	await frames(2)
	Input.action_press("p1_right")
	await frames(25)
	Input.action_release("p1_right")
	await get_tree().physics_frame
	var x0: float = p1.global_position.x
	await frames(45)
	return p1.global_position.x - x0


## Resuelve el minijuego activo del jugador, sea cual sea la variante.
func solve(p: Player, limit: int = 3000) -> void:
	var n: int = 0
	while p.state == Player.State.BUSY and n < limit:
		n += 1
		var mg: Minigame = p.minigame
		if mg == null:
			break
		if mg._cooldown_left > 0.0 or mg._grace > 0.0:
			await get_tree().process_frame
			continue
		var act: String = ""
		if mg is RepairMinigame:
			var r: RepairMinigame = mg
			if r._marker >= r._zone_start + 0.04 and r._marker <= r._zone_start + game.tuning.repair_zone_width - 0.04:
				act = "interact"
		elif mg is RepairHoldMinigame:
			# Estilo Stardew: se mantiene apretada la tecla para subir y se suelta para bajar
			var h: RepairHoldMinigame = mg
			var key: String = "p%d_interact" % p.id
			if h._pos + h._vel * 0.25 < h._zone_center + h.zone_velocity() * 0.25:
				Input.action_press(key)
			else:
				Input.action_release(key)
			await get_tree().process_frame
			continue
		elif mg is CleanMinigame:
			var c: CleanMinigame = mg
			act = CleanMinigame.DIR_NAMES[c._sequence[c._index]]
		elif mg is CleanScrubMinigame:
			var s: CleanScrubMinigame = mg
			act = CleanScrubMinigame.SIDES[s._expect]
		if act != "":
			await pulse("p%d_%s" % [p.id, act])
		else:
			await get_tree().process_frame
	Input.action_release("p%d_interact" % p.id)


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	var packed: PackedScene = load("res://scenes/game.tscn")
	office = packed.instantiate() as Office
	add_child(office)
	await frames(5)
	p1 = office.players[0]
	p2 = office.players[1]
	office.modifiers.countdown = 99999.0
	check(office.machines.size() == 6, "6 máquinas creadas en el modo infinito")
	check(office.desks.size() == 4, "4 puestos")
	check(office.mess_candidate_count() >= 80, "hay muchos lugares posibles para ensuciar, todos sobre rutas (%d)" % office.mess_candidate_count())
	check(game.state == 1, "partida en curso")

	# Rutas aleatorias razonables por los pasillos
	var variants: Dictionary = {}
	var home: Vector2 = office.desks[0].home
	var target: Vector2 = office.machines[3].use_point
	for i in 30:
		var r: Array[Vector2] = office.plan_route(home, target)
		variants[str(r)] = true
		check_route_sane(r, target)
	check(variants.size() >= 2, "las rutas varían entre viajes (%d distintas)" % variants.size())

	# Primera avería a los ~6 s; dos empleados al inicio
	check(office.employee_count() == 2, "dos empleados al inicio (%d)" % office.employee_count())
	await frames(60 * 12)
	var printer: Machine = office.machines[0]
	check(printer.state == Machine.State.BROKEN, "la impresora se rompe sola")
	await frames(60 * 12)
	var mess_nodes: Array[Node] = get_tree().get_nodes_in_group("mess")
	check(mess_nodes.size() > 0, "una máquina rota lanza papeles")
	var inside: bool = true
	for m in mess_nodes:
		var mp: Vector2 = (m as Node2D).global_position
		if not Office.AREA.has_point(mp):
			inside = false
	check(inside, "los papeles caen dentro de la oficina")
	# Variedad: la suciedad ya no cae siempre en los mismos lugares
	var landings: Dictionary = {}
	var on_corridor: int = 0
	var landing_total: int = 60
	var saved_cap: int = game.tuning.max_mess_total
	game.tuning.max_mess_total = 999
	for i in landing_total:
		var known: Array = office.spots.keys()
		office.throw_paper(office.machines[1])
		for id in office.spots.keys():
			if id in known:
				continue
			var lp: Vector2 = office.spots[id]
			landings[str(lp.round())] = true
			if office.graph.distance_to_routes(lp) <= 10.0:
				on_corridor += 1
			office.spots.erase(id)
		for n in office.get_children():
			if n is ThrownPaper:
				n.queue_free()
	game.tuning.max_mess_total = saved_cap
	office.machines[1].mess_count = 0
	check(landings.size() >= 30, "la suciedad cae en lugares muy variados (%d lugares distintos en %d papeles)" % [landings.size(), landing_total])
	check(on_corridor == landing_total, "TODOS los papeles caen sobre las rutas de los empleados (%d de %d)" % [on_corridor, landing_total])

	# Reparar (variante 1) con panel sobre el jugador y bloqueo del otro
	Machine.force_variant = 0
	p1.global_position = printer.global_position + Vector2(0, -50)
	p2.global_position = printer.global_position + Vector2(40, -50)
	await frames(3)
	check(p1.hint == printer, "J1 detecta la máquina rota")
	await pulse("p1_interact")
	check(p1.state == Player.State.BUSY and printer.occupant == p1, "J1 empieza a reparar")
	check(p1.minigame != null and p1.minigame.get_parent() == p1, "el minijuego cuelga del jugador")
	await pulse("p2_interact")
	check(p2.state == Player.State.FREE, "J2 queda bloqueado mientras J1 repara")
	await solve(p1)
	check(printer.state == Machine.State.OK, "reparación (zona verde) completada")
	check(printer.grace_left > 1.5 and printer.grace_left <= 4.0, "gracia tras reparar (%.1f s)" % printer.grace_left)
	check(not printer.can_break(), "una máquina recién reparada no puede romperse")

	# Reparar (variante 2: mantener en zona)
	Machine.force_variant = 1
	printer.break_down()
	await frames(3)
	await pulse("p1_interact")
	check(p1.state == Player.State.BUSY and p1.minigame is RepairHoldMinigame, "variante 2 de reparación activa")
	await solve(p1)
	check(printer.state == Machine.State.OK, "reparación (mantener en zona) completada")

	# Dos paneles a la vez no se superponen
	var cafe: Machine = office.machines[2]
	var water: Machine = office.machines[3]
	cafe.break_down()
	Machine.force_variant = 0
	p1.global_position = cafe.global_position + Vector2(0, -50)
	p2.global_position = cafe.global_position + Vector2(30, -50)
	await frames(3)
	await pulse("p1_interact")
	await pulse("p2_interact")
	await frames(5)
	var overlap: bool = false
	if p1.minigame != null and p2.minigame != null:
		var a: Rect2 = Rect2(p1.minigame.global_position + Minigame.PANEL.position, Minigame.PANEL.size)
		var b: Rect2 = Rect2(p2.minigame.global_position + Minigame.PANEL.position, Minigame.PANEL.size)
		overlap = a.intersects(b)
		check(p2.state == Player.State.BUSY or overlap == false, "paneles de los dos jugadores")
	p1.cancel_task()
	p2.cancel_task()
	check(not overlap, "los paneles de los dos jugadores no se superponen")
	water.break_down()
	cafe.on_task_success()
	water.on_task_success()

	# Limpiar (variante 1, con error) y (variante 2)
	office.throw_paper(printer)
	office.throw_paper(printer)
	await frames(90)
	var mess_list: Array[Node] = get_tree().get_nodes_in_group("mess")
	check(mess_list.size() >= 2, "hay suciedad para limpiar (%d)" % mess_list.size())
	Mess.force_variant = 0
	var mess: Mess = mess_list[0] as Mess
	p1.global_position = mess.global_position
	await frames(3)
	check(p1.hint == mess, "J1 detecta la suciedad")
	await pulse("p1_interact")
	check(p1.state == Player.State.BUSY, "J1 empieza a limpiar")
	await frames(30)
	var cm: CleanMinigame = p1.minigame as CleanMinigame
	check(cm != null, "limpieza por secuencia activa")
	var wrong: int = (cm._sequence[0] + 1) % 4
	await pulse("p1_" + CleanMinigame.DIR_NAMES[wrong])
	check(cm._cooldown_left > 0.0, "error en limpieza activa el cooldown")
	await frames(90)
	check(cm._cooldown_left <= 0.0 and cm._index == 0, "la tarea se reinicia tras el cooldown")
	var before: int = get_tree().get_nodes_in_group("mess").size()
	var spots_before: int = office.spots.size()
	await solve(p1)
	await frames(3)
	check(get_tree().get_nodes_in_group("mess").size() == before - 1, "limpiar por secuencia elimina la mancha")
	check(office.spots.size() == spots_before - 1, "el lugar de suciedad se libera al limpiar (%d -> %d)" % [spots_before, office.spots.size()])

	Mess.force_variant = 1
	var mess2: Mess = get_tree().get_nodes_in_group("mess")[0] as Mess
	p1.global_position = mess2.global_position
	await frames(3)
	await pulse("p1_interact")
	check(p1.minigame is CleanScrubMinigame, "limpieza por fregado activa")
	before = get_tree().get_nodes_in_group("mess").size()
	await solve(p1)
	await frames(3)
	check(get_tree().get_nodes_in_group("mess").size() == before - 1, "limpiar fregando elimina la mancha")

	# Protección: no se rompe mientras un empleado la tiene reservada
	var other: Machine = office.machines[1]
	other.state = Machine.State.OK
	other.grace_left = 0.0
	other.reserved_by = office.employees[0]
	check(not other.can_break(), "una máquina reservada por un empleado no se rompe")
	other.reserved_by = null
	check(other.can_break(), "sin reserva ni gracia sí puede romperse")

	# Estadísticas individuales
	check(p1.repairs >= 2, "J1 cuenta arreglos (%d)" % p1.repairs)
	check(p1.cleans >= 2, "J1 cuenta limpiezas (%d)" % p1.cleans)
	check(p1.mistakes >= 1, "J1 cuenta errores (%d)" % p1.mistakes)

	# Idiomas
	Lang.set_language("en")
	check(Lang.t("menu.play") == "Play", "inglés")
	Lang.set_language("pt")
	check(Lang.t("menu.play") == "Jogar", "portugués de Brasil")
	Lang.set_language("es")
	check(Lang.t("menu.play") == "Jugar", "español")
	var missing: int = 0
	for key in Lang.TEXT:
		for code in Lang.LANGS:
			if not (Lang.TEXT[key] as Dictionary).has(code):
				missing += 1
	check(missing == 0, "todas las claves tienen los 3 idiomas")

	# Modificadores con timer: cada uno cambia algo distinto y termina solo
	p1.global_position = Vector2(640, 640)
	var normal_slide: float = await slide_distance()
	Modifiers.force_key = "mod.slippery"
	office.modifiers.countdown = 0.05
	await frames(10)
	check(game.slippery and office.modifiers.is_active(), "el modificador se activa al llegar el timer")
	var slippery_slide: float = await slide_distance()
	check(slippery_slide > normal_slide + 10.0, "con suelo resbaladizo el jugador patina (%.0f vs %.0f px)" % [slippery_slide, normal_slide])
	office.modifiers.active_left = 0.05
	await frames(10)
	check(not game.slippery and not office.modifiers.is_active(), "el suelo resbaladizo termina solo")
	check(office.modifiers.countdown > 20.0, "arranca la recuperación antes del siguiente")

	Modifiers.force_key = "mod.reversed"
	office.modifiers.countdown = 0.05
	await frames(10)
	check(game.reversed and not game.slippery, "movimiento invertido se activa")
	p1.global_position = Vector2(640, 640)
	p1.velocity = Vector2.ZERO
	await frames(2)
	var x_before: float = p1.global_position.x
	Input.action_press("p1_right")
	await frames(20)
	Input.action_release("p1_right")
	check(p1.global_position.x < x_before - 20.0, "con movimiento invertido 'derecha' mueve a la izquierda")
	check(office.modifiers.active_left < game.tuning.modifier_duration_reversed + 0.1, "dura menos que los otros")
	office.modifiers.active_left = 0.05
	await frames(10)
	check(not game.reversed, "movimiento invertido termina solo")

	Modifiers.force_key = "mod.overload"
	office.modifiers.countdown = 0.05
	await frames(10)
	check(game.overload, "sobrecarga de oficina se activa")
	office.modifiers.active_left = 0.05
	await frames(10)
	check(not game.overload, "la sobrecarga termina sola")
	Modifiers.force_key = ""

	# Sin forzar, el sorteo no repite el anterior y siempre es un modificador válido
	var valid: bool = true
	var seen: Dictionary = {}
	var m := Modifiers.new()
	for i in 30:
		m._start()
		valid = valid and (m.active_key in Modifiers.POOL)
		seen[m.active_key] = true
		m._end()
	check(valid and seen.size() == Modifiers.POOL.size(), "el sorteo cubre los %d modificadores (%d)" % [Modifiers.POOL.size(), seen.size()])
	m.free()
	game.slippery = false
	game.reversed = false
	game.clear_modifiers()

	# Ritmo creciente: cada minuto los empleados se apuran un escalón
	var base_speed: float = game.tuning.employee_speed
	var saved_survived: float = game.survived
	game.survived = 10.0
	var s0: float = game.employee_speed_now()
	var w0: float = game.work_wait_scale()
	game.survived = 130.0
	var s2: float = game.employee_speed_now()
	var w2: float = game.work_wait_scale()
	game.survived = 100000.0
	var s_max: float = game.employee_speed_now()
	var w_min: float = game.work_wait_scale()
	game.survived = saved_survived
	check(is_equal_approx(s0, base_speed), "al inicio la velocidad es la base (%.0f)" % s0)
	check(s2 > s0 * 1.15 and s2 < s0 * 1.25, "a los 2 minutos van ~20 %% más rápido (%.0f)" % s2)
	check(w2 < w0, "a los 2 minutos esperan menos en su puesto (%.2f < %.2f)" % [w2, w0])
	check(is_equal_approx(s_max, base_speed * (1.0 + game.tuning.pace_speed_max_bonus)), "la velocidad tiene tope (%.0f)" % s_max)
	check(is_equal_approx(w_min, game.tuning.pace_wait_min_scale), "las esperas tienen mínimo (%.2f)" % w_min)
	var pace_events: Array[int] = []
	game.pace_increased.connect(func(l: int) -> void: pace_events.append(l))
	game._pace_seen = 0
	game.survived = 59.9
	await frames(20)
	check(pace_events.size() >= 1 and pace_events[0] == 1, "se emite el aviso al cumplir el primer minuto (%s)" % str(pace_events))
	game.survived = saved_survived
	game._pace_seen = game.pace_level()

	# Un solo viaje a la vez durante el primer minuto
	check(max_trips_early <= 1, "máximo 1 viaje simultáneo al principio (visto %d)" % max_trips_early)

	# Sin hacer nada la partida debe terminar por paciencia
	Engine.time_scale = 8.0
	var guard: int = 0
	while game.state == 1 and guard < 60 * 60 * 3:
		guard += 1
		await get_tree().process_frame
	Engine.time_scale = 1.0
	check(game.state == 2, "la partida termina cuando la paciencia llega a 0 (%.0f s de juego)" % game.survived)
	check(office.employee_count() >= 2, "van apareciendo empleados (%d)" % office.employee_count())

	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)


func check_route_sane(route: Array[Vector2], target: Vector2) -> void:
	if route.is_empty() or route[route.size() - 1] != target:
		failures += 1
		print("FALLA ruta inválida: ", route)
