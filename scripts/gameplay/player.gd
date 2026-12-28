class_name Player
extends CharacterBody2D
## Jugador (teclado). Mismas capacidades para J1 y J2: reparar y limpiar.

enum State { FREE, BUSY }

const RADIUS: float = 16.0
const KEY_NAMES: Dictionary = {
	1: {"interact": "E", "cancel": "Q"},
	2: {"interact": "Enter", "cancel": "Backspace"},
}

var id: int = 1
var body_color: Color = Color.WHITE
var max_speed: float = 240.0
## Aceleración y fricción normales; con el suelo resbaladizo se usan las del tuning.
var accel: float = 2200.0
var friction: float = 2600.0
var state: State = State.FREE
var facing: Vector2 = Vector2.DOWN
var target: Interactable = null
var hint: Interactable = null
var minigame: Minigame = null
var partner: Player = null
var office: Office = null
## Última entrada usada: con mando se muestran los botones del mando (A / B) en vez de las teclas.
var uses_pad: bool = false
var _anim: float = 0.0

# Modo sabotaje
## Trampa guardada para tirarle al rival ("" = ninguna) y tareas hechas para ganar la próxima.
var trap: String = ""
var trap_charge: int = 0
## Trampa que está sufriendo ahora, cuánto le queda y el respiro posterior.
var affliction: String = ""
var affliction_left: float = 0.0
var shield_left: float = 0.0

# Estadísticas individuales de la partida
var repairs: int = 0
var cleans: int = 0
var mistakes: int = 0


func setup(player_id: int, color: Color, pos: Vector2) -> void:
	id = player_id
	body_color = color
	position = pos


## Puntos del modo sabotaje: reparar y limpiar valen lo mismo.
func score() -> int:
	return repairs + cleans


func act(action_name: String) -> StringName:
	return StringName("p%d_%s" % [id, action_name])


func key_label(action_name: String) -> String:
	if uses_pad:
		return "A" if action_name == "interact" else "B"
	if id == 2 and action_name == "cancel":
		return Lang.t("key.backspace")
	return KEY_NAMES[id][action_name]


func _ready() -> void:
	z_index = 5
	collision_layer = 1
	collision_mask = 2
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS - 2.0
	shape.shape = circle
	add_child(shape)


func _physics_process(delta: float) -> void:
	_update_affliction(delta)
	if affliction == "sab.stapler":
		velocity = Vector2.ZERO
		queue_redraw()
		return
	if state == State.BUSY:
		velocity = Vector2.ZERO
		_anim += delta
		if Input.is_action_just_pressed(act("cancel")):
			cancel_task()
		queue_redraw()
		return
	var a: float = accel
	var f: float = friction
	if Game.slippery or affliction == "sab.banana":
		a = Game.tuning.slippery_accel
		f = Game.tuning.slippery_friction
	var dir: Vector2 = Input.get_vector(act("left"), act("right"), act("up"), act("down"))
	# Mareado durante el evento de movimiento invertido: los dos efectos se anulan
	if Game.reversed != (affliction == "sab.dizzy"):
		dir = -dir
	if dir != Vector2.ZERO:
		var top_speed: float = max_speed * (Game.tuning.sabotage_glue_speed if affliction == "sab.glue" else 1.0)
		velocity = velocity.move_toward(dir * top_speed, a * delta)
		facing = dir.normalized()
	else:
		velocity = velocity.move_toward(Vector2.ZERO, f * delta)
	move_and_slide()
	_update_hint()
	if hint != null and hint.can_join(self) and Input.is_action_just_pressed(act("interact")):
		start_task(hint)
	elif trap != "" and Input.is_action_just_pressed(act("cancel")):
		throw_trap()
	queue_redraw()


## Modo sabotaje: le tira al rival la trampa guardada.
func throw_trap() -> void:
	if trap == "" or partner == null:
		return
	Sabotage.throw(self, partner, trap)
	trap = ""


## Sufre una trampa del rival. Si acaba de sufrir otra, no le hace nada.
func suffer(key: String) -> void:
	if affliction != "" or shield_left > 0.0:
		FloatText.spawn(get_parent(), global_position + Vector2(0, -44), Lang.t("sab.blocked"), Color.WHITE)
		return
	affliction = key
	affliction_left = Sabotage.duration(key)
	if key == "sab.stapler" and state == State.BUSY:
		cancel_task()
	FxBurst.spawn(get_parent(), global_position, Sabotage.COLORS[key], 18)
	FloatText.spawn(get_parent(), global_position + Vector2(0, -44), Lang.t(key), Sabotage.COLORS[key])
	Sfx.play("fail", 1.4)


func _update_affliction(delta: float) -> void:
	shield_left = maxf(shield_left - delta, 0.0)
	if affliction == "":
		return
	affliction_left -= delta
	if affliction_left <= 0.0:
		affliction = ""
		shield_left = Game.tuning.sabotage_shield_time


## Cada tantas tareas completadas se gana una trampa (de a una por vez).
func _charge_trap() -> void:
	if Game.mode != Game.Mode.SABOTAGE or trap != "":
		return
	trap_charge += 1
	if trap_charge >= Game.tuning.sabotage_tasks:
		trap_charge = 0
		trap = Sabotage.pick()


func _update_hint() -> void:
	var best: Interactable = null
	var best_score: float = 0.0
	for n in get_tree().get_nodes_in_group("interactable"):
		var it: Interactable = n as Interactable
		if it == null or it.office != office or it.is_queued_for_deletion() or not it.is_available():
			continue
		var score: float = global_position.distance_to(it.global_position) - it.reach
		if score < best_score:
			best_score = score
			best = it
	hint = best


func start_task(it: Interactable) -> void:
	target = it
	it.join(self)
	state = State.BUSY
	_anim = 0.0
	minigame = it.create_minigame()
	minigame.player = self
	# Más arriba de esto el panel quedaría tapado por la barra superior
	minigame.below = global_position.y < 216.0
	minigame.finished.connect(_on_minigame_finished)
	add_child(minigame)


func cancel_task() -> void:
	if is_instance_valid(minigame):
		minigame.queue_free()
	_end_task()


func _on_minigame_finished() -> void:
	if is_instance_valid(target):
		var at: Vector2 = target.global_position
		var was_machine: bool = target is Machine
		target.on_task_success()
		if was_machine:
			repairs += 1
			_celebrate(at, Color(1.0, 0.7, 0.2), Lang.t("fx.repaired"), "success")
		else:
			cleans += 1
			_celebrate(at, Color(0.4, 0.8, 1.0), Lang.t("fx.cleaned"), "clean")
		_charge_trap()
	if is_instance_valid(minigame):
		minigame.queue_free()
	_end_task()


func register_mistake() -> void:
	mistakes += 1
	Sfx.play("fail")
	FloatText.spawn(get_parent(), global_position + Vector2(0, -40), Lang.t("fx.mistake"), Color(1.0, 0.45, 0.4))


func _celebrate(at: Vector2, color: Color, text: String, sound: String) -> void:
	FxBurst.spawn(get_parent(), at, color, 16)
	FloatText.spawn(get_parent(), global_position + Vector2(0, -40), text, color)
	Sfx.play(sound)
	scale = Vector2(1.3, 0.75)
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _end_task() -> void:
	if is_instance_valid(target):
		target.leave(self)
	target = null
	minigame = null
	state = State.FREE


func _draw() -> void:
	var busy: bool = state == State.BUSY and is_instance_valid(target)
	var lean: Vector2 = Vector2.ZERO
	if busy:
		lean = GameDraw.task_lean(_anim, not (target is Machine))
	GameDraw.ground_shadow(self, Vector2(0, 14), RADIUS)
	GameDraw.ink_circle(self, lean, RADIUS, body_color, 4.5, false)
	# Brillo del cuerpo y cara que mira hacia donde camina (concentrada mientras trabaja)
	draw_arc(lean + Vector2(-4, -4), RADIUS - 6.0, PI + 0.3, PI + 1.6, 8, Color(1, 1, 1, 0.45), 3.0)
	var look: Vector2 = facing
	if busy:
		look = (target.global_position - global_position).normalized()
	draw_set_transform(lean + Vector2(look.x * 2.5, look.y * 1.5), 0.0, Vector2.ONE)
	GameDraw.face(self, 1 if affliction != "" else (3 if busy else 0), look, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if busy:
		if target is Machine:
			GameDraw.repairing(self, _anim, 1.0, lean)
		else:
			GameDraw.sweeping(self, _anim, 1.0, lean)
		GameDraw.sweat_drop(self, _anim, 1.0, lean)
	var tag: String = "J%d" % id if Lang.language != "en" else "P%d" % id
	GameDraw.bubble(self, tag, Vector2(0, -32), 15, body_color.lightened(0.55), true)
	_draw_traps()
	if state == State.BUSY:
		GameDraw.bubble(self, Lang.t("task.cancel") % key_label("cancel"), Vector2(0, 38), 15, UIStyle.PAPER)
	elif hint != null:
		if not hint.can_join(self):
			GameDraw.bubble(self, Lang.t("task.busy"), Vector2(0, 38), 17, UIStyle.PINK)
		else:
			GameDraw.bubble(self, "[%s] %s" % [key_label("interact"), Lang.t(hint.task_label())], Vector2(0, 38), 18, UIStyle.YELLOW)
	elif trap != "" and affliction != "sab.stapler":
		GameDraw.bubble(self, "[%s] %s" % [key_label("cancel"), Lang.t(trap)], Vector2(0, 38), 17, Sabotage.COLORS[trap])


## Modo sabotaje: trampa lista (o avance hacia la próxima) junto al nombre, y la que está sufriendo.
func _draw_traps() -> void:
	if Game.mode != Game.Mode.SABOTAGE:
		return
	if trap != "":
		Sabotage.icon(self, trap, Vector2(32, -32))
	else:
		for i in Game.tuning.sabotage_tasks:
			GameDraw.ink_circle(self, Vector2(26 + i * 12, -32), 5.0, UIStyle.YELLOW if i < trap_charge else UIStyle.PAPER_DARK, 2.5, false)
	if affliction != "":
		var spin: float = affliction_left * 6.0
		for i in 3:
			var a: float = spin + i * TAU / 3.0
			GameDraw.ink_circle(self, Vector2(cos(a) * 22.0, -8.0 + sin(a) * 8.0), 4.5, Sabotage.COLORS[affliction], 2.5, false)


func _input(event: InputEvent) -> void:
	note_input(event)


## Anota si este jugador usa mando o teclado (en el 1v1 lo llama `Versus`, que recibe los eventos).
func note_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		# Este jugador usa el mando con su número (J1 = mando 0, J2 = mando 1)
		if event.device == id - 1 and (event is InputEventJoypadButton or absf((event as InputEventJoypadMotion).axis_value) > 0.5):
			uses_pad = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.is_action(act("left")) or event.is_action(act("right")) or event.is_action(act("up")) or event.is_action(act("down")) or event.is_action(act("interact")) or event.is_action(act("cancel")):
			uses_pad = false
