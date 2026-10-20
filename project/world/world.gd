class_name World extends Node3D

signal enemies_remaining_changed(enemies_remaining: int, enemy_total: int)

const _END_GAME_DELAY_SECONDS: float = 1.0
const _GAME_OVER_SCENE_PATH: String = "res://game_over/game_over.tscn"

@export var heal_per_enemy_defeated: int = 20

var _enemy_total: int = 0
var _enemies_remaining: int = 0
var _has_game_ended: bool = false

@onready var _enemies: Node3D = $Enemies
@onready var _player: Player = $Player


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	for enemy: Enemy in _enemies.get_children():
		enemy.player = _player
		enemy.died.connect(_on_enemy_died)
	_enemy_total = _enemies.get_child_count()
	_enemies_remaining = _enemy_total
	enemies_remaining_changed.emit(_enemies_remaining, _enemy_total)
	_player.health_changed.connect(_on_player_health_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.is_pressed():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _end_game(did_player_win: bool) -> void:
	if _has_game_ended:
		return
	_has_game_ended = true
	get_tree().set_meta(&"player_won", did_player_win)
	get_tree().set_meta(&"enemies_defeated", _enemy_total - _enemies_remaining)
	get_tree().set_meta(&"enemy_total", _enemy_total)
	await get_tree().create_timer(_END_GAME_DELAY_SECONDS).timeout
	get_tree().change_scene_to_file(_GAME_OVER_SCENE_PATH)


func _on_enemy_died() -> void:
	_enemies_remaining -= 1
	enemies_remaining_changed.emit(_enemies_remaining, _enemy_total)
	_player.heal(heal_per_enemy_defeated)
	if _enemies_remaining == 0:
		_end_game(true)


func _on_player_health_changed(new_health: int) -> void:
	if new_health <= 0:
		_end_game(false)
