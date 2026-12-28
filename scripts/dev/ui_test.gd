extends Node
## Prueba de menús y flujo:
##   godot --headless --fixed-fps 60 res://scenes/dev/ui_test.tscn

var booted: bool = false
var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func event(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)
	var r := InputEventAction.new()
	r.action = action
	r.pressed = false
	Input.parse_input_event(r)
	await frames(2)


func _ready() -> void:
	if booted:
		_run.call_deferred()
		return
	# Este nodo es la escena de arranque: crea una copia que sobrevive al cambio de escena.
	var tester: Node = get_script().new()
	tester.booted = true
	get_tree().root.add_child.call_deferred(tester)
	get_tree().change_scene_to_file.call_deferred("res://scenes/ui/main_menu.tscn")


func find_button(text: String) -> Button:
	for n in get_tree().current_scene.find_children("*", "Button", true, false):
		if (n as Button).text == text:
			return n as Button
	return null


func has_text(text: String) -> bool:
	for n in get_tree().current_scene.find_children("*", "Label", true, false):
		if (n as Label).text == text:
			return true
	return false


func _run() -> void:
	var game: Node = get_node("/root/Game")
	game.persist_enabled = false
	Lang.set_language("es")
	await frames(10)

	# Sonidos sintetizados: existen y se pueden reproducir
	var sfx_ok: bool = Sfx._streams.size() == 12
	for id in Sfx._streams:
		var wav: AudioStreamWAV = Sfx._streams[id] as AudioStreamWAV
		if wav == null or wav.data.size() < 400:
			sfx_ok = false
		Sfx.play(id)
	check(sfx_ok, "los 12 efectos de sonido están generados y suenan sin errores")

	# Menú principal
	check(has_text("OFFICE") and has_text("TOGETHER"), "menú principal visible")
	for label in ["Jugar", "Ajustes", "Créditos", "Salir"]:
		check(find_button(label) != null, "botón '%s'" % label)
	var focused: Control = get_viewport().gui_get_focus_owner()
	check(focused is Button and (focused as Button).text == "Jugar", "el foco inicial está en Jugar")

	# Créditos y volver con Esc
	find_button("Créditos").pressed.emit()
	await frames(10)
	check(has_text("CRÉDITOS"), "pantalla de créditos")
	await event("ui_cancel")
	await frames(10)
	check(has_text("OFFICE") and has_text("TOGETHER"), "Esc en créditos vuelve al menú")

	# Ajustes: cambio de idioma
	find_button("Ajustes").pressed.emit()
	await frames(10)
	check(has_text("AJUSTES"), "pantalla de ajustes")
	var pickers: Array[Node] = get_tree().current_scene.find_children("*", "OptionButton", true, false)
	check(pickers.size() == 1, "hay un selector de idioma")
	var picker: OptionButton = pickers[0] as OptionButton
	check(picker.item_count == 3, "3 idiomas disponibles")
	picker.select(1)
	picker.item_selected.emit(1)
	await frames(10)
	check(has_text("SETTINGS"), "ajustes pasa a inglés")
	picker = get_tree().current_scene.find_children("*", "OptionButton", true, false)[0] as OptionButton
	picker.select(2)
	picker.item_selected.emit(2)
	await frames(10)
	check(has_text("CONFIGURAÇÕES"), "ajustes pasa a portugués")
	picker = get_tree().current_scene.find_children("*", "OptionButton", true, false)[0] as OptionButton
	picker.select(0)
	picker.item_selected.emit(0)
	await frames(10)
	check(has_text("AJUSTES"), "ajustes vuelve a español")
	await event("ui_cancel")
	await frames(10)
	check(has_text("OFFICE") and has_text("TOGETHER"), "Esc en ajustes vuelve al menú")

	# Jugar -> elección de modo -> modo infinito
	find_button("Jugar").pressed.emit()
	await frames(15)
	check(has_text("ELEGÍ UN MODO"), "Jugar abre la elección de modo")
	for card_name in ["Modo infinito", "Modo niveles", "1 contra 1", "Sabotaje"]:
		var card: Button = find_card(card_name)
		check(card != null and card.find_children("*", "ModeIcon", true, false).size() == 1, "está el modo '%s' con su ícono" % card_name)
	await event("ui_cancel")
	await frames(10)
	check(has_text("OFFICE") and has_text("TOGETHER"), "Esc en la elección de modo vuelve al menú")
	find_button("Jugar").pressed.emit()
	await frames(15)
	find_card("Modo infinito").pressed.emit()
	await frames(20)
	var office: Office = get_tree().current_scene as Office
	check(office != null and game.level == null, "el modo infinito abre la partida sin nivel")
	check(game.state == 1, "la partida arranca en estado jugando")

	# Pausa y reanudar con la tecla
	await event("pause")
	check(get_tree().paused, "Esc pausa el juego")
	check(find_button("Continuar") != null, "el menú de pausa muestra Continuar")
	var t0: float = game.survived
	await frames(30)
	check(is_equal_approx(game.survived, t0), "el tiempo no avanza en pausa")
	await event("pause")
	check(not get_tree().paused, "Esc otra vez reanuda")
	await frames(30)
	check(game.survived > t0, "el tiempo vuelve a avanzar")

	# Pausa -> Reiniciar
	await event("pause")
	find_button("Reiniciar").pressed.emit()
	await frames(20)
	check(get_tree().current_scene is Office and game.survived < 1.0, "Reiniciar empieza de cero")

	# Fin de partida: resultados, botones bloqueados un instante, reintentar
	office = get_tree().current_scene as Office
	office.players[0].repairs = 3
	office.players[1].mistakes = 2
	game.patience = 1.0
	game.register_anger()
	await frames(10)
	check(game.state == 2, "la partida termina sin paciencia")
	var retry: Button = find_button("Reintentar")
	check(retry != null and retry.disabled, "Reintentar arranca bloqueado (anti-salto)")
	check(has_text("RESULTADOS INDIVIDUALES"), "se muestran los resultados individuales")
	await frames(90)
	retry = find_button("Reintentar")
	check(retry != null and not retry.disabled, "Reintentar se habilita después de un momento")
	retry.pressed.emit()
	await frames(20)
	check(get_tree().current_scene is Office and game.state == 1 and game.survived < 1.0, "Reintentar arranca una partida nueva")
	check(not game.slippery, "el modificador no se arrastra entre partidas")

	# Volver al menú desde la pausa
	await event("pause")
	find_button("Menú principal").pressed.emit()
	await frames(20)
	check(has_text("OFFICE") and has_text("TOGETHER") and not get_tree().paused, "Menú principal desde la pausa")

	# 1v1 y sabotaje desde el menú
	find_button("Jugar").pressed.emit()
	await frames(15)
	find_card("1 contra 1").pressed.emit()
	await frames(20)
	check(get_tree().current_scene is Versus and game.state == 1, "1 contra 1 abre la pantalla dividida")
	await event("pause")
	check(get_tree().paused and find_button("Reiniciar") != null, "el 1 contra 1 se puede pausar")
	find_button("Reiniciar").pressed.emit()
	await frames(20)
	check(get_tree().current_scene is Versus and game.survived < 1.0, "Reiniciar en el 1 contra 1 vuelve al 1 contra 1")
	await event("pause")
	find_button("Menú principal").pressed.emit()
	await frames(20)
	find_button("Jugar").pressed.emit()
	await frames(15)
	find_card("Sabotaje").pressed.emit()
	await frames(20)
	check(get_tree().current_scene is Office and game.mode == Game.Mode.SABOTAGE, "Sabotaje abre la oficina compartida")
	await event("pause")
	find_button("Menú principal").pressed.emit()
	await frames(20)

	# Modo niveles desde el menú: selección, bloqueo lineal y arranque del nivel 1
	game.level_stars.clear()
	find_button("Jugar").pressed.emit()
	await frames(15)
	find_card("Modo niveles").pressed.emit()
	await frames(15)
	check(has_text("NIVELES"), "el modo niveles abre la selección de niveles")
	var cards: Array[Button] = level_cards()
	check(cards.size() == 3, "hay 3 niveles (%d)" % cards.size())
	check(not cards[0].disabled and cards[1].disabled and cards[2].disabled, "solo el nivel 1 está abierto al principio")
	cards[0].pressed.emit()
	await frames(25)
	check(get_tree().current_scene is Office and game.level != null and game.level_index == 0, "el nivel 1 arranca con su ficha")
	check(get_tree().current_scene.find_children("*", "Hud", true, false).size() == 1, "el nivel tiene HUD")
	await event("pause")
	find_button("Menú principal").pressed.emit()
	await frames(20)
	check(has_text("NIVELES"), "desde un nivel, el menú vuelve a la selección de niveles")
	game.level_stars[0] = 2
	get_tree().reload_current_scene()
	await frames(20)
	cards = level_cards()
	check(not cards[1].disabled and cards[2].disabled, "ganar el nivel 1 abre el 2 (desbloqueo lineal)")
	await event("ui_cancel")
	await frames(10)
	check(has_text("ELEGÍ UN MODO"), "Esc en niveles vuelve a la elección de modo")
	game.play_infinite()
	game.level_stars.clear()

	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)


func find_card(title: String) -> Button:
	for n in get_tree().current_scene.find_children("*", "Label", true, false):
		if (n as Label).text == title and n.get_parent() is Button:
			return n.get_parent() as Button
	return null


func level_cards() -> Array[Button]:
	var out: Array[Button] = []
	for n in get_tree().current_scene.find_children("*", "Button", true, false):
		if n.has_meta("level_index"):
			out.append(n as Button)
	out.sort_custom(func(a: Button, b: Button) -> bool: return int(a.get_meta("level_index")) < int(b.get_meta("level_index")))
	return out
