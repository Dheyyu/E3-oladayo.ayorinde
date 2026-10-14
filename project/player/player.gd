class_name Player extends CharacterBody3D

const _MAX_PITCH: float = deg_to_rad(60.0)
const _SWING_ANGLE: float = deg_to_rad(35.0)
const _LIMB_BLEND: float = 15.0
const _AIM_ARM_ANGLE: float = deg_to_rad(90.0)

@export var arrow_scene: PackedScene
@export var speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var turn_speed: float = 10.0
@export var stride_rate: float = 1.6
@export var min_launch_speed: float = 8.0
@export var max_launch_speed: float = 28.0
@export var draw_time: float = 1.0

var _stride_time: float = 0.0
var _is_drawing: bool = false
var _draw_amount: float = 0.0

@onready var _camera_boom: Node3D = $CameraBoom
@onready var _arrow_spawn: Marker3D = $CameraBoom/ArrowSpawn
@onready var _body: Node3D = $Body
@onready var _left_shoulder: Node3D = $Body/LeftShoulder
@onready var _right_shoulder: Node3D = $Body/RightShoulder
@onready var _left_hip: Node3D = $Body/LeftHip
@onready var _right_hip: Node3D = $Body/RightHip
@onready var _bow: Node3D = $Body/LeftShoulder/Bow


func _ready() -> void:
	assert(arrow_scene != null)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed(&"jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_forward", &"move_backward"
	)
	var camera_yaw: Basis = Basis(Vector3.UP, _camera_boom.rotation.y)
	var direction: Vector3 = (camera_yaw * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		if not _is_drawing:
			_face_yaw(atan2(-direction.x, -direction.z), delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

	if _is_drawing:
		_draw_amount = minf(_draw_amount + delta / draw_time, 1.0)
		_face_yaw(_camera_boom.rotation.y, delta)

	move_and_slide()
	_animate_limbs(delta)


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_is_drawing = false
		return

	if event.is_action_pressed(&"shoot"):
		_is_drawing = true
		_draw_amount = 0.0
	elif event.is_action_released(&"shoot") and _is_drawing:
		_release_arrow()

	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion == null:
		return
	_camera_boom.rotation.y -= mouse_motion.relative.x * mouse_sensitivity
	var pitch: float = _camera_boom.rotation.x - mouse_motion.relative.y * mouse_sensitivity
	_camera_boom.rotation.x = clampf(pitch, -_MAX_PITCH, _MAX_PITCH)


func _face_yaw(target_yaw: float, delta: float) -> void:
	var weight: float = minf(turn_speed * delta, 1.0)
	_body.rotation.y = lerp_angle(_body.rotation.y, target_yaw, weight)


func _release_arrow() -> void:
	_is_drawing = false
	var arrow: Arrow = arrow_scene.instantiate() as Arrow
	add_sibling(arrow)
	arrow.global_transform = _arrow_spawn.global_transform
	arrow.add_collision_exception_with(self)
	var launch_speed: float = lerpf(min_launch_speed, max_launch_speed, _draw_amount)
	arrow.linear_velocity = -_arrow_spawn.global_basis.z * launch_speed
	_draw_amount = 0.0


func _animate_limbs(delta: float) -> void:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	var swing: float = 0.0
	if is_on_floor() and horizontal_speed > 0.1:
		_stride_time += delta * stride_rate * TAU
		swing = sin(_stride_time) * _SWING_ANGLE
	else:
		_stride_time = 0.0

	var blend: float = minf(_LIMB_BLEND * delta, 1.0)
	_left_hip.rotation.x = lerpf(_left_hip.rotation.x, swing, blend)
	_right_hip.rotation.x = lerpf(_right_hip.rotation.x, -swing, blend)

	if _is_drawing:
		var aim_angle: float = _AIM_ARM_ANGLE + _camera_boom.rotation.x
		_left_shoulder.rotation.x = lerpf(_left_shoulder.rotation.x, aim_angle, blend)
		_right_shoulder.rotation.x = lerpf(_right_shoulder.rotation.x, aim_angle, blend)
		_bow.rotation.x = lerpf(_bow.rotation.x, -_AIM_ARM_ANGLE, blend)
	else:
		_left_shoulder.rotation.x = lerpf(_left_shoulder.rotation.x, -swing, blend)
		_right_shoulder.rotation.x = lerpf(_right_shoulder.rotation.x, swing, blend)
		_bow.rotation.x = lerpf(_bow.rotation.x, 0.0, blend)
