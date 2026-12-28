class_name ModeIcon
extends Control
## Ícono de cada modo de juego, dibujado con el estilo de tinta:
## "infinite" (∞) y "levels" (escalera con bandera).

const SIDE: float = 92.0

var kind: String = "infinite"


func _init(icon_kind: String = "infinite") -> void:
	kind = icon_kind
	custom_minimum_size = Vector2(SIDE, SIDE)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	GameDraw.ink_rect(self, Rect2(4, 4, SIDE - 8, SIDE - 8), UIStyle.PAPER, 4.0, false)
	match kind:
		"infinite":
			_draw_infinite()
		"levels":
			_draw_levels()


func _draw_infinite() -> void:
	var points := PackedVector2Array()
	for i in 49:
		var t: float = i * TAU / 48.0
		var k: float = 31.0 / (1.0 + sin(t) * sin(t))
		points.append(Vector2(SIDE / 2.0 + k * cos(t), SIDE / 2.0 + k * sin(t) * cos(t) * 1.25))
	draw_polyline(points, UIStyle.INK, 17.0)
	draw_polyline(points, UIStyle.GREEN, 9.0)


func _draw_levels() -> void:
	var colors: Array[Color] = [UIStyle.GREEN, UIStyle.YELLOW, UIStyle.ORANGE]
	for i in 3:
		var h: float = 16.0 + i * 15.0
		GameDraw.ink_rect(self, Rect2(13.0 + i * 22.0, 80.0 - h, 22.0, h), colors[i], 3.5, false)
	# Bandera en el último escalón
	draw_line(Vector2(66, 34), Vector2(66, 12), UIStyle.INK, 4.0)
	draw_colored_polygon(PackedVector2Array([Vector2(66, 10), Vector2(82, 17), Vector2(66, 24)]), UIStyle.RED)
	draw_polyline(PackedVector2Array([Vector2(66, 10), Vector2(82, 17), Vector2(66, 24)]), UIStyle.INK, 2.5)
