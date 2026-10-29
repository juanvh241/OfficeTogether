extends Node
## Prueba del descuido (desgaste y regeneración de la paciencia) y de la meta de los niveles
## (medidor de productividad, victoria y derrota por tiempo):
##   godot --headless --fixed-fps 60 res://scenes/dev/goal_test.tscn

var failures: int = 0
var game: Node
var office: Office


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func new_office() -> void:
	if is_instance_valid(office):
		office.free()
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	for e in office.employees:
		e._timer = 9999.0
	game.start_run()
	await frames(3)


func clear_problems() -> void:
	for m in office.machines:
		m.state = Machine.State.OK
		m.broken_age = 0.0
	for n in get_tree().get_nodes_in_group("mess"):
		n.remove_from_group("mess")
		n.queue_free()
	await frames(2)


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false

	# --- A) Descuido en el modo infinito ------------------------------------------------------
	game.play_infinite()
	await new_office()
	var t: GameTuning = game.tuning
	game.patience = 50.0
	game._since_anger = 100.0
	await clear_problems()
	var before: float = game.patience
	await frames(60)
	check(game.patience > before + 0.8, "sin problemas la paciencia se regenera normal (+%.1f en 1 s)" % (game.patience - before))
	office.machines[0].break_down()
	office.machines[0].broken_age = 0.0
	game.patience = 50.0
	await frames(60)
	check(game.patience <= 50.0 + t.regen_per_second * t.regen_with_problems_scale * 1.2, "con un problema activo casi no se regenera (%.2f)" % game.patience)
	office.machines[0].broken_age = t.neglect_delay + 1.0
	game._since_anger = 0.0
	game.patience = 80.0
	await frames(120)
	check(game.patience < 80.0 - t.neglect_drain_per_second * 1.2, "un problema descuidado desgasta la paciencia (%.1f)" % game.patience)
	var after_one: float = 80.0 - game.patience
	for m in office.machines:
		m.break_down()
		m.broken_age = t.neglect_delay + 1.0
	game._since_anger = 0.0
	game.patience = 80.0
	await frames(120)
	var after_many: float = 80.0 - game.patience
	check(after_many > after_one and after_many <= t.neglect_drain_cap * 2.2, "con más problemas el desgaste es mayor pero tiene tope (%.1f vs %.1f)" % [after_many, after_one])

	# --- B) Meta de los niveles ------------------------------------------------------------------
	game.play_level(0)
	await new_office()
	var lv: LevelData = game.level
	var gain: float = 100.0 / lv.duration
	check(game.productivity < 1.0 and game.goal_time_limit() == lv.duration * lv.time_limit_factor, "el nivel arranca con productividad 0 y un tiempo máximo (%.0f s)" % game.goal_time_limit())
	await clear_problems()
	await frames(120)
	check(absf(game.productivity - gain * 2.0) < gain * 0.6, "con la oficina sana sube al ritmo del nivel (%.1f en 2 s, esperado %.1f)" % [game.productivity, gain * 2.0])
	office.machines[0].break_down()
	office.machines[0].broken_age = lv.goal_grace + 1.0
	var frozen_from: float = game.productivity
	await frames(120)
	check(game.productivity < frozen_from + gain * 2.0 * 0.6, "con un problema sin atender se frena (%.1f → %.1f)" % [frozen_from, game.productivity])
	for m in office.machines:
		m.break_down()
		m.broken_age = lv.goal_grace + 1.0
	game.productivity = 40.0
	await frames(180)
	check(game.productivity < 40.0 and game.productivity >= 40.0 - 0.5 * gain * 3.3, "con varios problemas retrocede, pero despacio (%.1f)" % game.productivity)
	check(game.state == 1, "y todavía no se perdió")

	# Victoria al llenar
	await clear_problems()
	game.productivity = 99.8
	await frames(40)
	check(game.state == 2 and game.won, "al llenar la productividad se gana el nivel")

	# Derrota por tiempo
	game.play_level(0)
	await new_office()
	game.survived = game.goal_time_limit() - 0.2
	game.productivity = 30.0
	await frames(30)
	check(game.state == 2 and not game.won and game.time_up, "si se acaba el tiempo sin llenarla se pierde por tiempo")

	# Perder por paciencia no es "tiempo"
	game.play_level(0)
	await new_office()
	game.patience = 1.0
	game.register_anger()
	await frames(5)
	check(game.state == 2 and not game.won and not game.time_up, "perder por paciencia no se marca como falta de tiempo")

	# El infinito no usa la meta
	game.play_infinite()
	await new_office()
	await clear_problems()
	await frames(60)
	check(game.productivity == 0.0 and game.state == 1, "el modo infinito no usa la productividad")

	game.play_infinite()
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
