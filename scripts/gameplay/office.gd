class_name Office
extends Node2D
## Escena de juego: arma la oficina (pasillos, máquinas, puestos, lugares de suciedad),
## los jugadores, el director, el HUD y los overlays.

const SCREEN: Vector2 = Vector2(1280, 720)
const AREA: Rect2 = Rect2(16, 64, 1248, 630)

## Pasillos: líneas verticales y horizontales de la grilla del mapa.
const V_LINES: Array[float] = [250.0, 500.0, 750.0, 1030.0]
const H_LINES: Array[float] = [190.0, 320.0, 445.0, 570.0]
const CORRIDOR_WIDTH: float = 46.0

## Tipos de máquina (el número es el de `LevelData.machine_ids`): 0 impresora, 1 expendedora, 2 cafetera, 3 dispenser, 4 servidor (se arregla de a dos).
const MACHINE_TYPES: Array[Dictionary] = [
	{"name": "machine.printer", "color": Color(0.55, 0.6, 0.7)},
	{"name": "machine.vending", "color": Color(0.62, 0.5, 0.78)},
	{"name": "machine.coffee", "color": Color(0.65, 0.45, 0.35)},
	{"name": "machine.water", "color": Color(0.4, 0.65, 0.75)},
	{"name": "machine.server", "color": Color(0.47, 0.5, 0.66), "needs_two": true},
]

## Lugares donde puede ir una máquina: 0 arriba-izquierda, 1 arriba-derecha, 2 abajo-izquierda,
## 3 abajo-derecha, 4 centro arriba, 5 centro abajo. `stub` es donde se para quien la usa y `links`
## los cruces (fila, columna) de la grilla a los que se conecta. La expendedora y el dispenser son altos: van en una esquina (en el centro solo impresora o cafetera).
const MACHINE_SLOTS: Array[Dictionary] = [
	{"pos": Vector2(110, 190), "stub": Vector2(185, 190), "links": [Vector2i(0, 0)]},
	{"pos": Vector2(1170, 190), "stub": Vector2(1095, 190), "links": [Vector2i(0, 3)]},
	{"pos": Vector2(110, 570), "stub": Vector2(185, 570), "links": [Vector2i(3, 0)]},
	{"pos": Vector2(1170, 570), "stub": Vector2(1095, 570), "links": [Vector2i(3, 3)]},
	{"pos": Vector2(625, 135), "stub": Vector2(625, 190), "links": [Vector2i(0, 1), Vector2i(0, 2)]},
	{"pos": Vector2(625, 628), "stub": Vector2(625, 570), "links": [Vector2i(3, 1), Vector2i(3, 2)]},
]

## Modo infinito: seis máquinas (tipo, lugar). Las primeras cuatro mantienen su orden histórico.
const INFINITE_LAYOUT: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 4), Vector2i(0, 5),
]
## 1v1 y sabotaje: igual, pero con otra cafetera en vez del servidor (nadie puede contar con ayuda).
const DUEL_LAYOUT: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3), Vector2i(2, 4), Vector2i(0, 5),
]

## La suciedad no cae en puntos fijos: cada papel elige un lugar nuevo entre muchos candidatos
## que están SOLO sobre las rutas de los empleados, respetando estas distancias.
const MESS_SPACING: float = 70.0
const MESS_MACHINE_CLEAR: float = 90.0
const MESS_USE_POINT_CLEAR: float = 55.0
const MESS_STEP: float = 36.0

## Colores de los empleados: todos distintos entre sí y de los jugadores (azul, naranja) y del enojo (rojo).
const EMPLOYEE_COLORS: Array[Color] = [
	Color(0.45, 0.92, 0.72),
	Color(0.72, 0.58, 1.0),
	Color(1.0, 0.62, 0.82),
	Color(0.80, 0.95, 0.30),
	Color(0.95, 0.85, 0.60),
]

var machines: Array[Machine] = []
var desks: Array[Desk] = []
var employees: Array[Employee] = []
var players: Array[Player] = []
var graph: PathGraph
## Lugares de suciedad activos: id -> posición. Se crean al lanzar un papel y se liberan al limpiar.
var spots: Dictionary = {}

var modifiers: Modifiers
## 1v1: jugador (1 o 2) dueño de esta oficina. 0 = oficina normal, con los dos.
## Con dueño no arma HUD, eventos ni pantallas (de eso se ocupa `Versus`) y la cámara lo sigue.
var solo_id: int = 0
## Tamaño de la vista de cada mitad de la pantalla dividida.
const SPLIT_VIEW: Vector2 = Vector2(637, 629)

var _overlay: Overlay
var _camera: Camera2D
var _active_trips: int = 0
var _mess_candidates: Array[Vector2] = []
var _next_spot_id: int = 0
var _used_employee_colors: Array[int] = []


func _ready() -> void:
	_build_walls()
	_build_graph_and_machines()
	_build_desks()
	_spawn_players()
	_build_mess_candidates()

	var director := Director.new()
	director.office = self
	add_child(director)
	var blackout := Blackout.new()
	blackout.office = self
	add_child(blackout)

	_camera = Camera2D.new()
	_camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(_camera)
	if solo_id > 0:
		_camera.position = _camera_goal()
		var marks := OffscreenMarks.new()
		marks.office = self
		add_child(marks)
		Game.side_angered.connect(_on_side_angered)
		return

	modifiers = Modifiers.new()
	add_child(modifiers)
	var hud := Hud.new()
	hud.modifiers = modifiers
	hud.players = players
	add_child(hud)

	Game.employee_angered.connect(_on_anger)

	_overlay = Overlay.new()
	add_child(_overlay)
	_overlay.resume_requested.connect(_resume)
	_overlay.restart_requested.connect(func() -> void: Game.goto_scene(Game.run_scene()))
	_overlay.menu_requested.connect(func() -> void: Game.goto_scene(Game.back_scene()))
	_overlay.next_requested.connect(_on_next_level)
	Game.level_won.connect(_on_level_won)
	Game.run_finished.connect(_on_run_finished)

	Game.start_run()


func _process(delta: float) -> void:
	if solo_id > 0:
		_camera.position = _camera.position.lerp(_camera_goal(), 1.0 - exp(-9.0 * delta))


## La oficina entra entera de alto: la cámara solo se mueve de costado, siguiendo al jugador.
func _camera_goal() -> Vector2:
	return Vector2(clampf(players[0].position.x - SPLIT_VIEW.x / 2.0, 0.0, SCREEN.x - SPLIT_VIEW.x), 66.0)


func view_rect() -> Rect2:
	return Rect2(_camera.position, SPLIT_VIEW)


## Índice de la oficina en el 1v1 (0 = J1, 1 = J2); en los demás modos siempre 0.
func side() -> int:
	return maxi(solo_id - 1, 0)


func _on_side_angered(angry_side: int) -> void:
	if angry_side == side():
		_on_anger()


func _unhandled_input(event: InputEvent) -> void:
	if solo_id > 0:
		return
	if event.is_action_pressed("pause") and Game.state == Game.State.PLAYING:
		get_viewport().set_input_as_handled()
		get_tree().paused = true
		_overlay.show_pause()


func _resume() -> void:
	_overlay.close()
	get_tree().paused = false


func collect_stats() -> Array[Dictionary]:
	var stats: Array[Dictionary] = []
	for p in players:
		stats.append({"id": p.id, "repairs": p.repairs, "cleans": p.cleans, "mistakes": p.mistakes})
	return stats


func _on_run_finished(survived: float, best: float, is_record: bool) -> void:
	var info: Dictionary = {}
	if Game.level != null:
		info = {"won": false, "stars": 0, "has_next": false, "time_up": Game.time_up, "productivity": int(Game.productivity)}
	elif Game.mode == Game.Mode.SABOTAGE:
		var a: int = players[0].score()
		var b: int = players[1].score()
		info = {"winner": 0 if a == b else (1 if a > b else 2), "reason": Lang.t("duel.points") % [a, b]}
	_overlay.show_game_over(survived, best, is_record, collect_stats(), info)


func _on_level_won(index: int, stars: int, survived: float) -> void:
	var info: Dictionary = {"won": true, "stars": stars, "has_next": index + 1 < Game.level_count()}
	_overlay.show_game_over(survived, 0.0, false, collect_stats(), info)


func _on_next_level() -> void:
	Game.play_level(Game.level_index + 1)
	Game.goto_scene(Game.GAME_SCENE)


## Sacudida breve de cámara cuando un empleado se enoja.
func _on_anger() -> void:
	var tween: Tween = create_tween()
	for i in 4:
		var strength: float = 7.0 * (1.0 - float(i) / 4.0)
		tween.tween_property(_camera, "offset", Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.04)
	tween.tween_property(_camera, "offset", Vector2.ZERO, 0.05)


# --- Consultas / servicios ---------------------------------------------------

func employee_count() -> int:
	return employees.size()


func count_problems() -> int:
	var total: int = 0
	for n in get_tree().get_nodes_in_group("mess"):
		if (n as Mess).office == self:
			total += 1
	for m in machines:
		if m.state == Machine.State.BROKEN:
			total += 1
	return total


## `entering`: el empleado llega caminando desde fuera de la pantalla en vez de aparecer en su escritorio.
func spawn_employee(entering: bool = false) -> void:
	var free: Array[Desk] = []
	for d in desks:
		if not d.taken:
			free.append(d)
	if free.is_empty():
		return
	var employee := Employee.new()
	var waiting: int = 0
	for e in employees:
		if e.state == Employee.State.ENTERING:
			waiting += 1
	employee.setup(self, free.pick_random(), entering, waiting * 0.9)
	add_child(employee)
	employees.append(employee)


## Control de salidas: el primer minuto solo sale un empleado a la vez.
func request_trip() -> bool:
	var tuning: GameTuning = Game.tuning
	var limit: int = 1 if Game.survived < tuning.trips_grace_seconds else tuning.trips_after_grace
	return _active_trips < limit


func trip_started() -> void:
	_active_trips += 1


func trip_ended() -> void:
	_active_trips = maxi(_active_trips - 1, 0)


## Largo (px) de la ruta más corta entre dos puntos, para saber cuánto tarda un empleado en llegar.
func route_length(from_pos: Vector2, to_pos: Vector2) -> float:
	var length: float = 0.0
	var prev: Vector2 = from_pos
	for p in graph.route(from_pos, to_pos, 1.0):
		length += prev.distance_to(p)
		prev = p
	return length


func plan_route(from_pos: Vector2, to_pos: Vector2, direct: bool = false) -> Array[Vector2]:
	return graph.route(from_pos, to_pos, 1.0 if direct else Game.tuning.route_noise_max)


## Una máquina rota lanza un papel que cae en un lugar nuevo y lejano de la máquina.
func throw_paper(from: Machine) -> void:
	if spots.size() >= Game.tuning.max_mess_total:
		return
	var landing: Vector2 = _pick_mess_position(from.global_position)
	if landing == Vector2.INF:
		return
	var id: int = _next_spot_id
	_next_spot_id += 1
	spots[id] = landing
	from.mess_count += 1
	var paper := ThrownPaper.new()
	add_child(paper)
	paper.launch(from.global_position, landing, from.mess_kind())
	paper.landed.connect(_on_paper_landed.bind(id, from))


func release_spot(id: int) -> void:
	spots.erase(id)


func _on_paper_landed(id: int, from: Machine) -> void:
	if not spots.has(id):
		return
	var pos: Vector2 = spots[id]
	var mess := Mess.new()
	mess.office = self
	mess.source = from
	mess.spot_index = id
	mess.kind = from.mess_kind()
	add_child(mess)
	mess.global_position = pos
	Sfx.play("land")
	FxBurst.spawn(self, pos, Mess.splash_color(from.mess_kind()), 8, 90.0, 0.35, 120.0)


## Elige dónde cae el próximo papel: siempre sobre una ruta que caminan los empleados
## (para que puedan toparse con la mancha), entre los lugares más alejados de la máquina que lo
## lanza, así reparar y limpiar suelen quedar en lados distintos del mapa.
func _pick_mess_position(origin: Vector2) -> Vector2:
	var tuning: GameTuning = Game.tuning
	var pool: Array[Vector2] = []
	for c in _mess_candidates:
		if _is_spot_free(c):
			pool.append(c)
	if pool.is_empty():
		return Vector2.INF
	pool.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.distance_to(origin) > b.distance_to(origin))
	var far_count: int = maxi(1, int(ceil(pool.size() * tuning.mess_far_fraction)))
	var chosen: Vector2 = pool[randi() % far_count]
	# Un pequeño desvío al azar, siempre dentro del ancho del pasillo
	return chosen + Vector2(randf_range(-7.0, 7.0), randf_range(-7.0, 7.0))


func _is_spot_free(pos: Vector2) -> bool:
	for other in spots.values():
		if pos.distance_to(other as Vector2) < MESS_SPACING:
			return false
	return true


## Cantidad de lugares posibles para ensuciar (para pruebas y depuración).
func mess_candidate_count() -> int:
	return _mess_candidates.size()


func mess_candidate_positions() -> Array[Vector2]:
	return _mess_candidates.duplicate()


## Los lugares posibles son puntos a lo largo de TODAS las rutas de los empleados (los tramos
## del grafo de pasillos, incluidos los cruces), descartando los que quedan pegados a una máquina
## o a su punto de uso. Nada cae fuera de las rutas ni sobre una máquina.
func _build_mess_candidates() -> void:
	_mess_candidates.clear()
	var seen: Dictionary = {}
	for seg in graph.edge_segments():
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var count: int = maxi(1, int(round(a.distance_to(b) / MESS_STEP)))
		for i in count + 1:
			var p: Vector2 = a.lerp(b, float(i) / float(count))
			var key: String = str(p.round())
			if seen.has(key):
				continue
			seen[key] = true
			if _near_machine(p):
				continue
			_mess_candidates.append(p)


func _near_machine(p: Vector2) -> bool:
	for m in machines:
		if p.distance_to(m.position) < MESS_MACHINE_CLEAR or p.distance_to(m.use_point) < MESS_USE_POINT_CLEAR:
			return true
	return false


# --- Construcción del nivel ---------------------------------------------------

func _build_graph_and_machines() -> void:
	graph = PathGraph.new()
	var grid: Array = []
	var id: int = 0
	for r in H_LINES.size():
		var row: Array[int] = []
		for c in V_LINES.size():
			graph.add_point(id, Vector2(V_LINES[c], H_LINES[r]))
			row.append(id)
			id += 1
		grid.append(row)
	for r in H_LINES.size():
		for c in V_LINES.size():
			var here: int = grid[r][c]
			if c + 1 < V_LINES.size():
				graph.add_edge(here, grid[r][c + 1])
			if r + 1 < H_LINES.size():
				graph.add_edge(here, grid[r + 1][c])

	# Máquinas: lugares fijos del mapa (esquinas y centro arriba / abajo) y tipos disponibles.
	# En el modo infinito están las 6; cada nivel elige cuáles y de qué tipo (ver LevelData).
	var stub_id: int = 100
	var layout: Array[Vector2i] = []
	if Game.level != null:
		for i in Game.level.machine_ids.size():
			var slot_id: int = Game.level.machine_slots[i] if i < Game.level.machine_slots.size() else i
			layout.append(Vector2i(Game.level.machine_ids[i], slot_id))
	else:
		layout = (INFINITE_LAYOUT if Game.mode == Game.Mode.INFINITE else DUEL_LAYOUT).duplicate()
	for entry in layout:
		var kind: Dictionary = MACHINE_TYPES[entry.x]
		var slot: Dictionary = MACHINE_SLOTS[entry.y]
		var m := Machine.new()
		m.setup(kind["name"], kind["color"], slot["pos"], slot["stub"])
		m.office = self
		m.needs_two = kind.get("needs_two", false)
		m.node_id = stub_id
		graph.add_point(stub_id, slot["stub"])
		for link in slot["links"]:
			graph.add_edge(stub_id, grid[link.x][link.y])
		stub_id += 1
		add_child(m)
		machines.append(m)


func _build_desks() -> void:
	# Los 4 escritorios juntos en el bloque del centro (entre los pasillos x 500 / 750 e y 320 / 445),
	# en dos filas de dos. Quien está en la fila de arriba trabaja de pie en el pasillo de arriba (y 320)
	# y quien está abajo en el pasillo de abajo (y 445): así ninguna máquina de las esquinas queda cerca
	# y las de arriba / abajo al centro se alcanzan dando una vuelta por los pasillos.
	var size: Vector2 = Vector2(84, 32)
	var specs: Array[Dictionary] = [
		{"pos": Vector2(579, 361), "home": Vector2(0, -35)},
		{"pos": Vector2(671, 361), "home": Vector2(0, -35)},
		{"pos": Vector2(579, 405), "home": Vector2(0, 40)},
		{"pos": Vector2(671, 405), "home": Vector2(0, 40)},
	]
	for s in specs:
		var d := Desk.new()
		d.setup(s["pos"], size, s["home"])
		add_child(d)
		desks.append(d)


func _spawn_players() -> void:
	if solo_id > 0:
		var solo := Player.new()
		solo.setup(solo_id, Overlay.TEAM_COLORS[solo_id - 1], Vector2(450, 383))
		solo.office = self
		add_child(solo)
		players = [solo]
		return
	var p1 := Player.new()
	p1.setup(1, Overlay.TEAM_COLORS[0], Vector2(450, 383))
	p1.office = self
	add_child(p1)
	var p2 := Player.new()
	p2.setup(2, Overlay.TEAM_COLORS[1], Vector2(800, 383))
	p2.office = self
	add_child(p2)
	p1.partner = p2
	p2.partner = p1
	players = [p1, p2]


func _build_walls() -> void:
	var t: float = 40.0
	_wall(Rect2(AREA.position.x - t, AREA.position.y - t, AREA.size.x + 2 * t, t))
	_wall(Rect2(AREA.position.x - t, AREA.end.y, AREA.size.x + 2 * t, t))
	_wall(Rect2(AREA.position.x - t, AREA.position.y, t, AREA.size.y))
	_wall(Rect2(AREA.end.x, AREA.position.y, t, AREA.size.y))


func _wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	body.position = rect.get_center()
	body.add_child(shape)
	add_child(body)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SCREEN), UIStyle.TEAL_DARK)
	# Alfombra a cuadros
	draw_rect(AREA, Color(0.25, 0.50, 0.50))
	var tile: float = 64.0
	for iy in int(AREA.size.y / tile) + 1:
		for ix in int(AREA.size.x / tile) + 1:
			if (ix + iy) % 2 == 0:
				var cell := Rect2(AREA.position + Vector2(ix * tile, iy * tile), Vector2(tile, tile)).intersection(AREA)
				draw_rect(cell, Color(1, 1, 1, 0.045))
	# Pasillos: baldosa clara con borde de tinta y línea central punteada
	var corridor: Color = Color(0.95, 0.89, 0.74)
	var half: float = CORRIDOR_WIDTH / 2.0
	for y in H_LINES:
		draw_rect(Rect2(AREA.position.x, y - half, AREA.size.x, CORRIDOR_WIDTH), corridor)
	for x in V_LINES:
		draw_rect(Rect2(x - half, AREA.position.y, CORRIDOR_WIDTH, AREA.size.y), corridor)
	var edge: Color = Color(UIStyle.INK, 0.55)
	var v_breaks: Array[float] = []
	for x in V_LINES:
		v_breaks.append(x)
	var h_breaks: Array[float] = []
	for y in H_LINES:
		h_breaks.append(y)
	for y in H_LINES:
		for side in [-1.0, 1.0]:
			_edge_line(Vector2(AREA.position.x, y + side * half), AREA.size.x, true, v_breaks, half, edge)
	for x in V_LINES:
		for side in [-1.0, 1.0]:
			_edge_line(Vector2(x + side * half, AREA.position.y), AREA.size.y, false, h_breaks, half, edge)
	var dash: Color = Color(0.62, 0.48, 0.28, 0.55)
	for y in H_LINES:
		var x: float = AREA.position.x + 8.0
		while x < AREA.end.x - 8.0:
			draw_line(Vector2(x, y), Vector2(minf(x + 16.0, AREA.end.x - 8.0), y), dash, 3.0)
			x += 32.0
	for x in V_LINES:
		var y: float = AREA.position.y + 8.0
		while y < AREA.end.y - 8.0:
			draw_line(Vector2(x, y), Vector2(x, minf(y + 16.0, AREA.end.y - 8.0)), dash, 3.0)
			y += 32.0
	# Marco del salón
	draw_rect(AREA.grow(3.0), UIStyle.INK, false, 6.0)


## Dibuja una línea de borde de pasillo salteando las intersecciones.
func _edge_line(start: Vector2, length: float, horizontal: bool, breaks: Array[float], half: float, color: Color) -> void:
	var from_t: float = start.x if horizontal else start.y
	var to_t: float = from_t + length
	var cursor: float = from_t
	for b in breaks:
		var gap_a: float = b - half
		var gap_b: float = b + half
		if gap_b <= cursor or gap_a >= to_t:
			continue
		if gap_a > cursor:
			_segment(start, cursor, gap_a, horizontal, color)
		cursor = maxf(cursor, gap_b)
	if cursor < to_t:
		_segment(start, cursor, to_t, horizontal, color)


func _segment(start: Vector2, a: float, b: float, horizontal: bool, color: Color) -> void:
	if horizontal:
		draw_line(Vector2(a, start.y), Vector2(b, start.y), color, 3.0)
	else:
		draw_line(Vector2(start.x, a), Vector2(start.x, b), color, 3.0)


## Reparte un color de empleado que nadie esté usando (no hay dos empleados del mismo color).
func claim_employee_color() -> Color:
	for i in EMPLOYEE_COLORS.size():
		if not _used_employee_colors.has(i):
			_used_employee_colors.append(i)
			return EMPLOYEE_COLORS[i]
	return EMPLOYEE_COLORS[randi() % EMPLOYEE_COLORS.size()]
