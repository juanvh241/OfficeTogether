class_name Hud
extends CanvasLayer
## HUD con el estilo de papel: carita y barra de paciencia, reloj, nota con el próximo
## evento, sello para los modificadores y tira de controles abajo.

var modifiers: Modifiers

var _root: Control
var _bar: ProgressBar
var _fill: StyleBoxFlat
var _face: HudFace
var _time_label: Label
var _event_note: PanelContainer
var _event_label: Label
var _banner: Label
var _pace_label: Label
var _progress: ColorRect
var _productivity_label: Label
var _hint_bar: Label
var _hint_note: PanelContainer
var _hint_label: Label
var _hint_index: int = 0
## Modo sabotaje: jugadores cuyos puntos se muestran (los pasa `Office`).
var players: Array[Player] = []
var _score_labels: Array[Label] = []
var _flash: ColorRect
var _ice: ColorRect
var _shown: float = 100.0
var _target: float = 100.0
var _shake: float = 0.0
var _clock: float = 0.0


func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.theme = UIStyle.theme()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Franja superior
	var strip := ColorRect.new()
	strip.color = UIStyle.TEAL_DARK
	strip.size = Vector2(1280, 64)
	_root.add_child(strip)
	var strip_line := ColorRect.new()
	strip_line.color = UIStyle.INK
	strip_line.position = Vector2(0, 61)
	strip_line.size = Vector2(1280, 5)
	_root.add_child(strip_line)

	# Paciencia: carita + rótulo + barra
	_face = HudFace.new()
	_face.position = Vector2(12, 8)
	_face.size = Vector2(48, 48)
	_root.add_child(_face)
	var title: Label = UIStyle.label(Lang.t("hud.patience"), 21, UIStyle.PAPER, true, 7)
	title.position = Vector2(72, 2)
	_root.add_child(title)
	_bar = ProgressBar.new()
	_bar.position = Vector2(72, 31)
	_bar.size = Vector2(440, 24)
	_bar.show_percentage = false
	_bar.min_value = 0.0
	_bar.max_value = 100.0
	_fill = UIStyle.box(UIStyle.GREEN, 7, 0, false)
	var back: StyleBoxFlat = UIStyle.box(UIStyle.PAPER_DARK, 10, 4, false)
	_bar.add_theme_stylebox_override("fill", _fill)
	_bar.add_theme_stylebox_override("background", back)
	_root.add_child(_bar)

	# Nota amarilla con el próximo evento
	_event_note = PanelContainer.new()
	_event_note.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(UIStyle.YELLOW, 4, 4, true, Vector2(4, 5)), 16, 3, 16, 5))
	_event_note.position = Vector2(560, 10)
	_event_note.rotation_degrees = 1.5
	_event_label = UIStyle.label("", 22, UIStyle.INK)
	_event_note.add_child(_event_label)
	_root.add_child(_event_note)

	# Reloj con el tiempo sobrevivido
	var clock_tag := PanelContainer.new()
	clock_tag.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(UIStyle.PAPER, 10, 4, true, Vector2(4, 5)), 8, 3, 16, 5))
	clock_tag.position = Vector2(1040, 8)
	clock_tag.custom_minimum_size = Vector2(226, 0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var clock := HudClock.new()
	clock.custom_minimum_size = Vector2(42, 40)
	row.add_child(clock)
	_time_label = UIStyle.label("", 30, UIStyle.INK, true)
	row.add_child(_time_label)
	clock_tag.add_child(row)
	_root.add_child(clock_tag)

	# Tira de controles abajo
	var hint_strip := ColorRect.new()
	hint_strip.color = UIStyle.PAPER
	hint_strip.position = Vector2(0, 697)
	hint_strip.size = Vector2(1280, 23)
	_root.add_child(hint_strip)
	var hint_line := ColorRect.new()
	hint_line.color = UIStyle.INK
	hint_line.position = Vector2(0, 695)
	hint_line.size = Vector2(1280, 4)
	_root.add_child(hint_line)
	_hint_bar = UIStyle.label(_controls_hint(), 16, UIStyle.INK)
	var hint: Label = _hint_bar
	Input.joy_connection_changed.connect(func(_device: int, _connected: bool) -> void: _hint_bar.text = _controls_hint())
	hint.position = Vector2(0, 695)
	hint.size = Vector2(1280, 26)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_root.add_child(hint)

	# Velo de color mientras dura un modificador
	_ice = ColorRect.new()
	_ice.color = Color(0.5, 0.85, 1.0, 0.0)
	_ice.position = Vector2(0, 66)
	_ice.size = Vector2(1280, 629)
	_ice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_ice)

	# Sello del modificador
	_banner = UIStyle.label("", 48, UIStyle.PAPER, true, 14)
	_banner.add_theme_color_override("font_shadow_color", UIStyle.INK)
	_banner.add_theme_constant_override("shadow_offset_x", 5)
	_banner.add_theme_constant_override("shadow_offset_y", 6)
	_banner.position = Vector2(0, 86)
	_banner.size = Vector2(1280, 64)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.pivot_offset = Vector2(640, 32)
	_banner.rotation_degrees = -1.5
	_banner.visible = false
	_root.add_child(_banner)

	# Modo niveles: etiqueta del nivel, barra de progreso y pistas
	if Game.level != null:
		var level_tag := PanelContainer.new()
		level_tag.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(UIStyle.GREEN, 8, 4, true, Vector2(4, 5)), 14, 2, 14, 5))
		level_tag.position = Vector2(852, 10)
		level_tag.rotation_degrees = -1.5
		level_tag.add_child(UIStyle.label(Lang.t("hud.level") % (Game.level_index + 1), 28, UIStyle.INK, true))
		_root.add_child(level_tag)
		var track := ColorRect.new()
		track.color = Color(UIStyle.INK, 0.55)
		track.position = Vector2(0, 55)
		track.size = Vector2(1280, 10)
		_root.add_child(track)
		_progress = ColorRect.new()
		_progress.color = UIStyle.GREEN
		_progress.position = Vector2(0, 55)
		_progress.size = Vector2(0, 10)
		_productivity_label = UIStyle.label("", 19, UIStyle.PAPER, false, 5)
		_productivity_label.position = Vector2(852, 40)
		_root.add_child(_productivity_label)
		_root.add_child(_progress)
		_hint_note = PanelContainer.new()
		_hint_note.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(UIStyle.YELLOW, 6, 4, true, Vector2(5, 6)), 22, 8, 22, 10))
		_hint_note.position = Vector2(20, 350)
		_hint_note.custom_minimum_size = Vector2(480, 0)
		_hint_label = UIStyle.label("", 21, UIStyle.INK)
		_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_hint_note.add_child(_hint_label)
		_hint_note.modulate.a = 0.0
		_root.add_child(_hint_note)

	# Modo sabotaje: puntos de cada jugador
	if Game.mode == Game.Mode.SABOTAGE:
		var score_row := HBoxContainer.new()
		score_row.add_theme_constant_override("separation", 10)
		score_row.position = Vector2(866, 12)
		for i in 2:
			var tag := PanelContainer.new()
			tag.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(Overlay.TEAM_COLORS[i], 8, 4, true, Vector2(4, 5)), 8, 0, 8, 3))
			tag.custom_minimum_size = Vector2(72, 0)
			var score_label: Label = UIStyle.label("0", 28, UIStyle.INK, true)
			score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tag.add_child(score_label)
			score_row.add_child(tag)
			_score_labels.append(score_label)
		_root.add_child(score_row)

	# Aviso del ritmo de empleados
	_pace_label = UIStyle.label("", 28, UIStyle.YELLOW, true, 10)
	_pace_label.position = Vector2(0, 156)
	_pace_label.size = Vector2(1280, 36)
	_pace_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pace_label.modulate.a = 0.0
	_root.add_child(_pace_label)

	_flash = ColorRect.new()
	_flash.color = Color(1, 0.1, 0.05, 0.0)
	_flash.size = Vector2(1280, 720)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_flash)

	Game.patience_changed.connect(_on_patience_changed)
	Game.employee_angered.connect(_on_angered)
	Game.pace_increased.connect(_on_pace_increased)
	_on_patience_changed(Game.patience, Game.tuning.patience_max)
	_shown = _target


func _process(delta: float) -> void:
	_clock += delta
	_shown = move_toward(_shown, _target, 120.0 * delta)
	_bar.value = _shown
	for i in _score_labels.size():
		_score_labels[i].text = str(players[i].score())
	if Game.level != null:
		# En los niveles el reloj cuenta hacia atrás lo que falta para ganar
		_time_label.text = Game.format_time(maxf(Game.goal_time_limit() - Game.survived, 0.0))
		_progress.size.x = 1280.0 * clampf(Game.productivity / 100.0, 0.0, 1.0)
		var stalled: bool = Game.neglected(Game.problem_ages(), Game.level.goal_grace) > 0
		_progress.color = UIStyle.RED if stalled else UIStyle.GREEN
		_productivity_label.text = Lang.t("hud.productivity") % int(Game.productivity)
		_update_hints()
	else:
		_time_label.text = Game.format_time(Game.survived)
	var ratio: float = _shown / 100.0
	if ratio > 0.6:
		_fill.bg_color = UIStyle.GREEN
	elif ratio > 0.3:
		_fill.bg_color = UIStyle.YELLOW
	else:
		_fill.bg_color = UIStyle.RED
	_face.level = ratio
	# La barra late cuando queda poca paciencia y tiembla al enojarse un empleado.
	_shake = maxf(_shake - delta * 18.0, 0.0)
	_bar.position.x = 72.0 + sin(_clock * 70.0) * _shake
	_face.wobble = _shake * 0.5
	if ratio <= 0.3 and Game.state == Game.State.PLAYING:
		_bar.modulate.a = 0.7 + 0.3 * sin(_clock * 9.0)
	else:
		_bar.modulate.a = 1.0
	_update_event()


## Muestra las pistas del nivel una por una (sin texto largo fijo en pantalla).
func _update_hints() -> void:
	var keys: Array[String] = Game.level.hint_keys
	if _hint_index >= keys.size():
		return
	var due: float = 3.0 + _hint_index * Game.level.hint_interval
	if Game.survived < due:
		return
	# La tarjeta va en la esquina de arriba que cada nivel indica (ahí casi no hay juego)
	_hint_note.position = Vector2(20.0 if Game.level.hint_corner == 0 else 1260.0 - _hint_note.custom_minimum_size.x, 76.0)
	_hint_label.text = Lang.t(keys[_hint_index])
	_hint_index += 1
	Sfx.play("tick")
	var tween: Tween = create_tween()
	tween.tween_property(_hint_note, "modulate:a", 1.0, 0.25)
	tween.tween_interval(7.0)
	tween.tween_property(_hint_note, "modulate:a", 0.0, 0.6)


func _update_event() -> void:
	if modifiers == null:
		return
	if not modifiers.has_events():
		_event_note.visible = false
		_banner.visible = false
		return
	if modifiers.is_active():
		_event_note.visible = false
		_banner.visible = true
		_banner.text = "%s  %d" % [Lang.t(modifiers.active_key), int(ceil(modifiers.active_left))]
		var tint: Color = modifiers.active_color()
		_banner.add_theme_color_override("font_color", tint)
		# El corte de luz ya oscurece la oficina: sin velo de color
		_ice.color = Color(tint.r, tint.g, tint.b, 0.0 if modifiers.active_key == "mod.blackout" else 0.10)
	else:
		_banner.visible = false
		_ice.color.a = 0.0
		_event_note.visible = true
		_event_label.text = Lang.t("hud.next_event") % Game.format_time(maxf(modifiers.countdown, 0.0))


func _on_patience_changed(value: float, max_value: float) -> void:
	_target = value / max_value * 100.0


func _on_pace_increased(level: int) -> void:
	var tuning: GameTuning = Game.tuning
	var bonus: float = minf(level * tuning.pace_speed_step, tuning.pace_speed_max_bonus)
	# Desde el escalón 6 el mensaje va rotando: además de la velocidad, avisa qué otra cosa se endureció
	var slot: int = 0 if level < 6 else (level - 6) % 5
	if slot == 0:
		_pace_label.text = Lang.t("hud.pace") % int(round(bonus * 100.0))
	else:
		_pace_label.text = Lang.t("hud.late%d" % slot)
	Sfx.play("alert", 1.4)
	var tween: Tween = create_tween()
	tween.tween_property(_pace_label, "modulate:a", 1.0, 0.2)
	tween.tween_interval(2.2)
	tween.tween_property(_pace_label, "modulate:a", 0.0, 0.6)


func _on_angered() -> void:
	_shake = 9.0
	_flash.color.a = 0.28
	var tween: Tween = create_tween()
	tween.tween_property(_flash, "color:a", 0.0, 0.5)


## Texto de la barra de controles de abajo: teclado o mando según lo que haya conectado.
func _controls_hint() -> String:
	var pads: Array[int] = Input.get_connected_joypads()
	var j1: String = Lang.t("hud.hint_j1_pad") if pads.has(0) else Lang.t("hud.hint_j1_kb")
	var j2: String = Lang.t("hud.hint_j2_pad") if pads.has(1) else Lang.t("hud.hint_j2_kb")
	var line: String = "%s      %s      %s" % [j1, j2, Lang.t("hud.hint_pause")]
	return Lang.t("hud.hint_trap") + "      " + line if Game.mode == Game.Mode.SABOTAGE else line
