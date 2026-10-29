extends Control
## Selección de niveles: tarjetas con número, nombre, duración y estrellas.
## Desbloqueo lineal: se abre el siguiente al ganar el anterior.

const LEFT: float = 84.0
const CARD_SIZE: Vector2 = Vector2(270, 270)
const GAP: float = 24.0
const COLS: int = 3
const COLORS: Array[Color] = [UIStyle.GREEN, UIStyle.YELLOW, UIStyle.ORANGE, UIStyle.PINK, UIStyle.BLUE]


func _ready() -> void:
	theme = UIStyle.theme()
	UIStyle.mark_scene_start()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(DeskBackground.new())

	var title: Label = UIStyle.logo_label(Lang.t("levels.title"), 58, UIStyle.ORANGE)
	title.position = Vector2(LEFT - 6, 34)
	add_child(title)

	var focus_target: Button = null
	var first_open: int = -1
	for i in Game.level_count():
		var card: Button = _level_card(i)
		var col: int = i % COLS
		var row: int = i / COLS
		var target := Vector2(LEFT + col * (CARD_SIZE.x + GAP), 150 + row * (CARD_SIZE.y + GAP))
		card.position = target + Vector2(0, 60)
		card.modulate.a = 0.0
		add_child(card)
		var tween: Tween = card.create_tween().set_parallel(true)
		tween.tween_property(card, "position", target, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08 * i)
		tween.tween_property(card, "modulate:a", 1.0, 0.2).set_delay(0.08 * i)
		if Game.is_level_unlocked(i) and Game.stars_of(i) == 0 and first_open < 0:
			first_open = i
			focus_target = card
		elif focus_target == null and Game.is_level_unlocked(i):
			focus_target = card

	var back: Button = UIStyle.sticker(Lang.t("settings.back"), UIStyle.RED, _back, -0.6, 300.0)
	back.position = Vector2(LEFT, 580)
	add_child(back)
	if focus_target == null:
		focus_target = back
	focus_target.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()


func _level_card(index: int) -> Button:
	var unlocked: bool = Game.is_level_unlocked(index)
	var data: LevelData = Game.get_level(index)
	var card: Button = UIStyle.sticker("", COLORS[index % COLORS.size()], _on_level.bind(index), (-1.0 if index % 2 == 0 else 1.0), CARD_SIZE.x)
	card.custom_minimum_size = CARD_SIZE
	card.size = CARD_SIZE
	card.disabled = not unlocked
	card.set_meta("level_index", index)

	var number: Label = UIStyle.logo_label(str(index + 1), 78, UIStyle.PAPER)
	number.position = Vector2(20, 2)
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(number)

	var name_label: Label = UIStyle.label(Lang.t(data.name_key), 30, UIStyle.INK, true)
	name_label.position = Vector2(20, 118)
	name_label.size = Vector2(240, 70)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(name_label)

	if unlocked:
		var stars := StarRow.new(Game.stars_of(index), 17.0)
		stars.position = Vector2(14, 214)
		card.add_child(stars)
	else:
		var locked: Label = UIStyle.label(Lang.t("levels.locked"), 28, Color(UIStyle.INK, 0.75), true)
		locked.position = Vector2(20, 200)
		locked.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(locked)
	return card


func _on_level(index: int) -> void:
	Game.play_level(index)
	Game.goto_scene(Game.GAME_SCENE)


func _back() -> void:
	Game.goto_scene(Game.MODE_SCENE)
