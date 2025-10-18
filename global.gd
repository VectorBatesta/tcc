extends Node2D

# Put your parallax textures in res://backgrounds/
# Example filenames: res://backgrounds/layer_far.png, layer_mid.png, layer_near.png
var parallax_layers := [
	{ "file": "res://backgrounds/layer_far.png",  "motion_scale_x": 0.25 },
	{ "file": "res://backgrounds/layer_mid.png",  "motion_scale_x": 0.5  },
	{ "file": "res://backgrounds/layer_near.png", "motion_scale_x": 0.9  },
]

var music_player: AudioStreamPlayer = null




func _ready():
	pass




func play_sound(soundName: String):
	var path = "res://sounds/%s.wav" % soundName
	var sfx := AudioStreamPlayer.new()
	sfx.stream = load(path)
	sfx.pitch_scale = randf_range(0.8, 1.2)
	add_child(sfx)
	sfx.play()
	sfx.finished.connect(sfx.queue_free)


func play_music(soundName: String, loop: bool = false) -> void:
	var path = "res://sounds/%s.wav" % soundName
	if music_player == null:
		music_player = AudioStreamPlayer.new()
		add_child(music_player)
	music_player.stream = load(path)
	music_player.play()
	music_player.loop = loop
	
	if music_player.loop == false:
		music_player.finished.connect(func():
			music_player.queue_free()
			music_player = null)
