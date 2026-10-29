extends Node
## Prueba del aviso antes de salir: el empleado elige máquina, se queda en su puesto mientras la flecha y
## el punto titilan, y recién después camina:
##   godot --headless --fixed-fps 60 res://scenes/dev/telegraph_test.tscn

var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var game: Node = get_node("/root/Game")
	game.persist_enabled = false
	game.play_infinite()
	game.survived = 100.0
	var office: Office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await get_tree().process_frame
	office.spawn_employee()
	var e: Employee = office.employees[0]
	for m in office.machines:
		m.active = (m == office.machines[2])
	var target: Machine = office.machines[2]
	e._timer = 0.1
	var tele: float = game.tuning.trip_telegraph_time
	var guard: int = 0
	while e.state != Employee.State.PREPARING and guard < 600:
		guard += 1
		await get_tree().process_frame
	check(e.state == Employee.State.PREPARING and e.machine == target, "al decidir ir a una máquina primero pasa por la pausa de aviso")
	check(target.announced_employee() == e, "la máquina sabe quién viene (para mostrar su punto)")
	check(target.heading_employee() == null, "todavía no está caminando")
	var start_pos: Vector2 = e.position
	var visible_frames: int = 0
	var hidden_frames: int = 0
	var frames_waiting: int = 0
	var moved: bool = false
	var switches: int = 0
	var last_visible: bool = e.telegraph_visible()
	while e.state == Employee.State.PREPARING and frames_waiting < 1200:
		frames_waiting += 1
		await get_tree().process_frame
		if e.position.distance_to(start_pos) > 1.0:
			moved = true
		if e.telegraph_visible():
			visible_frames += 1
		else:
			hidden_frames += 1
		if e.telegraph_visible() != last_visible:
			switches += 1
			last_visible = e.telegraph_visible()
	check(not moved, "durante el aviso se queda quieto en su puesto")
	check(visible_frames > 10 and hidden_frames > 10 and switches >= 4, "la flecha y el punto titilan unas pocas veces (%d cambios)" % switches)
	check(e.state == Employee.State.GOING, "pasado el aviso empieza a caminar")
	check(e.telegraph_visible() and target.heading_employee() == e, "ya caminando, la flecha y el punto quedan fijos")
	var waited: float = frames_waiting / 60.0
	check(waited > tele - 0.4 and waited < tele + 0.6, "el aviso dura lo configurado (%.1f s de %.1f s)" % [waited, tele])
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
