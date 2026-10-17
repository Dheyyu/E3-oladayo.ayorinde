class_name Rock extends RigidBody3D

@export var lifetime_seconds: float = 6.0
@export var damage: int = 20


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(lifetime_seconds).timeout.connect(queue_free)


func _on_body_entered(body: Node) -> void:
	var struck_player: Player = body as Player
	if struck_player != null:
		struck_player.take_damage(damage)
	queue_free()
