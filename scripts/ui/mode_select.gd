extends Control
## Elección de modo: infinito, niveles, 1v1 o sabotaje. Mismo estilo de menú, todo a la izquierda.

const LEFT: float = 84.0
const CARD_SIZE: Vector2 = Vector2(640, 112)


func _ready() -> void:
	theme = UIStyle.theme()
	UIStyle.mark_scene_start()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(DeskBackground.new())

	var title: Label = UIStyle.logo_label(Lang.t("mode.title"), 52, UIStyle.ORANGE)
	title.position = Vector2(LEFT - 6, 14)
	add_child(title)

	var best_text: String = ""
	if Game.best_time > 0.0:
		best_text = Lang.t("over.record") % Game.format_time(Game.best_time)
	var entries: Array[Button] = [
		_card("infinite", best_text, UIStyle.GREEN, _on_infinite, -0.5),
		_card("levels", "", UIStyle.BLUE, _on_levels, 0.4),
		_card("versus", "", UIStyle.YELLOW, _on_versus, -0.4),
		_card("sabotage", "", UIStyle.PINK, _on_sabotage, 0.5),
		UIStyle.sticker(Lang.t("settings.back"), UIStyle.RED, _back, -0.6, 300.0),
	]
	for i in entries.size():
		var b: Button = entries[i]
		add_child(b)
		var target := Vector2(LEFT, 104 + i * (CARD_SIZE.y + 16.0))
		b.position = target + Vector2(-740, 0)
		var tween: Tween = b.create_tween()
		tween.tween_property(b, "position", target, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.06 * i)
	entries[0].grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()


## Tarjeta con el ícono del modo, título, descripción y un dato chico en la esquina.
func _card(kind: String, extra: String, color: Color, callback: Callable, tilt: float) -> Button:
	var card: Button = UIStyle.sticker("", color, callback, tilt, CARD_SIZE.x)
	card.custom_minimum_size = CARD_SIZE
	card.size = CARD_SIZE
	var icon := ModeIcon.new(kind)
	icon.position = Vector2(14, (CARD_SIZE.y - ModeIcon.SIDE) / 2.0)
	card.add_child(icon)
	var heading: Label = UIStyle.label(Lang.t("mode." + kind), 36, UIStyle.INK, true)
	heading.position = Vector2(122, 4)
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(heading)
	var text: Label = UIStyle.label(Lang.t("mode.%s_desc" % kind), 21, UIStyle.INK)
	text.add_theme_constant_override("line_spacing", -4)
	# El ajuste de línea va antes que el tamaño: si no, la etiqueta se queda con el ancho del texto entero
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.position = Vector2(122, 48)
	text.size = Vector2(CARD_SIZE.x - 140, 56)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(text)
	if extra != "":
		var tag: Label = UIStyle.label(extra, 22, Color(UIStyle.INK, 0.8))
		tag.position = Vector2(CARD_SIZE.x - 220, 14)
		tag.size = Vector2(200, 30)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tag)
	return card


func _on_infinite() -> void:
	Game.play_infinite()
	Game.goto_scene(Game.GAME_SCENE)


func _on_levels() -> void:
	Game.goto_scene(Game.LEVELS_SCENE)


func _on_versus() -> void:
	Game.play_versus()
	Game.goto_scene(Game.run_scene())


func _on_sabotage() -> void:
	Game.play_sabotage()
	Game.goto_scene(Game.run_scene())


func _back() -> void:
	Game.goto_scene(Game.MENU_SCENE)
