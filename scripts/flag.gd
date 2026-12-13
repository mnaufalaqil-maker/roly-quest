extends Area2D

# Level berikutnya; kosong = belum ada.
@export var next_level_path: String = ""
# Path ke layar "Level Selesai!" (default: instance bernama LevelComplete).
@export var level_complete_path: NodePath = NodePath("../LevelComplete")

var _finished := false

# Dipanggil oleh sinyal body_entered (disambung manual di panel Signals).
func _on_body_entered(body: Node2D) -> void:
	if _finished or not body.has_method("respawn"):
		return
	_finished = true
	AudioManager.play_sfx("finish")
	AudioManager.stop_music()
	# Hentikan kontrol pemain (gravitasi tetap jalan).
	if body.has_method("freeze"):
		body.freeze()
	# Hentikan stopwatch di HUD.
	get_tree().call_group("hud", "stop_timer")
	var screen := get_node_or_null(level_complete_path)
	if screen != null and screen.has_method("show_screen"):
		screen.show_screen(next_level_path)
