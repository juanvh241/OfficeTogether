class_name Desk
extends StaticBody2D
## Puesto de trabajo fijo de un empleado.

var size: Vector2 = Vector2(100, 46)
## Dónde está parado el empleado cuando trabaja.
var home: Vector2 = Vector2.ZERO
var taken: bool = false


func setup(pos: Vector2, desk_size: Vector2, home_offset: Vector2) -> void:
	position = pos
	size = desk_size
	home = pos + home_offset


func _ready() -> void:
	z_index = 2
	collision_layer = 2
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	add_child(shape)


func _draw() -> void:
	var rect := Rect2(-size / 2.0, size)
	GameDraw.ink_rect(self, rect, Color(0.82, 0.60, 0.36))
	# Vetas de madera
	var grain: Color = Color(0.55, 0.36, 0.18, 0.55)
	var tall: bool = size.y > size.x
	var lines: int = 3 if size.y >= 40.0 else 2
	for i in lines:
		if tall:
			var x: float = rect.position.x + 9.0 + i * 12.0
			draw_line(Vector2(x, rect.position.y + 6.0), Vector2(x, rect.end.y - 6.0), grain, 2.0)
		else:
			var y: float = rect.position.y + 7.0 + i * 9.0 if lines == 2 else rect.position.y + 8.0 + i * 13.0
			draw_line(Vector2(rect.position.x + 6.0, y), Vector2(rect.end.x - 6.0, y), grain, 2.0)
	# Monitor con pie y teclado (más chico en los escritorios bajos)
	var k: float = minf(1.0, size.y / 46.0 + 0.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
	GameDraw.ink_rect(self, Rect2(-13, -12, 26, 18), UIStyle.INK, 3.0, false)
	draw_rect(Rect2(-10, -9, 20, 12), Color(0.55, 0.95, 0.85))
	draw_rect(Rect2(-3, 6, 6, 4), UIStyle.INK)
	draw_rect(Rect2(-12, 12, 24, 5), UIStyle.PAPER)
	draw_rect(Rect2(-12, 12, 24, 5), UIStyle.INK, false, 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
