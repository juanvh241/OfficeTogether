extends Node
## Estado global: partida, paciencia compartida, ajustes, cambio de escenas.

signal patience_changed(value: float, max_value: float)
signal employee_angered
## Cada minuto (según tuning) los empleados se apuran un escalón más.
signal pace_increased(level: int)
signal run_finished(survived: float, best: float, is_record: bool)
## Modo niveles: se aguantó el tiempo del nivel (índice, estrellas, segundos).
signal level_won(index: int, stars: int, survived: float)

## Modo 1v1: un empleado de la oficina `side` (0 = J1, 1 = J2) se enojó.
signal side_angered(side: int)
## Modo 1v1: terminó el duelo (ganador 1 o 2; 0 = empate).
signal duel_finished(winner: int, survived: float)

enum State { MENU, PLAYING, OVER }
enum Mode { INFINITE, LEVELS, VERSUS, SABOTAGE }

const SETTINGS_PATH: String = "user://settings.cfg"
const TUNING_PATH: String = "res://resources/tuning.tres"
const MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"
const SETTINGS_SCENE: String = "res://scenes/ui/settings.tscn"
const CREDITS_SCENE: String = "res://scenes/ui/credits.tscn"
const GAME_SCENE: String = "res://scenes/game.tscn"
const VERSUS_SCENE: String = "res://scenes/versus.tscn"
const VERSUS_TUNING_PATH: String = "res://resources/tuning_versus.tres"
const MODE_SCENE: String = "res://scenes/ui/mode_select.tscn"
const LEVELS_SCENE: String = "res://scenes/ui/level_select.tscn"
const LEVEL_PATTERN: String = "res://resources/levels/level_%02d.tres"

## Balance base (infinito). `tuning` es el activo: en un nivel es una copia con sus cambios.
var base_tuning: GameTuning
var tuning: GameTuning
## Modo de la partida actual.
var mode: Mode = Mode.INFINITE
## Modo 1v1: paciencia de cada oficina (0 = J1, 1 = J2) y quién ganó.
var side_patience: Array[float] = [100.0, 100.0]
var winner: int = 0
## Nivel en juego (null = sin nivel).
var level: LevelData = null
var level_index: int = -1
var won: bool = false
## Estrellas por nivel (índice -> 0..3). Se guardan en los ajustes.
var level_stars: Dictionary = {}
var state: State = State.MENU
var patience: float = 100.0
var survived: float = 0.0
## Modo niveles: medidor de productividad (0..100). Al llenarlo se gana el nivel.
var productivity: float = 0.0
## Modo niveles: se perdió porque se acabó el tiempo máximo (no la paciencia).
var time_up: bool = false
var best_time: float = 0.0
var volume: float = 0.8
var fullscreen: bool = false
## Modificador activo: suelo resbaladizo (lo lee el jugador al moverse).
var slippery: bool = false
## Modificador activo: movimiento invertido (solo el movimiento; los minijuegos no cambian).
var reversed: bool = false
## Modificador activo: sobrecarga de oficina (más averías y suciedad).
var overload: bool = false
## Modificador activo: corte de luz (solo se ve alrededor de cada jugador).
var blackout: bool = false
## Las pruebas automáticas lo apagan para no pisar el récord ni los ajustes reales.
var persist_enabled: bool = true

var _since_anger: float = 0.0
var _side_since: Array[float] = [0.0, 0.0]
var _pace_seen: int = 0
var _levels: Array[LevelData] = []


func _ready() -> void:
	if ResourceLoader.exists(TUNING_PATH):
		base_tuning = load(TUNING_PATH) as GameTuning
	if base_tuning == null:
		base_tuning = GameTuning.new()
	tuning = base_tuning
	_load_levels()
	_setup_inputs()
	load_settings()
	patience = tuning.patience_max


func _process(delta: float) -> void:
	if state != State.PLAYING:
		return
	survived += delta
	if mode == Mode.VERSUS:
		_process_versus(delta)
		return
	_since_anger += delta
	var ages: Array[float] = problem_ages()
	_update_patience(delta, ages)
	if state != State.PLAYING:
		return
	if level != null:
		_update_goal(delta, ages)
		if state != State.PLAYING:
			return
	_update_pace()


func _update_pace() -> void:
	var step: int = pace_level()
	if step > _pace_seen:
		_pace_seen = step
		if tuning.pace_speed_step > 0.0:
			pace_increased.emit(step)


## Modo 1v1: cada oficina tiene su propia paciencia, con las mismas reglas que la compartida.
func _process_versus(delta: float) -> void:
	for side in 2:
		_side_since[side] += delta
		side_patience[side] = _patience_after(side_patience[side], _side_since[side], problem_ages(side), delta)
	_check_duel()
	if state == State.PLAYING:
		_update_pace()


## Cuánto lleva sin atenderse cada problema de la oficina (máquinas rotas y manchas), en segundos.
## `side` (solo 1v1) limita la cuenta a una de las dos oficinas; -1 = todas.
func problem_ages(side: int = -1) -> Array[float]:
	var ages: Array[float] = []
	for n in get_tree().get_nodes_in_group("machines"):
		var m: Machine = n as Machine
		if m != null and m.state == Machine.State.BROKEN and _in_side(m, side):
			ages.append(m.broken_age)
	for n in get_tree().get_nodes_in_group("mess"):
		var ms: Mess = n as Mess
		if ms != null and not ms.is_queued_for_deletion() and _in_side(ms, side):
			ages.append(ms.age)
	return ages


func _in_side(it: Interactable, side: int) -> bool:
	return side < 0 or (it.office != null and it.office.side() == side)


## Cuántos problemas llevan al menos `seconds` sin atenderse.
func neglected(ages: Array[float], seconds: float) -> int:
	var count: int = 0
	for a in ages:
		if a >= seconds:
			count += 1
	return count


## Paciencia: el descuido la desgasta y, mientras haya problemas, casi no se recupera.
func _update_patience(delta: float, ages: Array[float]) -> void:
	var before: float = patience
	patience = _patience_after(patience, _since_anger, ages, delta)
	if patience != before:
		patience_changed.emit(patience, tuning.patience_max)
	if patience <= 0.0:
		_end_run()


## Paciencia que queda después de `delta` segundos (desgaste por descuido y recuperación).
func _patience_after(value: float, since_anger: float, ages: Array[float], delta: float) -> float:
	var drain: float = minf(neglected(ages, tuning.neglect_delay) * tuning.neglect_drain_per_second, tuning.neglect_drain_cap)
	if drain > 0.0:
		value = maxf(value - drain * delta, 0.0)
		if value <= 0.0:
			return 0.0
	if since_anger >= tuning.regen_delay and value < tuning.patience_max:
		var regen_scale: float = 1.0 if ages.is_empty() else tuning.regen_with_problems_scale
		value = minf(value + tuning.regen_per_second * regen_scale * delta, tuning.patience_max)
	return value


## Meta de los niveles: la productividad sube mientras la oficina funciona y frena (o retrocede) si hay
## problemas sin atender. Se gana llenándola y se pierde si se acaba el tiempo máximo.
func _update_goal(delta: float, ages: Array[float]) -> void:
	var gain: float = 100.0 / level.duration
	var rate: float = gain * (1.0 - 0.6 * neglected(ages, level.goal_grace))
	rate = maxf(rate, -0.5 * gain)
	productivity = clampf(productivity + rate * delta, 0.0, 100.0)
	if productivity >= 100.0:
		_win_run()
	elif survived >= goal_time_limit():
		time_up = true
		_end_run()


## Tiempo máximo del nivel actual (segundos).
func goal_time_limit() -> float:
	return level.duration * level.time_limit_factor if level != null else 0.0


# --- Modos y niveles ------------------------------------------------------------

func _load_levels() -> void:
	_levels.clear()
	var number: int = 1
	while ResourceLoader.exists(LEVEL_PATTERN % number):
		var data: LevelData = load(LEVEL_PATTERN % number) as LevelData
		if data == null:
			break
		_levels.append(data)
		number += 1


func level_count() -> int:
	return _levels.size()


func get_level(index: int) -> LevelData:
	return _levels[index]


func stars_of(index: int) -> int:
	return int(level_stars.get(index, 0))


## Lineal: el primero siempre está abierto; los demás se abren al ganar el anterior.
func is_level_unlocked(index: int) -> bool:
	return index == 0 or stars_of(index - 1) > 0


## Modo infinito: balance base, sin final.
func play_infinite() -> void:
	mode = Mode.INFINITE
	level = null
	level_index = -1
	tuning = base_tuning


## Modo sabotaje: el infinito de siempre, pero compitiendo por puntos y con trampas al rival.
func play_sabotage() -> void:
	play_infinite()
	mode = Mode.SABOTAGE


## Modo 1v1: pantalla dividida, una oficina por jugador, con su propio balance.
func play_versus() -> void:
	play_infinite()
	mode = Mode.VERSUS
	if ResourceLoader.exists(VERSUS_TUNING_PATH):
		tuning = load(VERSUS_TUNING_PATH) as GameTuning


## Escena de juego del modo elegido (para empezar y para reiniciar).
func run_scene() -> String:
	return VERSUS_SCENE if mode == Mode.VERSUS else GAME_SCENE


## Modo niveles: copia del balance base con los cambios del nivel.
func play_level(index: int) -> void:
	mode = Mode.LEVELS
	level = _levels[index]
	level_index = index
	tuning = base_tuning.duplicate() as GameTuning
	level.apply_to(tuning)


## Escena a la que se vuelve desde la pausa o los resultados.
func back_scene() -> String:
	return LEVELS_SCENE if level != null else MENU_SCENE


func _win_run() -> void:
	state = State.OVER
	won = true
	clear_modifiers()
	var percent: float = patience / tuning.patience_max * 100.0
	var stars: int = level.stars_for(percent)
	if stars > stars_of(level_index):
		level_stars[level_index] = stars
	save_settings()
	Sfx.play("win")
	get_tree().paused = true
	level_won.emit(level_index, stars, survived)


## Escalón de ritmo actual: sube 1 cada `pace_step_seconds` (por defecto cada minuto).
func pace_level() -> int:
	return int(survived / tuning.pace_step_seconds)


## Velocidad de los empleados con el bonus por tiempo (con tope).
func employee_speed_now() -> float:
	var bonus: float = minf(pace_level() * tuning.pace_speed_step, tuning.pace_speed_max_bonus)
	return tuning.employee_speed * (1.0 + bonus)


## Multiplicador de las esperas en el puesto: se acortan con cada escalón.
func work_wait_scale() -> float:
	return maxf(1.0 - pace_level() * tuning.pace_wait_step, tuning.pace_wait_min_scale)


## ¿Está activo el ritmo creciente? (modo infinito; los niveles lo apagan con `pace_enabled = false`).
func ramp_active() -> bool:
	return tuning.pace_speed_step > 0.0


## Multiplicador del intervalo entre manchas de una máquina rota: baja con cada escalón de ritmo (con piso).
func mess_interval_scale() -> float:
	if not ramp_active():
		return 1.0
	return maxf(1.0 - pace_level() * tuning.late_mess_step, tuning.late_mess_min_scale)


## Cuánta paciencia cuesta un enojo ahora: sube con cada escalón de ritmo (con tope).
func anger_penalty_now() -> float:
	if not ramp_active():
		return tuning.anger_penalty
	return tuning.anger_penalty * minf(1.0 + pace_level() * tuning.late_anger_step, tuning.late_anger_max_scale)


## Segundos de recuperación entre eventos: se acortan con el ritmo (con piso).
func modifier_interval_now() -> float:
	if not ramp_active():
		return tuning.modifier_interval
	return maxf(tuning.modifier_interval - pace_level() * tuning.late_modifier_step, minf(tuning.late_modifier_min_interval, tuning.modifier_interval))


func clear_modifiers() -> void:
	slippery = false
	reversed = false
	overload = false
	blackout = false


func start_run() -> void:
	side_patience = [tuning.patience_max, tuning.patience_max]
	_side_since = [0.0, 0.0]
	winner = 0
	productivity = 0.0
	time_up = false
	patience = tuning.patience_max
	survived = 0.0
	_since_anger = 0.0
	_pace_seen = 0
	won = false
	clear_modifiers()
	state = State.PLAYING
	get_tree().paused = false
	patience_changed.emit(patience, tuning.patience_max)


## Un empleado llegó a una máquina rota/sucia y se enojó.
## En el 1v1 `side` dice en qué oficina fue y baja solo la paciencia de ese jugador.
func register_anger(side: int = 0) -> void:
	if state != State.PLAYING:
		return
	if mode == Mode.VERSUS:
		side_patience[side] = maxf(side_patience[side] - anger_penalty_now(), 0.0)
		_side_since[side] = 0.0
		side_angered.emit(side)
		_check_duel()
		return
	patience = maxf(patience - anger_penalty_now(), 0.0)
	_since_anger = 0.0
	employee_angered.emit()
	patience_changed.emit(patience, tuning.patience_max)
	if patience <= 0.0:
		_end_run()


## Modo 1v1: pierde el primero que se queda sin paciencia.
func _check_duel() -> void:
	var out1: bool = side_patience[0] <= 0.0
	var out2: bool = side_patience[1] <= 0.0
	if not out1 and not out2:
		return
	winner = 0 if out1 and out2 else (2 if out1 else 1)
	state = State.OVER
	clear_modifiers()
	Sfx.play("win")
	get_tree().paused = true
	duel_finished.emit(winner, survived)


func _end_run() -> void:
	state = State.OVER
	clear_modifiers()
	var is_record: bool = mode == Mode.INFINITE and survived > best_time
	if is_record:
		best_time = survived
	save_settings()
	Sfx.play("over")
	get_tree().paused = true
	run_finished.emit(survived, best_time, is_record)


func goto_scene(path: String) -> void:
	get_tree().paused = false
	state = State.MENU
	Sfx.play_music("gameplay" if path in [GAME_SCENE, VERSUS_SCENE] else "menu")
	get_tree().change_scene_to_file(path)


func format_time(seconds: float) -> String:
	var total: int = int(seconds)
	return "%02d:%02d" % [total / 60, total % 60]


# --- Ajustes -----------------------------------------------------------------

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var loaded: bool = cfg.load(SETTINGS_PATH) == OK
	if loaded:
		volume = float(cfg.get_value("audio", "volume", 0.8))
		fullscreen = bool(cfg.get_value("video", "fullscreen", false))
		best_time = float(cfg.get_value("score", "best_time", 0.0))
		for i in _levels.size():
			level_stars[i] = int(cfg.get_value("levels", "stars_%d" % i, 0))
	# Primer arranque: idioma del sistema (ES, EN o PT-BR); si no, español.
	if loaded and cfg.has_section_key("general", "language"):
		Lang.set_language(str(cfg.get_value("general", "language", "es")))
	else:
		Lang.set_language(Lang.detect_language())
	apply_settings()


func save_settings() -> void:
	if not persist_enabled:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", volume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("score", "best_time", best_time)
	for i in level_stars:
		cfg.set_value("levels", "stars_%d" % int(i), int(level_stars[i]))
	cfg.set_value("general", "language", Lang.language)
	cfg.save(SETTINGS_PATH)


func apply_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


# --- Inputs (teclado) --------------------------------------------------------

func _setup_inputs() -> void:
	_bind_player("p1", KEY_A, KEY_D, KEY_W, KEY_S, KEY_E, KEY_Q)
	_bind_player("p2", KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_ENTER, KEY_BACKSPACE)
	_bind("pause", KEY_ESCAPE)
	_bind("pause", KEY_P)
	# Mandos: el mando 0 maneja al jugador 1 y el mando 1 al jugador 2 (cruceta o stick izquierdo, A interactúa, B cancela)
	_bind_pad("p1", 0)
	_bind_pad("p2", 1)
	var start := InputEventJoypadButton.new()
	start.button_index = JOY_BUTTON_START
	InputMap.action_add_event("pause", start)
	# Menús con mando (cualquier mando): A acepta y B vuelve
	for pair in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var menu_ev := InputEventJoypadButton.new()
		menu_ev.button_index = pair[1]
		if not InputMap.action_has_event(pair[0], menu_ev):
			InputMap.action_add_event(pair[0], menu_ev)


func _bind_player(prefix: String, left: Key, right: Key, up: Key, down: Key, interact: Key, cancel: Key) -> void:
	_bind(prefix + "_left", left)
	_bind(prefix + "_right", right)
	_bind(prefix + "_up", up)
	_bind(prefix + "_down", down)
	_bind(prefix + "_interact", interact)
	_bind(prefix + "_cancel", cancel)


func _bind(action: String, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2)
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action, ev)


## Controles de mando de un jugador: cruceta o stick izquierdo para moverse, A interactúa y B cancela.
func _bind_pad(prefix: String, device: int) -> void:
	_bind_pad_button(prefix + "_left", JOY_BUTTON_DPAD_LEFT, device)
	_bind_pad_button(prefix + "_right", JOY_BUTTON_DPAD_RIGHT, device)
	_bind_pad_button(prefix + "_up", JOY_BUTTON_DPAD_UP, device)
	_bind_pad_button(prefix + "_down", JOY_BUTTON_DPAD_DOWN, device)
	_bind_pad_button(prefix + "_interact", JOY_BUTTON_A, device)
	_bind_pad_button(prefix + "_cancel", JOY_BUTTON_B, device)
	_bind_pad_axis(prefix + "_left", JOY_AXIS_LEFT_X, -1.0, device)
	_bind_pad_axis(prefix + "_right", JOY_AXIS_LEFT_X, 1.0, device)
	_bind_pad_axis(prefix + "_up", JOY_AXIS_LEFT_Y, -1.0, device)
	_bind_pad_axis(prefix + "_down", JOY_AXIS_LEFT_Y, 1.0, device)


func _bind_pad_button(action: String, button: JoyButton, device: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.device = device
	InputMap.action_add_event(action, ev)


func _bind_pad_axis(action: String, axis: JoyAxis, direction: float, device: int) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = direction
	ev.device = device
	InputMap.action_add_event(action, ev)
