extends Node
## Prueba de estrés de enojos con suciedad en el camino:
##   godot --headless --fixed-fps 60 res://scenes/dev/anger_test.tscn
## Busca dos fallas reportadas por el equipo:
##   1) un empleado que pasa por una mancha y NO se enoja;
##   2) un empleado que se enoja con una mancha pero NO vuelve a su puesto, sigue hacia la máquina.

const TRIALS: int = 160

var failures: int = 0
var game: Node
var office: Office
var angers: int = 0
var anger_log: Array[String] = []


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func reset_world() -> void:
	for n in get_tree().get_nodes_in_group("mess"):
		n.remove_from_group("mess")
		n.queue_free()
	office.spots.clear()
	for m in office.machines:
		m.state = Machine.State.OK
		m.reserved_by = null
		m.grace_left = 0.0
		m.mess_count = 0
	# Los demás se quedan quietos: si no, salen solos a caminar por la misma mancha.
	for emp in office.employees:
		emp._timer = 9999.0
	game.patience = game.tuning.patience_max
	game._since_anger = 0.0
	office._active_trips = 0
	await get_tree().process_frame
	await get_tree().process_frame


func mess_positions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for n in get_tree().get_nodes_in_group("mess"):
		if not (n as Node).is_queued_for_deletion():
			out.append((n as Node2D).global_position)
	return out


func nearest_mess(p: Vector2) -> float:
	var best: float = INF
	for mp in mess_positions():
		best = minf(best, mp.distance_to(p))
	return best


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	game.play_infinite()
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await get_tree().process_frame
	for i in 4:
		office.spawn_employee()
	for e in office.employees:
		e._timer = 9999.0
	game.employee_angered.connect(func() -> void:
		angers += 1
		var who: String = ""
		for emp in office.employees:
			if emp._angry_left > 1.35:
				who += " [%s estado=%d pos=%s]" % [emp.name, emp.state, str(emp.global_position.round())]
		anger_log.append(who))
	Engine.time_scale = 3.0

	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var missed: int = 0
	var continued: int = 0
	var expected_angry_ok: int = 0
	var expected_angry_total: int = 0
	var unfinished: int = 0
	var worst_forward: float = 0.0
	var examples: Array[String] = []
	var mismatches: Array[String] = []

	for trial in TRIALS:
		await reset_world()
		var e: Employee = office.employees[rng.randi() % office.employees.size()]
		e.state = Employee.State.WORKING
		e.position = e.desk.home
		e._timer = 9999.0
		var target: Machine = office.machines[rng.randi() % office.machines.size()]
		var route: Array[Vector2] = office.plan_route(e.position, target.use_point)

		# Una mancha puesta justo sobre un tramo de la ruta (con el mismo desvío que en el juego)
		var seg: int = rng.randi_range(1, maxi(route.size() - 2, 1))
		var a: Vector2 = route[seg - 1]
		var b: Vector2 = route[mini(seg, route.size() - 1)]
		var spot: Vector2 = a.lerp(b, rng.randf_range(0.15, 0.85)) + Vector2(rng.randf_range(-7, 7), rng.randf_range(-7, 7))
		var near_machine: bool = spot.distance_to(target.use_point) < 60.0 or spot.distance_to(target.position) < 90.0
		var ms := Mess.new()
		ms.office = office
		ms.kind = ["paper", "coffee", "water", "chips"][rng.randi() % 4]
		office.add_child(ms)
		ms.global_position = spot

		angers = 0
		anger_log.clear()
		e.machine = target
		target.reserved_by = e
		e._route = route.duplicate()
		e._angry_this_trip = false
		e._blocked_time = 0.0
		office.trip_started()
		e.state = Employee.State.GOING

		var was_going: bool = true
		var anger_pos: Vector2 = Vector2.ZERO
		var d_machine_at_anger: float = 0.0
		var min_after: float = INF
		var frames_after: int = 0
		var angered_by_mess: bool = false
		var guard: int = 0
		var min_to_my_mess: float = INF
		var route_at_anger: String = ""
		var states_seen: Dictionary = {}
		while e.state != Employee.State.WORKING and guard < 4000:
			guard += 1
			states_seen[e.state] = true
			await get_tree().process_frame
			if e.state == Employee.State.GOING:
				min_to_my_mess = minf(min_to_my_mess, e.global_position.distance_to(spot))
			# 1) ¿pasó cerca de una mancha sin enojarse?
			if e.state == Employee.State.GOING and not e._angry_this_trip and nearest_mess(e.global_position) < 20.0:
				missed += 1
				if examples.size() < 4:
					examples.append("NO SE ENOJÓ: trial %d, pos %s, mancha a %.1f px" % [trial, str(e.global_position.round()), nearest_mess(e.global_position)])
			# 2) tras enojarse, ¿vuelve o sigue hacia la máquina?
			if was_going and e.state == Employee.State.RETURNING:
				was_going = false
				anger_pos = e.global_position
				d_machine_at_anger = e.global_position.distance_to(target.global_position)
				angered_by_mess = target.state == Machine.State.OK
				route_at_anger = str(e._route)
				min_after = d_machine_at_anger
			if not was_going and frames_after < 120:
				frames_after += 1
				min_after = minf(min_after, e.global_position.distance_to(target.global_position))
		if guard >= 4000:
			unfinished += 1
		if not was_going and angered_by_mess:
			var forward: float = d_machine_at_anger - min_after
			worst_forward = maxf(worst_forward, forward)
			if forward > 25.0 + 0.5 * anger_pos.distance_to(e.desk.home):
				continued += 1
				if examples.size() < 8:
					examples.append("SIGUIÓ HACIA LA MÁQUINA: trial %d, se enojó en %s y se acercó %.0f px más a %s (escritorio en %s, máquina en %s)" % [trial, str(anger_pos.round()), forward, target.machine_name, str(e.desk.home.round()), str(target.global_position.round())])
		if not near_machine:
			expected_angry_total += 1
			if angers == 1:
				expected_angry_ok += 1
			elif mismatches.size() < 6:
				mismatches.append("ENOJOS=%d: trial %d, mancha en %s (ruta de %d puntos, tramo %d), mínima distancia a la mancha %.1f px, estados %s, elegido %s, enojos:%s" % [angers, trial, str(spot.round()), route.size(), seg, min_to_my_mess, str(states_seen.keys()), e.name, str(anger_log)])
		ms.queue_free()

	Engine.time_scale = 1.0
	for line in mismatches:
		print("   ", line)
	for line in examples:
		print("   ", line)
	print("   resumen: %d viajes, enojos esperados bien=%d/%d, no se enojó=%d, siguió hacia la máquina=%d (peor: %.0f px), viajes sin terminar=%d" % [TRIALS, expected_angry_ok, expected_angry_total, missed, continued, worst_forward, unfinished])
	check(missed == 0, "un empleado que pasa por una mancha siempre se enoja (%d casos fallidos)" % missed)
	check(expected_angry_ok == expected_angry_total, "un viaje con una mancha en la ruta termina en exactamente un enojo (%d de %d)" % [expected_angry_ok, expected_angry_total])
	check(continued == 0, "tras enojarse por una mancha el empleado vuelve a su puesto y no sigue hacia la máquina (%d casos, peor %.0f px)" % [continued, worst_forward])
	check(unfinished == 0, "todos los viajes terminan (%d sin terminar)" % unfinished)
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
