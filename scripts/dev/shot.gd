extends Node
## Captura de pantalla de una escena (necesita ventana, no --headless):
##   SHOT_SCENE=res://scenes/ui/main_menu.tscn SHOT_OUT=C:/tmp/menu.png SHOT_FRAMES=90 godot --path . res://scenes/dev/shot.tscn

func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	get_node("/root/Game").persist_enabled = false
	var lvl: String = OS.get_environment("SHOT_LEVEL")
	if lvl != "":
		get_node("/root/Game").play_level(int(lvl))
	elif OS.get_environment("SHOT_SCENE").ends_with("game.tscn"):
		get_node("/root/Game").play_infinite()
	var path: String = OS.get_environment("SHOT_SCENE")
	if path == "":
		path = "res://scenes/ui/main_menu.tscn"
	var scene: Node = (load(path) as PackedScene).instantiate()
	add_child(scene)
	if OS.get_environment("SHOT_PREP") != "":
		var off: Office = scene as Office
		get_node("/root/Game").survived = 100.0
		await get_tree().process_frame
		off.spawn_employee()
		for m in off.machines:
			m.active = (m == off.machines[0])
		off.employees[0]._timer = 0.1
		while off.employees[0].state != Employee.State.PREPARING:
			await get_tree().process_frame
		for i in 8:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_OUT"))
		get_tree().quit()
		return
	var frames: int = int(OS.get_environment("SHOT_FRAMES")) if OS.get_environment("SHOT_FRAMES") != "" else 90
	for i in frames:
		await get_tree().process_frame
	var out: String = OS.get_environment("SHOT_OUT")
	if out == "":
		out = "user://shot.png"
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
