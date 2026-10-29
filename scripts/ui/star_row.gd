class_name StarRow
extends Control
## Fila de estrellas con contorno de tinta (para niveles y resultados).

var total: int = 3
var star_radius: float = 20.0
## Cuántas estrellas se ven llenas (puede animarse con `animate_to`).
var shown: float = 0.0:
	set(value):
		shown = value
		queue_redraw()


func _init(filled: int = 0, radius: float = 20.0) -> void:
	shown = float(filled)
	star_radius = radius
	custom_minimum_size = Vector2(total * radius * 2.5, radius * 2.4)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Llena las estrellas una por una con un pequeño tic sonoro.
func animate_to(count: int, delay: float = 0.3) -> void:
	shown = 0.0
	var tween: Tween = create_tween()
	tween.tween_interval(delay)
	for i in count:
		tween.tween_property(self, "shown", float(i + 1), 0.22)
		tween.tween_callback(func() -> void: Sfx.play("success", 1.0 + i * 0.25))


func _draw() -> void:
	for i in total:
		var center := Vector2((i + 0.5) * star_radius * 2.5, size.y / 2.0)
		var fill: float = clampf(shown - i, 0.0, 1.0)
		_star(center, star_radius, fill)


func _star(center: Vector2, radius: float, fill: float) -> void:
	var points := PackedVector2Array()
	for k in 10:
		var r: float = radius if k % 2 == 0 else radius * 0.46
		var a: float = -PI / 2.0 + k * PI / 5.0
		points.append(center + Vector2(cos(a), sin(a)) * r)
	var shadow := PackedVector2Array()
	for p in points:
		shadow.append(p + Vector2(3, 4))
	draw_colored_polygon(shadow, GameDraw.SHADOW)
	var color: Color = UIStyle.PAPER_DARK.lerp(UIStyle.YELLOW, fill)
	draw_colored_polygon(points, color)
	var outline := PackedVector2Array(points)
	outline.append(points[0])
	draw_polyline(outline, UIStyle.INK, 3.5)
