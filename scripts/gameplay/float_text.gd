class_name FloatText
extends Node2D
## Texto que sube y se desvanece ("+1 Arreglo", "¡Ups!").

const DURATION: float = 0.9
const RISE: float = 46.0

var _text: String = ""
var _color: Color = Color.WHITE
var _t: float = 0.0
var _start: Vector2 = Vector2.ZERO


static func spawn(parent: Node, pos: Vector2, text: String, color: Color = Color.WHITE) -> void:
	var ft := FloatText.new()
	ft._text = text
	ft._color = color
	parent.add_child(ft)
	ft.global_position = pos
	ft._start = pos


func _ready() -> void:
	z_index = 45


func _process(delta: float) -> void:
	_t += delta / DURATION
	if _t >= 1.0:
		queue_free()
		return
	global_position = _start + Vector2(0.0, -RISE * (1.0 - pow(1.0 - _t, 2.0)))
	queue_redraw()


func _draw() -> void:
	var font: Font = UIStyle.title_font()
	var fade: float = clampf(2.0 * (1.0 - _t), 0.0, 1.0)
	var c: Color = _color
	c.a = fade
	var width: float = font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var pos := Vector2(-width / 2.0, 0)
	draw_string_outline(font, pos, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 9, Color(UIStyle.INK, fade))
	draw_string(font, pos, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, c)
