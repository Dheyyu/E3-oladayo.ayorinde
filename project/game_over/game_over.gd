extends Control

const _WORLD_SCENE_PATH: String = "res://world/world.tscn"
const _MAIN_MENU_SCENE_PATH: String = "res://main_menu/main_menu.tscn"

var _is_changing_scene: bool = false

@onready var _score_label: Label = %ScoreLabel
@onready var _play_again_button: Button = %PlayAgainButton
@onready var _main_menu_button: Button = %MainMenuButton
@onready var _button_click_sound: AudioStreamPlayer = $ButtonClickSound
@onready var _game_over_jingle: AudioStreamPlayer = $GameOverJingle
@onready var _music: AudioStreamPlayer = $Music

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_score_label.text = str(get_tree().get_meta(&"final_score", 0))
	get_tree().remove_meta(&"final_score")
	_play_again_button.pressed.connect(_on_play_again_button_pressed)
	_main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	_play_again_button.grab_focus()
	_game_over_jingle.finished.connect(_music.play)


func _on_play_again_button_pressed() -> void:
	_change_scene_after_click(_WORLD_SCENE_PATH)


func _on_main_menu_button_pressed() -> void:
	_change_scene_after_click(_MAIN_MENU_SCENE_PATH)


func _change_scene_after_click(scene_path: String) -> void:
	if _is_changing_scene:
		return
	_is_changing_scene = true
	_button_click_sound.play()
	await _button_click_sound.finished
	get_tree().change_scene_to_file(scene_path)
