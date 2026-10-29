class_name UIStyle
extends RefCounted
## Estilo visual de los menús: Flash de principios de los 2000 (contornos gruesos,
## colores planos, sombras duras) con elementos de oficina (post-its, papel, formularios).

const INK: Color = Color(0.09, 0.07, 0.12)
const PAPER: Color = Color(0.99, 0.95, 0.83)
const PAPER_DARK: Color = Color(0.92, 0.85, 0.66)
const TEAL: Color = Color(0.16, 0.55, 0.52)
const TEAL_DARK: Color = Color(0.08, 0.31, 0.33)
const ORANGE: Color = Color(1.0, 0.55, 0.16)
const YELLOW: Color = Color(1.0, 0.85, 0.28)
const GREEN: Color = Color(0.42, 0.80, 0.36)
const BLUE: Color = Color(0.33, 0.64, 0.96)
const RED: Color = Color(0.94, 0.30, 0.27)
const PINK: Color = Color(1.0, 0.62, 0.72)

static var scene_start_ms: int = 0

static var _fonts: Dictionary = {}
static var _theme: Theme = null


static func mark_scene_start() -> void:
	scene_start_ms = Time.get_ticks_msec()


static func title_font() -> Font:
	if not _fonts.has("title"):
		_fonts["title"] = load("res://assets/fonts/LilitaOne-Regular.ttf")
	return _fonts["title"] as Font


static func body_font() -> Font:
	if not _fonts.has("body"):
		_fonts["body"] = load("res://assets/fonts/PatrickHand-Regular.ttf")
	return _fonts["body"] as Font


# --- Cajas ---------------------------------------------------------------------

## Caja con contorno grueso y sombra dura desplazada.
static func box(fill: Color, radius: int = 10, border_w: int = 5, shadow: bool = true, shadow_offset: Vector2 = Vector2(6, 7)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = INK
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	if shadow:
		s.shadow_color = INK
		s.shadow_size = 1
		s.shadow_offset = shadow_offset
	return s


static func with_margins(s: StyleBoxFlat, left: float, top: float, right: float, bottom: float) -> StyleBoxFlat:
	s.content_margin_left = left
	s.content_margin_top = top
	s.content_margin_right = right
	s.content_margin_bottom = bottom
	return s


static func focus_ring() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = Color.WHITE
	s.set_border_width_all(4)
	s.set_corner_radius_all(14)
	s.set_expand_margin_all(5)
	return s


# --- Tema ----------------------------------------------------------------------

static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = body_font()
	t.default_font_size = 24

	t.set_color("font_color", "Label", INK)

	# Botones (también los usa OptionButton)
	for type_name in ["Button", "OptionButton"]:
		t.set_font("font", type_name, title_font())
		t.set_font_size("font_size", type_name, 28)
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			t.set_color(color_name, type_name, INK)
		t.set_color("font_disabled_color", type_name, Color(0.4, 0.37, 0.42))
		t.set_stylebox("normal", type_name, with_margins(box(PAPER), 22, 8, 22, 10))
		t.set_stylebox("hover", type_name, with_margins(box(PAPER.lightened(0.2), 10, 5, true, Vector2(8, 9)), 22, 8, 22, 10))
		t.set_stylebox("pressed", type_name, with_margins(box(PAPER_DARK, 10, 5, true, Vector2(2, 3)), 22, 10, 22, 8))
		t.set_stylebox("disabled", type_name, with_margins(box(Color(0.75, 0.72, 0.68), 10, 5, false), 22, 8, 22, 10))
		t.set_stylebox("focus", type_name, focus_ring())

	# Etiquetas dentro de contenedores de papel
	t.set_stylebox("panel", "PanelContainer", with_margins(box(PAPER, 14, 6, true, Vector2(9, 11)), 30, 24, 30, 28))

	# Casilla de verificación
	t.set_font("font", "CheckBox", body_font())
	t.set_font_size("font_size", "CheckBox", 28)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(color_name, "CheckBox", INK)
	t.set_icon("checked", "CheckBox", _check_texture(true))
	t.set_icon("unchecked", "CheckBox", _check_texture(false))
	t.set_icon("checked_disabled", "CheckBox", _check_texture(true))
	t.set_icon("unchecked_disabled", "CheckBox", _check_texture(false))
	t.set_stylebox("focus", "CheckBox", focus_ring())
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		t.set_stylebox(state, "CheckBox", empty)
	t.set_constant("h_separation", "CheckBox", 14)

	# Deslizador
	var track: StyleBoxFlat = box(PAPER_DARK, 8, 4, false)
	track.content_margin_top = 9
	track.content_margin_bottom = 9
	t.set_stylebox("slider", "HSlider", track)
	var fill: StyleBoxFlat = box(ORANGE, 8, 4, false)
	fill.content_margin_top = 9
	fill.content_margin_bottom = 9
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	var knob: Texture2D = _circle_texture(34, ORANGE.lightened(0.15), INK, 5)
	t.set_icon("grabber", "HSlider", knob)
	t.set_icon("grabber_highlight", "HSlider", _circle_texture(34, YELLOW, INK, 5))
	t.set_icon("grabber_disabled", "HSlider", knob)
	t.set_stylebox("focus", "HSlider", focus_ring())

	# Lista desplegable del selector de idioma
	t.set_stylebox("panel", "PopupMenu", box(PAPER, 10, 5, true, Vector2(6, 7)))
	t.set_stylebox("hover", "PopupMenu", box(YELLOW, 8, 3, false))
	t.set_font("font", "PopupMenu", title_font())
	t.set_font_size("font_size", "PopupMenu", 24)
	t.set_color("font_color", "PopupMenu", INK)
	t.set_color("font_hover_color", "PopupMenu", INK)
	t.set_constant("v_separation", "PopupMenu", 12)
	_theme = t
	return t


# --- Piezas ----------------------------------------------------------------------

## Texto con la tipografía del juego. `title` usa la fuente gruesa; `outline` agrega contorno.
static func label(text: String, size: int = 24, color: Color = INK, title: bool = false, outline: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", title_font() if title else body_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", INK)
		l.add_theme_constant_override("outline_size", outline)
	return l


static func spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c


## Texto de logotipo: grande, con contorno grueso y sombra dura.
static func logo_label(text: String, size: int, color: Color) -> Label:
	var l: Label = label(text, size, color, true, 20)
	l.add_theme_color_override("font_shadow_color", INK)
	l.add_theme_constant_override("shadow_offset_x", 7)
	l.add_theme_constant_override("shadow_offset_y", 9)
	l.add_theme_constant_override("shadow_outline_size", 20)
	return l


## Botón tipo etiqueta pegada: color propio, algo inclinado, se levanta al enfocarlo.
static func sticker(text: String, color: Color, callback: Callable, tilt: float = 0.0, min_width: float = 380.0) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(min_width, 62)
	b.rotation_degrees = tilt
	b.add_theme_stylebox_override("normal", with_margins(box(color), 26, 8, 22, 10))
	b.add_theme_stylebox_override("hover", with_margins(box(color.lightened(0.22), 10, 5, true, Vector2(9, 10)), 26, 8, 22, 10))
	b.add_theme_stylebox_override("pressed", with_margins(box(color.darkened(0.12), 10, 5, true, Vector2(2, 3)), 26, 10, 22, 8))
	b.resized.connect(func() -> void: b.pivot_offset = b.size / 2.0)
	b.pressed.connect(func() -> void: Sfx.play("click"))
	b.pressed.connect(callback)
	b.focus_entered.connect(func() -> void: _lift(b, true))
	b.focus_exited.connect(func() -> void: _lift(b, false))
	b.mouse_entered.connect(func() -> void:
		if b.is_inside_tree() and not b.disabled:
			b.grab_focus())
	return b


static func _lift(b: Button, on: bool) -> void:
	if not b.is_inside_tree():
		return
	if on and Time.get_ticks_msec() - scene_start_ms > 450:
		Sfx.play("tick")
	var tween: Tween = b.create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(b, "scale", Vector2(1.06, 1.06) if on else Vector2.ONE, 0.14)


## Hoja de papel con contorno y sombra; los hijos se acomodan dentro.
static func paper_panel(tilt: float = 0.0, fill: Color = PAPER) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", with_margins(box(fill, 14, 6, true, Vector2(9, 11)), 30, 24, 30, 28))
	p.rotation_degrees = tilt
	p.resized.connect(func() -> void: p.pivot_offset = p.size / 2.0)
	return p


## Nota adhesiva con texto manuscrito.
static func post_it(text: String, color: Color = YELLOW, tilt: float = -2.0, size: int = 26, width: float = 360.0) -> PanelContainer:
	var p: PanelContainer = paper_panel(tilt, color)
	p.add_theme_stylebox_override("panel", with_margins(box(color, 4, 5, true, Vector2(7, 9)), 20, 16, 20, 18))
	p.custom_minimum_size = Vector2(width, 0)
	var l: Label = label(text, size, INK)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(l)
	return p


# --- Texturas generadas por código ----------------------------------------------------

static func _circle_texture(size: int, fill: Color, border: Color, border_w: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c: float = (size - 1) / 2.0
	var r: float = size / 2.0 - 0.5
	for y in size:
		for x in size:
			var d: float = Vector2(x - c, y - c).length()
			var edge: float = clampf(r - d + 0.5, 0.0, 1.0)
			if edge <= 0.0:
				continue
			var inner: float = clampf(d - (r - border_w) + 0.5, 0.0, 1.0)
			var col: Color = fill.lerp(border, inner)
			col.a = edge
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _check_texture(checked: bool) -> ImageTexture:
	var size: int = 38
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var half: float = size / 2.0 - 1.0
	var radius: float = 7.0
	for y in size:
		for x in size:
			var p := Vector2(x - (size - 1) / 2.0, y - (size - 1) / 2.0)
			var q := Vector2(absf(p.x), absf(p.y)) - Vector2(half - radius, half - radius)
			var sd: float = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - radius
			var edge: float = clampf(0.5 - sd, 0.0, 1.0)
			if edge <= 0.0:
				continue
			var inner: float = clampf(sd + 4.5 + 0.5, 0.0, 1.0)
			var col: Color = PAPER.lerp(INK, inner)
			col.a = edge
			img.set_pixel(x, y, col)
	if checked:
		_stamp_line(img, Vector2(9, 20), Vector2(16, 28), 3.0, ORANGE.darkened(0.1))
		_stamp_line(img, Vector2(16, 28), Vector2(30, 9), 3.0, ORANGE.darkened(0.1))
	return ImageTexture.create_from_image(img)


static func _stamp_line(img: Image, a: Vector2, b: Vector2, radius: float, color: Color) -> void:
	var steps: int = int(a.distance_to(b) * 2.0)
	for i in steps + 1:
		var p: Vector2 = a.lerp(b, float(i) / float(maxi(steps, 1)))
		for y in range(int(p.y - radius) - 1, int(p.y + radius) + 2):
			for x in range(int(p.x - radius) - 1, int(p.x + radius) + 2):
				if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
					continue
				if Vector2(x, y).distance_to(p) <= radius:
					img.set_pixel(x, y, color)
