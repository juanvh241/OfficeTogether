extends Node
## Prueba de mesas centradas, colores de empleados, flecha/mira y tipos de suciedad:
##   godot --headless --fixed-fps 60 res://scenes/dev/look_test.tscn

var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var game: Node = get_node("/root/Game")
	game.persist_enabled = false
	game.play_infinite()
	var office: Office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await frames(3)

	# --- Los 4 escritorios juntos en el bloque del centro, sin pisar pasillos -----------------
	var half: float = Office.CORRIDOR_WIDTH / 2.0
	var block := Rect2(523, 343, 204, 79)
	var inside_block: bool = true
	var clear_of_routes: bool = true
	var same_size: bool = true
	var homes_on_routes: bool = true
	for d in office.desks:
		var rect := Rect2(d.position - d.size / 2.0, d.size)
		if not block.grow(1.0).encloses(rect):
			inside_block = false
		if d.size != office.desks[0].size:
			same_size = false
		for y in Office.H_LINES:
			if rect.intersects(Rect2(Office.AREA.position.x, y - half, Office.AREA.size.x, half * 2.0)):
				clear_of_routes = false
		for x in Office.V_LINES:
			if rect.intersects(Rect2(x - half, Office.AREA.position.y, half * 2.0, Office.AREA.size.y)):
				clear_of_routes = false
		# Quien trabaja de pie queda en el pasillo de arriba (y 320) o de abajo (y 445), pegado a su mesa
		if absf(d.home.y - 320.0) > 8.0 and absf(d.home.y - 445.0) > 8.0:
			homes_on_routes = false
	check(inside_block, "los 4 escritorios están juntos dentro del bloque del centro")
	check(same_size, "los escritorios son del mismo tamaño")
	check(clear_of_routes, "ningún escritorio pisa una ruta de los empleados")
	check(homes_on_routes, "los empleados trabajan en el pasillo de arriba o de abajo del bloque")

	# --- Colores únicos por empleado ----------------------------------------------------------
	for i in 4:
		office.spawn_employee()
	check(office.employees.size() == 4, "4 empleados")
	var distinct: Dictionary = {}
	for e in office.employees:
		distinct[e.tint.to_html()] = true
	check(distinct.size() == 4, "cada empleado tiene un color distinto (%d de 4)" % distinct.size())
	var clash: bool = false
	for e in office.employees:
		for pc in [Color(0.35, 0.65, 1.0), Color(1.0, 0.55, 0.3), UIStyle.RED]:
			if absf(e.tint.h - pc.h) < 0.04 and absf(e.tint.s - pc.s) < 0.2:
				clash = true
	check(not clash, "ningún empleado se parece a los jugadores ni al rojo del enojo")

	# --- Flecha y mira: el empleado que va a una máquina la marca con su color -----------------
	var emp: Employee = office.employees[0]
	var target: Machine = office.machines[2]
	check(target.heading_employee() == null, "una máquina sin visitas no tiene mira")
	emp.machine = target
	target.reserved_by = emp
	emp.state = Employee.State.GOING
	check(target.heading_employee() == emp, "la máquina sabe qué empleado va hacia ella")
	check(target.heading_employee().tint == emp.tint, "y la mira usa el color de ese empleado")
	emp.state = Employee.State.USING
	check(target.heading_employee() == null, "al llegar y usarla, ya no se marca")
	emp.state = Employee.State.WORKING
	target.reserved_by = null
	emp.machine = null

	# --- Cada máquina deja su propia suciedad -----------------------------------------------------
	var expected_kinds: Dictionary = {"machine.printer": "paper", "machine.vending": "chips", "machine.coffee": "coffee", "machine.water": "water", "machine.server": "cable"}
	var kinds_ok: bool = true
	for m in office.machines:
		if m.mess_kind() != expected_kinds[m.machine_name]:
			kinds_ok = false
	check(kinds_ok, "impresora=hojas, expendedora=papas fritas, cafetera=café, dispenser=agua, servidor=cables")
	check(office.machines[1].machine_name == "machine.vending", "la fotocopiadora fue reemplazada por una expendedora")
	game.tuning.max_mess_total = 999
	var seen_kinds: Dictionary = {}
	for m in office.machines:
		m.mess_count = 0
		office.throw_paper(m)
	await frames(80)
	for n in get_tree().get_nodes_in_group("mess"):
		var ms: Mess = n as Mess
		seen_kinds[ms.kind] = true
		check(ms.source != null and ms.kind == ms.source.mess_kind(), "la mancha de %s es de tipo %s" % [ms.source.machine_name, ms.kind])
	check(seen_kinds.size() == 5, "aparecen los 5 tipos de suciedad (%s)" % str(seen_kinds.keys()))
	# Se limpian igual que siempre
	var p1: Player = office.players[0]
	for n in get_tree().get_nodes_in_group("mess"):
		var ms: Mess = n as Mess
		ms.on_task_success()
	await frames(5)
	check(get_tree().get_nodes_in_group("mess").size() == 0 and office.spots.is_empty(), "todos los tipos se limpian y liberan su lugar")
	p1.global_position = Vector2(600, 390)

	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
