class_name GameDraw
extends RefCounted
## Utilidades de dibujo con el estilo del juego: contornos gruesos, sombras duras y burbujas de papel.
## Se llaman desde el `_draw()` de cada nodo y reciben ese nodo como `ci`.

const SHADOW: Color = Color(0.02, 0.08, 0.1, 0.38)
const SHADOW_OFFSET: Vector2 = Vector2(6, 8)

static var _boxes: Dictionary = {}


static func ink() -> Color:
	return UIStyle.INK


## Rectángulo con sombra dura, relleno y contorno de tinta.
static func ink_rect(ci: CanvasItem, rect: Rect2, fill: Color, width: float = 4.0, shadow: bool = true) -> void:
	if shadow:
		ci.draw_rect(Rect2(rect.position + SHADOW_OFFSET, rect.size), SHADOW)
	ci.draw_rect(rect, fill)
	ci.draw_rect(rect, UIStyle.INK, false, width)


static func ink_circle(ci: CanvasItem, center: Vector2, radius: float, fill: Color, width: float = 4.0, shadow: bool = true) -> void:
	if shadow:
		ci.draw_circle(center + SHADOW_OFFSET, radius, SHADOW)
	ci.draw_circle(center, radius + width * 0.5, UIStyle.INK)
	ci.draw_circle(center, radius - width * 0.5, fill)


## Elipse aplastada bajo un personaje (sombra de apoyo).
static func ground_shadow(ci: CanvasItem, center: Vector2, radius: float) -> void:
	ci.draw_set_transform(center, 0.0, Vector2(1.0, 0.42))
	ci.draw_circle(Vector2.ZERO, radius, SHADOW)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func box(fill: Color, radius: int = 8, border: int = 3, shadow_offset: Vector2 = Vector2(3, 4)) -> StyleBoxFlat:
	var key: String = "%s|%d|%d|%s" % [fill.to_html(), radius, border, str(shadow_offset)]
	if not _boxes.has(key):
		_boxes[key] = UIStyle.box(fill, radius, border, shadow_offset != Vector2.ZERO, shadow_offset)
	return _boxes[key] as StyleBoxFlat


static func text_width(text: String, size: int, title: bool = false) -> float:
	var font: Font = UIStyle.title_font() if title else UIStyle.body_font()
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


## Texto centrado en `center` con contorno de tinta.
static func label(ci: CanvasItem, text: String, center: Vector2, size: int, color: Color, title: bool = false, outline: int = 0) -> void:
	var font: Font = UIStyle.title_font() if title else UIStyle.body_font()
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var pos := Vector2(center.x - w / 2.0, center.y + size * 0.34)
	if outline > 0:
		ci.draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, UIStyle.INK)
	ci.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## Etiqueta de papel con texto (para avisos, nombres y prompts).
static func bubble(ci: CanvasItem, text: String, center: Vector2, size: int = 18, fill: Color = Color(1, 1, 1, 0), title: bool = false) -> void:
	var color: Color = fill if fill.a > 0.0 else UIStyle.PAPER
	var w: float = text_width(text, size, title) + 22.0
	var h: float = size + 14.0
	var rect := Rect2(center - Vector2(w / 2.0, h / 2.0), Vector2(w, h))
	ci.draw_style_box(box(color), rect)
	label(ci, text, center, size, UIStyle.INK, title)


## Llave inglesa / francesa (reparar): mango largo con agujero, cabeza con boca abierta y tornillo regulador.
static func wrench(ci: CanvasItem, pos: Vector2, scale: float = 1.0, angle_deg: float = -40.0) -> void:
	var steel := Color(0.80, 0.84, 0.88)
	ci.draw_set_transform(pos, deg_to_rad(angle_deg), Vector2(scale, scale))
	# Mango
	ci.draw_line(Vector2(0, 26), Vector2(0, -4), UIStyle.INK, 11.0)
	ci.draw_line(Vector2(0, 26), Vector2(0, -4), steel, 6.0)
	ci.draw_circle(Vector2(0, 26), 7.0, UIStyle.INK)
	ci.draw_circle(Vector2(0, 26), 5.0, steel)
	ci.draw_circle(Vector2(0, 26), 2.2, UIStyle.INK)
	# Cabeza: bloque con la boca abierta (mordaza fija a la izquierda, móvil a la derecha)
	var head := PackedVector2Array([
		Vector2(-12, -2), Vector2(-12, -26), Vector2(-4, -26), Vector2(-4, -13),
		Vector2(4, -13), Vector2(4, -26), Vector2(12, -26), Vector2(12, -2),
	])
	ci.draw_colored_polygon(head, steel)
	var outline := PackedVector2Array(head)
	outline.append(head[0])
	ci.draw_polyline(outline, UIStyle.INK, 3.5)
	# Tornillo regulador y brillo
	ci.draw_circle(Vector2(0, -6), 3.6, UIStyle.INK)
	ci.draw_circle(Vector2(0, -6), 2.0, Color(0.55, 0.6, 0.66))
	ci.draw_line(Vector2(-8, -22), Vector2(-8, -8), Color(1, 1, 1, 0.6), 2.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Cables sueltos enredados (lo que tira el servidor).
static func loose_cables(ci: CanvasItem, scale: float = 1.0) -> void:
	var colors: Array[Color] = [UIStyle.RED, UIStyle.BLUE, UIStyle.YELLOW]
	for c in 3:
		var points := PackedVector2Array()
		for i in 15:
			var t: float = i / 14.0
			points.append(Vector2(lerpf(-22, 22, t), sin(t * 7.0 + c * 2.1) * 9.0 + (c - 1) * 4.0) * scale)
		ci.draw_polyline(points, UIStyle.INK, 7.0 * scale)
		ci.draw_polyline(points, colors[c], 3.5 * scale)
		ci.draw_circle(points[14], 4.0 * scale, UIStyle.INK)


## Escoba (limpiar).
static func broom(ci: CanvasItem, pos: Vector2, scale: float = 1.0) -> void:
	ci.draw_set_transform(pos, deg_to_rad(25.0), Vector2(scale, scale))
	ci.draw_line(Vector2(0, -16), Vector2(0, 4), UIStyle.INK, 8.0)
	ci.draw_line(Vector2(0, -16), Vector2(0, 4), UIStyle.PAPER_DARK, 3.5)
	var bristles := PackedVector2Array([Vector2(-8, 3), Vector2(8, 3), Vector2(12, 17), Vector2(-12, 17)])
	ci.draw_colored_polygon(bristles, UIStyle.YELLOW)
	ci.draw_polyline(PackedVector2Array([Vector2(-8, 3), Vector2(8, 3), Vector2(12, 17), Vector2(-12, 17), Vector2(-8, 3)]), UIStyle.INK, 3.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Insignia redonda con un ícono (llave o escoba) que flota sobre un objeto.
static func task_badge(ci: CanvasItem, pos: Vector2, repair: bool, time: float) -> void:
	var bob: float = sin(time * 4.0) * 3.0
	var center: Vector2 = pos + Vector2(0, bob)
	var color: Color = UIStyle.ORANGE if repair else UIStyle.BLUE
	ink_circle(ci, center, 15.0, color, 4.0, true)
	if repair:
		wrench(ci, center + Vector2(0, 1), 0.62)
	else:
		broom(ci, center + Vector2(0, 0), 0.6)


## Cara de personaje: ojos que miran hacia `look` y una expresión (0 normal, 1 enojado, 2 contento).
static func face(ci: CanvasItem, mood: int, look: Vector2, scale: float = 1.0) -> void:
	var eye_y: float = -3.0 * scale
	var spread: float = 5.5 * scale
	var pupil: Vector2 = look.limit_length(1.0) * 1.8 * scale
	for side in [-1.0, 1.0]:
		var c := Vector2(side * spread, eye_y)
		var eye_r: float = 3.7 if mood == 3 else 4.2
		ci.draw_circle(c, eye_r * scale, Color.WHITE)
		ci.draw_arc(c, eye_r * scale, 0.0, TAU, 12, UIStyle.INK, 1.6)
		ci.draw_circle(c + pupil, (2.3 if mood == 3 else 2.0) * scale, UIStyle.INK)
		if mood == 1:
			ci.draw_line(c + Vector2(side * 5.0, -7.0) * scale, c + Vector2(-side * 4.0, -3.0) * scale, UIStyle.INK, 2.4)
		elif mood == 3:
			# Concentración: ceja casi recta, apenas más baja hacia el centro
			ci.draw_line(c + Vector2(side * 5.0, -6.5) * scale, c + Vector2(-side * 3.5, -5.0) * scale, UIStyle.INK, 2.2)
	match mood:
		1:
			ci.draw_arc(Vector2(0, 9.5 * scale), 4.5 * scale, PI + 0.4, TAU - 0.4, 8, UIStyle.INK, 2.2)
		2:
			ci.draw_arc(Vector2(0, 3.5 * scale), 6.0 * scale, 0.3, PI - 0.3, 10, UIStyle.INK, 2.2)
		3:
			# Boca chiquita y apretada, de quien está muy concentrado
			ci.draw_polyline(PackedVector2Array([Vector2(-4, 8) * scale, Vector2(-2, 6.5) * scale, Vector2(0, 8) * scale, Vector2(2, 6.5) * scale, Vector2(4, 8) * scale]), UIStyle.INK, 2.0)
		_:
			ci.draw_line(Vector2(-3.5, 7.5) * scale, Vector2(3.5, 7.5) * scale, UIStyle.INK, 2.0)


## Flecha gruesa con contorno de tinta, apuntando hacia `angle`.
static func arrow(ci: CanvasItem, pos: Vector2, angle: float, color: Color, scale: float = 1.0) -> void:
	ci.draw_set_transform(pos, angle, Vector2(scale, scale))
	var pts := PackedVector2Array([
		Vector2(15, 0), Vector2(-3, -12), Vector2(-3, -5), Vector2(-14, -5),
		Vector2(-14, 5), Vector2(-3, 5), Vector2(-3, 12),
	])
	var shadow := PackedVector2Array()
	for p in pts:
		shadow.append(p + Vector2(2, 3))
	ci.draw_colored_polygon(shadow, SHADOW)
	ci.draw_colored_polygon(pts, color)
	var outline := PackedVector2Array(pts)
	outline.append(pts[0])
	ci.draw_polyline(outline, UIStyle.INK, 3.5)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Mira / enmarque en las cuatro esquinas de `rect`, que late suavemente.
static func reticle(ci: CanvasItem, rect: Rect2, color: Color, time: float) -> void:
	var r: Rect2 = rect.grow(sin(time * 7.0) * 3.0)
	var length: float = 22.0
	var corners: Array[Array] = [
		[r.position, Vector2(1, 1)],
		[Vector2(r.end.x, r.position.y), Vector2(-1, 1)],
		[Vector2(r.position.x, r.end.y), Vector2(1, -1)],
		[r.end, Vector2(-1, -1)],
	]
	for c in corners:
		var origin: Vector2 = c[0]
		var dir: Vector2 = c[1]
		var h: Vector2 = origin + Vector2(dir.x * length, 0.0)
		var v: Vector2 = origin + Vector2(0.0, dir.y * length)
		ci.draw_polyline(PackedVector2Array([h, origin, v]), UIStyle.INK, 10.0)
		ci.draw_polyline(PackedVector2Array([h, origin, v]), color, 5.0)


## Escoba barriendo de lado a lado junto a un personaje. `origin` es el centro del personaje.
static func sweeping(ci: CanvasItem, time: float, scale: float = 1.0, origin: Vector2 = Vector2.ZERO) -> void:
	var sw: float = sin(time * 7.0)
	var top: Vector2 = origin + Vector2(15.0, -6.0) * scale
	var bottom: Vector2 = origin + Vector2(26.0 + sw * 16.0, 24.0) * scale
	var angle: float = (top - bottom).angle() + PI / 2.0
	# Marcas de barrido y polvo que se levanta en cada pasada
	ci.draw_arc(origin + Vector2(26, 27) * scale, 18.0 * scale, deg_to_rad(20), deg_to_rad(160), 10, Color(UIStyle.INK, 0.18), 3.0)
	for i in 3:
		var t: float = fmod(time * 1.6 + i * 0.33, 1.0)
		var p: Vector2 = origin + Vector2(26.0 - sw * 6.0 + (i - 1) * 9.0, 24.0 - t * 12.0) * scale
		ci.draw_circle(p, (2.5 + t * 3.5) * scale, Color(0.9, 0.86, 0.75, 0.7 * (1.0 - t)))
	ci.draw_set_transform(bottom, angle, Vector2(scale, scale))
	ci.draw_line(Vector2(0, 0), Vector2(0, -34), UIStyle.INK, 8.0)
	ci.draw_line(Vector2(0, 0), Vector2(0, -34), UIStyle.PAPER_DARK, 3.5)
	var bristles := PackedVector2Array([Vector2(-7, 0), Vector2(7, 0), Vector2(12, 15), Vector2(-12, 15)])
	ci.draw_colored_polygon(bristles, UIStyle.YELLOW)
	ci.draw_polyline(PackedVector2Array([Vector2(-7, 0), Vector2(7, 0), Vector2(12, 15), Vector2(-12, 15), Vector2(-7, 0)]), UIStyle.INK, 3.0)
	ci.draw_line(Vector2(-3, 4), Vector2(-5, 13), UIStyle.INK, 1.5)
	ci.draw_line(Vector2(3, 4), Vector2(5, 13), UIStyle.INK, 1.5)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# La mano que sostiene el palo
	ci.draw_circle(top, 5.0 * scale, UIStyle.INK)
	ci.draw_circle(top, 3.0 * scale, UIStyle.PAPER)


## Llave inglesa girando con chispas junto a un personaje. `origin` es el centro del personaje.
static func repairing(ci: CanvasItem, time: float, scale: float = 1.0, origin: Vector2 = Vector2.ZERO) -> void:
	var turn: float = sin(time * 9.0)
	var hand: Vector2 = origin + Vector2(22.0, -2.0) * scale
	var angle: float = deg_to_rad(40.0 + turn * 30.0)
	var k: float = 0.8 * scale
	# La mano agarra el mango (a 14 px del centro de la llave) y la cabeza apunta hacia afuera
	wrench(ci, hand - Vector2(0, 14.0).rotated(angle) * k, k, rad_to_deg(angle))
	ci.draw_circle(hand, 5.0 * scale, UIStyle.INK)
	ci.draw_circle(hand, 3.0 * scale, UIStyle.PAPER)
	# Chispas amarillas en el extremo de la llave en cada vuelta de tuerca
	var phase: float = fmod(time * 9.0 / TAU, 1.0)
	if phase < 0.28 or (phase > 0.5 and phase < 0.78):
		var seed_i: int = int(time * 9.0 / TAU * 2.0)
		var tip: Vector2 = hand + Vector2(0, -40.0).rotated(angle) * k
		for j in 3:
			var a: float = -PI / 2.0 + (j - 1) * 0.7 + seed_i
			ci.draw_line(tip, tip + Vector2(cos(a), sin(a)) * 11.0 * scale, UIStyle.YELLOW, 3.0)


## Cuánto se mueve el cuerpo mientras hace la tarea: se inclina al barrer y vibra al reparar.
static func task_lean(time: float, sweeping: bool, scale: float = 1.0) -> Vector2:
	if sweeping:
		return Vector2(sin(time * 7.0) * 2.5, absf(sin(time * 7.0)) * -1.5) * scale
	return Vector2(sin(time * 31.0) * 0.9, cos(time * 27.0) * 0.9) * scale


## Gotita de sudor que resbala por la frente: el esfuerzo se nota.
static func sweat_drop(ci: CanvasItem, time: float, scale: float = 1.0, origin: Vector2 = Vector2.ZERO) -> void:
	var t: float = fmod(time * 0.8, 1.0)
	var p: Vector2 = origin + Vector2(-13.0, -12.0 + t * 12.0) * scale
	var col := Color(0.55, 0.82, 1.0, 1.0 - t * t)
	ci.draw_circle(p, 3.3 * scale, Color(UIStyle.INK, col.a))
	ci.draw_circle(p, 2.1 * scale, col)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -7) * scale, p + Vector2(-2.4, -1.5) * scale, p + Vector2(2.4, -1.5) * scale]), col)
