class_name Enemy extends CharacterBody3D

signal died

@export var max_health: int = 100
@export var arrow_damage: int = 35

var _health: int = 0


func _ready() -> void:
	_health = max_health


func register_hit() -> void:
	if _is_dead():
		return
	_health -= arrow_damage
	if _is_dead():
		died.emit()
		queue_free()


func _is_dead() -> bool:
	return _health <= 0
