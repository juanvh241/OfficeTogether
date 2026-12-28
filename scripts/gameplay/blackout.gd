class_name Blackout
extends ColorRect
## Oscuridad del corte de luz: tapa la oficina y deja ver solo un círculo alrededor de cada jugador.
## Va por encima del mapa y de los personajes, pero por debajo de los paneles de los minijuegos.

const FADE_PER_SECOND: float = 3.0

var office: Office
var _strength: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 15
	visible = false


func _ready() -> void:
	var area: Rect2 = Office.AREA.grow(8.0)
	position = area.position
	size = area.size
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/blackout.gdshader") as Shader
	mat.set_shader_parameter("origin", area.position)
	material = mat


func _process(delta: float) -> void:
	_strength = move_toward(_strength, 1.0 if Game.blackout else 0.0, FADE_PER_SECOND * delta)
	visible = _strength > 0.0
	if not visible:
		return
	var lights := PackedVector2Array()
	for p in office.players:
		lights.append(p.global_position)
	var count: int = lights.size()
	lights.resize(2)
	var mat: ShaderMaterial = material as ShaderMaterial
	mat.set_shader_parameter("lights", lights)
	mat.set_shader_parameter("light_count", count)
	mat.set_shader_parameter("radius", Game.tuning.blackout_radius)
	mat.set_shader_parameter("strength", _strength)
