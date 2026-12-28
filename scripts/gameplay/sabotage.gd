class_name Sabotage
extends Node2D
## Modo sabotaje: trampas que un jugador le tira al otro. Este nodo es la trampa en vuelo:
## persigue al rival y le aplica el efecto al llegar.

const KEYS: Array[String] = ["sab.banana", "sab.glue", "sab.dizzy", "sab.stapler"]
const COLORS: Dictionary = {
	"sab.banana": UIStyle.YELLOW,
	"sab.glue": UIStyle.GREEN,
	"sab.dizzy": Color(0.8, 0.6, 1.0),
	"sab.stapler": UIStyle.RED,
}
const FLIGHT_TIME: float = 0.45

## Solo para pruebas: fuerza una trampa concreta. "" = al azar.
static var force_key: String = ""

var key: String = ""
var target: Player = null
var _from: Vector2 = Vector2.ZERO
var _t: float = 0.0


static func pick() -> String:
	return force_key if force_key != "" else KEYS.pick_random()


static func duration(sabotage_key: String) -> float:
	match sabotage_key:
		"sab.banana":
			return Game.tuning.sabotage_banana_time
		"sab.glue":
			return Game.tuning.sabotage_glue_time
		"sab.dizzy":
			return Game.tuning.sabotage_dizzy_time
	return Game.tuning.sabotage_stapler_time


static func throw(from: Player, to: Player, sabotage_key: String) -> void:
	var s := Sabotage.new()
	s.key = sabotage_key
	s.target = to
	s._from = from.global_position
	from.get_parent().add_child(s)
	s.global_position = s._from
	Sfx.play("throw", 1.3)


func _ready() -> void:
	z_index = 35


func _process(delta: float) -> void:
	_t += delta / FLIGHT_TIME
	if not is_instance_valid(target):
		queue_free()
		return
	if _t >= 1.0:
		target.suffer(key)
		queue_free()
		return
	global_position = _from.lerp(target.global_position, _t) + Vector2(0, -sin(_t * PI) * 70.0)
	queue_redraw()


func _draw() -> void:
	icon(self, key, Vector2.ZERO, 1.3)


## Ícono redondo de una trampa.
static func icon(ci: CanvasItem, sabotage_key: String, center: Vector2, scale: float = 1.0) -> void:
	GameDraw.ink_circle(ci, center, 13.0 * scale, UIStyle.PAPER, 3.0, false)
	ci.draw_set_transform(center, 0.0, Vector2(scale, scale))
	var color: Color = COLORS[sabotage_key]
	match sabotage_key:
		"sab.banana":
			ci.draw_arc(Vector2(1, -5), 9.0, 0.25, PI - 0.25, 12, UIStyle.INK, 7.5)
			ci.draw_arc(Vector2(1, -5), 9.0, 0.35, PI - 0.35, 12, color, 4.0)
		"sab.glue":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -10), Vector2(7, 3), Vector2(-7, 3)]), UIStyle.INK)
			ci.draw_circle(Vector2(0, 3), 7.5, UIStyle.INK)
			ci.draw_circle(Vector2(0, 3), 5.2, color)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -6), Vector2(4, 2), Vector2(-4, 2)]), color)
		"sab.dizzy":
			var spiral := PackedVector2Array()
			for i in 22:
				var a: float = i * 0.62
				spiral.append(Vector2(cos(a), sin(a)) * (1.0 + i * 0.4))
			ci.draw_polyline(spiral, UIStyle.INK, 4.5)
			ci.draw_polyline(spiral, color, 2.0)
		_:
			ci.draw_line(Vector2(-8, 5), Vector2(8, 5), UIStyle.INK, 5.0)
			ci.draw_line(Vector2(-7, 2), Vector2(8, -5), UIStyle.INK, 8.0)
			ci.draw_line(Vector2(-6, 1.5), Vector2(7, -4.5), color, 4.5)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
