extends Area2D

# Ambil titik spawn dari scene yang sama.
@onready var spawn_point: Marker2D = get_node("../SpawnPoint")

# Dipanggil oleh sinyal body_entered (disambung manual di panel Signals).
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("hit_and_respawn"):
		body.hit_and_respawn(spawn_point.global_position)
	elif body.has_method("respawn"):
		body.respawn(spawn_point.global_position)
