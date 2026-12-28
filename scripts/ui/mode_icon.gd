class_name ModeIcon
extends Control
## Ícono de cada modo de juego, dibujado con el estilo de tinta:
## "infinite" (∞), "levels" (escalera con bandera), "versus" (pantalla partida) y "sabotage" (bomba).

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
		"versus":
			_draw_versus()
		"sabotage":
			_draw_sabotage()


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


func _draw_versus() -> void:
	draw_rect(Rect2(8, 8, SIDE / 2.0 - 8, SIDE - 16), Color(0.55, 0.77, 1.0))
	draw_rect(Rect2(SIDE / 2.0, 8, SIDE / 2.0 - 8, SIDE - 16), Color(1.0, 0.72, 0.5))
	draw_line(Vector2(SIDE / 2.0, 6), Vector2(SIDE / 2.0, SIDE - 6), UIStyle.INK, 5.0)
	for side in 2:
		var center := Vector2(26.5 + side * 39.0, 38)
		GameDraw.ink_circle(self, center, 13.0, Overlay.TEAM_COLORS[side], 3.5, false)
		draw_set_transform(center, 0.0, Vector2.ONE)
		GameDraw.face(self, 1, Vector2.RIGHT if side == 0 else Vector2.LEFT, 0.8)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	GameDraw.label(self, "VS", Vector2(SIDE / 2.0, 68), 25, UIStyle.YELLOW, true, 9)


func _draw_sabotage() -> void:
	var center := Vector2(41, 54)
	draw_circle(center, 25.0, UIStyle.INK)
	draw_arc(center, 16.0, PI + 0.3, PI + 1.3, 8, Color(1, 1, 1, 0.7), 5.0)
	draw_line(center + Vector2(15, -17), center + Vector2(21, -24), UIStyle.INK, 11.0)
	draw_arc(Vector2(66, 34), 10.0, PI, TAU - 0.3, 8, UIStyle.INK, 4.0)
	for i in 8:
		var a: float = i * TAU / 8.0
		var ray := Vector2(cos(a), sin(a))
		draw_line(Vector2(76, 30) + ray * 3.0, Vector2(76, 30) + ray * 9.0, UIStyle.ORANGE if i % 2 == 0 else UIStyle.RED, 3.0)
