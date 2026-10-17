class_name Rock extends RigidBody3D

@export var lifetime_seconds: float = 6.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(lifetime_seconds).timeout.connect(queue_free)


func _on_body_entered(_body: Node) -> void:
	queue_free()
