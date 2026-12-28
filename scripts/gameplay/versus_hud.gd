class_name VersusHud
extends CanvasLayer
## HUD del 1v1: una barra de paciencia por jugador, reloj compartido en el medio y avisos de eventos.

var modifiers: Modifiers
var offices: Array[Office] = []

var _bars: Array[ProgressBar] = []
var _fills: Array[StyleBoxFlat] = []
var _faces: Array[HudFace] = []
var _flashes: Array[ColorRect] = []
var _hints: Array[Label] = []
var _time_label: Label
var _event_note: PanelContainer
var _event_label: Label
var _banner: Label
var _pace_label: Label


func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.theme = UIStyle.theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect(root, Rect2(0, 0, 1280, 64), UIStyle.TEAL_DARK)
	_rect(root, Rect2(0, 61, 1280, 5), UIStyle.INK)
	_rect(root, Rect2(637, 61, 6, 640), UIStyle.INK)
	_rect(root, Rect2(0, 697, 1280, 23), UIStyle.PAPER)
	_rect(root, Rect2(0, 695, 1280, 4), UIStyle.INK)
	for i in 2:
		_build_side(root, i)

	# Reloj compartido en el centro
	var clock := PanelContainer.new()
	clock.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(UIStyle.PAPER, 10, 4, true, Vector2(4, 5)), 10, 4, 10, 6))
	clock.position = Vector2(565, 6)
	clock.custom_minimum_size = Vector2(150, 0)
	_time_label = UIStyle.label("", 32, UIStyle.INK, true)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock.add_child(_time_label)
	root.add_child(clock)

	_event_note = PanelContainer.new()
	_event_note.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(UIStyle.YELLOW, 4, 3, true, Vector2(3, 4)), 10, 0, 10, 2))
	_event_note.custom_minimum_size = Vector2(200, 0)
	_event_note.position = Vector2(540, 64)
	_event_label = UIStyle.label("", 18, UIStyle.INK)
	_event_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_note.add_child(_event_label)
	root.add_child(_event_note)

	_banner = _wide_label(root, 90, 44, UIStyle.PAPER)
	_pace_label = _wide_label(root, 152, 26, UIStyle.YELLOW)
	_pace_label.modulate.a = 0.0
	Game.side_angered.connect(_on_angered)
	Game.pace_increased.connect(_on_pace_increased)
	Input.joy_connection_changed.connect(func(_device: int, _connected: bool) -> void: _update_hints())
	_update_hints()


func _build_side(root: Control, i: int) -> void:
	var x: float = 0.0 if i == 0 else 740.0
	var face := HudFace.new()
	face.position = Vector2(x + 12, 8)
	face.size = Vector2(48, 48)
	root.add_child(face)
	_faces.append(face)
	var title: Label = UIStyle.label("%s · %s" % [Lang.t("stats.player") % (i + 1), Lang.t("hud.patience")], 20, Overlay.TEAM_COLORS[i].lightened(0.25), true, 7)
	title.position = Vector2(x + 72, 2)
	root.add_child(title)
	var bar := ProgressBar.new()
	bar.position = Vector2(x + 72, 31)
	bar.size = Vector2(440, 24)
	bar.show_percentage = false
	bar.max_value = 100.0
	var fill: StyleBoxFlat = UIStyle.box(UIStyle.GREEN, 7, 0, false)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", UIStyle.box(UIStyle.PAPER_DARK, 10, 4, false))
	bar.value = 100.0
	root.add_child(bar)
	_bars.append(bar)
	_fills.append(fill)
	var hint: Label = UIStyle.label("", 16, UIStyle.INK)
	hint.position = Vector2(i * 640.0, 695)
	hint.size = Vector2(640, 26)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(hint)
	_hints.append(hint)
	# Marco del color del jugador: deja claro qué mitad es de quién
	var frame := Panel.new()
	var border := StyleBoxFlat.new()
	border.draw_center = false
	border.border_color = Overlay.TEAM_COLORS[i]
	border.set_border_width_all(6)
	frame.add_theme_stylebox_override("panel", border)
	frame.position = Versus.VIEW_ORIGINS[i]
	frame.size = Office.SPLIT_VIEW
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)
	_flashes.append(_rect(root, Rect2(Versus.VIEW_ORIGINS[i], Office.SPLIT_VIEW), Color(1, 0.1, 0.05, 0.0)))


func _rect(root: Control, rect: Rect2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.position = rect.position
	r.size = rect.size
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(r)
	return r


func _wide_label(root: Control, y: float, size: int, color: Color) -> Label:
	var l: Label = UIStyle.label("", size, color, true, 12)
	l.position = Vector2(0, y)
	l.size = Vector2(1280, size + 16)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(l)
	return l


func _update_hints() -> void:
	var pads: Array[int] = Input.get_connected_joypads()
	for i in 2:
		_hints[i].text = Lang.t("hud.hint_j%d_%s" % [i + 1, "pad" if pads.has(i) else "kb"])


func _process(delta: float) -> void:
	_time_label.text = Game.format_time(Game.survived)
	for i in 2:
		var target: float = Game.side_patience[i] / Game.tuning.patience_max * 100.0
		_bars[i].value = move_toward(_bars[i].value, target, 120.0 * delta)
		var ratio: float = _bars[i].value / 100.0
		_fills[i].bg_color = UIStyle.GREEN if ratio > 0.6 else (UIStyle.YELLOW if ratio > 0.3 else UIStyle.RED)
		_faces[i].level = ratio
	_event_note.visible = not modifiers.is_active()
	_banner.visible = modifiers.is_active()
	if modifiers.is_active():
		_banner.text = "%s  %d" % [Lang.t(modifiers.active_key), int(ceil(modifiers.active_left))]
		_banner.add_theme_color_override("font_color", modifiers.active_color())
	else:
		_event_label.text = Lang.t("hud.next_event") % Game.format_time(maxf(modifiers.countdown, 0.0))


func _on_angered(side: int) -> void:
	_flashes[side].color.a = 0.28
	create_tween().tween_property(_flashes[side], "color:a", 0.0, 0.5)


func _on_pace_increased(level: int) -> void:
	var bonus: float = minf(level * Game.tuning.pace_speed_step, Game.tuning.pace_speed_max_bonus)
	_pace_label.text = Lang.t("hud.pace") % int(round(bonus * 100.0))
	Sfx.play("alert", 1.4)
	var tween: Tween = create_tween()
	tween.tween_property(_pace_label, "modulate:a", 1.0, 0.2)
	tween.tween_interval(2.2)
	tween.tween_property(_pace_label, "modulate:a", 0.0, 0.6)
