extends CharacterBody3D

const _MAX_PITCH: float = deg_to_rad(60.0)
const _SWING_ANGLE: float = deg_to_rad(35.0)
const _LIMB_BLEND: float = 15.0

@export var speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var turn_speed: float = 10.0
@export var stride_rate: float = 1.6

var _stride_time: float = 0.0

@onready var _camera_boom: Node3D = $CameraBoom
@onready var _body: Node3D = $Body
@onready var _left_shoulder: Node3D = $Body/LeftShoulder
@onready var _right_shoulder: Node3D = $Body/RightShoulder
@onready var _left_hip: Node3D = $Body/LeftHip
@onready var _right_hip: Node3D = $Body/RightHip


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
		_turn_body_toward(direction, delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

	move_and_slide()
	_animate_limbs(delta)


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion == null:
		return
	_camera_boom.rotation.y -= mouse_motion.relative.x * mouse_sensitivity
	var pitch: float = _camera_boom.rotation.x - mouse_motion.relative.y * mouse_sensitivity
	_camera_boom.rotation.x = clampf(pitch, -_MAX_PITCH, _MAX_PITCH)


func _turn_body_toward(direction: Vector3, delta: float) -> void:
	var target_yaw: float = atan2(-direction.x, -direction.z)
	var weight: float = minf(turn_speed * delta, 1.0)
	_body.rotation.y = lerp_angle(_body.rotation.y, target_yaw, weight)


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
	_left_shoulder.rotation.x = lerpf(_left_shoulder.rotation.x, -swing, blend)
	_right_shoulder.rotation.x = lerpf(_right_shoulder.rotation.x, swing, blend)
