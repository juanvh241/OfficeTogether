extends Control
## Créditos como un memo pegado sobre el escritorio.

## Equipo (solo los nombres).
const TEAM: Array[String] = ["Austin Ham", "Juan Martin Vianco", "Lautaro Perez"]

## Música con licencia Creative Commons (CC BY): título, artista, fuente y licencia.
const MUSIC: Array[Dictionary] = [
	{"title": "Clone", "artist": "1000 Handz", "source": "Free Music Archive", "license": "CC BY"},
	{"title": "Birds Of Feathers", "artist": "1000 Handz", "source": "Free Music Archive", "license": "CC BY"},
]


func _ready() -> void:
	theme = UIStyle.theme()
	UIStyle.mark_scene_start()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(DeskBackground.new())

	var memo: PanelContainer = UIStyle.paper_panel(1.0)
	memo.position = Vector2(70, 28)
	memo.custom_minimum_size = Vector2(620, 0)
	add_child(memo)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	memo.add_child(box)

	box.add_child(UIStyle.logo_label(Lang.t("credits.title"), 50, UIStyle.ORANGE))
	box.add_child(UIStyle.spacer(5))
	box.add_child(UIStyle.label("Office Together", 36, UIStyle.INK, true))
	box.add_child(UIStyle.label(Lang.t("credits.tagline"), 24, Color(UIStyle.INK, 0.8)))
	box.add_child(UIStyle.spacer(6))

	for name in TEAM:
		box.add_child(UIStyle.label(name, 30, UIStyle.INK, true))
	box.add_child(UIStyle.spacer(8))

	box.add_child(UIStyle.label(Lang.t("credits.music"), 28, UIStyle.ORANGE.darkened(0.2), true))
	for track in MUSIC:
		box.add_child(UIStyle.label("\"%s\" · %s" % [track["title"], track["artist"]], 24, UIStyle.INK, true))
		var detail: String = "%s · %s" % [Lang.t("credits.source") % track["source"], Lang.t("credits.license") % track["license"]]
		box.add_child(UIStyle.label(detail, 20, Color(UIStyle.INK, 0.8)))
		box.add_child(UIStyle.spacer(2))
	box.add_child(UIStyle.spacer(6))
	var back: Button = UIStyle.sticker(Lang.t("settings.back"), UIStyle.RED, _back, -0.8, 300.0)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(back)
	back.grab_focus.call_deferred()

	memo.modulate.a = 0.0
	var tween: Tween = memo.create_tween().set_parallel(true)
	var target: Vector2 = memo.position
	memo.position = target + Vector2(0, -50)
	tween.tween_property(memo, "position", target, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(memo, "modulate:a", 1.0, 0.2)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_back()


func _back() -> void:
	Game.goto_scene(Game.MENU_SCENE)
