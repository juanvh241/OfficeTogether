extends Node
## Prueba del comportamiento de empleados (enojos, bloqueo, manchas, viajes simultáneos):
##   godot --headless --fixed-fps 60 res://scenes/dev/employee_test.tscn

var failures: int = 0
var game: Node
var office: Office
var angers: int = 0
var trace: bool = false


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	_run.call_deferred()


func start_trip(e: Employee, m: Machine) -> void:
	if e.state != Employee.State.WORKING:
		print("FALLA el empleado no estaba libre al iniciar el viaje de prueba")
		failures += 1
	e.machine = m
	m.reserved_by = e
	e._route = office.plan_route(e.position, m.use_point)
	e._angry_this_trip = false
	e._blocked_time = 0.0
	office.trip_started()
	e.state = Employee.State.GOING


## Espera (en segundos de juego) a que el empleado vuelva a su puesto.
func wait_home(e: Employee, max_seconds: float) -> float:
	var t: float = 0.0
	var last_state: int = -1
	var last_trips: int = -1
	while e.state != Employee.State.WORKING and t < max_seconds:
		await get_tree().process_frame
		t += get_process_delta_time()
		if trace and (e.state != last_state or office._active_trips != last_trips):
			print("      t=%.1f state=%d trips=%d angers=%d pos=(%.0f,%.0f)" % [t, e.state, office._active_trips, angers, e.position.x, e.position.y])
			last_state = e.state
			last_trips = office._active_trips
	return t


func reset_world() -> void:
	for n in get_tree().get_nodes_in_group("mess"):
		n.queue_free()
	for m in office.machines:
		m.state = Machine.State.OK
		m.reserved_by = null
		m.grace_left = 0.0
		m.mess_count = 0
	office.spots.clear()
	game.patience = game.tuning.patience_max
	angers = 0
	game._since_anger = 0.0
	await frames(3)


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	game.employee_angered.connect(func() -> void: angers += 1)
	add_child(office)
	# Sin director ni modificadores: controlamos todo a mano.
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await frames(3)
	office.spawn_employee()
	var e: Employee = office.employees[0]
	e._timer = 9999.0
	var machine: Machine = office.machines[3]
	Engine.time_scale = 4.0
	var full: float = game.tuning.patience_max
	var penalty: float = game.tuning.anger_penalty

	# A) Máquina sana: usa, no se enoja, vuelve y libera todo
	await reset_world()
	start_trip(e, machine)
	var passed_using: bool = false
	var guard: int = 0
	while e.state != Employee.State.WORKING and guard < 3000:
		guard += 1
		if e.state == Employee.State.USING:
			passed_using = true
		await get_tree().process_frame
	check(passed_using, "A) llega a la máquina sana y la usa")
	check(is_equal_approx(game.patience, full), "A) no baja la paciencia")
	check(machine.reserved_by == null and office._active_trips == 0, "A) libera la máquina y el cupo de viaje")

	# B) Máquina rota: un enojo exacto y vuelve
	await reset_world()
	machine.break_down()
	start_trip(e, machine)
	await wait_home(e, 60.0)
	check(angers == 1, "B) máquina rota causa exactamente un enojo (%d)" % angers)
	check(e.state == Employee.State.WORKING and office._active_trips == 0, "B) vuelve al puesto y libera el viaje")

	# C y D) Mancha en el camino (con y sin máquina rota) desde todos los puestos y hacia todas las máquinas
	var bad: int = 0
	var combos: int = 0
	for d in office.desks.size():
		for mi in office.machines.size():
			for broken in [false, true]:
				await reset_world()
				e.desk = office.desks[d]
				e.position = e.desk.home
				e.state = Employee.State.WORKING
				e._timer = 9999.0
				var target: Machine = office.machines[mi]
				for mm in office.machines:
					mm.mess_count = 99
				if broken:
					target.break_down()
				var r: Array[Vector2] = office.plan_route(e.position, target.use_point)
				var m := Mess.new()
				m.office = office
				office.add_child(m)
				m.global_position = r[mini(2, r.size() - 1)]
				start_trip(e, target)
				e._route = r.duplicate()
				trace = false
				print("   -- combo puesto=%d maquina=%d rota=%s" % [d, mi, str(broken)]) if trace else null
				var took: float = await wait_home(e, 60.0)
				combos += 1
				var ok: bool = angers == 1 and e.state == Employee.State.WORKING and office._active_trips == 0
				if not ok:
					bad += 1
					print("   combo fallido: puesto=%d máquina=%d rota=%s enojos=%d estado=%d viajes=%d t=%.0f ruta=%d" % [d, mi, str(broken), angers, e.state, office._active_trips, took, r.size()])
	check(bad == 0, "C/D) mancha en el camino = un solo enojo y el viaje termina (%d combinaciones, %d con problemas)" % [combos, bad])
	e.desk = office.desks[0]
	e.position = e.desk.home
	e.state = Employee.State.WORKING
	e._timer = 9999.0
	office._active_trips = 0
	machine = office.machines[3]

	# E) Un jugador parado en el camino lo bloquea: espera y se enoja
	var route: Array[Vector2] = []
	await reset_world()
	var p1: Player = office.players[0]
	route = office.plan_route(e.position, machine.use_point)
	p1.global_position = route[0]
	start_trip(e, machine)
	e._route = route.duplicate()
	var waited: float = 0.0
	while e.state == Employee.State.GOING and waited < 12.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
	check(e.state == Employee.State.RETURNING and waited >= 3.0, "E) bloqueado por un jugador espera ~4 s y se enoja (%.1f s)" % waited)
	check(angers == 1, "E) el bloqueo cuesta un enojo (%d)" % angers)
	var back: float = await wait_home(e, 60.0)
	check(e.state == Employee.State.WORKING, "E) igual vuelve a su puesto aunque el jugador siga ahí (%.0f s)" % back)
	p1.global_position = Vector2(585, 390)

	# F) Salidas simultáneas: 1 solo en el primer minuto, hasta 3 después
	await reset_world()
	for i in 3:
		office.spawn_employee()
	check(office.employees.size() == 4, "F) 4 empleados en 4 puestos")
	game.survived = 10.0
	var max_early: int = 0
	for emp in office.employees:
		emp._timer = 0.05
	for i in 240:
		await get_tree().process_frame
		max_early = maxi(max_early, office._active_trips)
	check(max_early == 1, "F) primer minuto: máximo 1 viaje a la vez (visto %d)" % max_early)
	# Deja que terminen los viajes y reabre el cupo
	for emp in office.employees:
		emp._timer = 9999.0
	for emp in office.employees:
		await wait_home(emp, 80.0)
	await reset_world()
	game.survived = 100.0
	for emp in office.employees:
		emp._timer = 0.05
	var max_late: int = 0
	for i in 120:
		await get_tree().process_frame
		max_late = maxi(max_late, office._active_trips)
	check(max_late == 3, "F) después del minuto: hasta 3 viajes a la vez (visto %d)" % max_late)

	Engine.time_scale = 1.0
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
