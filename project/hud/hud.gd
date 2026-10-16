extends Control

@export var world: World
@export var player: Player

@onready var _enemies_label: Label = %EnemiesLabel
@onready var _power_bar: ProgressBar = %PowerBar


func _ready() -> void:
	assert(world != null)
	assert(player != null)
	world.enemies_remaining_changed.connect(_on_world_enemies_remaining_changed)
	player.draw_strength_changed.connect(_on_player_draw_strength_changed)


func _on_world_enemies_remaining_changed(enemies_remaining: int, enemy_total: int) -> void:
	_enemies_label.text = "Enemies left: %d / %d" % [enemies_remaining, enemy_total]


func _on_player_draw_strength_changed(draw_strength: float) -> void:
	_power_bar.value = draw_strength
	_power_bar.visible = draw_strength > 0.0
