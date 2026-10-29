class_name Director
extends Node
## Dificultad solo por tiempo: más empleados, más averías y un mínimo de
## problemas activos para que los jugadores nunca se queden sin nada que hacer.

var office: Office

var _break_timer: float = 10.0
var _since_break: float = 0.0
var _first: bool = true
var _last_side: int = 0
var _side_streak: int = 0
var _overload_seen: bool = false

## Zonas del mapa para no repetir: izquierda (x menor), derecha (x mayor) y centro (arriba / abajo).
const SIDE_LEFT_X: float = 420.0
const SIDE_RIGHT_X: float = 860.0


func _ready() -> void:
	_break_timer = Game.tuning.first_break_delay


func _process(delta: float) -> void:
	if Game.state != Game.State.PLAYING or office == null:
		return
	var tuning: GameTuning = Game.tuning
	var t: float = Game.survived
	_since_break += delta
	# Al empezar una sobrecarga se rompe algo enseguida (no hay que esperar al temporizador en curso)
	if Game.overload and not _overload_seen:
		_break_timer = minf(_break_timer, 1.0)
	_overload_seen = Game.overload

	var wanted: int = mini(tuning.employees_start + int(t / tuning.employee_step_seconds), tuning.employees_max)
	if office.employee_count() < wanted:
		office.spawn_employee(true)

	_break_timer -= delta
	if _break_timer <= 0.0:
		_break_machine()
		var interval: float = maxf(tuning.break_interval_min, tuning.break_interval_start - tuning.break_interval_decay_per_sec * t)
		_break_timer = interval * randf_range(0.8, 1.2) * (tuning.overload_interval_scale if Game.overload else 1.0)

	var min_problems: int = mini(1 + int(t / tuning.min_problems_step_seconds), tuning.min_problems_cap) + (1 if Game.overload else 0)
	if _since_break > 2.0 and office.count_problems() < min_problems:
		_break_machine()


## Fases por tiempo: cuántas máquinas pueden estar rotas a la vez.
func max_broken(t: float) -> int:
	var tuning: GameTuning = Game.tuning
	var base: int = tuning.max_broken_phase6
	if t < tuning.phase2_start:
		base = tuning.max_broken_phase1
	elif t < tuning.phase3_start:
		base = tuning.max_broken_phase2
	elif t < tuning.phase4_start:
		base = tuning.max_broken_phase3
	elif t < tuning.phase5_start:
		base = tuning.max_broken_phase4
	elif t < tuning.phase6_start:
		base = tuning.max_broken_phase5
	# Sobrecarga: mientras dura, se permite una máquina rota más a la vez
	return base + (tuning.overload_extra_broken if Game.overload else 0)


func _break_machine() -> void:
	var broken: int = 0
	var candidates: Array[Machine] = []
	for m in office.machines:
		if m.state == Machine.State.BROKEN:
			broken += 1
		elif m.can_break():
			candidates.append(m)
	if broken >= max_broken(Game.survived) or candidates.is_empty():
		return
	var pick: Machine = pick_machine(candidates)
	if _first and office.machines[0].can_break():
		pick = office.machines[0]
	_first = false
	_remember_side(pick)
	pick.break_down()
	_since_break = 0.0


## Elige qué máquina se rompe. Favorece las que están lejos de los jugadores libres y evita
## romper muchas veces seguidas del mismo lado, para que nadie se quede en "su mitad".
func pick_machine(candidates: Array[Machine]) -> Machine:
	var tuning: GameTuning = Game.tuning
	var refs: Array[Vector2] = []
	for p in office.players:
		if p.state == Player.State.FREE:
			refs.append(p.global_position)
	if refs.is_empty():
		for p in office.players:
			refs.append(p.global_position)
	var weights: Array[float] = []
	var total: float = 0.0
	for m in candidates:
		var nearest: float = INF
		for r in refs:
			nearest = minf(nearest, r.distance_to(m.global_position))
		var w: float = 1.0 + nearest / 300.0 * tuning.cross_bias
		if _side_of(m) == _last_side and _side_streak >= tuning.side_streak_limit:
			w *= 0.25
		weights.append(w)
		total += w
	var roll: float = randf() * total
	for i in candidates.size():
		roll -= weights[i]
		if roll <= 0.0:
			return candidates[i]
	return candidates.back()


func _side_of(m: Machine) -> int:
	if m.global_position.x < SIDE_LEFT_X:
		return -1
	return 1 if m.global_position.x > SIDE_RIGHT_X else 0


func _remember_side(m: Machine) -> void:
	var side: int = _side_of(m)
	if side == _last_side:
		_side_streak += 1
	else:
		_last_side = side
		_side_streak = 1
