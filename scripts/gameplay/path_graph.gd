class_name PathGraph
extends AStar2D
## Grafo de los pasillos. Cada consulta usa costos con ruido para que las
## rutas elegidas varíen entre viajes (pero siempre razonables).

var _edges: Array[Vector2i] = []
var _noise: Dictionary = {}


func add_edge(a: int, b: int) -> void:
	connect_points(a, b)
	_edges.append(Vector2i(mini(a, b), maxi(a, b)))


func randomize_noise(max_scale: float) -> void:
	for e in _edges:
		_noise[e] = randf_range(1.0, max_scale)


func _compute_cost(from_id: int, to_id: int) -> float:
	var base: float = get_point_position(from_id).distance_to(get_point_position(to_id))
	var key := Vector2i(mini(from_id, to_id), maxi(from_id, to_id))
	return base * float(_noise.get(key, 1.0))


func _estimate_cost(from_id: int, end_id: int) -> float:
	return get_point_position(from_id).distance_to(get_point_position(end_id))
## Lista de puntos a recorrer: hasta el pasillo más cercano, por el grafo, y al destino.
func route(from_pos: Vector2, to_pos: Vector2, max_scale: float) -> Array[Vector2]:
	randomize_noise(max_scale)
	# Quien está a mitad de un pasillo puede salir por cualquiera de sus dos puntas (y lo mismo
	# al llegar): se elige el recorrido total más corto, para no avanzar hacia el lado equivocado.
	var starts: Array[Vector2] = _anchors(from_pos)
	var ends: Array[Vector2] = _anchors(to_pos)
	var best: PackedVector2Array = PackedVector2Array()
	var best_len: float = INF
	for s in starts:
		for t in ends:
			var path: PackedVector2Array = get_point_path(int(s.x), int(t.x))
			if path.is_empty():
				continue
			var length: float = s.y + t.y
			for i in range(1, path.size()):
				length += path[i - 1].distance_to(path[i])
			if length < best_len:
				best_len = length
				best = path
	var out: Array[Vector2] = []
	for p in best:
		out.append(p)
	# Si el primer punto queda "atrás" del recorrido (ya estoy en ese pasillo), no hace falta
	# ir hasta él para volver: se saltea.
	while out.size() >= 2 and (out[0] - from_pos).dot(out[1] - out[0]) < 0.0 \
			and Geometry2D.get_closest_point_to_segment(from_pos, out[0], out[1]).distance_to(from_pos) < 12.0:
		out.remove_at(0)
	out.append(to_pos)
	return out


## Puntos del grafo por donde se puede entrar o salir desde una posición, como (id, costo de llegar).
## Si está sobre un pasillo, son las dos puntas de ese tramo; si no, los tres nodos más cercanos.
func _anchors(pos: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var best_edge: Vector2i = Vector2i(-1, -1)
	var best_d: float = INF
	for e in _edges:
		var a: Vector2 = get_point_position(e.x)
		var b: Vector2 = get_point_position(e.y)
		var d: float = pos.distance_to(Geometry2D.get_closest_point_to_segment(pos, a, b))
		if d < best_d:
			best_d = d
			best_edge = e
	if best_d < 40.0:
		var snap: Vector2 = Geometry2D.get_closest_point_to_segment(pos, get_point_position(best_edge.x), get_point_position(best_edge.y))
		for id in [best_edge.x, best_edge.y]:
			out.append(Vector2(id, pos.distance_to(snap) + snap.distance_to(get_point_position(id))))
		return out
	var ids: Array[int] = []
	for id in get_point_ids():
		ids.append(id)
	ids.sort_custom(func(x: int, y: int) -> bool:
		return get_point_position(x).distance_squared_to(pos) < get_point_position(y).distance_squared_to(pos))
	for id in ids.slice(0, 3):
		out.append(Vector2(id, pos.distance_to(get_point_position(id))))
	return out


## Todos los tramos que caminan los empleados, como pares de puntos (inicio, fin).
func edge_segments() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for e in _edges:
		out.append(PackedVector2Array([get_point_position(e.x), get_point_position(e.y)]))
	return out


## Distancia de un punto a la ruta más cercana (0 = justo sobre un pasillo transitable).
func distance_to_routes(p: Vector2) -> float:
	var best: float = INF
	for seg in edge_segments():
		var closest: Vector2 = Geometry2D.get_closest_point_to_segment(p, seg[0], seg[1])
		best = minf(best, p.distance_to(closest))
	return best
