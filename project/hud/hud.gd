extends Control

@export var world: World

@onready var _score_label: Label = %ScoreLabel


func _ready() -> void:
	assert(world != null)
	world.score_changed.connect(_on_world_score_changed)


func _on_world_score_changed(new_score: int) -> void:
	_score_label.text = str(new_score)
