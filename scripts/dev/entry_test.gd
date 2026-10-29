extends Node
## Prueba de la entrada de empleados, el enojo persistente y las animaciones de tarea:
##   godot --headless --fixed-fps 60 res://scenes/dev/entry_test.tscn

var failures: int = 0
var game: Node
var office: Office


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	game.play_infinite()
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await frames(3)

	# --- Entrada desde fuera de la pantalla ---------------------------------------
	office.spawn_employee(true)
	office.spawn_employee(true)
	var a: Employee = office.employees[0]
	var b: Employee = office.employees[1]
	a._timer = 9999.0
	b._timer = 9999.0
	check(a.state == Employee.State.ENTERING and (a.position.x < 0.0 or a.position.x > 1280.0), "el empleado nuevo empieza fuera de la pantalla (%s)" % str(a.position))
	check(b._enter_delay > 0.0, "el segundo entra un poco después del primero")
	Engine.time_scale = 4.0
	var guard: int = 0
	while (a.state == Employee.State.ENTERING or b.state == Employee.State.ENTERING) and guard < 3000:
		guard += 1
		await get_tree().process_frame
	Engine.time_scale = 1.0
	check(guard < 3000, "los dos llegan a su puesto (%d cuadros)" % guard)
	check(a.state == Employee.State.WORKING and a.position.distance_to(a.desk.home) < 1.0, "el primero queda trabajando en su escritorio")
	check(b.state == Employee.State.WORKING and b.position.distance_to(b.desk.home) < 1.0, "el segundo también")
	check(a.collision_mask == 1, "al llegar vuelve a chocar con los jugadores")

	# --- El enojo dura hasta volver al escritorio ----------------------------------
	for e in office.employees:
		e._timer = 9999.0
	var target: Machine = office.machines[0]
	a.machine = target
	target.reserved_by = a
	a._route = office.plan_route(a.position, target.use_point)
	a._angry_this_trip = false
	office.trip_started()
	a.position = target.use_point + Vector2(0, 40)
	a.state = Employee.State.GOING
	check(not a.is_angry(), "yendo a la máquina no está enojado")
	a._get_angry()
	check(a.is_angry() and a.state == Employee.State.RETURNING, "al enojarse queda rojo y vuelve")
	var still_angry: bool = true
	var seen_returning: int = 0
	Engine.time_scale = 4.0
	guard = 0
	while a.state == Employee.State.RETURNING and guard < 3000:
		guard += 1
		seen_returning += 1
		if not a.is_angry():
			still_angry = false
		await get_tree().process_frame
	Engine.time_scale = 1.0
	check(seen_returning > 30 and still_angry, "sigue enojado todo el camino de vuelta (%d cuadros)" % seen_returning)
	check(a.state == Employee.State.WORKING and not a.is_angry(), "al llegar a su escritorio se calma")

	# --- Animaciones de tarea -----------------------------------------------------------
	var p: Player = office.players[0]
	var broken: Machine = office.machines[1]
	p.global_position = broken.global_position + Vector2(0, 60)
	await frames(2)
	p.start_task(broken)
	await frames(30)
	check(p.state == Player.State.BUSY and p._anim > 0.2, "reparando: el jugador anima la llave (%.2f s)" % p._anim)
	p.cancel_task()
	var mess := Mess.new()
	mess.office = office
	mess.kind = "paper"
	office.add_child(mess)
	mess.global_position = p.global_position + Vector2(80, 0)
	await frames(2)
	p.start_task(mess)
	await frames(30)
	check(p.state == Player.State.BUSY and p._anim > 0.2, "limpiando: el jugador anima la escoba (%.2f s)" % p._anim)
	p.cancel_task()
	check(p.state == Player.State.FREE, "al cancelar vuelve a estar libre")

	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
