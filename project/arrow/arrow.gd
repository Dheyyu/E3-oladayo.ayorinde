class_name Arrow extends RigidBody3D

@export var lifetime_seconds: float = 8.0
@export var impact_sound: AudioStream

var _is_stuck: bool = false


func _ready() -> void:
	assert(impact_sound != null)
	get_tree().create_timer(lifetime_seconds).timeout.connect(queue_free)


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if _is_stuck:
		return
	if state.get_contact_count() > 0:
		_strike(state.get_contact_collider_object(0), state.get_contact_local_position(0))
		return
	_point_along_flight_path(state)


func _point_along_flight_path(state: PhysicsDirectBodyState3D) -> void:
	var flight_velocity: Vector3 = state.linear_velocity
	if flight_velocity.length_squared() < 0.01:
		return
	state.transform.basis = Basis.looking_at(flight_velocity, Vector3.UP)
	state.angular_velocity = Vector3.ZERO


func _strike(struck_object: Object, impact_point: Vector3) -> void:
	_is_stuck = true
	set_deferred(&"freeze", true)
	var struck_enemy: Enemy = struck_object as Enemy
	if struck_enemy != null:
		struck_enemy.register_hit()
		queue_free()
		return
	var struck_target: Target = struck_object as Target
	var was_scored: bool = struck_target != null and struck_target.try_score_hit(impact_point)
	if not was_scored:
		_play_sound(impact_sound)


func _play_sound(stream: AudioStream) -> void:
	var sound: AudioStreamPlayer = AudioStreamPlayer.new()
	sound.stream = stream
	sound.autoplay = true
	sound.finished.connect(sound.queue_free)
	add_sibling.call_deferred(sound)
