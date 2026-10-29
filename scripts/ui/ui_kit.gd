class_name UIKit
extends RefCounted
## Helpers para armar UI con nodos nativos de Godot (sin assets).

const BG_COLOR: Color = Color(0.10, 0.11, 0.16)
const ACCENT: Color = Color(1.0, 0.72, 0.2)
const MUTED: Color = Color(0.75, 0.78, 0.88)


static func background() -> ColorRect:
	var rect := ColorRect.new()
	rect.color = BG_COLOR
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return rect


static func label(text: String, size: int = 20, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func button(text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 52)
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(func() -> void: Sfx.play("click"))
	b.pressed.connect(callback)
	return b


static func spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c


static func centered_box(parent: Control, separation: int = 14) -> VBoxContainer:
	var center := CenterContainer.new()
	parent.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", separation)
	center.add_child(box)
	return box
