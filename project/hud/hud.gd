extends Control

@export var world: World
@export var player: Player

@onready var _time_label: Label = %TimeLabel
@onready var _score_label: Label = %ScoreLabel
@onready var _power_bar: ProgressBar = %PowerBar


func _ready() -> void:
	assert(world != null)
	assert(player != null)
	world.time_changed.connect(_on_world_time_changed)
	world.score_changed.connect(_on_world_score_changed)
	player.draw_strength_changed.connect(_on_player_draw_strength_changed)


func _on_world_time_changed(time_remaining: float) -> void:
	_time_label.text = "Time: %d" % ceili(time_remaining)


func _on_world_score_changed(new_score: int) -> void:
	_score_label.text = "Score: %d" % new_score


func _on_player_draw_strength_changed(draw_strength: float) -> void:
	_power_bar.value = draw_strength
	_power_bar.visible = draw_strength > 0.0
