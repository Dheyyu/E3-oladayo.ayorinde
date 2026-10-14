extends Control

@export var world: World

@onready var _time_label: Label = %TimeLabel
@onready var _score_label: Label = %ScoreLabel


func _ready() -> void:
	assert(world != null)
	world.time_changed.connect(_on_world_time_changed)
	world.score_changed.connect(_on_world_score_changed)


func _on_world_time_changed(time_remaining: float) -> void:
	_time_label.text = "Time: %d" % ceili(time_remaining)


func _on_world_score_changed(new_score: int) -> void:
	_score_label.text = "Score: %d" % new_score
