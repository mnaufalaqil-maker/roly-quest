extends CanvasLayer

const STAR_FULL := preload("res://assets/star_full.png")
const STAR_EMPTY := preload("res://assets/star_empty.png")

@onready var coin_label: Label = $Panel/CoinLabel
@onready var time_label: Label = $Panel/TimeLabel
@onready var stars := [$Panel/Star1, $Panel/Star2, $Panel/Star3]
@onready var panel: Panel = $Panel

var _next_level_path := ""
var _panel_tween: Tween

# Dipanggil Flag setelah pemain menyentuh bendera.
func show_screen(next_path: String = "") -> void:
	_next_level_path = next_path
	var hud := get_tree().get_first_node_in_group("level_stats")
	var collected := 0
	var total := 0
	var stars_earned := 0
	var time_text := "00:00"
	if hud != null:
		if hud.has_method("mark_finished"):
			hud.mark_finished()
		if hud.has_method("get_collected"):
			collected = hud.get_collected()
		if hud.has_method("get_total"):
			total = hud.get_total()
		if hud.has_method("get_stars"):
			stars_earned = hud.get_stars()
		if hud.has_method("get_time_string"):
			time_text = hud.get_time_string()
	coin_label.text = "Koin: %d/%d" % [collected, total]
	time_label.text = "Waktu: %s" % time_text
	for i in stars.size():
		stars[i].texture = STAR_FULL if i < stars_earned else STAR_EMPTY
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

# Dipanggil oleh tombol Lanjut (disambung manual di panel Signals).
func _on_lanjut_pressed() -> void:
	if _next_level_path != "":
		get_tree().change_scene_to_file(_next_level_path)
	else:
		print("Belum ada level berikutnya.")
