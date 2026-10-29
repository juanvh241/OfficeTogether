extends Node
## Prueba del soporte de mandos: cruceta o stick izquierdo mueven, A interactúa, B cancela, Start pausa.
## El mando 0 es el jugador 1 y el mando 1 el jugador 2; el teclado sigue funcionando igual.
##   godot --headless --fixed-fps 60 res://scenes/dev/pad_test.tscn

var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func button(index: JoyButton, device: int, pressed: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.device = device
	ev.button_index = index
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func axis(which: JoyAxis, value: float, device: int) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.device = device
	ev.axis = which
	ev.axis_value = value
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _run() -> void:
	var game: Node = get_node("/root/Game")
	game.persist_enabled = false
	game.play_infinite()
	var office: Office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await get_tree().process_frame
	await get_tree().process_frame
	var p1: Player = office.players[0]
	var p2: Player = office.players[1]

	# --- Cruceta ---------------------------------------------------------------------
	for pair in [[JOY_BUTTON_DPAD_LEFT, "p1_left"], [JOY_BUTTON_DPAD_RIGHT, "p1_right"], [JOY_BUTTON_DPAD_UP, "p1_up"], [JOY_BUTTON_DPAD_DOWN, "p1_down"]]:
		button(pair[0], 0, true)
		check(Input.is_action_pressed(pair[1]), "la cruceta del mando 0 mueve al jugador 1 (%s)" % pair[1])
		check(not Input.is_action_pressed(pair[1].replace("p1", "p2")), "y no mueve al jugador 2 (%s)" % pair[1].replace("p1", "p2"))
		button(pair[0], 0, false)
	# --- Stick izquierdo ------------------------------------------------------------------
	axis(JOY_AXIS_LEFT_X, 1.0, 0)
	axis(JOY_AXIS_LEFT_Y, -1.0, 0)
	var dir: Vector2 = Input.get_vector("p1_left", "p1_right", "p1_up", "p1_down")
	check(dir.x > 0.5 and dir.y < -0.5, "el stick izquierdo del mando 0 mueve al jugador 1 en diagonal (%s)" % str(dir))
	axis(JOY_AXIS_LEFT_X, 0.0, 0)
	axis(JOY_AXIS_LEFT_Y, 0.0, 0)
	axis(JOY_AXIS_LEFT_X, -0.9, 1)
	check(Input.get_vector("p2_left", "p2_right", "p2_up", "p2_down").x < -0.5, "el stick del mando 1 mueve al jugador 2")
	check(Input.get_vector("p1_left", "p1_right", "p1_up", "p1_down").length() < 0.1, "y no mueve al jugador 1")
	axis(JOY_AXIS_LEFT_X, 0.1, 1)
	check(Input.get_vector("p2_left", "p2_right", "p2_up", "p2_down").length() < 0.1, "un stick casi quieto no mueve (zona muerta)")
	axis(JOY_AXIS_LEFT_X, 0.0, 1)
	# --- A interactúa, B cancela ------------------------------------------------------------
	button(JOY_BUTTON_A, 0, true)
	check(Input.is_action_pressed("p1_interact") and not Input.is_action_pressed("p2_interact"), "A del mando 0 interactúa con el jugador 1")
	button(JOY_BUTTON_A, 0, false)
	button(JOY_BUTTON_A, 1, true)
	check(Input.is_action_pressed("p2_interact") and not Input.is_action_pressed("p1_interact"), "A del mando 1 interactúa con el jugador 2")
	button(JOY_BUTTON_A, 1, false)
	button(JOY_BUTTON_B, 0, true)
	check(Input.is_action_pressed("p1_cancel"), "B cancela")
	button(JOY_BUTTON_B, 0, false)
	# --- Start = pausa ------------------------------------------------------------------------
	var start := InputEventJoypadButton.new()
	start.button_index = JOY_BUTTON_START
	start.pressed = true
	check(start.is_action("pause"), "Start del mando es la tecla de pausa")
	# --- El teclado sigue igual ---------------------------------------------------------------------
	key(KEY_D, true)
	check(Input.is_action_pressed("p1_right"), "el teclado sigue moviendo al jugador 1 (D)")
	key(KEY_D, false)
	key(KEY_ENTER, true)
	check(Input.is_action_pressed("p2_interact"), "y el Enter sigue interactuando con el jugador 2")
	key(KEY_ENTER, false)
	# --- Un jugador de verdad se mueve con el mando ------------------------------------------------------------
	var before: Vector2 = p1.global_position
	axis(JOY_AXIS_LEFT_X, 1.0, 0)
	for i in 30:
		await get_tree().process_frame
	axis(JOY_AXIS_LEFT_X, 0.0, 0)
	check(p1.global_position.x > before.x + 20.0, "el jugador 1 camina hacia la derecha con el stick (%.0f px)" % (p1.global_position.x - before.x))
	check(p1.uses_pad and p1.key_label("interact") == "A" and p1.key_label("cancel") == "B", "con mando, los carteles dicen A y B")
	key(KEY_E, true)
	key(KEY_E, false)
	await get_tree().process_frame
	check(not p1.uses_pad and p1.key_label("interact") == "E", "al volver al teclado, los carteles dicen la tecla")
	check(not p2.uses_pad and p2.key_label("cancel") == "Retroceso", "el jugador 2 sin mando sigue mostrando sus teclas")
	# --- Los menús también se manejan con el mando (cruceta/stick, A acepta, B vuelve) ---------------
	var a_ev := InputEventJoypadButton.new()
	a_ev.button_index = JOY_BUTTON_A
	var b_ev := InputEventJoypadButton.new()
	b_ev.button_index = JOY_BUTTON_B
	var dpad_ev := InputEventJoypadButton.new()
	dpad_ev.button_index = JOY_BUTTON_DPAD_DOWN
	var stick_ev := InputEventJoypadMotion.new()
	stick_ev.axis = JOY_AXIS_LEFT_Y
	stick_ev.axis_value = 1.0
	check(a_ev.is_action("ui_accept") and b_ev.is_action("ui_cancel"), "en los menús A acepta y B vuelve")
	check(dpad_ev.is_action("ui_down") and stick_ev.is_action("ui_down"), "en los menús la cruceta y el stick mueven el foco")
	# --- La barra de controles de abajo entra en la pantalla en los 3 idiomas, aun con dos mandos ---------
	var widest: float = 0.0
	for lang_code in ["es", "en", "pt"]:
		Lang.set_language(lang_code)
		var line: String = "%s      %s      %s" % [Lang.t("hud.hint_j1_pad"), Lang.t("hud.hint_j2_pad"), Lang.t("hud.hint_pause")]
		widest = maxf(widest, GameDraw.text_width(line, 16))
	Lang.set_language("es")
	check(widest < 1260.0, "la barra de controles con dos mandos entra en 1280 px (%.0f px)" % widest)
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
