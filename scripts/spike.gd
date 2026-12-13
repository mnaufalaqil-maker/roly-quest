extends Area2D

# Titik spawn di level (default: sibling RespawnZone).
@export var spawn_point_path: NodePath = NodePath("../RespawnZone/SpawnPoint")

# Dipanggil oleh sinyal body_entered (disambung manual di panel Signals).
func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("respawn") and not body.has_method("hit_and_respawn"):
		return
	var spawn_point := get_node_or_null(spawn_point_path)
	if spawn_point == null:
		push_warning("SpawnPoint tidak ditemukan di: %s" % spawn_point_path)
		return
	if body.has_method("hit_and_respawn"):
		body.hit_and_respawn(spawn_point.global_position)
	elif body.has_method("respawn"):
		body.respawn(spawn_point.global_position)
