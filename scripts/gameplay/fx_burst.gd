class_name FxBurst
extends Node2D
## Ráfaga de partículas simples (chispas, polvo, estrellitas) dibujadas por código.

var _parts: Array[Dictionary] = []
var _gravity: float = 0.0


static func spawn(parent: Node, pos: Vector2, color: Color, count: int = 12, speed: float = 170.0, life: float = 0.5, gravity: float = 260.0) -> void:
	var fx := FxBurst.new()
	fx._gravity = gravity
	parent.add_child(fx)
	fx.global_position = pos
	for i in count:
		var angle: float = randf() * TAU
		var v: float = speed * randf_range(0.4, 1.0)
		fx._parts.append({
			"pos": Vector2.ZERO,
			"vel": Vector2(cos(angle), sin(angle)) * v,
			"life": life * randf_range(0.6, 1.0),
			"max": life,
			"size": randf_range(2.0, 5.0),
			"col": color.lightened(randf_range(-0.1, 0.3)),
		})


func _ready() -> void:
	z_index = 40


func _process(delta: float) -> void:
	var alive: bool = false
	for p in _parts:
		if p["life"] > 0.0:
			p["life"] -= delta
			p["vel"] = (p["vel"] as Vector2) + Vector2(0.0, _gravity * delta)
			p["pos"] = (p["pos"] as Vector2) + (p["vel"] as Vector2) * delta
			alive = true
	queue_redraw()
	if not alive:
		queue_free()


func _draw() -> void:
	for p in _parts:
		if p["life"] > 0.0:
			var t: float = clampf(float(p["life"]) / float(p["max"]), 0.0, 1.0)
			var c: Color = p["col"]
			var r: float = float(p["size"]) * (0.5 + 0.7 * t)
			draw_circle(p["pos"], r + 1.8, Color(UIStyle.INK, t))
			c.a = t
			draw_circle(p["pos"], r, c)
