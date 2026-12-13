extends Control

# Musik latar untuk menu dan ending (track yang sama, tidak di-restart).
func _ready() -> void:
	AudioManager.play_music("game")

# Disambung manual: PlayButton.pressed -> MainMenu._on_play_pressed
func _on_play_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")

# Disambung manual: QuitButton.pressed -> MainMenu._on_quit_pressed
func _on_quit_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().quit()





func _on_quit_button_pressed() -> void:
	pass # Replace with function body.
