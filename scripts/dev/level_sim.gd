extends Node
## Simulación de balance con bots que juegan de verdad (mismos minijuegos y reglas):
##   godot --headless --fixed-fps 60 res://scenes/dev/balance_sim.tscn
## Sirve para ver cuánto sobrevive un equipo según su nivel y cómo evoluciona la tensión.

const MAX_SECONDS: float = 480.0
const SPEED: float = 240.0

var game: Node
var office: Office


class Bot:
	var player: Player
	var target: Interactable = null
	var think: float = 0.0
	var reaction: float = 0.6
	var miss_chance: float = 0.0
	var pending_release: String = ""
	var tasks_done: int = 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	Engine.time_scale = 4.0
	var configs: Array[Array] = [
		["2 bots buenos", 2, 0.5, 0.05],
		["2 bots normales", 2, 1.5, 0.20],
		["1 solo bot bueno", 1, 0.5, 0.05],
		["2 bots flojos", 2, 2.5, 0.35],
	]
	var repeats: int = int(OS.get_environment("SIM_REPEATS")) if OS.get_environment("SIM_REPEATS") != "" else 3
	var summary: Array[String] = []
	var only_level: int = int(OS.get_environment("SIM_LEVEL")) - 1 if OS.get_environment("SIM_LEVEL") != "" else -1
	for lvl in game.level_count():
		if only_level >= 0 and lvl != only_level:
			continue
		for c in configs:
			if OS.get_environment("SIM_CONFIG") != "" and not (c[0] as String).contains(OS.get_environment("SIM_CONFIG")):
				continue
			var wins: int = 0
			var pcts: Array[String] = []
			for r in repeats:
				game.play_level(lvl)
				await _simulate("N%d %s (%d/%d)" % [lvl + 1, c[0], r + 1, repeats], c[1], c[2], c[3])
				if game.won:
					wins += 1
					pcts.append("%d%%" % int(game.patience / game.tuning.patience_max * 100.0))
				else:
					pcts.append("perdió a los %s" % game.format_time(game.survived))
			summary.append("NIVEL %d | %s: ganó %d/%d | %s" % [lvl + 1, c[0], wins, repeats, ", ".join(pcts)])
	for s in summary:
		print(s)
	game.play_infinite()
	Engine.time_scale = 1.0
	get_tree().quit()


func _simulate(label: String, bot_count: int, reaction: float, miss: float) -> void:
	if office != null:
		office.queue_free()
		await get_tree().process_frame
	office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
	add_child(office)
	await get_tree().process_frame
	var bots: Array[Bot] = []
	for i in bot_count:
		var b := Bot.new()
		b.player = office.players[i]
		b.reaction = reaction
		b.miss_chance = miss
		bots.append(b)
	for pid in [1, 2]:
		for a in ["left", "right", "up", "down", "interact", "cancel"]:
			Input.action_release("p%d_%s" % [pid, a])
	print("=== %s ===" % label)
	var next_report: float = 10.0
	var angers: Array[int] = [0]
	var anger_cb: Callable = func() -> void: angers[0] += 1
	game.employee_angered.connect(anger_cb)
	var broken_sum: float = 0.0
	var problems_sum: float = 0.0
	var samples: int = 0
	var peak_nodes: int = 0
	while game.state == 1 and game.survived < MAX_SECONDS:
		await get_tree().process_frame
		var dt: float = get_process_delta_time()
		for b in bots:
			_step_bot(b, bots, dt)
		var broken: int = 0
		for m in office.machines:
			if m.state == Machine.State.BROKEN:
				broken += 1
		broken_sum += broken
		problems_sum += office.count_problems()
		samples += 1
		peak_nodes = maxi(peak_nodes, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
		if game.survived >= next_report:
			next_report += 10.0
			var done: int = 0
			for b in bots:
				done += b.tasks_done
			if OS.get_environment("SIM_DEBUG") != "": print("   t=%3ds prod=%3.0f paciencia=%3.0f rotas=%d suciedad=%d empleados=%d enojos=%d tareas=%d modificador=%s nodos=%d" % [
				int(game.survived), game.productivity, game.patience, broken, office.count_problems(), office.employee_count(),
				angers[0], done, str(office.modifiers.is_active()), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	game.employee_angered.disconnect(anger_cb)
	var total_tasks: int = 0
	var total_mistakes: int = 0
	for p in office.players:
		total_tasks += p.repairs + p.cleans
		total_mistakes += p.mistakes
	var ended: String = "PERDIERON" if game.state == 2 else "SIGUEN VIVOS al llegar al tope"
	print("   -> %s a los %s | enojos=%d tareas=%d errores=%d | rotas prom=%.1f problemas prom=%.1f | nodos pico=%d" % [
		ended, game.format_time(game.survived), angers[0], total_tasks, total_mistakes,
		broken_sum / maxf(samples, 1), problems_sum / maxf(samples, 1), peak_nodes])


func _step_bot(b: Bot, bots: Array[Bot], dt: float) -> void:
	var p: Player = b.player
	# Suelta la tecla pulsada en el cuadro anterior
	if b.pending_release != "":
		Input.action_release(b.pending_release)
		b.pending_release = ""
	if p.state == Player.State.BUSY:
		if _task_input(b):
			b.tasks_done += 0
		return
	if b.target != null and not is_instance_valid(b.target):
		b.target = null
	if b.target != null and not b.target.is_available():
		# Se resolvió (o la tomó otro): contamos si fue de este bot
		b.target = null
	if b.target == null:
		b.think -= dt
		if b.think > 0.0:
			return
		b.think = b.reaction
		b.target = _pick_target(b, bots)
		return
	# Caminar hacia el objetivo
	var goal: Vector2 = b.target.global_position
	if b.target is Machine:
		goal = (b.target as Machine).use_point
	var speed: float = SPEED
	p.global_position = p.global_position.move_toward(goal, speed * dt)
	if p.global_position.distance_to(goal) < 6.0 and b.target.occupant == null:
		var before: int = p.repairs + p.cleans
		p.start_task(b.target)
		b.target = null
		b.tasks_done += 1


func _pick_target(b: Bot, bots: Array[Bot]) -> Interactable:
	var taken: Array[Interactable] = []
	for other in bots:
		if other != b and other.target != null:
			taken.append(other.target)
		if other != b and other.player.target != null:
			taken.append(other.player.target)
	var best: Interactable = null
	var best_score: float = INF
	for n in get_tree().get_nodes_in_group("interactable"):
		var it: Interactable = n as Interactable
		if it == null or it.is_queued_for_deletion() or not it.is_available() or it.occupant != null or it in taken:
			continue
		var score: float = b.player.global_position.distance_to(it.global_position)
		if it is Machine:
			score -= 160.0  # arreglar la fuente primero
		if score < best_score:
			best_score = score
			best = it
	return best


## Presiona la tecla que pide el minijuego (con algo de torpeza). Devuelve true si presionó.
func _task_input(b: Bot) -> bool:
	var p: Player = b.player
	var mg: Minigame = p.minigame
	if mg == null or mg._cooldown_left > 0.0 or mg._grace > 0.0:
		return false
	var act: String = ""
	if mg is RepairMinigame:
		var r: RepairMinigame = mg
		var margin: float = 0.04
		if r._marker >= r._zone_start + margin and r._marker <= r._zone_start + game.tuning.repair_zone_width - margin:
			act = "interact"
	elif mg is RepairHoldMinigame:
		var h: RepairHoldMinigame = mg
		if h._pos + h._vel * 0.25 < h._zone_center + h.zone_velocity() * 0.25:
			act = "interact"
	elif mg is CleanMinigame:
		var c: CleanMinigame = mg
		act = CleanMinigame.DIR_NAMES[c._sequence[c._index]]
		if randf() < 0.02:
			act = CleanMinigame.DIR_NAMES[randi() % 4]
	elif mg is CleanScrubMinigame:
		var s: CleanScrubMinigame = mg
		act = CleanScrubMinigame.SIDES[s._expect]
		if randf() < 0.02:
			act = CleanScrubMinigame.SIDES[1 - s._expect]
	elif mg.has_method("bot_action"):
		act = mg.call("bot_action")
	if act == "":
		return false
	# Torpeza: a veces pulsa cuando no debe
	if randf() < b.miss_chance * 0.08:
		act = "interact"
	var full: String = "p%d_%s" % [p.id, act]
	Input.action_press(full)
	b.pending_release = full
	return true
