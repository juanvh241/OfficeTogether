extends Node
## Prueba del modo por niveles y de las mejoras contra el "cada uno en su mitad":
##   godot --headless --fixed-fps 60 res://scenes/dev/level_test.tscn

var failures: int = 0
var game: Node
var office: Office


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	_run.call_deferred()


func new_office() -> Office:
	if is_instance_valid(office):
		office.free()
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	return office


func find_button(text: String) -> Button:
	for n in office.find_children("*", "Button", true, false):
		if (n as Button).text == text:
			return n as Button
	return null


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	game.level_stars.clear()

	# --- Fichas de nivel -------------------------------------------------------
	check(game.level_count() == 3, "hay 3 niveles cargados (%d)" % game.level_count())
	var l1: LevelData = game.get_level(0)
	var l2: LevelData = game.get_level(1)
	var l3: LevelData = game.get_level(2)
	check(l1.machine_ids.size() < l2.machine_ids.size() and l2.machine_ids.size() < l3.machine_ids.size(), "cada nivel suma máquinas (%d, %d, %d)" % [l1.machine_ids.size(), l2.machine_ids.size(), l3.machine_ids.size()])
	check(l1.employees_max < l3.employees_max and l1.employees_start <= l2.employees_start, "cada nivel suma oficinistas")
	check(l1.duration < l2.duration and l2.duration < l3.duration, "los niveles se alargan")
	check(l1.modifiers.is_empty() and l2.modifiers.is_empty() and l3.modifiers == ["mod.slippery"], "sin eventos en 1 y 2; suelo resbaladizo recién en el 3")
	check(l1.stars_for(95.0) == 3 and l1.stars_for(60.0) == 2 and l1.stars_for(10.0) == 1, "estrellas según la paciencia que queda")
	check(not game.is_level_unlocked(1) and game.is_level_unlocked(0), "al inicio solo el nivel 1 está abierto")
	game.level_stars[0] = 1
	check(game.is_level_unlocked(1) and not game.is_level_unlocked(2), "ganar el nivel 1 abre el 2")
	game.level_stars.clear()

	# --- El nivel pisa el balance sin tocar el base -----------------------------
	var base_employees: int = game.base_tuning.employees_start
	game.play_level(0)
	check(game.tuning != game.base_tuning and game.tuning.employees_max == l1.employees_max, "el nivel usa una copia del balance con sus valores")
	check(game.base_tuning.employees_start == base_employees, "el balance base queda intacto")
	game.play_infinite()
	check(game.level == null and game.tuning == game.base_tuning, "el modo infinito vuelve al balance base")

	# --- Nivel 1 en acción -----------------------------------------------------
	game.play_level(0)
	new_office()
	await frames(5)
	var active: int = 0
	for m in office.machines:
		if m.active:
			active += 1
	check(office.machines.size() == l1.machine_ids.size() and active == 2 and office.machines[0].machine_name == "machine.water" and office.machines[1].machine_name == "machine.printer", "nivel 1: solo existen el dispenser y la impresora (no hay máquinas bloqueadas)")
	check(office.machines[0].position == Office.MACHINE_SLOTS[0]["pos"] and office.machines[1].position == Office.MACHINE_SLOTS[5]["pos"], "nivel 1: dispenser arriba a la izquierda e impresora al centro abajo")
	check(not office.modifiers.has_events() and office.modifiers.countdown > 100000.0, "nivel 1: sin modificadores")
	check(game.employee_speed_now() == game.tuning.employee_speed, "nivel 1: los empleados no se apuran con el tiempo")
	var closed_ever_broken: bool = false
	var max_broken: int = 0
	var max_employees: int = 0
	var chose_inactive: bool = false
	Engine.time_scale = 4.0
	while game.survived < 80.0 and game.state == 1:
		await get_tree().process_frame
		var broken: int = 0
		for m in office.machines:
			if m.state == Machine.State.BROKEN:
				broken += 1
				if not m.active:
					closed_ever_broken = true
		max_broken = maxi(max_broken, broken)
		max_employees = maxi(max_employees, office.employee_count())
		for e in office.employees:
			if e.machine != null and not e.machine.active:
				chose_inactive = true
	Engine.time_scale = 1.0
	check(not closed_ever_broken, "nivel 1: las máquinas fuera de servicio nunca se rompen")
	check(max_broken <= 1, "nivel 1: una sola avería a la vez (visto %d)" % max_broken)
	check(max_employees <= l1.employees_max and max_employees >= 1, "nivel 1: pocos oficinistas (%d)" % max_employees)
	check(not chose_inactive, "los empleados nunca van a una máquina fuera de servicio")
	check(not game.slippery and not game.reversed and not game.overload, "nivel 1: ningún modificador activo")

	# --- Ganar el nivel --------------------------------------------------------
	for m in office.machines:
		m.state = Machine.State.OK
	for n in get_tree().get_nodes_in_group("mess"):
		n.remove_from_group("mess")
		n.queue_free()
	await frames(2)
	game.productivity = 99.5
	game.patience = 100.0
	var won_signal: Array[int] = []
	game.level_won.connect(func(i: int, s: int, _t: float) -> void: won_signal.append(s))
	await frames(40)
	check(game.state == 2 and game.won, "al llenar la productividad se gana el nivel")
	check(won_signal.size() == 1 and won_signal[0] == 3, "paciencia llena = 3 estrellas (%s)" % str(won_signal))
	check(game.stars_of(0) == 3 and game.is_level_unlocked(1), "las estrellas se guardan y se abre el nivel 2")
	check(find_button("Siguiente") != null, "la pantalla de resultados ofrece pasar al siguiente nivel")
	game.level_stars[0] = 3

	# --- Perder un nivel --------------------------------------------------------
	game.play_level(1)
	new_office()
	await frames(5)
	var l2_names: Array[String] = []
	for m in office.machines:
		l2_names.append(m.machine_name)
	check(office.machines.size() == 3 and "machine.vending" in l2_names and not ("machine.coffee" in l2_names), "nivel 2: tres máquinas, con expendedora y sin cafetera")
	game.patience = 1.0
	game.register_anger()
	await frames(20)
	check(game.state == 2 and not game.won and game.stars_of(1) == 0, "perder un nivel no da estrellas")
	check(find_button("Siguiente") == null and find_button("Niveles") != null, "al perder se ofrece reintentar y volver a niveles")

	# --- Nivel 3: aparece el primer modificador ------------------------------------
	game.play_level(2)
	new_office()
	await frames(5)
	check(office.modifiers.has_events() and office.modifiers.pool == ["mod.slippery"], "nivel 3: tiene eventos (solo suelo resbaladizo)")
	office.modifiers.countdown = 0.05
	await frames(10)
	check(game.slippery and not game.reversed, "nivel 3: el suelo resbaladizo se activa")
	for m in office.machines:
		check(m.active, "nivel 3: %s en servicio" % m.machine_name)

	# --- Mejoras contra el 'cada uno en su mitad' ------------------------------------
	game.play_infinite()
	new_office()
	await frames(5)
	var director: Director = null
	for c in office.get_children():
		if c is Director:
			director = c
			c.set_process(false)
	var candidates: Array[Machine] = []
	for m in office.machines:
		m.state = Machine.State.OK
		m.grace_left = 0.0
		candidates.append(m)
	office.players[0].global_position = Vector2(150, 380)
	office.players[1].global_position = Vector2(200, 400)
	await frames(2)
	var right: int = 0
	for i in 600:
		director._last_side = 0
		director._side_streak = 0
		if director.pick_machine(candidates).global_position.x > 400.0:
			right += 1
	check(right > 600 * 0.75, "con los dos jugadores a la izquierda, las averías prefieren el centro y la derecha (%d%%)" % int(right / 6.0))
	director._last_side = -1
	director._side_streak = 2
	var left_after_streak: int = 0
	for i in 600:
		if director.pick_machine(candidates).global_position.x < 420.0:
			left_after_streak += 1
	check(left_after_streak < 600 * 0.2, "tras dos averías seguidas del mismo lado, ese lado casi no se repite (%d%%)" % int(left_after_streak / 6.0))

	# Los papeles vuelan lejos de la máquina que los lanza (y caen en lugares distintos)
	var origin: Vector2 = office.machines[0].global_position
	var all_dist: float = 0.0
	var candidates_pos: Array[Vector2] = office.mess_candidate_positions()
	for cp in candidates_pos:
		all_dist += cp.distance_to(origin)
	all_dist /= candidates_pos.size()
	# Todos los lugares posibles están sobre las rutas de los empleados y lejos de las máquinas
	var off_route: int = 0
	var near_machine: int = 0
	for cp in candidates_pos:
		if office.graph.distance_to_routes(cp) > 1.0:
			off_route += 1
		for mm in office.machines:
			if cp.distance_to(mm.global_position) < 85.0:
				near_machine += 1
	check(off_route == 0, "ningún lugar posible queda fuera de las rutas de los empleados (%d fuera)" % off_route)
	check(near_machine == 0, "ningún lugar posible queda sobre una máquina (%d)" % near_machine)
	check(candidates_pos.size() >= 80, "hay muchos más lugares que los 5 originales (%d)" % candidates_pos.size())
	var off_after_jitter: int = 0
	var landed_dist: float = 0.0
	var clear_of_machines: bool = true
	var distinct: Dictionary = {}
	game.tuning.max_mess_total = 999
	for i in 60:
		office.spots.clear()
		office.machines[0].mess_count = 0
		office.throw_paper(office.machines[0])
		for lp in office.spots.values():
			landed_dist += (lp as Vector2).distance_to(origin)
			distinct[str((lp as Vector2).round())] = true
			if office.graph.distance_to_routes(lp as Vector2) > 10.0:
				off_after_jitter += 1
			for m in office.machines:
				if (lp as Vector2).distance_to(m.global_position) < 70.0:
					clear_of_machines = false
		for n in office.get_children():
			if n is ThrownPaper:
				n.queue_free()
	landed_dist /= 60.0
	check(landed_dist > all_dist * 1.2, "los papeles caen más lejos que el promedio del mapa (%.0f vs %.0f px)" % [landed_dist, all_dist])
	check(distinct.size() >= 25, "y en lugares variados (%d distintos en 60)" % distinct.size())
	check(clear_of_machines, "nunca caen pegados a una máquina")
	check(off_after_jitter == 0, "todos los papeles caen sobre una ruta, incluso con el desvío al azar (%d fuera)" % off_after_jitter)

	game.play_infinite()
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
