extends Node
## Prueba del aviso mínimo de avería: desde que se rompe una máquina hasta que un empleado llega
## a ella pasa al menos `break_warning_time`, esté donde esté el empleado y la máquina.
##   godot --headless --fixed-fps 60 res://scenes/dev/warning_test.tscn

var failures: int = 0
var game: Node
var office: Office
var angers: int = 0
var arrival_point: Vector2 = Vector2.ZERO


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func settle() -> void:
	for e in office.employees:
		e.state = Employee.State.WORKING
		e.position = e.desk.home
		e.velocity = Vector2.ZERO
		e._timer = 0.2
		e._route.clear()
		e._angry_this_trip = false
		e.machine = null
	for m in office.machines:
		m.state = Machine.State.OK
		m.reserved_by = null
		m.mess_count = 0
		m.grace_left = 0.0
		m.broken_age = 0.0
		m.active = false
	office._active_trips = 0
	for n in get_tree().get_nodes_in_group("mess"):
		n.remove_from_group("mess")
		n.queue_free()
	office.spots.clear()
	game.patience = game.tuning.patience_max
	await get_tree().process_frame
	await get_tree().process_frame


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	game.play_infinite()
	game.tuning.trips_after_grace = 4
	game.tuning.trips_grace_seconds = 0.0
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await get_tree().process_frame
	for i in 4:
		office.spawn_employee()
	game.survived = 100.0
	game.employee_angered.connect(func() -> void:
		# Solo cuenta el enojo de quien llegó a la máquina (no el de una mancha en el camino)
		for e in office.employees:
			if e._angry_left > 1.35 and e.global_position.distance_to(arrival_point) < 30.0:
				angers += 1)
	var warn: float = game.tuning.break_warning_time
	check(warn >= 5.0, "el aviso mínimo del infinito es razonable (%.1f s)" % warn)

	var shortest: float = INF
	var longest: float = 0.0
	var arrivals: int = 0
	var never: int = 0
	var near_checked: bool = false
	Engine.time_scale = 4.0
	for repeat in 2:
		for mi in office.machines.size():
			await settle()
			var target: Machine = office.machines[mi]
			arrival_point = target.use_point
			target.active = true
			target.break_down()
			var elapsed: float = 0.0
			angers = 0
			var arrived: bool = false
			var guard: int = 0
			while guard < 6000 and not arrived:
				guard += 1
				await get_tree().process_frame
				elapsed += get_process_delta_time()
				arrived = angers > 0
				# A los pocos segundos de romperse, nadie va todavía (aunque haya un empleado al lado)
				if not near_checked and elapsed > 1.0 and elapsed < 1.6:
					var heading: int = 0
					for e in office.employees:
						if e.machine == target:
							heading += 1
					if heading == 0:
						near_checked = true
			if arrived:
				arrivals += 1
				shortest = minf(shortest, elapsed)
				longest = maxf(longest, elapsed)
			else:
				never += 1
	Engine.time_scale = 1.0
	check(never == 0, "todas las averías terminan siendo visitadas (%d sin visita)" % never)
	check(shortest >= warn - 0.25, "el jugador siempre tiene al menos el aviso mínimo (menor tiempo %.1f s, mínimo %.1f s)" % [shortest, warn])
	check(longest < 60.0, "y nadie tarda una eternidad en notarla (mayor %.1f s)" % longest)
	print("   %d averías medidas: de %.1f s a %.1f s" % [arrivals, shortest, longest])
	game.play_infinite()
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
