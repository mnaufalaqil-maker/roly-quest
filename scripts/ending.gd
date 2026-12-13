extends Control

# Musik latar untuk ending.
func _ready() -> void:
	AudioManager.play_music("game")

# Disambung manual: MenuButton.pressed -> Ending._on_menu_pressed
func _on_menu_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_menu_button_pressed() -> void:
	pass # Replace with function body.
