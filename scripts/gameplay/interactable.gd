class_name Interactable
extends Node2D
## Base de todo lo que un jugador puede reparar o limpiar.

## Oficina a la que pertenece (en el 1v1 hay dos a la vez).
var office: Office = null
## Jugador que está usando este objeto ahora (bloquea al otro).
var occupant: Player = null
## Distancia (centro del objeto) a la que un jugador puede interactuar.
var reach: float = 60.0


func _init() -> void:
	add_to_group("interactable")


func is_available() -> bool:
	return false


## ¿Puede este jugador ponerse a trabajar acá ahora? (Por defecto, de a uno.)
func can_join(_player: Player) -> bool:
	return occupant == null


func join(player: Player) -> void:
	occupant = player


func leave(player: Player) -> void:
	if occupant == player:
		occupant = null


func task_label() -> String:
	return ""


func create_minigame() -> Minigame:
	return null


func on_task_success() -> void:
	pass
