class_name TrajectoryPreview extends Node3D

const _DOT_COUNT: int = 30
const _SECONDS_BETWEEN_DOTS: float = 0.06
const _DOT_RADIUS: float = 0.06
const _DOT_COLOR: Color = Color(1.0, 0.85, 0.2)

var _dots: Array[MeshInstance3D] = []
var _gravity: Vector3 = Vector3.ZERO


func _ready() -> void:
	top_level = true
	_gravity = _read_project_gravity()
	_create_dots()
	hide_arc()


func show_arc(launch_position: Vector3, launch_velocity: Vector3, shooter: RID) -> void:
	var previous_point: Vector3 = launch_position
	var has_struck_something: bool = false
	for dot_index: int in _DOT_COUNT:
		var dot: MeshInstance3D = _dots[dot_index]
		dot.visible = not has_struck_something
		if has_struck_something:
			continue
		var flight_time: float = (dot_index + 1) * _SECONDS_BETWEEN_DOTS
		var next_point: Vector3 = _point_in_flight(launch_position, launch_velocity, flight_time)
		var obstacle_hit: Dictionary = _cast_between(previous_point, next_point, shooter)
		if not obstacle_hit.is_empty():
			next_point = obstacle_hit["position"]
			has_struck_something = true
		dot.global_position = next_point
		previous_point = next_point


func hide_arc() -> void:
	for dot: MeshInstance3D in _dots:
		dot.visible = false


func _read_project_gravity() -> Vector3:
	var gravity_strength: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	var gravity_direction: Vector3 = ProjectSettings.get_setting(
	"physics/3d/default_gravity_vector"
	)
	return gravity_direction * gravity_strength


func _create_dots() -> void:
	var dot_material: StandardMaterial3D = StandardMaterial3D.new()
	dot_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dot_material.albedo_color = _DOT_COLOR
	var dot_mesh: SphereMesh = SphereMesh.new()
	dot_mesh.radius = _DOT_RADIUS
	dot_mesh.height = _DOT_RADIUS * 2.0
	dot_mesh.material = dot_material
	for _dot_index: int in _DOT_COUNT:
		var dot: MeshInstance3D = MeshInstance3D.new()
		dot.mesh = dot_mesh
		dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(dot)
		_dots.append(dot)


func _point_in_flight(
	launch_position: Vector3, launch_velocity: Vector3, flight_time: float
) -> Vector3:
	var gravity_drop: Vector3 = 0.5 * _gravity * flight_time * flight_time
	return launch_position + launch_velocity * flight_time + gravity_drop


func _cast_between(from_point: Vector3, to_point: Vector3, shooter: RID) -> Dictionary:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
	from_point, to_point
	)
	query.exclude = [shooter]
	return get_world_3d().direct_space_state.intersect_ray(query)
