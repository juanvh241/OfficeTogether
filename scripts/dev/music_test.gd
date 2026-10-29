extends Node
## Prueba de la música de fondo: pistas cargadas en bucle, fundido cruzado y cambio al entrar a la partida:
##   godot --headless --fixed-fps 60 res://scenes/dev/music_test.tscn

var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("OK    " if cond else "FALLA ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_run.call_deferred()


func current_player() -> AudioStreamPlayer:
	var best: AudioStreamPlayer = null
	for p in Sfx._music_players:
		if p.playing and (best == null or p.volume_db > best.volume_db):
			best = p
	return best


func _run() -> void:
	var tree: SceneTree = get_tree()
	var game: Node = get_node("/root/Game")
	game.persist_enabled = false
	for key in Sfx.MUSIC:
		var stream: AudioStream = load(Sfx.MUSIC[key]["path"]) as AudioStream
		check(stream != null and stream.get_length() > 30.0, "la pista '%s' carga y dura más de 30 s (%.0f s)" % [key, stream.get_length() if stream != null else 0.0])
		check(float(Sfx.MUSIC[key]["db"]) <= -12.0 and float(Sfx.MUSIC[key]["db"]) >= -24.0, "el volumen de '%s' es de fondo (%.0f dB)" % [key, Sfx.MUSIC[key]["db"]])
	await get_tree().create_timer(1.6).timeout
	var p: AudioStreamPlayer = current_player()
	check(Sfx._music_key == "menu" and p != null and is_equal_approx(p.volume_db, -15.0), "al abrir el juego suena la música del menú")
	check(p != null and (p.stream as AudioStreamMP3).loop, "la pista está en bucle")
	Sfx.play_music("gameplay")
	await get_tree().create_timer(1.6).timeout
	p = current_player()
	var playing: int = 0
	for q in Sfx._music_players:
		if q.playing:
			playing += 1
	check(Sfx._music_key == "gameplay" and p != null and is_equal_approx(p.volume_db, -18.0) and playing == 1, "pasa a la música de la partida con fundido y la del menú se apaga")
	game.goto_scene(game.MENU_SCENE)
	check(Sfx._music_key == "menu", "al volver a los menús vuelve la música del menú")
	game.goto_scene(game.GAME_SCENE)
	check(Sfx._music_key == "gameplay", "al entrar a la partida suena la de la partida")
	Sfx.play_music("gameplay")
	check(Sfx._music_key == "gameplay", "pedir la misma pista no la reinicia")
	print("RESULTADO: %d fallas" % failures)
	tree.quit(1 if failures > 0 else 0)
