extends Control

const _WORLD_SCENE_PATH: String = "res://world/world.tscn"

var _is_changing_scene: bool = false

@onready var _play_button: Button = %PlayButton
@onready var _button_click_sound: AudioStreamPlayer = $ButtonClickSound


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_play_button.pressed.connect(_on_play_button_pressed)
	_play_button.grab_focus()


func _on_play_button_pressed() -> void:
	_change_scene_after_click(_WORLD_SCENE_PATH)


func _change_scene_after_click(scene_path: String) -> void:
	if _is_changing_scene:
		return
	_is_changing_scene = true
	_button_click_sound.play()
	await _button_click_sound.finished
	get_tree().change_scene_to_file(scene_path)
