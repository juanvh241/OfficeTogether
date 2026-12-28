class_name RepairCoopMinigame
extends Minigame
## Reparar entre los dos (servidor): cada uno tiene su panel, pero comparten el arreglo.
## Tienen que apretar interactuar por turnos, uno y uno. Apretar fuera de turno hace retroceder
## y si se acaba el tiempo se reinicia. Mientras haya uno solo, espera a su compañero.

var machine: Machine
var _clock: float = 0.0


func _init() -> void:
	title = Lang.t("mg.repair_coop")
	accent = UIStyle.PINK


func _restart() -> void:
	if machine != null and _is_leader():
		machine.reset_coop()


## El primero que llegó lleva la cuenta del tiempo (así no corre dos veces).
func _is_leader() -> bool:
	return machine.occupant == player


func _tick(delta: float) -> void:
	_clock += delta
	if not machine.has_crew():
		return
	if _is_leader():
		machine.coop_time -= delta
		if machine.coop_time <= 0.0:
			_fail_both()
			return
	if not Input.is_action_just_pressed(player.act("interact")):
		return
	if machine.coop_turn != player.id:
		machine.coop_count = maxi(machine.coop_count - 1, 0)
		player.register_mistake()
		return
	var mate: Player = machine.crewmate_of(player)
	machine.coop_count += 1
	machine.coop_turn = mate.id
	Sfx.play("tick", 0.8 + machine.coop_count * 0.06)
	if machine.coop_count >= Game.tuning.repair_coop_count:
		if is_instance_valid(mate.minigame):
			mate.minigame.succeed()
		succeed()


func _fail_both() -> void:
	var mate: Player = machine.crewmate_of(player)
	fail()
	if is_instance_valid(mate.minigame):
		mate.minigame.fail()


func _draw_content() -> void:
	if not machine.has_crew():
		var dots: String = ".".repeat(1 + int(_clock * 2.5) % 3)
		draw_text(Lang.t("mg.coop_wait") + dots, Vector2(0, 8), 20, UIStyle.INK)
		return
	var my_turn: bool = machine.coop_turn == player.id
	var mate: Player = machine.crewmate_of(player)
	var turn_color: Color = player.body_color if my_turn else mate.body_color
	var text: String = Lang.t("mg.coop_now") % player.key_label("interact") if my_turn else Lang.t("mg.coop_mate")
	if my_turn:
		draw_rect(Rect2(-100, -13, 200, 27), Color(turn_color, 0.55))
	draw_text(text, Vector2(0, 0), 21 if my_turn else 17, UIStyle.INK if my_turn else Color(UIStyle.INK, 0.6))
	draw_bar(Rect2(-100, 19, 200, 12), float(machine.coop_count) / Game.tuning.repair_coop_count, UIStyle.GREEN)
	draw_bar(Rect2(-100, 36, 200, 7), machine.coop_time / Game.tuning.repair_coop_time, accent)


## Qué tecla apretaría un bot ahora (para pruebas y simulaciones).
func bot_action() -> String:
	return "interact" if machine.has_crew() and machine.coop_turn == player.id else ""
