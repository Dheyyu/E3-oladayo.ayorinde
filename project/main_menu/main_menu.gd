extends Control

const _WORLD_SCENE_PATH: String = "res://world/world.tscn"

@onready var _play_button: Button = %PlayButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_play_button.pressed.connect(_on_play_button_pressed)
	_play_button.grab_focus()


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file(_WORLD_SCENE_PATH)
