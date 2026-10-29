extends Node
## Simulación de "no hacer nada": los jugadores no tocan nada y se mide cuánto aguanta el juego.
##   godot --headless --fixed-fps 60 res://scenes/dev/idle_sim.tscn
## Sirve para ver si la dificultad obliga a jugar (si aguanta todo el nivel sin tocar nada, hay un problema).

const MAX_SECONDS: float = 600.0
const REPEATS: int = 3

var game: Node
var angers: int = 0
var min_patience: float = 100.0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	game = get_node("/root/Game")
	game.persist_enabled = false
	game.employee_angered.connect(func() -> void: angers += 1)
	Engine.time_scale = 8.0
	var summary: Array[String] = []
	var modes: Array[int] = [-1]
	for i in game.level_count():
		modes.append(i)
	for mode in modes:
		var label: String = "INFINITO" if mode < 0 else "NIVEL %d" % (mode + 1)
		var results: Array[String] = []
		for r in REPEATS:
			if mode < 0:
				game.play_infinite()
			else:
				game.play_level(mode)
			game.start_run()
			var office: Office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
			add_child(office)
			angers = 0
			min_patience = 100.0
			await get_tree().process_frame
			while game.state == 1 and game.survived < MAX_SECONDS:
				await get_tree().process_frame
				min_patience = minf(min_patience, game.patience)
			var outcome: String
			if game.state == 2 and game.won:
				outcome = "GANÓ sin tocar nada (%d enojos, paciencia mínima %d%%)" % [angers, int(min_patience)]
			elif game.state == 2:
				outcome = "perdió a los %s (%d enojos)" % [game.format_time(game.survived), angers]
			else:
				outcome = "SIGUE VIVO a los %s (%d enojos, paciencia mínima %d%%)" % [game.format_time(game.survived), angers, int(min_patience)]
			results.append(outcome)
			print("%s (%d/%d): %s" % [label, r + 1, REPEATS, outcome])
			office.free()
		summary.append("%s -> %s" % [label, " | ".join(results)])
	print("=== RESUMEN SIN TOCAR NADA ===")
	for s in summary:
		print(s)
	game.play_infinite()
	Engine.time_scale = 1.0
	get_tree().quit()
