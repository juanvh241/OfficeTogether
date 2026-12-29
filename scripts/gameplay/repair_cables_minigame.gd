class_name RepairCablesMinigame
extends Minigame
## Reparar (variante 3): llevar cada cable hasta el enchufe de su mismo color.
## Los cables vienen a la mano solos, de arriba hacia abajo. La punta se mueve libremente con las
## teclas de movimiento y se conecta sola al tocar su enchufe: no hay que apretar nada más.
## Pasar por un enchufe de otro color no hace nada.

const COLORS: Array[Color] = [
	Color(0.94, 0.25, 0.22), Color(0.22, 0.52, 1.0), Color(1.0, 0.84, 0.15), Color(0.95, 0.35, 0.85),
]
const LEFT_X: float = -92.0
const RIGHT_X: float = 92.0
const TOP_Y: float = -8.0
const ROW_GAP: float = 14.5
## Por dónde se puede mover la punta del cable.
const FIELD: Rect2 = Rect2(-84, -12, 166, 52)
## Distancia a la boca del enchufe a la que la punta se conecta sola.
const PLUG_DISTANCE: float = 8.0

## Color (índice) de cada fila de cada lado.
var _left: Array[int] = []
var _right: Array[int] = []
## Fila izquierda del cable en la mano y posición de su punta.
var _index: int = 0
var _tip: Vector2 = Vector2.ZERO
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
	_used.clear()
	_tip = _start_tip()


func _tick(delta: float) -> void:
	var dir: Vector2 = Input.get_vector(player.act("left"), player.act("right"), player.act("up"), player.act("down"))
	_tip = (_tip + dir * Game.tuning.repair_cables_speed * delta).clamp(FIELD.position, FIELD.end)
	var row: int = _right.find(_left[_index])
	if _tip.distance_to(_socket(row)) > PLUG_DISTANCE:
		return
	_used.append(row)
	Sfx.play("tick", 1.0 + _used.size() * 0.15)
	if _used.size() == _left.size():
		succeed()
		return
	_index += 1
	_tip = _start_tip()


## Donde arranca la punta del cable de turno: al lado de su salida.
func _start_tip() -> Vector2:
	return Vector2(LEFT_X + 20.0, _row_y(_index))


## Boca del enchufe de una fila.
func _socket(row: int) -> Vector2:
	return Vector2(RIGHT_X - 10.0, _row_y(row))


func _row_y(row: int) -> float:
	return TOP_Y + row * ROW_GAP


func _draw_content() -> void:
	for i in _right.size():
		var center := Vector2(RIGHT_X, _row_y(i))
		GameDraw.ink_rect(self, Rect2(center - Vector2(8, 5.5), Vector2(18, 11)), COLORS[_right[i]], 2.5, false)
	for i in _left.size():
		var color: Color = COLORS[_left[i]]
		var from := Vector2(LEFT_X, _row_y(i))
		if i < _used.size():
			_wire(from, Vector2(RIGHT_X, _row_y(_used[i])), color)
		elif i > _index:
			_wire(from, from + Vector2(14, 0), color)
	if not _done:
		# El cable en la mano va arriba de todo, con la ficha en la punta
		var held: Color = COLORS[_left[_index]]
		_wire(Vector2(LEFT_X, _row_y(_index)), _tip, held)
		draw_circle(_tip, 8.5, UIStyle.INK)
		draw_circle(_tip, 6.0, held)
		draw_circle(_tip, 2.5, UIStyle.PAPER)


func _wire(from: Vector2, to: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 13:
		var t: float = i / 12.0
		points.append(Vector2(lerpf(from.x, to.x, t), lerpf(from.y, to.y, smoothstep(0.15, 0.85, t))))
	draw_polyline(points, UIStyle.INK, 9.0)
	draw_polyline(points, color, 5.0)


## Qué tecla apretaría un bot ahora (para pruebas y simulaciones).
func bot_action() -> String:
	var gap: Vector2 = _socket(_right.find(_left[_index])) - _tip
	if absf(gap.y) > 5.0:
		return "down" if gap.y > 0.0 else "up"
	return "right" if gap.x > 0.0 else "left"
