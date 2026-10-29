class_name CleanMinigame
extends Minigame
## Limpiar (variante 1): secuencia corta de direcciones con las teclas de movimiento.

const DIR_NAMES: Array[String] = ["up", "right", "down", "left"]
const DIR_VECTORS: Array[Vector2] = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]

var _sequence: Array[int] = []
var _index: int = 0
var _time_left: float = 0.0


func _init() -> void:
	title = Lang.t("mg.clean_seq")
	accent = UIStyle.BLUE


func _restart() -> void:
	_sequence.clear()
	for i in Game.tuning.clean_sequence_length:
		_sequence.append(randi() % 4)
	_index = 0
	_time_left = Game.tuning.clean_time_limit


func _tick(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		fail()
		return
	for i in 4:
		if Input.is_action_just_pressed(player.act(DIR_NAMES[i])):
			if i == _sequence[_index]:
				_index += 1
				if _index >= _sequence.size():
					succeed()
			else:
				fail()
			return


func _draw_content() -> void:
	var count: int = _sequence.size()
	for i in count:
		var center := Vector2((i - (count - 1) / 2.0) * 46.0, 2.0)
		var color: Color = Color(0.92, 0.90, 0.85)
		if i < _index:
			color = UIStyle.GREEN
		elif i == _index:
			color = UIStyle.YELLOW
		draw_arrow(center, DIR_VECTORS[_sequence[i]], color)
	draw_bar(Rect2(-100, 30, 200, 10), _time_left / Game.tuning.clean_time_limit, accent)
