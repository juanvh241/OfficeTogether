class_name ThrownPaper
extends Node2D
## Objeto que sale volando de una máquina en arco y gira hasta caer: hoja de la impresora,
## salpicadura de café o de agua, o bolsa de papas fritas de la expendedora.

signal landed

const DURATION: float = 0.8
const ARC_HEIGHT: float = 90.0

var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _t: float = 0.0
var _kind: String = "paper"


func launch(from: Vector2, to: Vector2, kind: String = "paper") -> void:
	_from = from
	_to = to
	_kind = kind
	global_position = from
	Sfx.play("throw")


func _ready() -> void:
	z_index = 30


func _process(delta: float) -> void:
	_t += delta / DURATION
	if _t >= 1.0:
		landed.emit()
		queue_free()
		return
	var flat: Vector2 = _from.lerp(_to, _t)
	global_position = flat + Vector2(0.0, -sin(_t * PI) * ARC_HEIGHT)
	rotation = _t * TAU * 2.0
	queue_redraw()


func _draw() -> void:
	# Marca en el piso dónde va a caer, que se cierra a medida que el objeto baja
	var target: Vector2 = to_local(_to)
	var ring: float = lerpf(26.0, 14.0, _t)
	for i in 8:
		var a0: float = i * TAU / 8.0
		draw_arc(target, ring, a0, a0 + TAU / 16.0, 4, Color(UIStyle.ORANGE, 0.55 + 0.35 * _t), 3.0)
	match _kind:
		"coffee":
			draw_circle(Vector2.ZERO, 10.0, UIStyle.INK)
			draw_circle(Vector2.ZERO, 7.5, Color(0.42, 0.24, 0.10))
			draw_circle(Vector2(8, -5), 4.0, Color(0.42, 0.24, 0.10))
		"water":
			draw_circle(Vector2.ZERO, 10.0, UIStyle.INK)
			draw_circle(Vector2.ZERO, 7.5, Color(0.45, 0.78, 1.0))
			draw_circle(Vector2(-3, -3), 2.5, Color(1, 1, 1, 0.8))
			draw_circle(Vector2(9, 4), 3.5, Color(0.45, 0.78, 1.0))
		"chips":
			draw_rect(Rect2(-9, -13, 18, 26), UIStyle.YELLOW)
			draw_rect(Rect2(-6, -4, 12, 8), UIStyle.RED)
			draw_rect(Rect2(-9, -13, 18, 26), UIStyle.INK, false, 3.0)
		"cable":
			GameDraw.loose_cables(self, 0.7)
		_:
			draw_rect(Rect2(-8, -11, 16, 22), Color(0.99, 0.97, 0.9))
			draw_rect(Rect2(-8, -11, 16, 22), UIStyle.INK, false, 3.0)
			draw_line(Vector2(-4, -4), Vector2(4, -4), Color(UIStyle.INK, 0.5), 1.5)
			draw_line(Vector2(-4, 1), Vector2(4, 1), Color(UIStyle.INK, 0.5), 1.5)
