class_name Arrow extends RigidBody3D

@export var lifetime_seconds: float = 8.0

var _is_stuck: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(lifetime_seconds).timeout.connect(queue_free)


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if _is_stuck:
		return
	var flight_velocity: Vector3 = state.linear_velocity
	if flight_velocity.length_squared() < 0.01:
		return
	state.transform.basis = Basis.looking_at(flight_velocity, Vector3.UP)
	state.angular_velocity = Vector3.ZERO


func _stick() -> void:
	if _is_stuck:
		return
	_is_stuck = true
	set_deferred(&"freeze", true)


func _on_body_entered(_body: Node) -> void:
	_stick()
