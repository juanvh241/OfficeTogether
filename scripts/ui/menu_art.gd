class_name MenuArt
extends Control
## Ilustración animada del menú principal: el jugador 1 barre papeles con una escoba y el
## jugador 2 arregla una impresora averiada con una llave inglesa. Todo se dibuja por código.

const P1_POS: Vector2 = Vector2(730, 480)
const P2_POS: Vector2 = Vector2(1010, 545)
const PRINTER_POS: Vector2 = Vector2(1085, 330)
const S: float = 3.0

var _time: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_papers_pile()
	_draw_printer()
	_draw_player(P1_POS, UIStyle.BLUE, "P1" if Lang.language == "en" else "J1", 0)
	_draw_player(P2_POS, UIStyle.ORANGE, "P2" if Lang.language == "en" else "J2", 1)
	_draw_flying_papers()


## Montoncito de hojas que el jugador 1 va empujando con la escoba.
func _draw_papers_pile() -> void:
	var push: float = sin(_time * 7.0) * 10.0
	var base: Vector2 = P1_POS + Vector2(120, 88)
	GameDraw.ground_shadow(self, base + Vector2(0, 28), 70.0)
	for i in 5:
		var p: Vector2 = base + Vector2(i * 17.0 - 34.0 + push * (0.4 + i * 0.12), sin(i * 2.1) * 12.0)
		var rot: float = -0.5 + i * 0.35
		draw_set_transform(p + Vector2(4, 5), rot, Vector2.ONE * 1.5)
		draw_rect(Rect2(-9, -12, 18, 24), GameDraw.SHADOW)
		draw_set_transform(p, rot, Vector2.ONE * 1.5)
		draw_rect(Rect2(-9, -12, 18, 24), UIStyle.PAPER.darkened(0.03 * i))
		draw_rect(Rect2(-9, -12, 18, 24), UIStyle.INK, false, 2.5)
		draw_line(Vector2(-5, -4), Vector2(5, -4), Color(UIStyle.INK, 0.45), 1.5)
		draw_line(Vector2(-5, 2), Vector2(5, 2), Color(UIStyle.INK, 0.45), 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Impresora grande averiada: humo, luz roja que parpadea, chispas y la bandeja con hojas.
func _draw_printer() -> void:
	var body := Rect2(PRINTER_POS + Vector2(-100, -50), Vector2(200, 160))
	var shake: Vector2 = Vector2(sin(_time * 45.0) * 1.5, 0.0)
	GameDraw.ground_shadow(self, PRINTER_POS + Vector2(0, 128), 110.0)
	var tray := Rect2(body.position + Vector2(36, -40), Vector2(128, 42))
	GameDraw.ink_rect(self, tray, UIStyle.PAPER, 5.0, false)
	for i in 3:
		draw_line(tray.position + Vector2(18, 12 + i * 10), tray.position + Vector2(100 - i * 14, 12 + i * 10), Color(UIStyle.INK, 0.4), 3.0)
	GameDraw.ink_rect(self, Rect2(body.position + shake, body.size), UIStyle.BLUE.darkened(0.12), 6.0)
	GameDraw.ink_rect(self, Rect2(body.position + shake + Vector2(14, 14), Vector2(172, 34)), UIStyle.BLUE.lightened(0.25), 4.0, false)
	GameDraw.ink_rect(self, Rect2(body.position + shake + Vector2(28, 100), Vector2(144, 26)), UIStyle.INK, 3.0, false)
	GameDraw.ink_rect(self, Rect2(body.position + shake + Vector2(40, 108), Vector2(120, 40)), UIStyle.PAPER, 4.0, false)
	var blink: bool = fmod(_time, 0.8) < 0.4
	GameDraw.ink_circle(self, body.position + shake + Vector2(160, 30), 9.0, UIStyle.RED if blink else Color(0.5, 0.1, 0.1), 4.0, false)
	GameDraw.ink_circle(self, body.position + shake + Vector2(134, 30), 9.0, UIStyle.YELLOW, 4.0, false)
	# Humo gris que sube
	for i in 3:
		var t: float = fmod(_time * 0.6 + i * 0.33, 1.0)
		var puff := Vector2(PRINTER_POS.x - 50.0 + i * 50.0 + sin(_time * 2.0 + i * 2.0) * 8.0, body.position.y - 46.0 - t * 80.0)
		draw_circle(puff, 14.0 + t * 16.0, Color(0.30, 0.30, 0.34, 0.8 * (1.0 - t)))
	# Chispas
	if fmod(_time, 0.7) < 0.25:
		var s: int = int(_time * 14.0)
		var a := Vector2(body.position.x + 20.0 + (s * 37) % 150, body.position.y + 20.0 + (s * 23) % 70)
		draw_polyline(PackedVector2Array([a, a + Vector2(12, -9), a + Vector2(4, -17), a + Vector2(18, -28)]), UIStyle.YELLOW, 5.0)


func _draw_player(pos: Vector2, color: Color, tag: String, role: int) -> void:
	var bob: float = sin(_time * 7.0) * 3.0 if role == 0 else sin(_time * 9.0) * 1.5
	var c: Vector2 = pos + Vector2(0, bob) + GameDraw.task_lean(_time, role == 0, S)
	GameDraw.ground_shadow(self, pos + Vector2(0, 14.0 * S), 16.0 * S)
	GameDraw.ink_circle(self, c, 16.0 * S, color, 6.0, false)
	draw_arc(c + Vector2(-4, -4) * S, (16.0 - 6.0) * S, PI + 0.3, PI + 1.6, 8, Color(1, 1, 1, 0.45), 5.0)
	# Cara contenta mirando hacia lo que hace
	draw_set_transform(c + Vector2(2.5, 1.5) * S, 0.0, Vector2.ONE)
	GameDraw.face(self, 3, Vector2(1, 0.4), S)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if role == 0:
		GameDraw.sweeping(self, _time, S, c)
	else:
		GameDraw.repairing(self, _time, S, c)
	GameDraw.sweat_drop(self, _time, S, c)
	GameDraw.bubble(self, tag, c + Vector2(0, -16.0 * S - 18.0), 22, color.lightened(0.55), true)


## Hojas que salen volando de la impresora y caen cerca del jugador 1.
func _draw_flying_papers() -> void:
	for i in 4:
		var t: float = fmod(_time * 0.22 + i * 0.25, 1.0)
		var from: Vector2 = PRINTER_POS + Vector2(-30, -60)
		var to: Vector2 = P1_POS + Vector2(100 + i * 25, 100)
		var p: Vector2 = from.lerp(to, t) + Vector2(0, -sin(t * PI) * 170.0)
		draw_set_transform(p, t * 9.0 + i, Vector2.ONE * 1.4)
		draw_rect(Rect2(-9, -12, 18, 24), Color(UIStyle.PAPER, 0.95))
		draw_rect(Rect2(-9, -12, 18, 24), UIStyle.INK, false, 2.5)
		draw_line(Vector2(-5, -3), Vector2(5, -3), Color(UIStyle.INK, 0.45), 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
