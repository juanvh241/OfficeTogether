extends Node
## Prueba de robustez: teclas al azar de ambos jugadores y pausas, varias partidas seguidas.
##   godot --headless --fixed-fps 60 res://scenes/dev/fuzz_test.tscn

const ACTIONS: Array[String] = ["left", "right", "up", "down", "interact", "cancel"]

var office: Office


func _ready() -> void:
	_run.call_deferred()


func _press_event(action: String, pressed: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)


func _run() -> void:
	var game: Node = get_node("/root/Game")
	game.persist_enabled = false
	Engine.time_scale = 4.0
	var total_frames: int = 0
	for round in 3:
		office = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Office
		add_child(office)
		await get_tree().process_frame
		var frames: int = 0
		while game.state == 1 and frames < 4000:
			frames += 1
			total_frames += 1
			for pid in [1, 2]:
				var a: String = "p%d_%s" % [pid, ACTIONS[randi() % ACTIONS.size()]]
				if randf() < 0.5:
					Input.action_press(a)
				else:
					Input.action_release(a)
			if frames % 500 == 0:
				_press_event("pause", true)
				_press_event("pause", false)
				await get_tree().process_frame
				await get_tree().process_frame
				_press_event("pause", true)
				_press_event("pause", false)
			await get_tree().process_frame
		print("ronda %d: %d cuadros, estado=%d, tiempo=%.0f s" % [round, frames, game.state, game.survived])
		for pid in [1, 2]:
			for a in ACTIONS:
				Input.action_release("p%d_%s" % [pid, a])
		get_tree().paused = false
		office.queue_free()
		await get_tree().process_frame
	Engine.time_scale = 1.0
	print("FUZZ TERMINADO sin caídas (%d cuadros)" % total_frames)
	get_tree().quit()
