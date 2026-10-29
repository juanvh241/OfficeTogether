extends Node
## Prueba del minijuego "Reparar: mantener en verde" (estilo Stardew):
##   godot --headless --fixed-fps 60 res://scenes/dev/hold_test.tscn
## Reglas: tocar los bordes NO pierde; solo se pierde si la barra de progreso se vacía.

var failures: int = 0
var game: Node
var office: Office
var p1: Player
var machine: Machine


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	_run.call_deferred()


## Arranca una reparación de la variante "mantener en verde" y devuelve el minijuego.
func start_hold() -> RepairHoldMinigame:
	machine.break_down()
	machine.state = Machine.State.BROKEN
	p1.global_position = machine.global_position + Vector2(0, -50)
	p1.state = Player.State.FREE
	p1.target = null
	p1.minigame = null
	machine.occupant = null
	Machine.force_variant = 1
	p1.start_task(machine)
	await frames(30)
	return p1.minigame as RepairHoldMinigame


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	game.play_infinite()
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	for c in office.get_children():
		if c is Director or c is Modifiers:
			c.set_process(false)
	await frames(3)
	p1 = office.players[0]
	machine = office.machines[0]
	var t: GameTuning = game.tuning

	# 1) Sin tocar nada: el punto cae al principio y NO se pierde por tocar el borde
	var mg: RepairHoldMinigame = await start_hold()
	check(mg != null, "arranca el minijuego de mantener en verde")
	mg._restart()
	check(is_equal_approx(mg._progress, t.repair_hold_start), "la barra empieza al %d %%" % int(t.repair_hold_start * 100.0))
	var mistakes_before: int = p1.mistakes
	var touch_time: float = -1.0
	var fail_time: float = -1.0
	var progress_at_touch: float = 0.0
	var mistakes_at_touch: int = -1
	var elapsed: float = 0.0
	while elapsed < 12.0 and fail_time < 0.0:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		if mg._pos <= 0.0 and touch_time < 0.0:
			touch_time = elapsed
			progress_at_touch = mg._progress
			mistakes_at_touch = p1.mistakes
		if mg._cooldown_left > 0.0:
			fail_time = elapsed
	check(touch_time >= 0.0, "sin tocar nada, el punto llega al principio")
	check(progress_at_touch > 0.05 and mistakes_at_touch == mistakes_before, "al tocar el borde la barra todavía tiene progreso y no se perdió (%.0f %%)" % (progress_at_touch * 100.0))
	check(fail_time - touch_time > 0.3, "se pierde recién después, cuando la barra se vacía (%.1f s más tarde)" % (fail_time - touch_time))
	check(mg._progress <= 0.0 and p1.mistakes == mistakes_before + 1, "la derrota ocurre con la barra en 0 (errores +%d)" % (p1.mistakes - mistakes_before))

	# 2) Tras perder, se reinicia sola y se puede ganar manteniendo el punto en el verde
	while mg._cooldown_left > 0.0:
		await get_tree().process_frame
	check(absf(mg._progress - t.repair_hold_start) < 0.01, "tras el cooldown se reinicia la barra")
	var guard: int = 0
	var key: String = "p1_interact"
	while machine.state == Machine.State.BROKEN and guard < 1800 and p1.state == Player.State.BUSY:
		guard += 1
		var m2: RepairHoldMinigame = p1.minigame as RepairHoldMinigame
		if m2 == null:
			break
		if m2._pos + m2._vel * 0.25 < m2._zone_center + m2.zone_velocity() * 0.25:
			Input.action_press(key)
		else:
			Input.action_release(key)
		await get_tree().process_frame
	Input.action_release(key)
	check(machine.state == Machine.State.OK, "manteniendo el punto en el verde se repara la máquina")

	# 3) Apretar todo el tiempo (el punto pega en el borde de arriba) tampoco pierde al instante
	mg = await start_hold()
	mistakes_before = p1.mistakes
	Input.action_press(key)
	var top_touched: bool = false
	var mistakes_when_touched: int = -1
	for i in 150:
		await get_tree().process_frame
		if mg._pos >= 1.0 and not top_touched:
			top_touched = true
			mistakes_when_touched = p1.mistakes
	Input.action_release(key)
	check(top_touched, "apretando siempre, el punto llega al borde de arriba")
	check(mistakes_when_touched == mistakes_before, "tocar el borde de arriba tampoco hace perder")
	check(mg._pos >= 0.0 and mg._pos <= 1.0, "el punto nunca se sale de la barra")
	p1.cancel_task()

	# 4) El rebote es suave: la velocidad tras el choque es menor que antes
	mg = await start_hold()
	mg._pos = 0.02
	mg._vel = -0.9
	mg._tick(0.05)
	check(mg._pos == 0.0 and mg._vel > 0.0 and mg._vel < 0.9 * t.repair_hold_bounce + 0.05, "rebota suave en el borde (vel %.2f)" % mg._vel)
	p1.cancel_task()

	# 5) Un jugador con reflejos lentos (decide con lo que vio hace 0,15 s) también puede ganar
	var wins: int = 0
	for attempt in 3:
		mg = await start_hold()
		var history: Array[Vector3] = []
		var secs: float = 0.0
		while machine.state == Machine.State.BROKEN and p1.state == Player.State.BUSY and secs < 20.0:
			var cur: RepairHoldMinigame = p1.minigame as RepairHoldMinigame
			if cur == null:
				break
			history.append(Vector3(cur._pos, cur._vel, cur._zone_center + cur.zone_velocity() * 0.25))
			var seen: Vector3 = history[maxi(history.size() - 10, 0)]
			if seen.x + seen.y * 0.25 < seen.z:
				Input.action_press(key)
			else:
				Input.action_release(key)
			await get_tree().process_frame
			secs += get_process_delta_time()
		Input.action_release(key)
		if machine.state == Machine.State.OK:
			wins += 1
			machine.break_down()
		else:
			p1.cancel_task()
	check(wins >= 2, "con reflejos lentos (0,15 s) también se puede ganar (%d de 3 intentos)" % wins)

	# 6) La franja verde se mueve, suave y sin salirse de la barra
	mg = await start_hold()
	var half: float = t.repair_hold_zone_width / 2.0
	var min_center: float = 1.0
	var max_center: float = 0.0
	var max_step: float = 0.0
	var prev_center: float = mg._zone_center
	var seconds: float = 0.0
	while seconds < 10.0:
		mg._progress = 0.5
		if mg._pos + mg._vel * 0.25 < mg._zone_center + mg.zone_velocity() * 0.25:
			Input.action_press(key)
		else:
			Input.action_release(key)
		await get_tree().process_frame
		var dt: float = get_process_delta_time()
		seconds += dt
		min_center = minf(min_center, mg._zone_center)
		max_center = maxf(max_center, mg._zone_center)
		max_step = maxf(max_step, absf(mg._zone_center - prev_center) / maxf(dt, 0.0001))
		prev_center = mg._zone_center
	Input.action_release(key)
	check(max_center - min_center > 0.15, "la franja verde se mueve por la barra (recorrió %.2f)" % (max_center - min_center))
	check(min_center >= half - 0.001 and max_center <= 1.0 - half + 0.001, "la franja nunca se sale de la barra (%.2f a %.2f)" % [min_center, max_center])
	check(max_step <= t.repair_hold_zone_speed * 1.05, "se desliza suave, sin saltos (%.2f barras/s)" % max_step)
	p1.cancel_task()

	# 7) Con velocidad 0 la franja queda quieta (por si el equipo la quiere fija)
	var saved_speed: float = t.repair_hold_zone_speed
	t.repair_hold_zone_speed = 0.0
	mg = await start_hold()
	var start_center: float = mg._zone_center
	for i in 240:
		mg._progress = 0.5
		await get_tree().process_frame
	check(is_equal_approx(mg._zone_center, start_center), "con velocidad 0 la franja no se mueve")
	t.repair_hold_zone_speed = saved_speed
	p1.cancel_task()

	# 8) La franja es angosta, arranca lejos del punto (no regala progreso) y no se queda parada
	check(is_equal_approx(t.repair_hold_zone_width, 0.30), "la franja tiene el ancho original (%.2f de la barra)" % t.repair_hold_zone_width)
	check(t.repair_hold_zone_speed >= 0.33, "la franja es más rápida que antes (0,30) (%.2f barras/s)" % t.repair_hold_zone_speed)
	mg = await start_hold()
	var overlaps_start: int = 0
	for i in 200:
		mg._restart()
		var zr: Vector2 = mg.zone_range()
		if mg._pos >= zr.x and mg._pos <= zr.y:
			overlaps_start += 1
	check(overlaps_start == 0, "la franja nunca arranca sobre el punto, ni en el medio (%d de 200)" % overlaps_start)
	mg._restart()
	var progress_before: float = mg._progress
	mg._tick(0.05)
	check(mg._progress < progress_before, "al empezar la barra no sube sola (arranca afuera de la franja)")
	var still_frames: int = 0
	var total_frames: int = 0
	var last_center: float = mg._zone_center
	for i in 600:
		mg._progress = 0.5
		mg._move_zone(1.0 / 60.0, t)
		total_frames += 1
		if absf(mg._zone_center - last_center) < 0.00001:
			still_frames += 1
		last_center = mg._zone_center
	check(still_frames < total_frames * 0.03, "la franja no frena casi nunca (%d de %d cuadros quieta)" % [still_frames, total_frames])
	p1.cancel_task()

	Machine.force_variant = -1
	print("RESULTADO: %d fallas" % failures)
	get_tree().quit(1 if failures > 0 else 0)
