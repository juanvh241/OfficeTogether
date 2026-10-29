class_name HudFace
extends Control
## Carita del medidor de paciencia: contenta, normal o enojada según cuánto queda.

var level: float = 1.0
var wobble: float = 0.0
var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size / 2.0
	var color: Color = UIStyle.GREEN if level > 0.6 else (UIStyle.YELLOW if level > 0.3 else UIStyle.RED)
	var mood: int = 2 if level > 0.6 else (0 if level > 0.3 else 1)
	var shake: Vector2 = Vector2(sin(_time * 60.0) * wobble, 0.0)
	if level <= 0.3:
		shake += Vector2(sin(_time * 30.0) * 1.2, 0.0)
	draw_set_transform(center + shake, 0.0, Vector2.ONE)
	GameDraw.ink_circle(self, Vector2.ZERO, 21.0, color, 4.5, false)
	draw_arc(Vector2(-6, -6), 12.0, PI + 0.3, PI + 1.5, 8, Color(1, 1, 1, 0.5), 3.0)
	draw_set_transform(center + shake + Vector2(0, -1), 0.0, Vector2.ONE)
	GameDraw.face(self, mood, Vector2.DOWN, 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
