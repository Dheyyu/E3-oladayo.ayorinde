class_name Player extends CharacterBody3D

signal draw_strength_changed(draw_strength: float)
signal health_changed(new_health: int)

const _MAX_CAMERA_PITCH: float = deg_to_rad(60.0)
const _LIMB_SWING_ANGLE: float = deg_to_rad(35.0)
const _LIMB_EASE_SPEED: float = 15.0
const _ARM_RAISED_ANGLE: float = deg_to_rad(90.0)
const _ARROW_TIP_REACH: float = 0.6
const _AIM_CAMERA_POSITION: Vector3 = Vector3(0.6, 0.3, 1.2)
const _AIM_FIELD_OF_VIEW: float = 55.0
const _CAMERA_ZOOM_SPEED: float = 10.0
const _NOCK_DELAY_SECONDS: float = 0.4
const _HIT_SHAKE_SECONDS: float = 0.3
const _HIT_SHAKE_STRENGTH: float = 0.15

@export var arrow_scene: PackedScene
@export var bow_release_sound: AudioStream
@export var bow_draw_sound: AudioStream
@export var shot_blocked_sound: AudioStream
@export var jump_sound: AudioStream
@export var hurt_sound: AudioStream
@export var heal_sound: AudioStream
@export var walk_speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var body_turn_speed: float = 10.0
@export var strides_per_second: float = 1.6
@export var min_arrow_speed: float = 8.0
@export var max_arrow_speed: float = 28.0
@export var seconds_to_full_draw: float = 1.0
@export var max_health: int = 100

var _stride_phase: float = 0.0
var _is_drawing_bow: bool = false
var _draw_strength: float = 0.0
var _default_camera_position: Vector3 = Vector3.ZERO
var _default_field_of_view: float = 75.0
var _health: int = 0
var _shake_time_left: float = 0.0

@onready var _camera_boom: Node3D = $CameraBoom
@onready var _camera: Camera3D = $CameraBoom/Camera3D
@onready var _arrow_spawn: Marker3D = $CameraBoom/ArrowSpawn
@onready var _body: Node3D = $Body
@onready var _left_shoulder: Node3D = $Body/LeftShoulder
@onready var _right_shoulder: Node3D = $Body/RightShoulder
@onready var _left_hip: Node3D = $Body/LeftHip
@onready var _right_hip: Node3D = $Body/RightHip
@onready var _bow: Node3D = $Body/LeftShoulder/Bow
@onready var _trajectory_preview: TrajectoryPreview = $TrajectoryPreview


func _ready() -> void:
	_health = max_health
	assert(arrow_scene != null)
	assert(bow_release_sound != null)
	assert(bow_draw_sound != null)
	assert(shot_blocked_sound != null)
	assert(jump_sound != null)
	assert(hurt_sound != null)
	assert(heal_sound != null)
	_default_camera_position = _camera.position
	_default_field_of_view = _camera.fov


func _process(delta: float) -> void:
	_update_camera_zoom(delta)
	_update_camera_shake(delta)


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_jump()
	_handle_walking(delta)
	if _is_drawing_bow:
		_continue_drawing_bow(delta)
	move_and_slide()
	_animate_limbs(delta)


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_stop_drawing_bow()
		return
	if event.is_action_pressed(&"aim"):
		_start_drawing_bow()
	elif event.is_action_released(&"aim"):
		_stop_drawing_bow()
	elif event.is_action_pressed(&"shoot") and _is_drawing_bow:
		_release_arrow()
		_nock_next_arrow()
	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion != null:
		_orbit_camera(mouse_motion.relative)


func take_damage(amount: int) -> void:
	if _health <= 0:
		return
	_health = maxi(_health - amount, 0)
	health_changed.emit(_health)
	_play_sound(hurt_sound)
	_shake_time_left = _HIT_SHAKE_SECONDS


func heal(amount: int) -> void:
	if _health <= 0 or _health >= max_health:
		return
	_health = mini(_health + amount, max_health)
	health_changed.emit(_health)
	_play_sound(heal_sound)


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


func _handle_jump() -> void:
	if Input.is_action_just_pressed(&"jump") and is_on_floor():
		velocity.y = jump_velocity
		_play_sound(jump_sound)


func _handle_walking(delta: float) -> void:
	var input_direction: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_forward", &"move_backward"
	)
	var camera_facing: Basis = Basis(Vector3.UP, _camera_boom.rotation.y)
	var walk_input: Vector3 = Vector3(input_direction.x, 0.0, input_direction.y)
	var walk_direction: Vector3 = (camera_facing * walk_input).normalized()
	if walk_direction == Vector3.ZERO:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed)
		return
	velocity.x = walk_direction.x * walk_speed
	velocity.z = walk_direction.z * walk_speed
	if not _is_drawing_bow:
		_turn_body_toward_yaw(atan2(-walk_direction.x, -walk_direction.z), delta)


func _start_drawing_bow() -> void:
	_is_drawing_bow = true
	_draw_strength = 0.0
	_play_sound(bow_draw_sound)


func _continue_drawing_bow(delta: float) -> void:
	_draw_strength = minf(_draw_strength + delta / seconds_to_full_draw, 1.0)
	_turn_body_toward_yaw(_camera_boom.rotation.y, delta)
	_trajectory_preview.show_arc(_arrow_spawn.global_position, _launch_velocity(), get_rid())
	draw_strength_changed.emit(_draw_strength)


func _stop_drawing_bow() -> void:
	_is_drawing_bow = false
	_trajectory_preview.hide_arc()
	draw_strength_changed.emit(0.0)


func _nock_next_arrow() -> void:
	await get_tree().create_timer(_NOCK_DELAY_SECONDS).timeout
	var is_still_aiming: bool = Input.is_action_pressed(&"aim")
	var is_mouse_captured: bool = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if is_still_aiming and is_mouse_captured and not _is_drawing_bow:
		_start_drawing_bow()


func _launch_velocity() -> Vector3:
	var arrow_speed: float = lerpf(min_arrow_speed, max_arrow_speed, _draw_strength)
	return -_arrow_spawn.global_basis.z * arrow_speed


func _orbit_camera(mouse_movement: Vector2) -> void:
	_camera_boom.rotation.y -= mouse_movement.x * mouse_sensitivity
	var new_pitch: float = _camera_boom.rotation.x - mouse_movement.y * mouse_sensitivity
	_camera_boom.rotation.x = clampf(new_pitch, -_MAX_CAMERA_PITCH, _MAX_CAMERA_PITCH)


func _update_camera_zoom(delta: float) -> void:
	var zoom_progress: float = minf(_CAMERA_ZOOM_SPEED * delta, 1.0)
	var target_position: Vector3 = (
		_AIM_CAMERA_POSITION if _is_drawing_bow else _default_camera_position
	)
	var target_field_of_view: float = (
		_AIM_FIELD_OF_VIEW if _is_drawing_bow else _default_field_of_view
	)
	_camera.position = _camera.position.lerp(target_position, zoom_progress)
	_camera.fov = lerpf(_camera.fov, target_field_of_view, zoom_progress)


func _update_camera_shake(delta: float) -> void:
	if _shake_time_left <= 0.0:
		return
	_shake_time_left = maxf(_shake_time_left - delta, 0.0)
	var shake_strength: float = _HIT_SHAKE_STRENGTH * _shake_time_left / _HIT_SHAKE_SECONDS
	_camera.h_offset = randf_range(-shake_strength, shake_strength)
	_camera.v_offset = randf_range(-shake_strength, shake_strength)


func _turn_body_toward_yaw(target_yaw: float, delta: float) -> void:
	var turn_progress: float = minf(body_turn_speed * delta, 1.0)
	_body.rotation.y = lerp_angle(_body.rotation.y, target_yaw, turn_progress)


func _release_arrow() -> void:
	var launch_velocity: Vector3 = _launch_velocity()
	_stop_drawing_bow()
	if _is_shot_blocked(launch_velocity.normalized()):
		_play_sound(shot_blocked_sound)
		return
	var arrow: Arrow = arrow_scene.instantiate() as Arrow
	add_sibling(arrow)
	arrow.global_transform = _arrow_spawn.global_transform
	arrow.add_collision_exception_with(self)
	arrow.linear_velocity = launch_velocity
	_play_sound(bow_release_sound)


func _is_shot_blocked(launch_direction: Vector3) -> bool:
	var ray_start: Vector3 = _camera_boom.global_position
	var ray_end: Vector3 = _arrow_spawn.global_position + launch_direction * _ARROW_TIP_REACH
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_start, ray_end)
	query.exclude = [get_rid()]
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _animate_limbs(delta: float) -> void:
	var leg_swing: float = _calculate_leg_swing(delta)
	var ease_progress: float = minf(_LIMB_EASE_SPEED * delta, 1.0)
	_left_hip.rotation.x = lerpf(_left_hip.rotation.x, leg_swing, ease_progress)
	_right_hip.rotation.x = lerpf(_right_hip.rotation.x, -leg_swing, ease_progress)
	if _is_drawing_bow:
		_hold_bow_up(ease_progress)
	else:
		_swing_arms(leg_swing, ease_progress)


func _calculate_leg_swing(delta: float) -> float:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	if not is_on_floor() or horizontal_speed < 0.1:
		_stride_phase = 0.0
		return 0.0
	_stride_phase += delta * strides_per_second * TAU
	return sin(_stride_phase) * _LIMB_SWING_ANGLE


func _hold_bow_up(ease_progress: float) -> void:
	var aim_angle: float = _ARM_RAISED_ANGLE + _camera_boom.rotation.x
	_left_shoulder.rotation.x = lerpf(_left_shoulder.rotation.x, aim_angle, ease_progress)
	_right_shoulder.rotation.x = lerpf(_right_shoulder.rotation.x, aim_angle, ease_progress)
	_bow.rotation.x = lerpf(_bow.rotation.x, -_ARM_RAISED_ANGLE, ease_progress)


func _swing_arms(leg_swing: float, ease_progress: float) -> void:
	_left_shoulder.rotation.x = lerpf(_left_shoulder.rotation.x, -leg_swing, ease_progress)
	_right_shoulder.rotation.x = lerpf(_right_shoulder.rotation.x, leg_swing, ease_progress)
	_bow.rotation.x = lerpf(_bow.rotation.x, 0.0, ease_progress)


func _play_sound(stream: AudioStream) -> void:
	var sound: AudioStreamPlayer = AudioStreamPlayer.new()
	sound.stream = stream
	add_sibling(sound)
	sound.play()
	sound.finished.connect(sound.queue_free)
