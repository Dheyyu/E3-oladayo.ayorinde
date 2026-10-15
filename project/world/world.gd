class_name World extends Node3D

signal score_changed(new_score: int)
signal time_changed(time_remaining: float)

const GAME_DURATION: float = 60.0
const _END_GAME_DELAY_SECONDS: float = 1.0
const _GAME_OVER_SCENE_PATH: String = "res://game_over/game_over.tscn"

var _score: int = 0
var _time_remaining: float = GAME_DURATION

@onready var _targets: Node3D = $Targets


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	for target: Target in _targets.get_children():
		target.hit.connect(_on_target_hit)


func _process(delta: float) -> void:
	if _is_game_over():
		return
	_time_remaining = maxf(_time_remaining - delta, 0.0)
	time_changed.emit(_time_remaining)
	if _is_game_over():
		_end_game()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.is_pressed():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _is_game_over() -> bool:
	return _time_remaining <= 0.0


func _end_game() -> void:
	get_tree().set_meta(&"final_score", _score)
	await get_tree().create_timer(_END_GAME_DELAY_SECONDS).timeout
	get_tree().change_scene_to_file(_GAME_OVER_SCENE_PATH)


func _on_target_hit(points: int) -> void:
	if _is_game_over():
		return
	_score += points
	score_changed.emit(_score)
