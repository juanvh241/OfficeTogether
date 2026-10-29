class_name DeskBackground
extends Control
## Fondo animado: un escritorio de oficina visto desde arriba, con objetos de los 2000
## (disquete, CD, grapadora, taza, lápiz) y papeles que flotan despacio.
## La hoja grande de la derecha es el lugar reservado para la ilustración definitiva.

const BASE: Color = Color(0.13, 0.43, 0.43)
const SHADOW: Color = Color(0.04, 0.20, 0.22)

## En el menú principal la hoja grande se reemplaza por la ilustración de los jugadores.
var with_sheet: bool = true
var _time: float = 0.0
var _objects: Array[Dictionary] = []
var _papers: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	_objects = [
		{"kind": "sheet", "pos": Vector2(900, 360), "rot": 5.0, "sway": 5.0},
		{"kind": "note", "pos": Vector2(1190, 560), "rot": 9.0, "sway": 3.0},
		{"kind": "floppy", "pos": Vector2(640, 110), "rot": -12.0, "sway": 6.0},
		{"kind": "mug", "pos": Vector2(1160, 120), "rot": 0.0, "sway": 4.0},
		{"kind": "pencil", "pos": Vector2(1010, 640), "rot": -24.0, "sway": 5.0},
		{"kind": "cd", "pos": Vector2(690, 610), "rot": 0.0, "sway": 7.0},
		{"kind": "stapler", "pos": Vector2(1215, 330), "rot": 84.0, "sway": 3.0},
	]
	for o in _objects:
		o["phase"] = rng.randf() * TAU
	for i in 9:
		_papers.append({
			"pos": Vector2(rng.randf_range(0, 1280), rng.randf_range(0, 720)),
			"vel": Vector2(rng.randf_range(-26, -12), rng.randf_range(-16, -6)),
			"rot": rng.randf_range(0, TAU),
			"spin": rng.randf_range(-0.5, 0.5),
			"scale": rng.randf_range(0.7, 1.2),
		})


func _process(delta: float) -> void:
	_time += delta
	for p in _papers:
		p["pos"] = (p["pos"] as Vector2) + (p["vel"] as Vector2) * delta
		p["rot"] = float(p["rot"]) + float(p["spin"]) * delta
		var pos: Vector2 = p["pos"]
		if pos.x < -60 or pos.y < -60:
			p["pos"] = Vector2(randf_range(700, 1340), randf_range(740, 820))
	queue_redraw()


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, Vector2(1280, 720))
	draw_rect(area, BASE)
	for i in range(-6, 24):
		draw_line(Vector2(i * 64.0, -20), Vector2(i * 64.0 + 740.0, 720), Color(1, 1, 1, 0.045), 26.0)
	for o in _objects:
		if not with_sheet:
			continue
		var sway: Vector2 = Vector2(sin(_time * 0.8 + float(o["phase"])), cos(_time * 0.6 + float(o["phase"]))) * float(o["sway"])
		var pos: Vector2 = (o["pos"] as Vector2) + sway
		var rot: float = deg_to_rad(float(o["rot"]) + sin(_time * 0.5 + float(o["phase"])) * 1.2)
		_draw_object(String(o["kind"]), pos, rot)
	for p in _papers:
		draw_set_transform(p["pos"], p["rot"], Vector2.ONE * float(p["scale"]))
		draw_rect(Rect2(-14, -18, 28, 36), Color(0.99, 0.95, 0.85, 0.9))
		draw_rect(Rect2(-14, -18, 28, 36), Color(UIStyle.INK, 0.8), false, 3.0)
		draw_line(Vector2(-8, -6), Vector2(8, -6), Color(UIStyle.INK, 0.4), 2.0)
		draw_line(Vector2(-8, 2), Vector2(8, 2), Color(UIStyle.INK, 0.4), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_vignette()


func _draw_vignette() -> void:
	var dark: Color = Color(UIStyle.INK, 0.55)
	var clear: Color = Color(UIStyle.INK, 0.0)
	var t: float = 150.0
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, t), Vector2(0, t)]), PackedColorArray([dark, dark, clear, clear]))
	draw_polygon(PackedVector2Array([Vector2(0, 720 - t), Vector2(1280, 720 - t), Vector2(1280, 720), Vector2(0, 720)]), PackedColorArray([clear, clear, dark, dark]))
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(t, 0), Vector2(t, 720), Vector2(0, 720)]), PackedColorArray([dark, clear, clear, dark]))
	draw_polygon(PackedVector2Array([Vector2(1280 - t, 0), Vector2(1280, 0), Vector2(1280, 720), Vector2(1280 - t, 720)]), PackedColorArray([clear, dark, dark, clear]))


func _draw_object(kind: String, pos: Vector2, rot: float) -> void:
	# Primero la sombra dura desplazada, después el objeto
	draw_set_transform(pos + Vector2(9, 12), rot, Vector2.ONE)
	_shape(kind, true)
	draw_set_transform(pos, rot, Vector2.ONE)
	_shape(kind, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _outlined(rect: Rect2, fill: Color, shadow: bool, width: float = 5.0) -> void:
	if shadow:
		draw_rect(rect, SHADOW)
		return
	draw_rect(rect, fill)
	draw_rect(rect, UIStyle.INK, false, width)


func _shape(kind: String, shadow: bool) -> void:
	match kind:
		"sheet":
			_outlined(Rect2(-215, -270, 430, 540), UIStyle.PAPER, shadow)
			if not shadow:
				draw_rect(Rect2(-215, -270, 430, 70), UIStyle.TEAL.lightened(0.1))
				draw_rect(Rect2(-215, -270, 430, 70), UIStyle.INK, false, 5.0)
				for i in 11:
					var y: float = -160.0 + i * 38.0
					var len: float = 350.0 if i % 4 != 3 else 220.0
					draw_line(Vector2(-175, y), Vector2(-175 + len, y), Color(UIStyle.INK, 0.22), 4.0)
				draw_line(Vector2(-190, -200), Vector2(-190, 265), Color(UIStyle.RED, 0.5), 3.0)
				draw_arc(Vector2(100, 150), 52.0, 0.2, TAU - 0.5, 28, Color(0.55, 0.32, 0.15, 0.55), 8.0)
		"note":
			_outlined(Rect2(-70, -70, 140, 140), UIStyle.YELLOW, shadow)
			if not shadow:
				draw_line(Vector2(-44, -28), Vector2(40, -28), Color(UIStyle.INK, 0.55), 5.0)
				draw_line(Vector2(-44, 2), Vector2(26, 2), Color(UIStyle.INK, 0.55), 5.0)
				draw_line(Vector2(-44, 32), Vector2(44, 32), Color(UIStyle.INK, 0.55), 5.0)
		"floppy":
			_outlined(Rect2(-48, -48, 96, 96), UIStyle.BLUE, shadow)
			if not shadow:
				_outlined(Rect2(-24, -48, 48, 30), Color(0.82, 0.86, 0.9), false, 4.0)
				_outlined(Rect2(-32, 6, 64, 42), UIStyle.PAPER, false, 4.0)
				draw_line(Vector2(-22, 22), Vector2(22, 22), Color(UIStyle.INK, 0.5), 3.0)
		"mug":
			if shadow:
				draw_circle(Vector2.ZERO, 54.0, SHADOW)
				return
			draw_arc(Vector2(52, 0), 24.0, -PI / 2.0, PI / 2.0, 14, UIStyle.INK, 14.0)
			draw_arc(Vector2(52, 0), 24.0, -PI / 2.0, PI / 2.0, 14, UIStyle.ORANGE, 6.0)
			draw_circle(Vector2.ZERO, 54.0, UIStyle.INK)
			draw_circle(Vector2.ZERO, 49.0, UIStyle.ORANGE)
			draw_circle(Vector2.ZERO, 36.0, UIStyle.INK)
			draw_circle(Vector2.ZERO, 32.0, Color(0.42, 0.24, 0.12))
			draw_arc(Vector2(-8, -8), 16.0, 3.5, 5.2, 8, Color(1, 1, 1, 0.35), 4.0)
		"pencil":
			if shadow:
				draw_rect(Rect2(-130, -15, 260, 30), SHADOW)
				return
			_outlined(Rect2(-130, -15, 190, 30), UIStyle.YELLOW, false, 4.0)
			_outlined(Rect2(-150, -15, 22, 30), UIStyle.PINK, false, 4.0)
			_outlined(Rect2(-130, -15, 18, 30), Color(0.75, 0.78, 0.82), false, 4.0)
			var tip := PackedVector2Array([Vector2(60, -15), Vector2(112, 0), Vector2(60, 15)])
			draw_colored_polygon(tip, Color(0.95, 0.78, 0.55))
			draw_polyline(PackedVector2Array([Vector2(60, -15), Vector2(112, 0), Vector2(60, 15)]), UIStyle.INK, 4.0)
			draw_colored_polygon(PackedVector2Array([Vector2(98, -4), Vector2(112, 0), Vector2(98, 4)]), UIStyle.INK)
		"cd":
			if shadow:
				draw_circle(Vector2.ZERO, 60.0, SHADOW)
				return
			draw_circle(Vector2.ZERO, 60.0, UIStyle.INK)
			draw_circle(Vector2.ZERO, 55.0, Color(0.86, 0.92, 0.97))
			draw_arc(Vector2.ZERO, 40.0, 0.4, 1.6, 12, Color(0.95, 0.6, 0.85, 0.7), 8.0)
			draw_arc(Vector2.ZERO, 40.0, 3.5, 4.7, 12, Color(0.5, 0.85, 0.95, 0.7), 8.0)
			draw_circle(Vector2.ZERO, 15.0, UIStyle.INK)
			draw_circle(Vector2.ZERO, 11.0, BASE)
		"stapler":
			_outlined(Rect2(-85, -22, 170, 44), UIStyle.RED, shadow)
			if not shadow:
				_outlined(Rect2(-85, -34, 150, 22), UIStyle.RED.darkened(0.2), false, 4.0)
				draw_line(Vector2(-60, 0), Vector2(40, 0), Color(1, 1, 1, 0.35), 4.0)
