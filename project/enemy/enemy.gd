class_name Enemy extends CharacterBody3D

signal died

const _LIMB_SWING_ANGLE: float = deg_to_rad(35.0)
const _LIMB_EASE_SPEED: float = 15.0
const _ARRIVAL_DISTANCE: float = 0.5

@export var player: Player
@export var max_health: int = 100
@export var arrow_damage: int = 35
@export var walk_speed: float = 3.0
@export var stopping_distance: float = 12.0
@export var zone_radius: float = 5.0
@export var strides_per_second: float = 1.4

var _health: int = 0
var _home_position: Vector3 = Vector3.ZERO
var _stride_phase: float = 0.0

@onready var _left_shoulder: Node3D = $Body/LeftShoulder
@onready var _right_shoulder: Node3D = $Body/RightShoulder
@onready var _left_hip: Node3D = $Body/LeftHip
@onready var _right_hip: Node3D = $Body/RightHip


func _ready() -> void:
	_health = max_health
	_home_position = global_position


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
	if _is_dead():
		died.emit()
		queue_free()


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
	_right_shoulder.rotation.x = lerpf(_right_shoulder.rotation.x, leg_swing, ease_progress)


func _calculate_leg_swing(delta: float) -> float:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	if not is_on_floor() or horizontal_speed < 0.1:
		_stride_phase = 0.0
		return 0.0
	_stride_phase += delta * strides_per_second * TAU
	return sin(_stride_phase) * _LIMB_SWING_ANGLE


func _is_dead() -> bool:
	return _health <= 0
