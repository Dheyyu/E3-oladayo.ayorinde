extends Control

const _HEALTHY_COLOR: Color = Color("3fbf4f")
const _WOUNDED_COLOR: Color = Color("f2c230")
const _CRITICAL_COLOR: Color = Color("d63a3a")
const _HEALTHY_THRESHOLD: float = 0.6
const _WOUNDED_THRESHOLD: float = 0.3
const _HEAL_FILL_SECONDS: float = 0.8
const _DAMAGE_DRAIN_SECONDS: float = 0.25

@export var world: World
@export var player: Player

var _health_animation: Tween

@onready var _enemies_label: Label = %EnemiesLabel
@onready var _power_bar: ProgressBar = %PowerBar
@onready var _health_bar: ProgressBar = %HealthBar


func _ready() -> void:
	assert(world != null)
	assert(player != null)
	world.enemies_remaining_changed.connect(_on_world_enemies_remaining_changed)
	player.draw_strength_changed.connect(_on_player_draw_strength_changed)
	player.health_changed.connect(_on_player_health_changed)
	_health_bar.max_value = player.max_health
	_draw_health(player.max_health)


func _animate_health_to(new_health: int) -> void:
	if _health_animation != null:
		_health_animation.kill()
	var is_healing: bool = new_health > _health_bar.value
	var duration_seconds: float = _HEAL_FILL_SECONDS if is_healing else _DAMAGE_DRAIN_SECONDS
	_health_animation = create_tween()
	_health_animation.tween_method(
	_draw_health, _health_bar.value, float(new_health), duration_seconds)


func _draw_health(health: float) -> void:
	_health_bar.value = health
	var fill_style: StyleBoxFlat = _health_bar.get_theme_stylebox(&"fill") as StyleBoxFlat
	fill_style.bg_color = _color_for_health(health)


func _color_for_health(health: float) -> Color:
	var health_fraction: float = health / float(player.max_health)
	if health_fraction > _HEALTHY_THRESHOLD:
		return _HEALTHY_COLOR
	if health_fraction > _WOUNDED_THRESHOLD:
		return _WOUNDED_COLOR
	return _CRITICAL_COLOR


func _on_world_enemies_remaining_changed(enemies_remaining: int, enemy_total: int) -> void:
	_enemies_label.text = "Enemies left: %d / %d" % [enemies_remaining, enemy_total]


func _on_player_draw_strength_changed(draw_strength: float) -> void:
	_power_bar.value = draw_strength
	_power_bar.visible = draw_strength > 0.0


func _on_player_health_changed(new_health: int) -> void:
	_animate_health_to(new_health)
