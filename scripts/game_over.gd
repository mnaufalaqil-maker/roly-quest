extends CanvasLayer

@onready var reason_label: Label = $Panel/ReasonLabel
@onready var panel: Panel = $Panel

var _shown := false
var _panel_tween: Tween

# Dipanggil oleh player atau HUD lewat group.
func show_screen(reason: String) -> void:
	if _shown:
		return
	_shown = true
	if reason == "Waktu habis":
		AudioManager.play_sfx("timeout")
	else:
		AudioManager.play_sfx("death")
	AudioManager.stop_music()
	reason_label.text = reason
	get_tree().call_group("player", "freeze")
	get_tree().call_group("hud", "stop_timer")
	show()
	_play_panel_intro()

# Panel muncul dengan fade-in + scale-in (0.3 detik).
func _play_panel_intro() -> void:
	if _panel_tween != null and _panel_tween.is_valid():
		_panel_tween.kill()
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.85, 0.85)
	panel.modulate.a = 0.0
	_panel_tween = create_tween()
	_panel_tween.set_parallel(true)
	_panel_tween.tween_property(panel, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_panel_tween.tween_property(panel, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

# Dipanggil oleh tombol Ulangi (disambung manual di panel Signals).
func _on_ulangi_pressed() -> void:
	get_tree().reload_current_scene()
