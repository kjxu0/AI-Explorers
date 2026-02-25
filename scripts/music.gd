extends Node

@onready var bgm: AudioStreamPlayer = $BGMPlayer

func play_music():
	if not bgm.playing:
		bgm.play()

func stop_music():
	bgm.stop()
