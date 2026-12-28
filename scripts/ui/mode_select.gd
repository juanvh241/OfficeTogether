extends Control
## Elección de modo: infinito o por niveles. Mismo estilo de menú, todo a la izquierda.

const LEFT: float = 84.0


func _ready() -> void:
	theme = UIStyle.theme()
	UIStyle.mark_scene_start()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(DeskBackground.new())

	var title: Label = UIStyle.logo_label(Lang.t("mode.title"), 58, UIStyle.ORANGE)
	title.position = Vector2(LEFT - 6, 34)
	add_child(title)

	var best_text: String = ""
	if Game.best_time > 0.0:
		best_text = Lang.t("over.record") % Game.format_time(Game.best_time)
	var infinite: Button = _card("infinite", Lang.t("mode.infinite"), Lang.t("mode.infinite_desc"), best_text, UIStyle.GREEN, _on_infinite, -0.8)
	infinite.position = Vector2(LEFT, 136)
	add_child(infinite)

	var levels: Button = _card("levels", Lang.t("mode.levels"), Lang.t("mode.levels_desc"), "", UIStyle.BLUE, _on_levels, 0.7)
	levels.position = Vector2(LEFT, 364)
	add_child(levels)

	var back: Button = UIStyle.sticker(Lang.t("settings.back"), UIStyle.RED, _back, -0.6, 300.0)
	back.position = Vector2(LEFT, 596)
	add_child(back)
	for b in [infinite, levels, back]:
		var target: Vector2 = b.position
		b.position = target + Vector2(-540, 0)
		var tween: Tween = b.create_tween()
		tween.tween_property(b, "position", target, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08 * [infinite, levels, back].find(b))
	infinite.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()


## Tarjeta grande con el ícono del modo, título, descripción y un dato chico en la esquina.
func _card(kind: String, title: String, desc: String, extra: String, color: Color, callback: Callable, tilt: float) -> Button:
	var card: Button = UIStyle.sticker("", color, callback, tilt, 600.0)
	card.custom_minimum_size = Vector2(600, 200)
	card.size = Vector2(600, 200)
	var icon := ModeIcon.new(kind)
	icon.position = Vector2(24, 54)
	card.add_child(icon)
	var heading: Label = UIStyle.label(title, 44, UIStyle.INK, true)
	heading.position = Vector2(140, 14)
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(heading)
	var text: Label = UIStyle.label(desc, 26, UIStyle.INK)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.position = Vector2(140, 70)
	text.size = Vector2(440, 50)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(text)
	if extra != "":
		var tag: Label = UIStyle.label(extra, 24, Color(UIStyle.INK, 0.8))
		tag.position = Vector2(140, 156)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tag)
	return card


func _on_infinite() -> void:
	Game.play_infinite()
	Game.goto_scene(Game.GAME_SCENE)


func _on_levels() -> void:
	Game.goto_scene(Game.LEVELS_SCENE)


func _back() -> void:
	Game.goto_scene(Game.MENU_SCENE)
