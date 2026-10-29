class_name HudClock
extends Control
## Reloj de pared que acompaña al tiempo sobrevivido (una vuelta por minuto).


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size / 2.0
	GameDraw.ink_circle(self, center, 19.0, UIStyle.PAPER, 4.5, false)
	for i in 12:
		var a: float = i * TAU / 12.0 - PI / 2.0
		draw_line(center + Vector2(cos(a), sin(a)) * 13.0, center + Vector2(cos(a), sin(a)) * 16.0, UIStyle.INK, 2.0)
	var minute: float = fmod(Game.survived, 60.0) / 60.0 * TAU - PI / 2.0
	var hour: float = Game.survived / 3600.0 * TAU * 12.0 - PI / 2.0
	draw_line(center, center + Vector2(cos(hour), sin(hour)) * 8.0, UIStyle.INK, 3.5)
	draw_line(center, center + Vector2(cos(minute), sin(minute)) * 13.0, UIStyle.RED, 2.5)
	draw_circle(center, 2.5, UIStyle.INK)
