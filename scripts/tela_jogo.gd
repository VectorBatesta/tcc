extends Node2D

@onready var player_input: LineEdit = $InputDoPlayer
@onready var node_pontos: RichTextLabel = $Pontos
@onready var node_multiplicador: RichTextLabel = $Multiplicador
@onready var new_enemy_timer: Timer = $NewEnemyTimer
@onready var barra_vida: ProgressBar = $HealthBar
@onready var damagedParticles: CPUParticles2D = $DamagedPlayerParticles


@onready var pontos: float
@onready var multiplicador: float

@onready var EnemyScene = preload("res://scenes/tipo_inimigo.tscn")
@onready var GameOver = preload("res://scenes/gameover.tscn")

@onready var health: int = 5


#################
## NUNCA ZERAR ##
#################
@onready var difficulty: float
@onready var complexidade: float
@onready var progression: float
@onready var progression_grow: float
#################
## NUNCA ZERAR ##
#################


# facil = 1
# medio = 2
# dificil = 3
@export var diffEscolhida: int








func _ready():
	self.node_pontos.text = "Pontos: 0"
	
	match self.diffEscolhida:
		1:
			self.difficulty = 1
			self.complexidade = 2
			self.progression = 1
			self.progression_grow = 0.2
		2:
			self.difficulty = 2
			self.complexidade = 3
			self.progression = 1
			self.progression_grow = 0.25
		3:
			self.difficulty = 2
			self.complexidade = 4
			self.progression = 1
			self.progression_grow = 0.3

func _process(_delta):
	player_input.grab_focus()
	






func _input_recebida(input: String) -> void:
	player_input.text = ""
	
	for spawn in get_tree().get_nodes_in_group("GROUP_spawns"):
		for enemy in spawn.get_children():
			if enemy is not CPUParticles2D:
				enemy.recebeResposta(input)

func addpontos(quant: float, enemy_difficulty: float, enemy_complexidade: float):
	self.multiplicador = enemy_difficulty/3 * enemy_complexidade/2 * diffEscolhida
	self.node_multiplicador.text = "Multi: " + str(self.multiplicador)
	self.pontos += quant * self.multiplicador
	self.node_pontos.text = "Pontos: " + str(self.pontos)
	
	self.progression = self.progression + self.progression_grow 
	#print("progressao: " + str(self.progression))








func newEnemy():
	#get group of enemy spawns
	var GROUP_spawns = get_tree().get_nodes_in_group("GROUP_spawns")
	var free_spawns := []
	
	for s in GROUP_spawns:
		if s.get_child_count() == 0:
			free_spawns.append(s)
	
	if free_spawns.is_empty():
		print("resetando timer pois n há spawn livre")
		return
	
	########################
	#pega um spawn aleatorio e spawna um inimigo
	var spawn_point = free_spawns[randi() % free_spawns.size()]
	var enemy_instance = EnemyScene.instantiate()
	
	enemy_instance.difficulty = self.difficulty * (self.progression + self.progression / 5)
	enemy_instance.complexidade = self.complexidade + ((self.complexidade - 1.5) * self.progression / 2)
	spawn_point.add_child(enemy_instance)
	########################
	
	print("dificuldade: %s, complexidade: %s, progressao: %s" % [enemy_instance.difficulty, enemy_instance.complexidade, self.progression])
	






#todo: vida do player
func atacado():
	self.health -= 1
	self.barra_vida.value -= 20
	damagedParticles.restart()
	Global.play_sound("damagetaken")
	
	if self.health <= 0:
		var gameover_instance = GameOver.instantiate()
		gameover_instance.score = self.pontos
		get_tree().root.add_child(gameover_instance)
		self.queue_free()

func sair():
	var gameover_instance = GameOver.instantiate()
	gameover_instance.score = self.pontos
	get_tree().root.add_child(gameover_instance)
	self.queue_free()
	print("sair")
