class_name Machine
extends Interactable
## Máquina de la oficina. Rota: lanza papeles a los puntos de suciedad hasta que se repara.

enum State { OK, BROKEN }

const SIZE: Vector2 = Vector2(90, 60)

## Solo para pruebas: fuerza una variante de minijuego (0 zona verde, 1 mantener, 2 cables). -1 = al azar.
static var force_variant: int = -1

## Clave de traducción (ej. "machine.printer").
var machine_name: String = "machine.printer"
var body_color: Color = Color(0.5, 0.5, 0.55)
var state: State = State.OK
## Dónde se para el empleado a usarla (nodo del grafo de pasillos).
var use_point: Vector2 = Vector2.ZERO
var node_id: int = -1
var reserved_by: Employee = null
## En los niveles iniciales algunas máquinas están fuera de servicio.
var active: bool = true
var office: Office = null
## Manchas (o papeles en vuelo) que esta máquina tiene activas.
var mess_count: int = 0
## Segundos restantes en los que no puede volver a romperse (recién reparada).
var grace_left: float = 0.0
## Máquina que solo se arregla entre los dos jugadores a la vez (el servidor).
var needs_two: bool = false
## Segundo jugador trabajando en una máquina de a dos.
var helper: Player = null
## Arreglo de a dos: bombeos hechos, a quién le toca (id de jugador) y tiempo que queda.
var coop_count: int = 0
var coop_turn: int = 1
var coop_time: float = 0.0
## Segundos que lleva rota (0 si está bien): los empleados esperan a que cumpla el aviso mínimo.
var broken_age: float = 0.0

var _mess_timer: float = 0.0
var _overload_seen: bool = false
var _time: float = 0.0


func setup(display_name: String, color: Color, pos: Vector2, use_pos: Vector2) -> void:
	machine_name = display_name
	body_color = color
	position = pos
	use_point = use_pos


func _ready() -> void:
	z_index = 2
	reach = 115.0
	add_to_group("machines")
	var body := StaticBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = SIZE
	shape.shape = rect
	body.add_child(shape)
	add_child(body)


func _process(delta: float) -> void:
	_time += delta
	grace_left = maxf(grace_left - delta, 0.0)
	if Game.overload and not _overload_seen and state == State.BROKEN:
		_mess_timer = minf(_mess_timer, 0.8)
	_overload_seen = Game.overload
	if state == State.BROKEN:
		broken_age += delta
	if state == State.BROKEN:
		_mess_timer -= delta
		if _mess_timer <= 0.0:
			_mess_timer = Game.tuning.mess_interval * randf_range(0.8, 1.2) * Game.mess_interval_scale() * (Game.tuning.overload_interval_scale if Game.overload else 1.0)
			if office != null and mess_count < Game.tuning.max_mess_per_machine + (1 if Game.overload else 0):
				office.throw_paper(self)
	queue_redraw()


## Qué suciedad deja esta máquina al romperse: hojas, café, agua o bolsas de papas fritas.
func mess_kind() -> String:
	match machine_name:
		"machine.printer":
			return "paper"
		"machine.coffee":
			return "coffee"
		"machine.water":
			return "water"
		"machine.vending":
			return "chips"
		"machine.server":
			return "cable"
	return "paper"


## Empleado que va caminando hacia esta máquina ahora (null si nadie).
func heading_employee() -> Employee:
	if reserved_by != null and is_instance_valid(reserved_by) and reserved_by.state == Employee.State.GOING:
		return reserved_by
	return null


## Empleado que ya anunció que viene a esta máquina (titilando en su puesto) o que va caminando hacia ella.
func announced_employee() -> Employee:
	if reserved_by != null and is_instance_valid(reserved_by) and reserved_by.state in [Employee.State.PREPARING, Employee.State.GOING]:
		return reserved_by
	return null


## Una máquina solo puede romperse si está bien, sin gracia y sin empleado en camino.
func can_break() -> bool:
	return active and state == State.OK and grace_left <= 0.0 and reserved_by == null


func break_down() -> void:
	if state == State.BROKEN:
		return
	state = State.BROKEN
	broken_age = 0.0
	Sfx.play("break")
	_mess_timer = Game.tuning.mess_interval * 0.5


func is_available() -> bool:
	return state == State.BROKEN


func task_label() -> String:
	if needs_two:
		return "task.help" if occupant != null else "task.repair_two"
	return "task.repair"


func can_join(player: Player) -> bool:
	if not needs_two:
		return occupant == null
	return occupant == null or (helper == null and occupant != player)


func join(player: Player) -> void:
	if occupant == null:
		occupant = player
	else:
		helper = player
	reset_coop()


## Si se va uno, el otro queda esperando ayuda.
func leave(player: Player) -> void:
	if occupant == player:
		occupant = helper
		helper = null
	elif helper == player:
		helper = null
	reset_coop()


func has_crew() -> bool:
	return occupant != null and helper != null


func crewmate_of(player: Player) -> Player:
	return helper if player == occupant else occupant


func reset_coop() -> void:
	coop_count = 0
	coop_turn = occupant.id if occupant != null else 1
	coop_time = Game.tuning.repair_coop_time


func create_minigame() -> Minigame:
	if needs_two:
		var coop := RepairCoopMinigame.new()
		coop.machine = self
		return coop
	var variant: int = force_variant if force_variant >= 0 else randi() % 3
	if variant == 0:
		return RepairMinigame.new()
	if variant == 1:
		return RepairHoldMinigame.new()
	return RepairCablesMinigame.new()


func on_task_success() -> void:
	state = State.OK
	broken_age = 0.0
	# Respiro tras reparar: la gracia se acorta a medida que avanza la partida.
	var tuning: GameTuning = Game.tuning
	var progress: float = clampf(Game.survived / tuning.repair_grace_shift_time, 0.0, 1.0)
	grace_left = lerpf(tuning.repair_grace_start, tuning.repair_grace_late, progress)


func _draw() -> void:
	if not active:
		_draw_closed()
		return
	var broken: bool = state == State.BROKEN
	var pulse: float = 0.5 + 0.5 * sin(_time * 8.0)
	var shake: Vector2 = Vector2(sin(_time * 50.0) * 1.8, 0.0) if broken else Vector2.ZERO
	var body := Rect2(-SIZE / 2.0 + shake, SIZE)
	var fill: Color = body_color.darkened(0.18) if broken else body_color

	if broken:
		# Aura roja que late alrededor de la máquina averiada
		draw_rect(body.grow(9.0 + pulse * 4.0), Color(UIStyle.RED, 0.20 + 0.22 * pulse))

	elif Game.overload:
		# Sobrecarga: todas las máquinas sanas parpadean en naranja, a punto de fallar
		draw_rect(body.grow(5.0 + pulse * 3.0), Color(1.0, 0.6, 0.2, 0.12 + 0.22 * pulse))

	var badge_y: float = -58.0
	match machine_name:
		"machine.printer":
			# Bandeja con hojas asomando por arriba
			GameDraw.ink_rect(self, Rect2(body.position + Vector2(16, -16), Vector2(56, 18)), UIStyle.PAPER, 3.0, false)
			GameDraw.ink_rect(self, body, fill)
			GameDraw.ink_rect(self, Rect2(body.position + Vector2(12, 34), Vector2(66, 12)), UIStyle.INK, 2.0, false)
			GameDraw.ink_rect(self, Rect2(body.position + Vector2(18, 38), Vector2(54, 7)), UIStyle.PAPER, 2.0, false)
		"machine.vending":
			# Expendedora: gabinete alto con vidrio lleno de snacks, botonera y bandeja abajo
			var cab := Rect2(body.position + Vector2(2, -34), Vector2(86, 92))
			GameDraw.ink_rect(self, cab, fill)
			var glass := Rect2(cab.position + Vector2(8, 8), Vector2(50, 58))
			draw_rect(glass, Color(0.78, 0.93, 1.0, 0.95))
			var snack_colors: Array[Color] = [UIStyle.RED, UIStyle.YELLOW, UIStyle.ORANGE, UIStyle.GREEN]
			for row in 3:
				for col in 4:
					var sc: Color = snack_colors[(row + col) % snack_colors.size()]
					draw_rect(Rect2(glass.position + Vector2(4 + col * 11.5, 6 + row * 17), Vector2(9, 11)), sc)
					draw_rect(Rect2(glass.position + Vector2(4 + col * 11.5, 6 + row * 17), Vector2(9, 11)), UIStyle.INK, false, 1.5)
				draw_line(glass.position + Vector2(2, 19 + row * 17), glass.position + Vector2(48, 19 + row * 17), Color(UIStyle.INK, 0.6), 2.0)
			draw_rect(glass, UIStyle.INK, false, 3.0)
			for i in 3:
				GameDraw.ink_circle(self, cab.position + Vector2(71, 16 + i * 14), 4.0, UIStyle.PAPER, 2.0, false)
			GameDraw.ink_rect(self, Rect2(cab.position + Vector2(10, 72), Vector2(46, 14)), UIStyle.INK, 2.0, false)
			badge_y = -92.0
		"machine.coffee":
			GameDraw.ink_rect(self, body, fill)
			GameDraw.ink_rect(self, Rect2(body.position + Vector2(10, -12), Vector2(70, 18)), fill.darkened(0.2), 4.0, false)
			GameDraw.ink_circle(self, body.position + Vector2(45, 40), 11.0, Color.WHITE, 3.0, false)
			draw_circle(body.position + Vector2(45, 40), 6.0, Color(0.38, 0.2, 0.1))
			if not broken:
				for i in 3:
					var t: float = fmod(_time * 0.7 + i * 0.33, 1.0)
					draw_circle(Vector2(-10 + i * 10 + sin(_time * 3.0 + i) * 3.0, -22 - t * 26.0), 3.5 + t * 3.0, Color(1, 1, 1, 0.55 * (1.0 - t)))
		"machine.water":
			# Botellón de agua sobre la base
			var jug := Rect2(body.position + Vector2(20, -44), Vector2(50, 46))
			draw_rect(jug, Color(0.72, 0.9, 1.0, 0.85))
			draw_rect(Rect2(jug.position + Vector2(0, 14), Vector2(jug.size.x, jug.size.y - 14)), Color(0.35, 0.7, 1.0, 0.9))
			draw_rect(jug, UIStyle.INK, false, 4.0)
			GameDraw.ink_rect(self, body, fill)
			GameDraw.ink_circle(self, body.position + Vector2(45, 36), 7.0, UIStyle.RED if broken else UIStyle.BLUE, 3.0, false)
			badge_y = -84.0
		"machine.server":
			# Rack con bandejas y lucecitas que parpadean (rojas si está caído)
			GameDraw.ink_rect(self, body, fill)
			for row in 3:
				var tray := Rect2(body.position + Vector2(8, 7 + row * 16), Vector2(58, 13))
				GameDraw.ink_rect(self, tray, UIStyle.INK.lightened(0.12), 2.0, false)
				for led in 4:
					var on: bool = sin(_time * (5.0 + led) + row * 2.0 + led) > 0.0
					var led_color: Color = (UIStyle.RED if broken else UIStyle.GREEN) if on else Color(0.3, 0.3, 0.36)
					draw_circle(tray.position + Vector2(10 + led * 12, 6.5), 3.0, led_color)
		_:
			GameDraw.ink_rect(self, body, fill)

	# Luz de estado
	var light: Color = UIStyle.RED if broken and pulse > 0.5 else (Color(0.5, 0.1, 0.1) if broken else UIStyle.GREEN)
	GameDraw.ink_circle(self, body.position + Vector2(SIZE.x - 14, 14), 5.5, light, 2.5, false)

	if broken:
		# Humo gris que sube y chispas amarillas
		for i in 3:
			var t: float = fmod(_time * 0.8 + i * 0.33, 1.0)
			var puff := Vector2(-18 + i * 18 + sin(_time * 2.0 + i * 2.0) * 5.0, -30 - t * 44.0)
			draw_circle(puff, 8.0 + t * 9.0, Color(0.30, 0.30, 0.34, 0.85 * (1.0 - t)))
		if fmod(_time, 0.7) < 0.22:
			var seed_i: int = int(_time * 14.0)
			var a := Vector2(body.position.x + 6.0 + (seed_i * 17) % 70, body.position.y + 6.0 + (seed_i * 11) % 40)
			draw_polyline(PackedVector2Array([a, a + Vector2(6, -5), a + Vector2(2, -9), a + Vector2(9, -15)]), UIStyle.YELLOW, 3.0)

	GameDraw.bubble(self, Lang.t(machine_name), Vector2(0, 52), 16)
	# Punto del color del empleado que viene (titila antes de salir y queda fijo mientras camina)
	var visitor: Employee = announced_employee()
	if visitor != null and visitor.telegraph_visible():
		var dot_x: float = -(GameDraw.text_width(Lang.t(machine_name), 16) + 22.0) / 2.0 - 15.0
		GameDraw.ink_circle(self, Vector2(dot_x, 52), 9.0, visitor.tint, 3.5, false)
	# Marca tenue del lugar donde se para el empleado
	var spot: Vector2 = to_local(use_point)
	for i in 6:
		var a0: float = i * TAU / 6.0
		draw_arc(spot, 13.0, a0, a0 + TAU / 12.0, 4, Color(1, 1, 1, 0.45), 3.0)
	if broken:
		GameDraw.task_badge(self, Vector2(-14 if needs_two else 0, badge_y), true, _time)
		if needs_two:
			# Dos llaves: hacen falta los dos jugadores
			GameDraw.task_badge(self, Vector2(16, badge_y), true, _time + 0.4)
			GameDraw.bubble(self, "x2", Vector2(48, badge_y), 17, UIStyle.YELLOW, true)


## Máquina fuera de servicio: gris, tapada con cinta de peligro y sin interacción.
func _draw_closed() -> void:
	var body := Rect2(-SIZE / 2.0, SIZE)
	GameDraw.ink_rect(self, body, Color(0.58, 0.60, 0.63))
	GameDraw.ink_rect(self, Rect2(body.position + Vector2(10, 12), Vector2(70, 34)), Color(0.46, 0.48, 0.52), 3.0, false)
	draw_set_transform(Vector2.ZERO, deg_to_rad(-16.0), Vector2.ONE)
	draw_rect(Rect2(-62, -9, 124, 18), UIStyle.YELLOW)
	for i in 9:
		var x: float = -58.0 + i * 14.0
		draw_line(Vector2(x, 8), Vector2(x + 8, -8), UIStyle.INK, 4.0)
	draw_rect(Rect2(-62, -9, 124, 18), UIStyle.INK, false, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	GameDraw.bubble(self, Lang.t("machine.closed"), Vector2(0, 52), 15, Color(0.9, 0.9, 0.9))


## Zona que enmarca la mira cuando un empleado se dirige a esta máquina.
func _target_rect() -> Rect2:
	var rect := Rect2(-SIZE / 2.0, SIZE).grow(20.0)
	if machine_name == "machine.vending" or machine_name == "machine.water":
		rect = Rect2(rect.position.x, rect.position.y - 32.0, rect.size.x, rect.size.y + 32.0)
	return rect
