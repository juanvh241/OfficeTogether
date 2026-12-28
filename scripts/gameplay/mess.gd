class_name Mess
extends Interactable
## Suciedad en el piso. Cada máquina deja la suya: papeles (impresora), café (cafetera),
## agua (dispenser), bolsas de papas fritas (expendedora) o cables sueltos (servidor). Se limpia con el minijuego de limpieza.

## Solo para pruebas: fuerza una variante de minijuego (0 flechas, 1 fregar, 2 esponja). -1 = al azar.
static var force_variant: int = -1

## Tipos de suciedad disponibles.
const KINDS: Array[String] = ["paper", "coffee", "water", "chips", "cable"]

var source: Machine = null
var office: Office = null
var spot_index: int = -1
## Qué tipo de suciedad es: "paper", "coffee", "water", "chips" o "cable".
var kind: String = "paper"

var _items: Array[Dictionary] = []
var _blob: PackedVector2Array = PackedVector2Array()
var _drops: Array[Dictionary] = []
var _time: float = 0.0
## Segundos que lleva en el piso (para saber si está descuidada).
var age: float = 0.0


## Color de las salpicaduras al caer cada tipo de suciedad.
static func splash_color(mess_kind: String) -> Color:
	match mess_kind:
		"coffee":
			return Color(0.45, 0.26, 0.12)
		"water":
			return Color(0.45, 0.78, 1.0)
		"chips":
			return Color(1.0, 0.82, 0.25)
		"cable":
			return Color(0.55, 0.6, 0.7)
	return Color(0.9, 0.9, 0.85)


func _ready() -> void:
	z_index = 1
	reach = 55.0
	add_to_group("mess")
	match kind:
		"paper":
			for i in 4:
				_items.append({
					"pos": Vector2(randf_range(-16, 16), randf_range(-10, 10)),
					"rot": randf_range(-0.8, 0.8),
					"col": Color(0.95, 0.95, 0.9).darkened(randf_range(0.0, 0.15)),
				})
		"chips":
			for i in 2:
				_items.append({
					"pos": Vector2(-12 + i * 22, randf_range(-6, 6)),
					"rot": randf_range(-0.9, 0.9),
					"col": [UIStyle.YELLOW, UIStyle.ORANGE][i],
				})
			for i in 4:
				_drops.append({"pos": Vector2(randf_range(-26, 26), randf_range(-14, 18)), "r": randf_range(3.5, 5.0)})
		"cable":
			pass
		_:
			_blob = _make_puddle(randf_range(17.0, 23.0))
			for i in 4:
				var a: float = randf() * TAU
				_drops.append({"pos": Vector2(cos(a), sin(a)) * randf_range(24.0, 32.0), "r": randf_range(2.5, 4.0)})
	queue_redraw()


func is_available() -> bool:
	return true


func task_label() -> String:
	return "task.clean"


func create_minigame() -> Minigame:
	var variant: int = force_variant if force_variant >= 0 else randi() % 3
	if variant == 0:
		return CleanMinigame.new()
	if variant == 1:
		return CleanScrubMinigame.new()
	return CleanSpongeMinigame.new()


func on_task_success() -> void:
	if office != null:
		office.release_spot(spot_index)
	if is_instance_valid(source):
		source.mess_count = maxi(source.mess_count - 1, 0)
	remove_from_group("mess")
	queue_free()


func _process(delta: float) -> void:
	_time += delta
	age += delta
	queue_redraw()


## Charco de contorno irregular.
func _make_puddle(radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var count: int = 14
	for i in count:
		var a: float = i * TAU / count
		points.append(Vector2(cos(a) * 1.25, sin(a) * 0.85) * radius * randf_range(0.8, 1.15))
	return points


func _draw() -> void:
	match kind:
		"coffee":
			_draw_puddle(Color(0.42, 0.24, 0.10), Color(0.66, 0.44, 0.24))
			# Vasito tirado al lado
			GameDraw.ink_circle(self, Vector2(18, -10), 8.0, Color.WHITE, 3.0, false)
			draw_circle(Vector2(18, -10), 4.5, Color(0.42, 0.24, 0.10))
		"water":
			_draw_puddle(Color(0.45, 0.78, 1.0), Color(1, 1, 1, 0.7))
		"chips":
			_draw_chips()
		"cable":
			GameDraw.loose_cables(self)
		_:
			_draw_papers()
	GameDraw.task_badge(self, Vector2(0, -34), false, _time)


func _draw_papers() -> void:
	for p in _items:
		draw_set_transform((p["pos"] as Vector2) + Vector2(3, 4), p["rot"], Vector2.ONE)
		draw_rect(Rect2(-9, -12, 18, 24), GameDraw.SHADOW)
	for p in _items:
		draw_set_transform(p["pos"], p["rot"], Vector2.ONE)
		draw_rect(Rect2(-9, -12, 18, 24), p["col"])
		draw_rect(Rect2(-9, -12, 18, 24), UIStyle.INK, false, 2.5)
		draw_line(Vector2(-5, -5), Vector2(5, -5), Color(UIStyle.INK, 0.45), 1.5)
		draw_line(Vector2(-5, 1), Vector2(5, 1), Color(UIStyle.INK, 0.45), 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_puddle(fill: Color, shine: Color) -> void:
	var shadow := PackedVector2Array()
	for p in _blob:
		shadow.append(p + Vector2(3, 5))
	draw_colored_polygon(shadow, GameDraw.SHADOW)
	draw_colored_polygon(_blob, fill)
	var outline := PackedVector2Array(_blob)
	outline.append(_blob[0])
	draw_polyline(outline, UIStyle.INK, 3.0)
	# Brillo y salpicaduras
	draw_arc(Vector2(-6, -4), 8.0, PI + 0.4, PI + 1.6, 8, shine, 3.0)
	for d in _drops:
		draw_circle(d["pos"], float(d["r"]) + 1.5, UIStyle.INK)
		draw_circle(d["pos"], float(d["r"]), fill)


func _draw_chips() -> void:
	for p in _items:
		draw_set_transform((p["pos"] as Vector2) + Vector2(3, 4), p["rot"], Vector2.ONE)
		draw_rect(Rect2(-10, -14, 20, 28), GameDraw.SHADOW)
	for p in _items:
		draw_set_transform(p["pos"], p["rot"], Vector2.ONE)
		var bag := Rect2(-10, -14, 20, 28)
		draw_rect(bag, p["col"])
		# Bolsa con los bordes fruncidos arriba y abajo y una etiqueta roja
		for i in 5:
			var x: float = -10.0 + i * 5.0
			draw_line(Vector2(x, -14), Vector2(x + 2.5, -17), UIStyle.INK, 2.0)
			draw_line(Vector2(x, 14), Vector2(x + 2.5, 17), UIStyle.INK, 2.0)
		draw_rect(Rect2(-7, -4, 14, 9), UIStyle.RED)
		draw_circle(Vector2(0, 0), 2.5, UIStyle.YELLOW)
		draw_rect(bag, UIStyle.INK, false, 2.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Papitas sueltas
	for d in _drops:
		draw_circle(d["pos"], float(d["r"]) + 1.5, UIStyle.INK)
		draw_circle(d["pos"], float(d["r"]), Color(1.0, 0.82, 0.25))
