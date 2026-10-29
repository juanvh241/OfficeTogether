class_name Minigame
extends Node2D
## Base de minijuegos contextuales. Es hijo del jugador y se dibuja sobre su cabeza
## (o debajo si está cerca del borde superior). Si los dos jugadores trabajan juntos,
## los paneles se separan solos. Si se falla: cooldown y se reinicia la tarea.

signal finished

const PANEL: Rect2 = Rect2(-110, -48, 220, 96)
const GAP: float = 10.0
const DISTANCE: float = 100.0
const SCREEN_WIDTH: float = 1280.0

var player: Player
var title: String = ""
var accent: Color = Color.ORANGE
## true = el panel va debajo del jugador (cuando está cerca del borde superior).
var below: bool = false
var _grace: float = 0.25
var _cooldown_left: float = 0.0
var _done: bool = false


func _ready() -> void:
	z_index = 20
	_restart()
	_reposition()


func _process(delta: float) -> void:
	if _done:
		return
	_reposition()
	if _cooldown_left > 0.0:
		_cooldown_left -= delta
		if _cooldown_left <= 0.0:
			_restart()
			_grace = 0.15
	elif _grace > 0.0:
		_grace -= delta
	else:
		_tick(delta)
	queue_redraw()


func fail() -> void:
	_cooldown_left = Game.tuning.fail_cooldown
	player.register_mistake()


func succeed() -> void:
	if _done:
		return
	_done = true
	finished.emit()


func _restart() -> void:
	pass


func _tick(_delta: float) -> void:
	pass


func _draw_content() -> void:
	pass


func _reposition() -> void:
	var offset := Vector2(0.0, DISTANCE if below else -DISTANCE)
	var half: float = PANEL.size.x / 2.0 + 8.0
	var px: float = player.global_position.x
	var gx: float = clampf(px, half, SCREEN_WIDTH - half)
	var partner: Player = player.partner
	if partner != null and is_instance_valid(partner.minigame):
		var my_y: float = player.global_position.y + offset.y
		var other_y: float = partner.global_position.y + (DISTANCE if partner.minigame.below else -DISTANCE)
		var need: float = PANEL.size.x + GAP
		var dx: float = px - partner.global_position.x
		if absf(my_y - other_y) < PANEL.size.y + GAP and absf(dx) < need:
			# Los paneles se reparten a izquierda y derecha del punto medio, sin salir de la pantalla.
			var is_left: bool = dx < 0.0 or (dx == 0.0 and player.id == 1)
			var cx: float = clampf((px + partner.global_position.x) / 2.0, half + need / 2.0, SCREEN_WIDTH - half - need / 2.0)
			gx = cx - need / 2.0 if is_left else cx + need / 2.0
	offset.x = gx - px
	position = offset


func _draw() -> void:
	draw_style_box(GameDraw.box(UIStyle.PAPER, 10, 5, Vector2(6, 7)), PANEL)
	# Cabecera de color con el título
	var head := Rect2(PANEL.position + Vector2(5, 5), Vector2(PANEL.size.x - 10, 26))
	draw_rect(head, accent)
	draw_line(Vector2(head.position.x, head.end.y), Vector2(head.end.x, head.end.y), UIStyle.INK, 3.0)
	var title_size: int = 16
	while GameDraw.text_width(title, title_size, true) > head.size.x - 12.0 and title_size > 10:
		title_size -= 1
	GameDraw.label(self, title, head.get_center(), title_size, UIStyle.INK, true)
	_draw_content()
	if _cooldown_left > 0.0:
		draw_rect(PANEL.grow(-3.0), Color(UIStyle.RED, 0.86))
		GameDraw.label(self, Lang.t("mg.fail"), PANEL.get_center(), 21, UIStyle.PAPER, true, 7)


func draw_text(text: String, pos: Vector2, size: int, color: Color) -> void:
	GameDraw.label(self, text, pos, size, color)


## Barra con contorno de tinta; `ratio` es cuánto está llena.
func draw_bar(rect: Rect2, ratio: float, fill: Color) -> void:
	draw_rect(rect, UIStyle.PAPER_DARK)
	if ratio > 0.0:
		draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(ratio, 0.0, 1.0), rect.size.y)), fill)
	draw_rect(rect, UIStyle.INK, false, 3.0)


## Flecha gruesa con contorno de tinta.
func draw_arrow(center: Vector2, dir: Vector2, color: Color) -> void:
	draw_set_transform(center, dir.angle(), Vector2.ONE)
	draw_line(Vector2(-12, 0), Vector2(5, 0), UIStyle.INK, 10.0)
	draw_colored_polygon(PackedVector2Array([Vector2(1, -14), Vector2(19, 0), Vector2(1, 14)]), UIStyle.INK)
	draw_line(Vector2(-11, 0), Vector2(4, 0), color, 5.0)
	draw_colored_polygon(PackedVector2Array([Vector2(3, -9.5), Vector2(14.5, 0), Vector2(3, 9.5)]), color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
