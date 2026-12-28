class_name CleanSpongeMinigame
extends Minigame
## Limpiar (variante 3): arrastrar una esponja con las teclas de movimiento y frotar
## las manchas marrones hasta que desaparezcan todas.

const FIELD: Rect2 = Rect2(-100, -14, 200, 46)
const STAINS: int = 3
const STAIN_RADIUS: float = 11.0
## Distancia (centro a centro) a la que la esponja llega a frotar una mancha.
const RUB_DISTANCE: float = 20.0
const BROWN: Color = Color(0.45, 0.27, 0.12)

var _sponge: Vector2 = Vector2.ZERO
## Cada mancha: {"pos": Vector2, "left": 1 = entera .. 0 = limpia}.
var _stains: Array[Dictionary] = []
var _time_left: float = 0.0
var _foam: Array[Dictionary] = []


func _init() -> void:
	title = Lang.t("mg.clean_sponge")
	accent = UIStyle.BLUE


func _restart() -> void:
	_sponge = FIELD.get_center()
	_time_left = Game.tuning.clean_sponge_time
	_foam.clear()
	_stains.clear()
	# Una mancha por tercio del panel: siempre hay que recorrerlo entero
	var third: float = FIELD.size.x / STAINS
	for i in STAINS:
		var x: float = FIELD.position.x + third * (i + 0.5) + randf_range(-14.0, 14.0)
		var y: float = randf_range(FIELD.position.y + STAIN_RADIUS + 2.0, FIELD.end.y - STAIN_RADIUS - 2.0)
		_stains.append({"pos": Vector2(x, y), "left": 1.0})


func _tick(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		fail()
		return
	var dir: Vector2 = Input.get_vector(player.act("left"), player.act("right"), player.act("up"), player.act("down"))
	var before: Vector2 = _sponge
	_sponge += dir * Game.tuning.clean_sponge_speed * delta
	_sponge = _sponge.clamp(FIELD.position + Vector2(13, 9), FIELD.end - Vector2(13, 9))
	var moved: float = before.distance_to(_sponge)
	var dirty: int = 0
	for s in _stains:
		if float(s["left"]) <= 0.0:
			continue
		if _sponge.distance_to(s["pos"]) < RUB_DISTANCE:
			s["left"] = maxf(float(s["left"]) - moved / Game.tuning.clean_sponge_rub, 0.0)
			if moved > 0.0 and randf() < 0.4:
				_foam.append({"pos": _sponge + Vector2(randf_range(-12, 12), randf_range(-7, 7)), "life": 0.5})
			if float(s["left"]) <= 0.0:
				Sfx.play("tick", 1.3)
				continue
		dirty += 1
	for f in _foam:
		f["life"] = float(f["life"]) - delta
	_foam = _foam.filter(func(f: Dictionary) -> bool: return float(f["life"]) > 0.0)
	if dirty == 0:
		succeed()


func _draw_content() -> void:
	draw_rect(FIELD, Color(0.86, 0.93, 0.93))
	for s in _stains:
		var left: float = s["left"]
		if left > 0.0:
			var c := Color(BROWN, 0.35 + 0.65 * left)
			var r: float = STAIN_RADIUS * (0.55 + 0.45 * left)
			draw_circle(s["pos"], r, c)
			draw_circle((s["pos"] as Vector2) + Vector2(r * 0.8, -r * 0.4), r * 0.45, c)
			draw_circle((s["pos"] as Vector2) + Vector2(-r * 0.7, r * 0.5), r * 0.4, c)
	for f in _foam:
		draw_circle(f["pos"], 4.0, Color(1, 1, 1, minf(float(f["life"]) * 2.0, 0.9)))
	draw_rect(FIELD, UIStyle.INK, false, 2.5)
	GameDraw.ink_rect(self, Rect2(_sponge - Vector2(13, 9), Vector2(26, 18)), UIStyle.YELLOW, 3.0, false)
	draw_rect(Rect2(_sponge + Vector2(-11.5, 2), Vector2(23, 5.5)), UIStyle.GREEN)
	for hole in [Vector2(-7, -4), Vector2(0, -2), Vector2(6, -5)]:
		draw_circle(_sponge + hole, 1.6, UIStyle.ORANGE)
	draw_bar(Rect2(-100, 35, 200, 7), _time_left / Game.tuning.clean_sponge_time, accent)


## Qué tecla apretaría un bot ahora (para pruebas y simulaciones).
func bot_action() -> String:
	for s in _stains:
		if float(s["left"]) <= 0.0:
			continue
		var gap: Vector2 = (s["pos"] as Vector2) - _sponge
		if absf(gap.y) > 7.0:
			return "down" if gap.y > 0.0 else "up"
		# Frota de lado a lado sobre la mancha
		if absf(gap.x) > 12.0:
			return "right" if gap.x > 0.0 else "left"
		return "right" if fmod(_time_left, 0.2) > 0.1 else "left"
	return ""
