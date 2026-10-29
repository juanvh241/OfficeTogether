class_name RepairMinigame
extends Minigame
## Skill check: pulsar interactuar cuando el indicador está en la zona verde.

const BAR: Rect2 = Rect2(-100, -6, 200, 14)

var _step: int = 0
var _marker: float = 0.0
var _dir: float = 1.0
var _zone_start: float = 0.3


func _init() -> void:
	title = Lang.t("mg.repair_hit")
	accent = UIStyle.ORANGE


func _restart() -> void:
	_step = 0
	_marker = 0.0
	_dir = 1.0
	_new_zone()


func _new_zone() -> void:
	var width: float = Game.tuning.repair_zone_width
	_zone_start = randf_range(0.15, 1.0 - width - 0.05)
	_marker = 0.0
	_dir = 1.0


func _tick(delta: float) -> void:
	_marker += _dir * Game.tuning.repair_marker_speed * delta
	if _marker >= 1.0:
		_marker = 1.0
		_dir = -1.0
	elif _marker <= 0.0:
		_marker = 0.0
		_dir = 1.0
	if Input.is_action_just_pressed(player.act("interact")):
		var width: float = Game.tuning.repair_zone_width
		if _marker >= _zone_start and _marker <= _zone_start + width:
			_step += 1
			if _step >= Game.tuning.repair_steps:
				succeed()
			else:
				_new_zone()
		else:
			fail()


func _draw_content() -> void:
	var width: float = Game.tuning.repair_zone_width
	draw_rect(BAR, UIStyle.PAPER_DARK)
	draw_rect(Rect2(BAR.position.x + _zone_start * BAR.size.x, BAR.position.y, width * BAR.size.x, BAR.size.y), UIStyle.GREEN)
	draw_rect(BAR, UIStyle.INK, false, 3.0)
	var mx: float = BAR.position.x + _marker * BAR.size.x
	draw_rect(Rect2(mx - 5.0, BAR.position.y - 7.0, 10.0, BAR.size.y + 14.0), UIStyle.INK)
	draw_rect(Rect2(mx - 2.5, BAR.position.y - 4.0, 5.0, BAR.size.y + 8.0), Color.WHITE)
	for i in Game.tuning.repair_steps:
		var c: Color = UIStyle.GREEN if i < _step else UIStyle.PAPER_DARK
		GameDraw.ink_circle(self, Vector2((i - (Game.tuning.repair_steps - 1) / 2.0) * 26.0, 29.0), 8.0, c, 3.0, false)
