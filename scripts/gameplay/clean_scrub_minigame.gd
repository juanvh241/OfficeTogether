class_name CleanScrubMinigame
extends Minigame
## Limpiar (variante 2): fregar alternando izquierda y derecha.

const SIDES: Array[String] = ["left", "right"]

var _expect: int = 0
var _count: int = 0
var _time_left: float = 0.0


func _init() -> void:
	title = Lang.t("mg.clean_scrub")
	accent = UIStyle.BLUE


func _restart() -> void:
	_expect = randi() % 2
	_count = 0
	_time_left = Game.tuning.clean_time_limit + 1.0


func _tick(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		fail()
		return
	for i in 2:
		if Input.is_action_just_pressed(player.act(SIDES[i])):
			if i == _expect:
				_count += 1
				_expect = 1 - _expect
				if _count >= Game.tuning.clean_scrub_count:
					succeed()
			else:
				fail()
			return


func _draw_content() -> void:
	var dim: Color = Color(0.85, 0.83, 0.78)
	draw_arrow(Vector2(-44, -2), Vector2.LEFT, UIStyle.YELLOW if _expect == 0 else dim)
	draw_arrow(Vector2(44, -2), Vector2.RIGHT, UIStyle.YELLOW if _expect == 1 else dim)
	draw_bar(Rect2(-100, 20, 200, 12), float(_count) / float(Game.tuning.clean_scrub_count), UIStyle.GREEN)
	draw_bar(Rect2(-100, 36, 200, 7), _time_left / (Game.tuning.clean_time_limit + 1.0), accent)
