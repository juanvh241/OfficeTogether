class_name Modifiers
extends Node
## Modificadores temporales con cuenta regresiva.
## Ciclo: cuenta regresiva -> modificador activo (unos segundos) -> recuperación -> repite.

signal started(key: String)
signal ended

## Claves de los modificadores disponibles (se elige uno al azar, sin repetir el anterior).
const POOL: Array[String] = ["mod.slippery", "mod.reversed", "mod.overload", "mod.blackout"]
## Color del cartel y del velo de pantalla de cada modificador.
const COLORS: Dictionary = {
	"mod.slippery": Color(0.55, 0.88, 1.0),
	"mod.reversed": Color(0.8, 0.6, 1.0),
	"mod.overload": Color(1.0, 0.6, 0.35),
	"mod.blackout": Color(1.0, 0.93, 0.55),
}

## Solo para pruebas: fuerza un modificador concreto. "" = al azar.
static var force_key: String = ""

var countdown: float = 90.0
var active_left: float = 0.0
var active_key: String = ""

## Modificadores permitidos. En un nivel salen de su ficha (vacío = sin eventos).
var pool: Array[String] = POOL.duplicate()

var _last_key: String = ""


func _ready() -> void:
	countdown = Game.tuning.modifier_first_delay
	if Game.level != null:
		pool = Game.level.modifiers.duplicate()
		if pool.is_empty():
			countdown = 999999.0
			set_process(false)


## Si el nivel no tiene eventos, no hay cuenta regresiva que mostrar.
func has_events() -> bool:
	return not pool.is_empty()


func is_active() -> bool:
	return active_left > 0.0


func active_color() -> Color:
	return COLORS.get(active_key, Color.WHITE)


func _process(delta: float) -> void:
	if Game.state != Game.State.PLAYING:
		return
	if is_active():
		active_left -= delta
		if active_left <= 0.0:
			_end()
	else:
		countdown -= delta
		if countdown <= 0.0:
			_start()


func _start() -> void:
	active_key = force_key
	if active_key == "":
		var options: Array[String] = pool.duplicate()
		if options.size() > 1:
			options.erase(_last_key)
		active_key = options.pick_random()
	_last_key = active_key
	var tuning: GameTuning = Game.tuning
	active_left = tuning.modifier_duration_reversed if active_key == "mod.reversed" else tuning.modifier_duration
	_apply(active_key, true)
	Sfx.play("alert")
	started.emit(active_key)


func _end() -> void:
	_apply(active_key, false)
	active_left = 0.0
	active_key = ""
	countdown = Game.modifier_interval_now()
	ended.emit()


func _apply(key: String, on: bool) -> void:
	match key:
		"mod.slippery":
			Game.slippery = on
		"mod.reversed":
			Game.reversed = on
		"mod.overload":
			Game.overload = on
		"mod.blackout":
			Game.blackout = on
