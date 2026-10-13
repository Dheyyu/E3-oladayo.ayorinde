extends CharacterBody3D

## Limit on camera tilt so the view never flips or dips under the ground.
const _MAX_PITCH: float = deg_to_rad(60.0)

@export var speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

@onready var _camera_boom: Node3D = $CameraBoom


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed(&"jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_forward", &"move_backward"
	)
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion == null:
		return
	rotate_y(-mouse_motion.relative.x * mouse_sensitivity)
	_camera_boom.rotate_x(-mouse_motion.relative.y * mouse_sensitivity)
	_camera_boom.rotation.x = clampf(_camera_boom.rotation.x, -_MAX_PITCH, _MAX_PITCH)
