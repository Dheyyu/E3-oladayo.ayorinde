class_name Target extends StaticBody3D

signal hit(points: int)

const _FACE_CENTER_HEIGHT: float = 1.5
const _BULLSEYE_RADIUS: float = 0.2
const _MIDDLE_RING_RADIUS: float = 0.48
const _OUTER_RING_RADIUS: float = 0.75

@export var bullseye_points: int = 50
@export var middle_ring_points: int = 25
@export var outer_ring_points: int = 10


func register_hit(impact_point: Vector3) -> void:
	var points: int = _score_for_impact(impact_point)
	if points > 0:
		hit.emit(points)


func _score_for_impact(impact_point: Vector3) -> int:
	var distance_from_center: float = _distance_from_face_center(impact_point)
	if distance_from_center <= _BULLSEYE_RADIUS:
		return bullseye_points
	if distance_from_center <= _MIDDLE_RING_RADIUS:
		return middle_ring_points
	if distance_from_center <= _OUTER_RING_RADIUS:
		return outer_ring_points
	return 0


func _distance_from_face_center(impact_point: Vector3) -> float:
	var local_impact: Vector3 = to_local(impact_point)
	var offset_on_face: Vector2 = Vector2(local_impact.x, local_impact.y - _FACE_CENTER_HEIGHT)
	return offset_on_face.length()
