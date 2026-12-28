class_name Overlay
extends CanvasLayer
## Pantallas de pausa y fin de partida como hojas de papel sobre el escritorio
## (siguen funcionando con el árbol pausado).

signal resume_requested
signal restart_requested
signal menu_requested
signal next_requested

const PLAYER_COLORS: Array[Color] = [Color(0.78, 0.89, 1.0), Color(1.0, 0.85, 0.68)]

## Color de cada jugador en la partida.
const TEAM_COLORS: Array[Color] = [Color(0.35, 0.65, 1.0), Color(1.0, 0.55, 0.3)]

var _root: Control
var _pause_open: bool = false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50


func _ready() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _pause_open and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		resume_requested.emit()


func show_pause() -> void:
	var panel: PanelContainer = _open(-1.0)
	_pause_open = true
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title: Label = UIStyle.logo_label(Lang.t("pause.title"), 66, UIStyle.ORANGE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(UIStyle.spacer(8))
	var first: Button = UIStyle.sticker(Lang.t("pause.continue"), UIStyle.GREEN, func() -> void: resume_requested.emit(), -0.8, 360.0)
	box.add_child(first)
	box.add_child(UIStyle.sticker(Lang.t("pause.restart"), UIStyle.YELLOW, func() -> void: restart_requested.emit(), 0.7, 360.0))
	box.add_child(UIStyle.sticker(Lang.t("pause.menu"), UIStyle.BLUE, func() -> void: menu_requested.emit(), -0.5, 360.0))
	first.grab_focus.call_deferred()


## stats: un Dictionary por jugador con id, repairs, cleans y mistakes.
## level_info (solo en modo niveles): {"won": bool, "stars": int, "has_next": bool}.
## En los modos de duelo (1v1 y sabotaje): {"winner": 1, 2 o 0 si hay empate, "reason": texto}.
func show_game_over(survived: float, best: float, is_record: bool, stats: Array[Dictionary], level_info: Dictionary = {}) -> void:
	var panel: PanelContainer = _open(0.0)
	_pause_open = false
	var in_duel: bool = level_info.has("winner")
	var in_level: bool = not level_info.is_empty() and not in_duel
	var won: bool = bool(level_info.get("won", false))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	# Sello con el resultado: verde si se ganó el nivel, rojo si se acabó la paciencia
	var stamp := PanelContainer.new()
	var stamp_color: Color = UIStyle.GREEN if won else UIStyle.RED
	var duel_winner: int = int(level_info.get("winner", 0))
	if in_duel:
		stamp_color = TEAM_COLORS[duel_winner - 1] if duel_winner > 0 else UIStyle.YELLOW
	stamp.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(stamp_color, 8, 5, true, Vector2(6, 7)), 26, 6, 26, 10))
	stamp.rotation_degrees = -2.5
	stamp.resized.connect(func() -> void: stamp.pivot_offset = stamp.size / 2.0)
	stamp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var time_up: bool = bool(level_info.get("time_up", false))
	var stamp_text: String = Lang.t("result.level_done") if won else (Lang.t("over.timeup") if time_up else Lang.t("over.title"))
	if in_duel:
		stamp_text = Lang.t("duel.winner") % (Lang.t("stats.player") % duel_winner) if duel_winner > 0 else Lang.t("duel.tie")
	stamp.add_child(UIStyle.label(stamp_text, 44, UIStyle.PAPER, true, 8))
	box.add_child(stamp)

	if in_level:
		var level_line: String = Lang.t("level.n") % (Game.level_index + 1) + " · " + Lang.t(Game.level.name_key)
		var level_label: Label = UIStyle.label(level_line, 32, UIStyle.INK, true)
		level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(level_label)
		if won:
			var stars := StarRow.new(0, 24.0)
			stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			box.add_child(stars)
			stars.animate_to(int(level_info.get("stars", 1)))
		else:
			var lost_text: String = Lang.t("over.productivity") % int(level_info.get("productivity", 0)) if time_up else Lang.t("over.survived") % Game.format_time(survived)
			var lost_label: Label = UIStyle.label(lost_text, 30, Color(UIStyle.INK, 0.8))
			lost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(lost_label)
	elif in_duel:
		for line in [String(level_info.get("reason", "")), Lang.t("duel.time") % Game.format_time(survived)]:
			var duel_label: Label = UIStyle.label(line, 32, UIStyle.INK, line == level_info.get("reason", ""))
			duel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(duel_label)
	else:
		var survived_label: Label = UIStyle.label(Lang.t("over.survived") % Game.format_time(survived), 44, UIStyle.INK, true)
		survived_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(survived_label)
		var record_text: String = Lang.t("over.record_new") if is_record else Lang.t("over.record") % Game.format_time(best)
		var record_label: Label = UIStyle.label(record_text, 30, UIStyle.ORANGE.darkened(0.15) if is_record else Color(UIStyle.INK, 0.75), is_record)
		record_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(record_label)

	var header: Label = UIStyle.label(Lang.t("stats.header"), 26, Color(UIStyle.INK, 0.8))
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(header)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 28)
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in stats.size():
		columns.add_child(_stats_card(stats[i], i))
	box.add_child(columns)

	for entry in [["award.repairs", "repairs"], ["award.cleans", "cleans"], ["award.mistakes", "mistakes"]]:
		var line: String = _award_line(entry[0], entry[1], stats)
		if line != "":
			var award: Label = UIStyle.label(line, 24, UIStyle.INK)
			award.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(award)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 18)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	var list: Array[Button] = []
	var has_next: bool = bool(level_info.get("has_next", false))
	var width: float = 230.0 if (won and has_next) else 300.0
	if won and has_next:
		list.append(UIStyle.sticker(Lang.t("result.next"), UIStyle.GREEN, func() -> void: next_requested.emit(), -0.8, width))
		list.append(UIStyle.sticker(Lang.t("over.retry"), UIStyle.YELLOW, func() -> void: restart_requested.emit(), 0.6, width))
	else:
		list.append(UIStyle.sticker(Lang.t("over.retry"), UIStyle.GREEN, func() -> void: restart_requested.emit(), -0.8, width))
	var menu_text: String = Lang.t("levels.back") if in_level else Lang.t("pause.menu")
	list.append(UIStyle.sticker(menu_text, UIStyle.BLUE, func() -> void: menu_requested.emit(), 0.8, width))
	for b in list:
		buttons.add_child(b)
	box.add_child(UIStyle.spacer(4))
	box.add_child(buttons)
	_lock_buttons(list, 1.2)


## Evita que un jugador que sigue golpeando Enter salte la pantalla de resultados sin verla.
func _lock_buttons(buttons: Array[Button], seconds: float) -> void:
	for b in buttons:
		b.disabled = true
	await get_tree().create_timer(seconds, true, false, true).timeout
	for b in buttons:
		if is_instance_valid(b):
			b.disabled = false
	if is_instance_valid(buttons[0]):
		buttons[0].grab_focus()


func close() -> void:
	_pause_open = false
	visible = false
	if _root != null:
		_root.queue_free()
		_root = null


func _stats_card(s: Dictionary, index: int) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIStyle.with_margins(UIStyle.box(PLAYER_COLORS[index % 2], 8, 5, true, Vector2(5, 6)), 22, 10, 22, 12))
	card.custom_minimum_size = Vector2(250, 0)
	card.rotation_degrees = -1.2 if index == 0 else 1.2
	card.resized.connect(func() -> void: card.pivot_offset = card.size / 2.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	card.add_child(col)
	var pid: int = int(s["id"])
	col.add_child(UIStyle.label(Lang.t("stats.player") % pid, 32, UIStyle.INK, true))
	col.add_child(UIStyle.label("%s: %d" % [Lang.t("stats.repairs"), int(s["repairs"])], 28))
	col.add_child(UIStyle.label("%s: %d" % [Lang.t("stats.cleans"), int(s["cleans"])], 28))
	col.add_child(UIStyle.label("%s: %d" % [Lang.t("stats.mistakes"), int(s["mistakes"])], 28))
	return card


func _award_line(key: String, field: String, stats: Array[Dictionary]) -> String:
	if stats.size() < 2:
		return ""
	var a: int = int(stats[0][field])
	var b: int = int(stats[1][field])
	if a == 0 and b == 0:
		return ""
	if a == b:
		return Lang.t(key) % Lang.t("award.tie")
	var winner: int = int(stats[0]["id"]) if a > b else int(stats[1]["id"])
	return Lang.t(key) % (Lang.t("stats.player") % winner)


## Fondo oscurecido y hoja de papel centrada que aparece con un pequeño rebote.
func _open(tilt: float) -> PanelContainer:
	if _root != null:
		_root.queue_free()
	_root = Control.new()
	_root.theme = UIStyle.theme()
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(UIStyle.INK, 0.74)
	_root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	_root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel: PanelContainer = UIStyle.paper_panel(tilt)
	center.add_child(panel)
	UIStyle.mark_scene_start()
	visible = true
	_root.modulate.a = 0.0
	panel.scale = Vector2(0.86, 0.86)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_root, "modulate:a", 1.0, 0.25)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return panel
