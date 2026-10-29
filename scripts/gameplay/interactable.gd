class_name Interactable
extends Node2D
## Base de todo lo que un jugador puede reparar o limpiar.

## Jugador que está usando este objeto ahora (bloquea al otro).
var occupant: Player = null
## Distancia (centro del objeto) a la que un jugador puede interactuar.
var reach: float = 60.0


func _init() -> void:
	add_to_group("interactable")


func is_available() -> bool:
	return false


func task_label() -> String:
	return ""


func create_minigame() -> Minigame:
	return null


func on_task_success() -> void:
	pass
