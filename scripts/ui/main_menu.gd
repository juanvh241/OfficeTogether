extends Control
## Menú principal: título y opciones a la izquierda, escritorio de oficina a la derecha
## (la hoja grande es el lugar de la ilustración definitiva).

const LEFT: float = 84.0

var _logo: Array[Label] = []
var _time: float = 0.0


func _ready() -> void:
	theme = UIStyle.theme()
	UIStyle.mark_scene_start()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var desk_bg := DeskBackground.new()
	desk_bg.with_sheet = false
	add_child(desk_bg)
	add_child(MenuArt.new())
	_build_logo()
	_build_note()
	var play: Button = _build_buttons()
	_build_footer()
	play.grab_focus.call_deferred()


func _process(delta: float) -> void:
	# El logotipo se balancea apenas, como un cartel colgado
	_time += delta
	for i in _logo.size():
		var base: float = -4.0 if i == 0 else 2.0
		_logo[i].rotation_degrees = base + sin(_time * 1.3 + i * 1.7) * 0.9


func _build_logo() -> void:
	var better: Label = UIStyle.logo_label("OFFICE", 108, UIStyle.ORANGE)
	better.position = Vector2(LEFT - 8, 20)
	var together: Label = UIStyle.logo_label("TOGETHER", 82, UIStyle.PAPER)
	together.position = Vector2(LEFT + 22, 128)
	for l in [better, together]:
		add_child(l)
		l.resized.connect(func() -> void: l.pivot_offset = l.size / 2.0)
		_logo.append(l)
		# Entrada con rebote
		var target: Vector2 = l.position
		l.position = target + Vector2(-60, -120)
		l.modulate.a = 0.0
		var tween: Tween = l.create_tween().set_parallel(true)
		tween.tween_property(l, "position", target, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.05 * _logo.size())
		tween.tween_property(l, "modulate:a", 1.0, 0.2).set_delay(0.05 * _logo.size())


func _build_note() -> void:
	var note: PanelContainer = UIStyle.post_it(Lang.t("menu.subtitle"), UIStyle.YELLOW, -2.0, 26, 470.0)
	note.position = Vector2(LEFT + 4, 236)
	add_child(note)


func _build_buttons() -> Button:
	var specs: Array[Dictionary] = [
		{"text": Lang.t("menu.play"), "color": UIStyle.GREEN, "cb": _on_play, "tilt": -1.2},
		{"text": Lang.t("menu.settings"), "color": UIStyle.YELLOW, "cb": _on_settings, "tilt": 0.8},
		{"text": Lang.t("menu.credits"), "color": UIStyle.BLUE, "cb": _on_credits, "tilt": -0.6},
		{"text": Lang.t("menu.exit"), "color": UIStyle.RED, "cb": _on_exit, "tilt": 1.1},
	]
	var first: Button = null
	for i in specs.size():
		var s: Dictionary = specs[i]
		var b: Button = UIStyle.sticker(s["text"], s["color"], s["cb"], s["tilt"])
		var target: Vector2 = Vector2(LEFT, 352 + i * 72)
		b.position = target + Vector2(-520, 0)
		add_child(b)
		var tween: Tween = b.create_tween()
		tween.tween_property(b, "position", target, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.25 + i * 0.09)
		if first == null:
			first = b
	return first


func _build_footer() -> void:
	if Game.best_time > 0.0:
		var tag: PanelContainer = UIStyle.paper_panel(3.0, UIStyle.PAPER)
		tag.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(UIStyle.PAPER, 6, 5, true, Vector2(6, 7)), 18, 8, 18, 10))
		tag.add_child(UIStyle.label(Lang.t("menu.best") % Game.format_time(Game.best_time), 26, UIStyle.INK))
		tag.position = Vector2(LEFT + 6, 648)
		add_child(tag)


func _on_play() -> void:
	Game.goto_scene(Game.MODE_SCENE)


func _on_settings() -> void:
	Game.goto_scene(Game.SETTINGS_SCENE)


func _on_credits() -> void:
	Game.goto_scene(Game.CREDITS_SCENE)


func _on_exit() -> void:
	get_tree().quit()
