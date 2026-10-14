extends Node3D

var _score: int = 0

@onready var _targets: Node3D = $Targets


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	for target: Target in _targets.get_children():
		target.hit.connect(_on_target_hit)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.is_pressed():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_target_hit(points: int) -> void:
	_score += points
	print(_score)
