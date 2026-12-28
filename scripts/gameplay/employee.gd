class_name Employee
extends CharacterBody2D
## Empleado: trabaja en su puesto, de vez en cuando sale a una máquina por los pasillos
## (ruta distinta cada vez) y vuelve. Los jugadores lo bloquean si se le cruzan.
## Máximo un enojo por viaje: máquina rota, mancha en el camino o bloqueo prolongado.

enum State { WORKING, GOING, USING, RETURNING, ENTERING, PREPARING }

const RADIUS: float = 14.0
const MESS_TOUCH_DISTANCE: float = 28.0

var office: Office
var desk: Desk
var state: State = State.WORKING
var machine: Machine = null

var _route: Array[Vector2] = []
var _timer: float = 2.0
var _angry_left: float = 0.0
var _angry_this_trip: bool = false
var _blocked_time: float = 0.0
var _ghost_left: float = 0.0
var _enter_delay: float = 0.0
## Tiempo que lleva en la pausa de aviso (la flecha y el punto titilan antes de que salga).
var _prep_time: float = 0.0
var _anim: float = 0.0
## Color propio del empleado (único): el cuerpo, la flecha y la mira de la máquina a la que va.
var tint: Color = Color.WHITE


## `entering`: llega caminando desde fuera de la pantalla (tras `enter_delay` segundos) hasta su escritorio.
func setup(o: Office, d: Desk, entering: bool = false, enter_delay: float = 0.0) -> void:
	office = o
	desk = d
	desk.taken = true
	position = d.home
	tint = o.claim_employee_color()
	_timer = randf_range(3.0, 8.0)
	if entering:
		var from_left: bool = d.home.x < 640.0
		position = Vector2(-60.0 if from_left else 1340.0, 320.0)
		_enter_delay = enter_delay
		_route = o.plan_route(position, d.home, true)
		state = State.ENTERING
		collision_mask = 0


func _ready() -> void:
	z_index = 4
	collision_layer = 4
	collision_mask = 0 if state == State.ENTERING else 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS - 2.0
	shape.shape = circle
	add_child(shape)


func _physics_process(delta: float) -> void:
	var tuning: GameTuning = Game.tuning
	_angry_left = maxf(_angry_left - delta, 0.0)
	if _ghost_left > 0.0:
		_ghost_left -= delta
		if _ghost_left <= 0.0:
			collision_mask = 1
	match state:
		State.WORKING:
			_timer -= delta
			if _timer <= 0.0:
				_try_start_trip()
		State.GOING:
			var arrived: bool = _follow(delta)
			if _touching_mess():
				_get_angry()
			elif _blocked_time >= tuning.block_patience:
				_get_angry()
			elif arrived:
				_arrive()
		State.USING:
			_timer -= delta
			if _timer <= 0.0:
				_release_machine()
				_go_home()
		State.PREPARING:
			# Aviso: se queda en su puesto mientras la flecha y el punto de la máquina titilan
			velocity = Vector2.ZERO
			_prep_time += delta
			if _prep_time >= tuning.trip_telegraph_time:
				state = State.GOING
		State.ENTERING:
			if _enter_delay > 0.0:
				_enter_delay -= delta
			elif _follow(delta):
				collision_mask = 1
				position = desk.home
				velocity = Vector2.ZERO
				state = State.WORKING
		State.RETURNING:
			var home: bool = _follow(delta)
			if _blocked_time >= tuning.block_patience:
				# Ya se enojó este viaje: atraviesa al jugador un momento para no trabarse.
				_ghost_left = 1.5
				collision_mask = 0
				_blocked_time = 0.0
			if home:
				_finish_trip()
	queue_redraw()


func _try_start_trip() -> void:
	if not office.request_trip():
		_timer = randf_range(1.0, 3.0)
		return
	var picked: Machine = _pick_machine()
	if picked == null:
		_timer = randf_range(1.0, 3.0)
		return
	machine = picked
	machine.reserved_by = self
	_route = office.plan_route(position, machine.use_point)
	_angry_this_trip = false
	_blocked_time = 0.0
	office.trip_started()
	_prep_time = 0.0
	state = State.PREPARING


func _pick_machine() -> Machine:
	var tuning: GameTuning = Game.tuning
	var options: Array[Machine] = []
	var weights: Array[float] = []
	var total: float = 0.0
	for n in get_tree().get_nodes_in_group("machines"):
		var m: Machine = n as Machine
		if m == null or not m.active or m.reserved_by != null or m.office != office:
			continue
		if m.state == Machine.State.BROKEN:
			# El jugador tiene un aviso mínimo: si esta avería es reciente y queda cerca, todavía no la "nota".
			var travel: float = office.route_length(position, m.use_point) / maxf(Game.employee_speed_now(), 1.0)
			if m.broken_age + tuning.trip_telegraph_time + travel < tuning.break_warning_time:
				continue
		var w: float = tuning.weight_broken if m.state == Machine.State.BROKEN else tuning.weight_ok
		options.append(m)
		weights.append(w)
		total += w
	if options.is_empty():
		return null
	var roll: float = randf() * total
	for i in options.size():
		roll -= weights[i]
		if roll <= 0.0:
			return options[i]
	return options.back()


func _follow(delta: float) -> bool:
	if _route.is_empty():
		return true
	var target: Vector2 = _route[0]
	var to_target: Vector2 = target - position
	var speed: float = Game.employee_speed_now()
	# El umbral crece con el paso del frame para no oscilar alrededor del punto.
	if to_target.length() < maxf(4.0, speed * delta * 1.5):
		_route.remove_at(0)
		return _route.is_empty()
	velocity = to_target.normalized() * speed
	var before: Vector2 = position
	move_and_slide()
	if position.distance_to(before) < speed * delta * 0.25:
		_blocked_time += delta
	else:
		_blocked_time = 0.0
	return false


func _touching_mess() -> bool:
	if _angry_this_trip:
		return false
	for n in get_tree().get_nodes_in_group("mess"):
		var m: Mess = n as Mess
		if m != null and m.office == office and not m.is_queued_for_deletion() and m.global_position.distance_to(global_position) < MESS_TOUCH_DISTANCE:
			return true
	return false


func _arrive() -> void:
	if machine.state == Machine.State.BROKEN:
		_get_angry()
	else:
		state = State.USING
		_timer = Game.tuning.use_time


func _get_angry() -> void:
	_angry_this_trip = true
	_angry_left = 1.4
	FxBurst.spawn(office, global_position, Color(1.0, 0.3, 0.2), 12, 150.0, 0.45, 0.0)
	Sfx.play("anger")
	Game.register_anger(office.side())
	_release_machine()
	_go_home()


func _go_home() -> void:
	_route = office.plan_route(position, desk.home, true)
	_blocked_time = 0.0
	state = State.RETURNING


func _release_machine() -> void:
	if is_instance_valid(machine) and machine.reserved_by == self:
		machine.reserved_by = null
	machine = null


func _finish_trip() -> void:
	if _angry_this_trip:
		FxBurst.spawn(office, global_position, Color(0.8, 0.95, 1.0), 6, 80.0, 0.35, 0.0)
	state = State.WORKING
	velocity = Vector2.ZERO
	_timer = randf_range(Game.tuning.work_time_min, Game.tuning.work_time_max) * Game.work_wait_scale()
	_angry_this_trip = false
	office.trip_ended()


func _draw() -> void:
	_anim += get_process_delta_time()
	var angry: bool = is_angry()
	if angry:
		# Sigue rojo y echando humo hasta volver a su escritorio
		for i in 3:
			var t: float = fmod(_anim * 1.1 + i * 0.33, 1.0)
			draw_circle(Vector2(-8 + i * 8 + sin(_anim * 6.0 + i) * 2.0, -18 - t * 18.0), 3.0 + t * 3.0, Color(1, 1, 1, 0.7 * (1.0 - t)))
	var color: Color = UIStyle.RED.lightened(0.1) if angry else tint
	GameDraw.ground_shadow(self, Vector2(0, 12), RADIUS)
	GameDraw.ink_circle(self, Vector2.ZERO, RADIUS, color, 4.0, false)
	# Corbata
	var tie := PackedVector2Array([Vector2(-3, 9), Vector2(3, 9), Vector2(2.5, 16), Vector2(0, 19), Vector2(-2.5, 16)])
	draw_colored_polygon(tie, UIStyle.INK)
	var mood: int = 0
	if angry:
		mood = 1
	elif state == State.USING:
		mood = 2
	var look: Vector2 = velocity if velocity.length() > 1.0 else Vector2.DOWN
	draw_set_transform(Vector2(0, -2), 0.0, Vector2.ONE)
	GameDraw.face(self, mood, look.normalized(), 0.85)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if angry:
		GameDraw.bubble(self, "!!", Vector2(0, -32), 22, UIStyle.RED, true)
	elif state == State.USING:
		GameDraw.ink_circle(self, Vector2(0, -30), 11.0, UIStyle.GREEN, 3.5, false)
		draw_polyline(PackedVector2Array([Vector2(-5, -30), Vector2(-1.5, -26), Vector2(5.5, -35)]), Color.WHITE, 3.0)
	elif (state == State.GOING or state == State.PREPARING) and is_instance_valid(machine):
		if _blocked_time > 0.5:
			# Frenado por un jugador: pide permiso
			GameDraw.bubble(self, Lang.t("emp.excuse"), Vector2(0, -30), 14, UIStyle.PAPER)
		else:
			# Flecha del color del empleado hacia la máquina a la que va
			var to_machine: Vector2 = machine.global_position - global_position
			if to_machine.length() > 40.0 and telegraph_visible():
				var dir: Vector2 = to_machine.normalized()
				var bob: float = sin(Time.get_ticks_msec() / 1000.0 * 6.0) * 3.0
				GameDraw.arrow(self, dir * (32.0 + bob), dir.angle(), tint, 0.9)


## Enojado desde que se enoja hasta que vuelve a su escritorio (ahí se calma).
func is_angry() -> bool:
	return _angry_left > 0.0 or (_angry_this_trip and state == State.RETURNING)


## Durante la pausa de aviso la flecha y el punto de la máquina titilan; después quedan fijos.
func telegraph_visible() -> bool:
	if state != State.PREPARING:
		return true
	return fmod(_prep_time, 0.6) < 0.34
