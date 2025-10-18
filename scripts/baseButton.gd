extends Button

@export var diffEscolhida: int = 3

func _on_pressed():
	var tela_jogo = load("res://scenes/tela_jogo.tscn").instantiate()
	tela_jogo.diffEscolhida = self.diffEscolhida
	get_tree().root.add_child(tela_jogo)
	
	get_parent().queue_free()
