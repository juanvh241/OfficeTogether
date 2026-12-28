class_name RepairCablesMinigame
extends Minigame
## Reparar (variante 3): unir cada cable de la izquierda con el enchufe de su mismo color.
## El cable de turno ya viene en la mano: arriba / abajo elige el enchufe e interactuar conecta.
## Conectarlo a otro color es un error y se empieza de nuevo.

const COLORS: Array[Color] = [
	Color(0.94, 0.25, 0.22), Color(0.22, 0.52, 1.0), Color(1.0, 0.84, 0.15), Color(0.95, 0.35, 0.85),
]
const LEFT_X: float = -92.0
const RIGHT_X: float = 92.0
const TOP_Y: float = -8.0
const ROW_GAP: float = 14.5

## Color (índice) de cada fila de cada lado.
var _left: Array[int] = []
var _right: Array[int] = []
## Fila izquierda del cable en la mano y fila derecha a la que apunta.
var _index: int = 0
var _cursor: int = 0
## Filas derechas ya conectadas.
var _used: Array[int] = []


func _init() -> void:
	title = Lang.t("mg.repair_cables")
	accent = UIStyle.ORANGE


func _restart() -> void:
	_left = [0, 1, 2, 3]
	_right = [0, 1, 2, 3]
	_left.shuffle()
	_right.shuffle()
	_index = 0
	_cursor = 0
	_used.clear()


func _tick(_delta: float) -> void:
	if Input.is_action_just_pressed(player.act("down")):
		_move(1)
	elif Input.is_action_just_pressed(player.act("up")):
		_move(-1)
	elif Input.is_action_just_pressed(player.act("interact")):
		if _right[_cursor] != _left[_index]:
			fail()
			return
		_used.append(_cursor)
		_index += 1
		Sfx.play("tick", 1.0 + _index * 0.15)
		if _index >= _left.size():
			_index = _left.size() - 1
			succeed()
		else:
			_move(1)


## Pasa al próximo enchufe libre (da la vuelta al llegar al final).
func _move(step: int) -> void:
	for i in _right.size():
		_cursor = posmod(_cursor + step, _right.size())
		if not _used.has(_cursor):
			return


func _row_y(row: int) -> float:
	return TOP_Y + row * ROW_GAP


func _draw_content() -> void:
	for i in _left.size():
		var color: Color = COLORS[_left[i]]
		var from := Vector2(LEFT_X, _row_y(i))
		if i < _used.size():
			_wire(from, Vector2(RIGHT_X, _row_y(_used[i])), color)
		elif i == _index and not _done:
			_wire(from, Vector2(RIGHT_X - 24.0, _row_y(_cursor)), color)
		else:
			_wire(from, from + Vector2(16, 0), color)
	for i in _right.size():
		var center := Vector2(RIGHT_X, _row_y(i))
		GameDraw.ink_rect(self, Rect2(center - Vector2(8, 5.5), Vector2(18, 11)), COLORS[_right[i]], 2.5, false)
	if _index < _left.size() and not _done:
		# Mano que sostiene el cable y apunta al enchufe elegido
		var tip := Vector2(RIGHT_X - 19.0, _row_y(_cursor))
		draw_colored_polygon(PackedVector2Array([tip + Vector2(-7, -7), tip + Vector2(6, 0), tip + Vector2(-7, 7)]), UIStyle.INK)


func _wire(from: Vector2, to: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 13:
		var t: float = i / 12.0
		points.append(Vector2(lerpf(from.x, to.x, t), lerpf(from.y, to.y, smoothstep(0.15, 0.85, t))))
	draw_polyline(points, UIStyle.INK, 9.0)
	draw_polyline(points, color, 5.0)


## Qué tecla apretaría un bot ahora (para pruebas y simulaciones).
func bot_action() -> String:
	return "interact" if _right[_cursor] == _left[_index] else "down"
