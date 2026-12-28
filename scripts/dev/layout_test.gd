extends Node
## Prueba del mapa: máquinas repartidas (6 en el infinito, las justas por nivel), mesas por cuadrante,
## todo alcanzable por los pasillos y sin cosas pisadas:
##   godot --headless --fixed-fps 60 res://scenes/dev/layout_test.tscn

var failures: int = 0
var game: Node


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func build() -> Office:
	var office: Office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await get_tree().process_frame
	await get_tree().process_frame
	return office


func inspect(office: Office, label: String, expected_count: int) -> void:
	check(office.machines.size() == expected_count, "%s: %d máquinas (%d)" % [label, expected_count, office.machines.size()])
	var rects: Array[Rect2] = []
	var all_active: bool = true
	var inside: bool = true
	var overlap: bool = false
	for m in office.machines:
		all_active = all_active and m.active
		var r := Rect2(m.position - Machine.SIZE / 2.0, Machine.SIZE)
		inside = inside and Office.AREA.encloses(r)
		for other in rects:
			if other.grow(20.0).intersects(r):
				overlap = true
		for d in office.desks:
			if Rect2(d.position - d.size / 2.0, d.size).intersects(r.grow(10.0)):
				overlap = true
		rects.append(r)
	check(all_active, "%s: todas las máquinas están en servicio (nada bloqueado)" % label)
	check(inside, "%s: ninguna máquina se sale de la sala" % label)
	check(not overlap, "%s: ninguna máquina pisa a otra ni a una mesa" % label)
	# Todo se puede alcanzar: de cada mesa a cada máquina y de vuelta, y desde el centro
	var reach_ok: bool = true
	var longest: float = 0.0
	for d in office.desks:
		for m in office.machines:
			var route: Array[Vector2] = office.plan_route(d.home, m.use_point)
			var back: Array[Vector2] = office.plan_route(m.use_point, d.home, true)
			if route.is_empty() or back.is_empty() or route.back() != m.use_point or back.back() != d.home:
				reach_ok = false
			var length: float = 0.0
			var prev: Vector2 = d.home
			for p in route:
				length += prev.distance_to(p)
				prev = p
			longest = maxf(longest, length)
	check(reach_ok, "%s: todas las mesas llegan a todas las máquinas y vuelven" % label)
	check(longest < 2300.0, "%s: ninguna ruta es absurdamente larga (%.0f px)" % [label, longest])
	check(office.mess_candidate_count() >= 60, "%s: hay lugares de sobra para ensuciar (%d)" % [label, office.mess_candidate_count()])


## Distancia mínima entre dos máquinas cualesquiera: si es grande, el mapa obliga a recorrerlo.
func min_gap(office: Office) -> float:
	var best: float = INF
	for i in office.machines.size():
		for j in range(i + 1, office.machines.size()):
			best = minf(best, office.machines[i].position.distance_to(office.machines[j].position))
	return best


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false

	game.play_infinite()
	var office: Office = await build()
	inspect(office, "infinito", 6)
	var names: Dictionary = {}
	for m in office.machines:
		names[m.machine_name] = true
	check(names.size() == 5, "infinito: están los 5 tipos de máquina")
	check(office.machines[4].needs_two and office.machines[4].machine_name == "machine.server", "infinito: la del centro arriba es el servidor, que se arregla de a dos")
	check(office.machines[4].position.x == 625.0 and office.machines[4].position.y < 190.0, "infinito: una máquina en el centro arriba")
	check(office.machines[5].position.x == 625.0 and office.machines[5].position.y > 570.0, "infinito: una máquina en el centro abajo")
	var clustered: bool = true
	for d in office.desks:
		if absf(d.position.x - 625.0) > 60.0 or absf(d.position.y - 383.0) > 30.0:
			clustered = false
	check(clustered, "los 4 escritorios están juntos en el centro")
	# Ninguna máquina queda "al lado" de un empleado: la ruta más corta de cada puesto a cada máquina
	var shortest_route: float = INF
	var min_by_desk: Array[float] = []
	for d in office.desks:
		var best: float = INF
		for m in office.machines:
			best = minf(best, office.route_length(d.home, m.use_point))
		min_by_desk.append(best)
		shortest_route = minf(shortest_route, best)
	check(shortest_route > 280.0, "la máquina más cercana a cualquier puesto queda a una ruta de al menos 280 px (%.0f px)" % shortest_route)
	var players_free: bool = true
	for p in office.players:
		for d in office.desks:
			if Rect2(d.position - d.size / 2.0, d.size).grow(16.0).has_point(p.position):
				players_free = false
	check(players_free, "los jugadores no arrancan encerrados por los escritorios")
	var xs: Dictionary = {}
	for m in office.machines:
		xs[int(m.position.x < 400.0) * 1 + int(m.position.x > 880.0) * 2 + int(m.position.x >= 400.0 and m.position.x <= 880.0) * 4] = true
	check(xs.size() == 3, "las máquinas cubren izquierda, centro y derecha")
	office.free()

	for i in game.level_count():
		game.play_level(i)
		var lv: LevelData = game.get_level(i)
		var o: Office = await build()
		inspect(o, "nivel %d" % (i + 1), lv.machine_ids.size())
		check(lv.machine_slots.size() == lv.machine_ids.size(), "nivel %d: cada máquina tiene su lugar" % (i + 1))
		var slot_set: Dictionary = {}
		for s in lv.machine_slots:
			slot_set[s] = true
		check(slot_set.size() == lv.machine_slots.size(), "nivel %d: no hay dos máquinas en el mismo lugar" % (i + 1))
		check(min_gap(o) > 350.0, "nivel %d: las máquinas están bien separadas (%.0f px)" % [i + 1, min_gap(o)])
		var zones: Dictionary = {}
		for m in o.machines:
			zones[0 if m.position.x < 400.0 else (2 if m.position.x > 880.0 else 1)] = true
		check(zones.size() >= 2, "nivel %d: las máquinas no están todas del mismo lado" % (i + 1))
		o.free()
	game.play_infinite()
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
