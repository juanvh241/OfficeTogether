extends Control
## Ajustes como un formulario de oficina, con los controles en un post-it aparte.

var _content: Control
var _language_picker: OptionButton


func _ready() -> void:
	theme = UIStyle.theme()
	UIStyle.mark_scene_start()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(DeskBackground.new())
	_build()


func _build() -> void:
	if _content != null:
		_content.queue_free()
	_content = Control.new()
	add_child(_content)
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var form: PanelContainer = UIStyle.paper_panel(-1.2)
	form.position = Vector2(70, 58)
	form.custom_minimum_size = Vector2(620, 0)
	_content.add_child(form)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	form.add_child(box)

	box.add_child(UIStyle.logo_label(Lang.t("settings.title"), 56, UIStyle.ORANGE))
	box.add_child(UIStyle.spacer(6))

	var volume_row := HBoxContainer.new()
	volume_row.add_theme_constant_override("separation", 18)
	var volume_label: Label = UIStyle.label(Lang.t("settings.volume"), 32)
	volume_label.custom_minimum_size = Vector2(190, 0)
	volume_row.add_child(volume_label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = Game.volume
	slider.custom_minimum_size = Vector2(340, 40)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(_on_volume)
	volume_row.add_child(slider)
	box.add_child(volume_row)

	var language_row := HBoxContainer.new()
	language_row.add_theme_constant_override("separation", 18)
	var language_label: Label = UIStyle.label(Lang.t("settings.language"), 32)
	language_label.custom_minimum_size = Vector2(190, 0)
	language_row.add_child(language_label)
	_language_picker = OptionButton.new()
	_language_picker.custom_minimum_size = Vector2(340, 52)
	for code in Lang.LANGS:
		_language_picker.add_item(Lang.NAMES[code])
	_language_picker.selected = Lang.LANGS.find(Lang.language)
	_language_picker.item_selected.connect(_on_language)
	language_row.add_child(_language_picker)
	box.add_child(language_row)

	var fs := CheckBox.new()
	fs.text = Lang.t("settings.fullscreen")
	fs.button_pressed = Game.fullscreen
	fs.toggled.connect(_on_fullscreen)
	box.add_child(fs)

	box.add_child(UIStyle.spacer(8))
	var back: Button = UIStyle.sticker(Lang.t("settings.back"), UIStyle.RED, _back, 0.8, 300.0)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(back)

	# Controles en un post-it aparte
	var lines: Array[String] = [
		Lang.t("settings.controls"),
		"",
		Lang.t("settings.p1"),
		"",
		Lang.t("settings.p2"),
		"",
		Lang.t("settings.pause"),
		Lang.t("settings.menus"),
	]
	var note: PanelContainer = UIStyle.post_it("\n".join(lines), UIStyle.YELLOW, 2.4, 25, 420.0)
	note.position = Vector2(770, 120)
	_content.add_child(note)

	# Entrada: el formulario cae en su lugar
	form.modulate.a = 0.0
	var tween: Tween = form.create_tween().set_parallel(true)
	var target: Vector2 = form.position
	form.position = target + Vector2(0, -50)
	tween.tween_property(form, "position", target, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(form, "modulate:a", 1.0, 0.2)
	slider.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()


func _on_volume(value: float) -> void:
	Game.volume = value
	Game.apply_settings()


func _on_language(index: int) -> void:
	Lang.set_language(Lang.LANGS[index])
	Game.save_settings()
	Sfx.play("click")
	_build()
	_focus_language.call_deferred()


func _focus_language() -> void:
	if is_instance_valid(_language_picker):
		_language_picker.grab_focus()


func _on_fullscreen(on: bool) -> void:
	Game.fullscreen = on
	Game.apply_settings()


func _back() -> void:
	Game.save_settings()
	Game.goto_scene(Game.MENU_SCENE)
