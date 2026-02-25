extends Control

func _ready() -> void:
	Music.play_music()
	
func _on_btn_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/2menu-character.tscn")
