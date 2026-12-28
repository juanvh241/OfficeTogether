class_name Versus
extends Node
## Modo 1v1 a pantalla dividida: cada jugador atiende su propia oficina y pierde el primero que se
## queda sin paciencia. Cada `Office` vive en su `SubViewport` (mundo físico y cámara propios); acá están
## lo compartido: eventos, reloj, HUD, pausa y resultados.

## Dónde se dibuja cada mitad (deja 6 px en el medio para la línea divisoria).
const VIEW_ORIGINS: Array[Vector2] = [Vector2(0, 66), Vector2(643, 66)]

var offices: Array[Office] = []
var modifiers: Modifiers

var _views: Array[SubViewport] = []
var _overlay: Overlay


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 1
	add_child(layer)
	var back := ColorRect.new()
	back.color = UIStyle.INK
	back.size = Office.SCREEN
	layer.add_child(back)
	for i in 2:
		var view := SubViewport.new()
		view.disable_3d = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		view.size_2d_override = Vector2i(Office.SPLIT_VIEW)
		view.size_2d_override_stretch = true
		add_child(view)
		_views.append(view)
		var office := Office.new()
		office.solo_id = i + 1
		view.add_child(office)
		offices.append(office)
		var screen := TextureRect.new()
		screen.texture = view.get_texture()
		screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		screen.position = VIEW_ORIGINS[i]
		screen.size = Office.SPLIT_VIEW
		layer.add_child(screen)
	_fit_views()
	get_window().size_changed.connect(_fit_views)

	modifiers = Modifiers.new()
	add_child(modifiers)
	var hud := VersusHud.new()
	hud.modifiers = modifiers
	hud.offices = offices
	add_child(hud)

	_overlay = Overlay.new()
	add_child(_overlay)
	_overlay.resume_requested.connect(_resume)
	_overlay.restart_requested.connect(func() -> void: Game.goto_scene(Game.run_scene()))
	_overlay.menu_requested.connect(func() -> void: Game.goto_scene(Game.back_scene()))
	Game.duel_finished.connect(_on_duel_finished)
	Game.start_run()


## Las vistas se dibujan a la resolución real de la ventana para que no se vean borrosas al agrandarla.
func _fit_views() -> void:
	var factor: float = maxf(get_window().get_final_transform().get_scale().x, 0.1)
	for view in _views:
		view.size = Vector2i((Office.SPLIT_VIEW * factor).round())


## Los jugadores están dentro de los SubViewport y no reciben eventos: se los pasa esta escena.
func _input(event: InputEvent) -> void:
	for office in offices:
		office.players[0].note_input(event)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and Game.state == Game.State.PLAYING:
		get_viewport().set_input_as_handled()
		get_tree().paused = true
		_overlay.show_pause()


func _resume() -> void:
	_overlay.close()
	get_tree().paused = false


func _on_duel_finished(winner: int, survived: float) -> void:
	var stats: Array[Dictionary] = []
	for office in offices:
		stats.append_array(office.collect_stats())
	var reason: String = Lang.t("duel.both_out")
	if winner > 0:
		reason = Lang.t("duel.out") % (Lang.t("stats.player") % (3 - winner))
	_overlay.show_game_over(survived, 0.0, false, stats, {"winner": winner, "reason": reason})
