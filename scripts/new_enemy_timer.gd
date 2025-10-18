extends Timer

@onready var pai: Node2D = get_tree().root.get_node("TelaJogo")

# facil = 1
# medio = 2
# dificil = 3
#@export var diffEscolhida: int

func _ready():
	match pai.diffEscolhida:
		1:
			self.wait_time = 7.5
		2:
			self.wait_time = 6
		3:
			self.wait_time = 5
	_on_timer_spawn_enemy()

func _on_timer_spawn_enemy():
	pai.call_deferred("newEnemy")
	print("timer done")
