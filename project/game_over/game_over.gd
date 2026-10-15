extends Control

const _WORLD_SCENE_PATH: String = "res://world/world.tscn"
const _MAIN_MENU_SCENE_PATH: String = "res://main_menu/main_menu.tscn"

@onready var _score_label: Label = %ScoreLabel
@onready var _play_again_button: Button = %PlayAgainButton
@onready var _main_menu_button: Button = %MainMenuButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_score_label.text = str(get_tree().get_meta(&"final_score", 0))
	get_tree().remove_meta(&"final_score")
	_play_again_button.pressed.connect(_on_play_again_button_pressed)
	_main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	_play_again_button.grab_focus()


func _on_play_again_button_pressed() -> void:
	get_tree().change_scene_to_file(_WORLD_SCENE_PATH)


func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file(_MAIN_MENU_SCENE_PATH)
