extends Control

func _on_retry_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main.tscn")

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
