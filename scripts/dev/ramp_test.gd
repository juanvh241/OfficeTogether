extends Node
## Prueba de la sobrecarga (efecto inmediato) y de la rampa de dificultad del modo infinito:
##   godot --headless --fixed-fps 60 res://scenes/dev/ramp_test.tscn

var failures: int = 0
var game: Node


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func broken_count(office: Office) -> int:
	var n: int = 0
	for m in office.machines:
		if m.state == Machine.State.BROKEN:
			n += 1
	return n


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false

	# --- La rampa sigue subiendo mucho después del minuto 6 -----------------------------
	game.play_infinite()
	var t: GameTuning = game.tuning
	var speeds: Array[float] = []
	var waits: Array[float] = []
	var mess: Array[float] = []
	var anger: Array[float] = []
	var interval: Array[float] = []
	var brk: Array[int] = []
	var director := Director.new()
	for minutes in [2, 5, 7, 9, 12, 20]:
		game.survived = minutes * 60.0
		speeds.append(game.employee_speed_now())
		waits.append(game.work_wait_scale())
		mess.append(game.mess_interval_scale())
		anger.append(game.anger_penalty_now())
		interval.append(game.modifier_interval_now())
		brk.append(director.max_broken(game.survived))
	director.free()
	check(speeds[3] > speeds[2] and speeds[2] > speeds[1], "la velocidad de los empleados sigue subiendo pasados los 6 minutos (%.0f → %.0f → %.0f)" % [speeds[1], speeds[2], speeds[3]])
	check(waits[3] < waits[2] and mess[3] < mess[2] and anger[3] > anger[2], "las esperas, las manchas y los enojos siguen endureciéndose a los 9 minutos")
	check(interval[4] < interval[1], "los eventos vienen más seguido con el tiempo (%.0f s → %.0f s)" % [interval[1], interval[4]])
	check(brk[0] == 3 and brk[1] == 4 and brk[3] == 5, "más máquinas rotas a la vez: 3 → 4 → 5 (%s)" % str(brk))
	check(speeds[5] == speeds[4] and brk[5] == brk[4], "hay topes: pasado el minuto 12 no se descontrola")
	check(speeds[5] <= t.employee_speed * 2.01 and anger[5] <= t.anger_penalty * 1.61, "los topes son los esperados (velocidad ×2, enojo ×1,6)")

	# --- Los niveles no cambian (no tienen rampa) -------------------------------------------
	game.play_level(0)
	game.survived = 600.0
	check(not game.ramp_active() and game.mess_interval_scale() == 1.0 and is_equal_approx(game.anger_penalty_now(), game.tuning.anger_penalty) and game.modifier_interval_now() == game.tuning.modifier_interval, "los niveles no usan la rampa del infinito")

	# --- Sobrecarga: efecto inmediato ----------------------------------------------------------
	game.play_infinite()
	var office: Office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	var dir: Director = null
	for c in office.get_children():
		if c is Modifiers:
			c.set_process(false)
		if c is Director:
			dir = c
	await frames(3)
	game.survived = 10.0
	# Ya hay una máquina rota (el tope de la primera fase es 1) y el temporizador está lejos
	office.machines[0].break_down()
	office.machines[0].broken_age = 0.0
	dir._break_timer = 30.0
	dir._since_break = 0.0
	await frames(120)
	check(broken_count(office) == 1, "sin sobrecarga el tope de la primera fase se respeta (%d rotas)" % broken_count(office))
	game.overload = true
	office.machines[0]._mess_timer = 6.0
	await frames(150)
	check(broken_count(office) >= 2, "al empezar la sobrecarga se rompe otra máquina enseguida, aun con el temporizador lejos (%d rotas)" % broken_count(office))
	var messes: int = get_tree().get_nodes_in_group("mess").size() + get_tree().get_nodes_in_group("thrown").size()
	var thrown: int = 0
	for n in office.get_children():
		if n is ThrownPaper:
			thrown += 1
	check(messes + thrown >= 1, "y las máquinas rotas ensucian ya, sin esperar su temporizador (%d)" % (messes + thrown))
	game.overload = false

	game.play_infinite()
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
