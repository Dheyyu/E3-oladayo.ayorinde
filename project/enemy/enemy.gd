class_name Enemy extends CharacterBody3D

signal died

const _LIMB_SWING_ANGLE: float = deg_to_rad(35.0)
const _LIMB_EASE_SPEED: float = 15.0
const _ARRIVAL_DISTANCE: float = 0.5
const _PLAYER_CHEST_HEIGHT: float = 1.2
const _WIND_UP_ANGLE: float = deg_to_rad(-135.0)
const _RELEASE_ANGLE: float = deg_to_rad(100.0)
const _WIND_UP_SECONDS: float = 0.35
const _RELEASE_SECONDS: float = 0.12
const _HEALTH_BAR_WIDTH: float = 1.0
const _HIT_PUNCH_SCALE: float = 1.15
const _HIT_PUNCH_SECONDS: float = 0.08
const _DEATH_GROW_SCALE: float = 1.3
const _DEATH_SHRINK_SECONDS: float = 0.25
const _DEATH_FINAL_SCALE: float = 0.01

@export var player: Player
@export var rock_scene: PackedScene
@export var hit_sound: AudioStream
@export var throw_sound: AudioStream
@export var hit_volume_db: float = 6.0
@export var throw_range: float = 22.0
@export var seconds_between_throws: float = 2.5
@export var rock_flight_seconds: float = 1.2
@export var aim_error: float = 1.5
@export var max_health: int = 100
@export var arrow_damage: int = 35
@export var walk_speed: float = 3.0
@export var stopping_distance: float = 12.0
@export var zone_radius: float = 5.0
@export var strides_per_second: float = 1.4

var _health: int = 0
var _home_position: Vector3 = Vector3.ZERO
var _stride_phase: float = 0.0
var _is_throwing: bool = false

@onready var _left_shoulder: Node3D = $Body/LeftShoulder
@onready var _right_shoulder: Node3D = $Body/RightShoulder
@onready var _left_hip: Node3D = $Body/LeftHip
@onready var _right_hip: Node3D = $Body/RightHip
@onready var _throw_point: Marker3D = $ThrowPoint
@onready var _throw_timer: Timer = $ThrowTimer
@onready var _held_rock: MeshInstance3D = $Body/RightShoulder/HeldRock
@onready var _health_bar_fill: MeshInstance3D = $HealthBar/Fill
@onready var _body: Node3D = $Body
@onready var _collision_shape: CollisionShape3D = $CollisionShape3D
@onready var _health_bar: Node3D = $HealthBar


func _ready() -> void:
	assert(rock_scene != null)
	assert(hit_sound != null)
	assert(throw_sound != null)
	_health = max_health
	_show_health()
	_home_position = global_position
	_throw_timer.timeout.connect(_on_throw_timer_timeout)
	_schedule_next_throw()


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	if player != null:
		_face_player()
		_walk_within_zone()
	move_and_slide()
	_animate_limbs(delta)


func register_hit() -> void:
	if _is_dead():
		return
	_health -= arrow_damage
	_play_sound(hit_sound, hit_volume_db)
	if _is_dead():
		_die()
		return
	_show_health()
	_punch_body()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


func _face_player() -> void:
	var offset_to_player: Vector3 = _flatten(player.global_position - global_position)
	if offset_to_player.length_squared() < 0.01:
		return
	look_at(global_position + offset_to_player, Vector3.UP)


func _walk_within_zone() -> void:
	var offset_to_destination: Vector3 = _flatten(_zone_destination() - global_position)
	var distance_to_player: float = _flatten(player.global_position - global_position).length()
	var is_in_throwing_range: bool = distance_to_player <= stopping_distance
	var has_arrived: bool = offset_to_destination.length() <= _ARRIVAL_DISTANCE
	if is_in_throwing_range or has_arrived:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var walk_direction: Vector3 = offset_to_destination.normalized()
	velocity.x = walk_direction.x * walk_speed
	velocity.z = walk_direction.z * walk_speed


func _zone_destination() -> Vector3:
	var home_to_player: Vector3 = _flatten(player.global_position - _home_position)
	return _home_position + home_to_player.limit_length(zone_radius)


func _flatten(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


func _animate_limbs(delta: float) -> void:
	var leg_swing: float = _calculate_leg_swing(delta)
	var ease_progress: float = minf(_LIMB_EASE_SPEED * delta, 1.0)
	_left_hip.rotation.x = lerpf(_left_hip.rotation.x, leg_swing, ease_progress)
	_right_hip.rotation.x = lerpf(_right_hip.rotation.x, -leg_swing, ease_progress)
	_left_shoulder.rotation.x = lerpf(_left_shoulder.rotation.x, -leg_swing, ease_progress)
	if not _is_throwing:
		_right_shoulder.rotation.x = lerpf(_right_shoulder.rotation.x, leg_swing, ease_progress)


func _calculate_leg_swing(delta: float) -> float:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	if not is_on_floor() or horizontal_speed < 0.1:
		_stride_phase = 0.0
		return 0.0
	_stride_phase += delta * strides_per_second * TAU
	return sin(_stride_phase) * _LIMB_SWING_ANGLE


func _play_sound(stream: AudioStream, volume_db: float = 0.0) -> void:
	var sound: AudioStreamPlayer = AudioStreamPlayer.new()
	sound.stream = stream
	sound.volume_db = volume_db
	sound.autoplay = true
	sound.finished.connect(sound.queue_free)
	add_sibling.call_deferred(sound)


func _show_health() -> void:
	var health_fraction: float = clampf(float(_health) / float(max_health), 0.0, 1.0)
	_health_bar_fill.scale.x = health_fraction
	_health_bar_fill.position.x = -(1.0 - health_fraction) * _HEALTH_BAR_WIDTH * 0.5


func _punch_body() -> void:
	var punch: Tween = create_tween()
	punch.tween_property(_body, "scale", Vector3.ONE * _HIT_PUNCH_SCALE, _HIT_PUNCH_SECONDS)
	punch.tween_property(_body, "scale", Vector3.ONE, _HIT_PUNCH_SECONDS)


func _die() -> void:
	died.emit()
	set_physics_process(false)
	_throw_timer.stop()
	_health_bar.visible = false
	_collision_shape.set_deferred(&"disabled", true)
	var pop: Tween = create_tween()
	pop.tween_property(_body, "scale", Vector3.ONE * _DEATH_GROW_SCALE, _HIT_PUNCH_SECONDS)
	pop.tween_property(_body, "scale", Vector3.ONE * _DEATH_FINAL_SCALE, _DEATH_SHRINK_SECONDS)
	pop.tween_callback(queue_free)


func _is_dead() -> bool:
	return _health <= 0


func _schedule_next_throw() -> void:
	_throw_timer.start(seconds_between_throws * randf_range(0.8, 1.2))


func _is_player_in_throwing_range() -> bool:
	return _flatten(player.global_position - global_position).length() <= throw_range


func _throw_rock() -> void:
	var rock: Rock = rock_scene.instantiate() as Rock
	add_sibling(rock)
	rock.global_position = _throw_point.global_position
	rock.add_collision_exception_with(self)
	rock.linear_velocity = _launch_velocity_toward(_aim_point())


func _start_throw() -> void:
	_is_throwing = true
	var throw_motion: Tween = create_tween()
	throw_motion.tween_property(_right_shoulder, "rotation:x", _WIND_UP_ANGLE, _WIND_UP_SECONDS)
	throw_motion.tween_property(_right_shoulder, "rotation:x", _RELEASE_ANGLE, _RELEASE_SECONDS)
	throw_motion.tween_callback(_release_rock)


func _release_rock() -> void:
	if _is_dead():
		return
	_held_rock.visible = false
	_throw_rock()
	_play_sound(throw_sound)
	_finish_throw()


func _finish_throw() -> void:
	_is_throwing = false
	_held_rock.visible = true


func _aim_point() -> Vector3:
	var miss_offset: Vector3 = Vector3(
		randf_range(-aim_error, aim_error), 0.0, randf_range(-aim_error, aim_error)
	)
	return player.global_position + Vector3.UP * _PLAYER_CHEST_HEIGHT + miss_offset


func _launch_velocity_toward(aim_point: Vector3) -> Vector3:
	var travel: Vector3 = aim_point - _throw_point.global_position
	return travel / rock_flight_seconds - 0.5 * get_gravity() * rock_flight_seconds


func _on_throw_timer_timeout() -> void:
	if player != null and _is_player_in_throwing_range():
		_start_throw()
	_schedule_next_throw()
