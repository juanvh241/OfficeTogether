class_name RepairHoldMinigame
extends Minigame
## Reparar (variante 2), estilo pesca de Stardew: mantener apretada la tecla de interactuar
## empuja el punto hacia la derecha; al soltarla, cae hacia el principio.
## La franja verde SE MUEVE sin parar: apenas llega a un destino sale hacia otro lejano,
## y ARRANCA LEJOS del punto (nunca regala progreso al empezar).
## La barra de progreso sube mientras el punto está en la franja y baja afuera.
## Tocar los bordes NO hace perder (el punto rebota un poco o se queda ahí): solo se
## pierde si la barra de progreso se vacía, y se repara cuando se llena.

const BAR: Rect2 = Rect2(-100, -6, 200, 14)
const MAX_SPEED: float = 1.1
## Por debajo de esta velocidad un choque con el borde no rebota: el punto se queda quieto.
const MIN_BOUNCE_SPEED: float = 0.2
## Margen que la franja deja hasta los extremos de la barra.
const ZONE_MARGIN: float = 0.02
## Cuánto como mínimo tiene que recorrer la franja hacia un nuevo destino (así no se queda dando vueltitas).
const ZONE_MIN_TRAVEL: float = 0.28
## El punto siempre arranca acá abajo; la franja arranca a esta distancia como mínimo (en barras).
const START_POS: float = 0.5
const ZONE_START_GAP: float = 0.22

var _pos: float = START_POS
var _vel: float = 0.0
## 0 = vacía (se pierde), 1 = llena (se repara).
var _progress: float = 0.3
## Centro actual de la franja verde (0..1) y hacia dónde va.
var _zone_center: float = 0.8
var _zone_target: float = 0.2


func _init() -> void:
	title = Lang.t("mg.repair_hold")
	accent = UIStyle.ORANGE


func _restart() -> void:
	_pos = START_POS
	_vel = 0.0
	_progress = Game.tuning.repair_hold_start
	# La franja aparece lejos del punto (a un lado u otro) y arranca yendo hacia el lado opuesto.
	# Todo se limita al rango válido para que, con cualquier ancho, la franja quede dentro de la barra.
	var half: float = Game.tuning.repair_hold_zone_width / 2.0
	var low: float = half + ZONE_MARGIN
	var high: float = 1.0 - half - ZONE_MARGIN
	var near_edge: float = clampf(START_POS - ZONE_START_GAP - half, low, high)
	var far_edge: float = clampf(START_POS + ZONE_START_GAP + half, low, high)
	if randi() % 2 == 0:
		_zone_center = randf_range(low, near_edge)
		_zone_target = randf_range(far_edge, high)
	else:
		_zone_center = randf_range(far_edge, high)
		_zone_target = randf_range(low, near_edge)


## Límites actuales de la franja verde (de 0 a 1 sobre la barra).
func zone_range() -> Vector2:
	var half: float = Game.tuning.repair_hold_zone_width / 2.0
	return Vector2(_zone_center - half, _zone_center + half)


func _tick(delta: float) -> void:
	var tuning: GameTuning = Game.tuning
	_move_zone(delta, tuning)
	var accel: float = -tuning.repair_hold_gravity
	if Input.is_action_pressed(player.act("interact")):
		accel += tuning.repair_hold_lift
	accel -= tuning.repair_hold_damping * _vel
	_vel = clampf(_vel + accel * delta, -MAX_SPEED, MAX_SPEED)
	_pos += _vel * delta
	# Bordes: rebote suave, nunca derrota
	if _pos <= 0.0:
		_pos = 0.0
		_vel = -_vel * tuning.repair_hold_bounce if _vel < -MIN_BOUNCE_SPEED else 0.0
	elif _pos >= 1.0:
		_pos = 1.0
		_vel = -_vel * tuning.repair_hold_bounce if _vel > MIN_BOUNCE_SPEED else 0.0
	# Progreso: sube en el verde, baja afuera
	var zone: Vector2 = zone_range()
	if _pos >= zone.x and _pos <= zone.y:
		_progress += delta / tuning.repair_hold_time
	else:
		_progress -= delta * tuning.repair_hold_drain
	if _progress >= 1.0:
		_progress = 1.0
		succeed()
	elif _progress <= 0.0:
		_progress = 0.0
		fail()


## La franja se desliza sin parar: al llegar a su destino elige otro lejano y sigue.
func _move_zone(delta: float, tuning: GameTuning) -> void:
	if tuning.repair_hold_zone_speed <= 0.0:
		return
	if absf(_zone_center - _zone_target) <= 0.002:
		_pick_zone_target(tuning)
	_zone_center = move_toward(_zone_center, _zone_target, tuning.repair_hold_zone_speed * delta)


func _pick_zone_target(tuning: GameTuning) -> void:
	var half: float = tuning.repair_hold_zone_width / 2.0
	var low: float = half + ZONE_MARGIN
	var high: float = 1.0 - half - ZONE_MARGIN
	for attempt in 8:
		var candidate: float = randf_range(low, high)
		if absf(candidate - _zone_center) >= ZONE_MIN_TRAVEL:
			_zone_target = candidate
			return
	# Si no hubo suerte, va al extremo opuesto
	_zone_target = low if _zone_center > (low + high) / 2.0 else high


func _draw_content() -> void:
	var zone: Vector2 = zone_range()
	draw_rect(BAR, UIStyle.PAPER_DARK)
	draw_rect(Rect2(BAR.position.x + zone.x * BAR.size.x, BAR.position.y, (zone.y - zone.x) * BAR.size.x, BAR.size.y), UIStyle.GREEN)
	draw_rect(BAR, UIStyle.INK, false, 3.0)
	GameDraw.ink_circle(self, Vector2(BAR.position.x + _pos * BAR.size.x, BAR.position.y + BAR.size.y / 2.0), 9.0, Color.WHITE, 3.5, false)
	# La barra de progreso se pone roja cuando está por vaciarse
	var fill: Color = UIStyle.GREEN if _progress > 0.2 else UIStyle.RED
	draw_bar(Rect2(-100, 24, 200, 12), _progress, fill)


## Hacia dónde y qué tan rápido se mueve la franja ahora (barras por segundo, con signo).
## Sirve para que los bots y las pruebas puedan "anticiparse" como lo haría una persona.
func zone_velocity() -> float:
	var gap: float = _zone_target - _zone_center
	if absf(gap) <= 0.002:
		return 0.0
	return signf(gap) * Game.tuning.repair_hold_zone_speed
