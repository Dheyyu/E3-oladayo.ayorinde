extends Control

const _WORLD_SCENE_PATH: String = "res://world/world.tscn"
const _MAIN_MENU_SCENE_PATH: String = "res://main_menu/main_menu.tscn"

@export var full_star_texture: Texture2D
@export var empty_star_texture: Texture2D

var _is_changing_scene: bool = false

@onready var _title_label: Label = %TitleLabel
@onready var _stars_container: HBoxContainer = %StarsContainer
@onready var _play_again_button: Button = %PlayAgainButton
@onready var _main_menu_button: Button = %MainMenuButton
@onready var _button_click_sound: AudioStreamPlayer = $ButtonClickSound
@onready var _game_over_jingle: AudioStreamPlayer = $GameOverJingle
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	assert(full_star_texture != null)
	assert(empty_star_texture != null)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_round_results()
	_play_again_button.pressed.connect(_on_play_again_button_pressed)
	_main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	_play_again_button.grab_focus()
	_game_over_jingle.finished.connect(_music.play)


func _show_round_results() -> void:
	var did_player_win: bool = get_tree().get_meta(&"player_won", false)
	var enemies_defeated: int = get_tree().get_meta(&"enemies_defeated", 0)
	_title_label.text = "Victory!" if did_player_win else "Defeated"
	_show_stars(enemies_defeated)
	get_tree().remove_meta(&"player_won")
	get_tree().remove_meta(&"enemies_defeated")
	get_tree().remove_meta(&"enemy_total")


func _show_stars(stars_earned: int) -> void:
	var stars: Array[Node] = _stars_container.get_children()
	for star_index: int in stars.size():
		var star: TextureRect = stars[star_index] as TextureRect
		star.texture = full_star_texture if star_index < stars_earned else empty_star_texture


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
