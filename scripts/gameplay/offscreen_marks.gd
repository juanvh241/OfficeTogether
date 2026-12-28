class_name OffscreenMarks
extends Node2D
## Pantalla dividida: insignias en el borde de la vista que avisan de máquinas rotas y manchas
## que quedaron fuera de cámara.

const MARGIN: float = 26.0

var office: Office
var _time: float = 0.0


func _ready() -> void:
	z_index = 50


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if Game.blackout:
		return
	var view: Rect2 = office.view_rect()
	for m in office.machines:
		if m.state == Machine.State.BROKEN:
			_mark(view, m.global_position, true)
	for id in office.spots:
		_mark(view, office.spots[id], false)


func _mark(view: Rect2, pos: Vector2, repair: bool) -> void:
	var dir: float = 0.0
	if pos.x < view.position.x:
		dir = -1.0
	elif pos.x > view.end.x:
		dir = 1.0
	else:
		return
	var at := Vector2(view.position.x + MARGIN if dir < 0.0 else view.end.x - MARGIN, pos.y)
	GameDraw.task_badge(self, at, repair, _time)
	var tip: Vector2 = at + Vector2(dir * 23.0, 0)
	draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-dir * 7, -7), tip + Vector2(-dir * 7, 7)]), UIStyle.INK)
