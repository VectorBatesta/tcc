extends Node2D

@export var score: float = 0.0
@onready var gameoverText: RichTextLabel = $GameOverText

@onready var TelaJogo

func _ready() -> void:
	gameoverText.bbcode_enabled = true

	var bb := ""
	bb += "[center]\n"
	bb += "[font_size=64][color=#ff5555][b]GAME OVER![/b][/color][/font_size]\n\n"
	bb += "[font_size=22][color=#f0f0f0]Sua pontuação final:\n[b]%d[/b][/color][/font_size]\n\n\n\n\n\n" % score
	bb += "[font_size=20][color=#bfbfbf]tentar novamente?[/color][/font_size]\n"
	bb += "[/center]"

	gameoverText.text = bb


func _on_novo_jogo_button_pressed() -> void:
	var main_menu = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(main_menu)
	self.queue_free()
