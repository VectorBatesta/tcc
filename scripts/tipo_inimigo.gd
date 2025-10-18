extends Node2D

@onready var TipoDeadEnemyParticles = preload("res://scenes/enemy_dead_particles.tscn")

@onready var TelaJogo = get_tree().root.get_node("TelaJogo")

const OPS_CHARS: Array = ["+", "-", "*", "/"]
#const OPS_CHARS: Array = ["/"]

#NAO ZERAR ESSES VALORES
@export var difficulty: float = 1 #quantidade de numeros na equação
@export var complexidade: float = 1 #variedade nas operações
#NAO ZERAR ESSES VALORES

var tolerancia_resposta = 0.2

@onready var equation_text = $EquationText
@onready var vida_timer = $TimerToAttack
@onready var vida_barra = $BarraVida

@onready var enemyParticles = $EnemyParticles

var rangeMin = 1
var rangeMax = 10

var rng := RandomNumberGenerator.new()

var respostaFinal: float

var equacao_duplets: Array
#[-1,		numero aleatorio]
#[operacao, numero aleatorio]


var total_time: int = 1

var _lowtime_looping: bool = false








func _ready():
	nova_equacao()
	
	vida_timer.wait_time = total_time
	vida_timer.start()
	
	vida_barra.max_value = total_time
	
	
	# https://easings.net/
	var x: float = self.difficulty
	var hue := 0.0
	var damp := 100.0
	var scaler := 0.1
	
	if x < 2:
		hue = 0
		damp = 100
		scaler = 0.1
	elif x < 5:
		hue = 0
		damp = 100 - ((x - 2) * 20)
		scaler = 0.03125 * (2 * x - 4)
	else:
		hue = (x - 5) / 5
		damp = 100 - ((x - 2) * 5)
		scaler = 0.1 * (x - 4.5) * 2
	
	enemyParticles.hue_variation_max = clamp(hue, 0, 1)
	enemyParticles.damping_min = clamp(damp, 5, 100)
	enemyParticles.damping_max = clamp(damp, 5, 100)
	enemyParticles.scale_amount_min = clamp(scaler, 0.1, 0.5)
	enemyParticles.scale_amount_max = clamp(scaler, 0.1, 0.5)
	
	
	
	





func _process(_delta: float) -> void:
	var percentage_timeToSolve: float
	
	percentage_timeToSolve = vida_timer.time_left / vida_timer.wait_time  # between 0 and 1
	vida_barra.value = vida_barra.max_value * percentage_timeToSolve
	
	#50% up to 100%
	if percentage_timeToSolve > 0.5:
		vida_barra.modulate = Color(1, 1, 1)
		_lowtime_looping = false
	#25% to 50%
	if percentage_timeToSolve > 0.25 and percentage_timeToSolve <= 0.5 and vida_timer.time_left < 20.0:
		vida_barra.modulate = Color.html("#ffff00")
	#less than 25%
	if percentage_timeToSolve <= 0.25 and vida_timer.time_left < 10.0:
		#vida_barra.modulate = Color(1, 0, 0)
		var t = (sin(Time.get_ticks_msec() / 1000.0 * 20) + 1.0) / 2.0
		vida_barra.modulate = Color(1, 0, 0).lerp(Color(1, 1, 1), t * 0.5)
		
		if not _lowtime_looping:
			_lowtime_looping = true
			_lowtime_loop() # start the async loop once


func _lowtime_loop() -> void:
	await get_tree().process_frame
	while _lowtime_looping and is_inside_tree():
		var lowtime_sound = load("res://sounds/lowtime.wav")
		var player := AudioStreamPlayer.new()
		player.stream = lowtime_sound
		add_child(player)
		player.play()
		
		await player.finished
		
		player.queue_free()

















func nova_equacao():
	generate_structure()
	evaluate_structure()
	
	equation_text.text = structure_to_text(self.equacao_duplets)
	
	respostaFinal = round(respostaFinal * 100) / 100.0
	print(respostaFinal)



func generate_structure() -> void:
	rng.randomize()
	self.equacao_duplets = []
	
	# 1st tuplet (marker -1 because no operation + first number)
	self.equacao_duplets.append([-1, rng.randi_range(rangeMin, rangeMax)])
	
	# generate the rest, avoiding consecutive "/", related to complexity
	for i in range(self.difficulty):
		#gets weary of what complexity is being played
		var allowed_ops: Array = OPS_CHARS.slice(0, self.complexidade)
		
		if self.equacao_duplets.size() > 0.0:
			if str(self.equacao_duplets.back()[0]) == "/":
				allowed_ops.erase("/")
		
		var operacao_aleatoria: String = allowed_ops[rng.randi_range(0, allowed_ops.size() - 1)]
		
		var numero_aleatorio: float
		if operacao_aleatoria == "/":
			numero_aleatorio = [2, 1].pick_random()
		elif operacao_aleatoria == "*":
			numero_aleatorio = [2, 3, 5, 10].pick_random()
		else:
			numero_aleatorio = rng.randi_range(rangeMin, rangeMax)
		
		self.equacao_duplets.append([operacao_aleatoria, numero_aleatorio])











func evaluate_structure() -> void:
	# sanity
	if self.equacao_duplets.is_empty():
		assert(false, "array vazio") # crash
	
	# build numbers and ops (normalize operator chars)
	var numbers: Array = []
	var ops: Array = []
	# first value
	numbers.append(float(self.equacao_duplets[0][1]))
	
	for i in range(1, self.equacao_duplets.size()):
		var raw_op = str(self.equacao_duplets[i][0])
		# normalize common symbols to '*' and '/'
		raw_op = raw_op.replace("x", "*").replace("X", "*").replace("×", "*")
		raw_op = raw_op.replace("÷", "/").replace("／", "/")
		ops.append(raw_op)
		# attempt conversion but keep raw for debug
		var raw_num = self.equacao_duplets[i][1]
		var conv = 0.0
		# safe conversion: if it's not convertible, push an error and bail
		if typeof(raw_num) in [TYPE_INT, TYPE_FLOAT]:
			conv = float(raw_num)
		else:
			# try converting string, but guard empty
			var s = str(raw_num).strip_edges()
			if s == "":
				push_error("evaluate_structure: empty numeric token at index %d" % i)
				return
			conv = float(s)
		numbers.append(conv)
	
	# quick sanity check
	if numbers.size() != ops.size() + 1:
		push_error("evaluate_structure: mismatch sizes (numbers: %d, ops: %d)" % [numbers.size(), ops.size()])
		print("equacao_duplets =", self.equacao_duplets)
		print("numbers =", numbers)
		print("ops =", ops)
		return
	
	# 1) collapse * and / left-to-right, with debug output
	var idx: int = 0
	while idx < ops.size():
		var op: String = str(ops[idx])
		if op == "*" or op == "/":
			# guard access
			if idx + 1 >= numbers.size():
				push_error("evaluate_structure: unexpected index %d (numbers size %d)" % [idx+1, numbers.size()])
				return
	
			var a: float = float(numbers[idx])
			var b: float = float(numbers[idx + 1])
			var result: float = 0.0
	
			if op == "*":
				result = a * b
			else:
				# safer zero check
				if is_equal_approx(b, 0.0):
					# full debug dump so you can see why b is zero
					push_error("division by zero in evaluate_structure at idx %d" % idx)
					print("  idx =", idx)
					print("  op =", op)
					print("  a (raw) =", numbers[idx], "a =", a)
					print("  b (raw) =", numbers[idx + 1], "b =", b)
					print("  numbers =", numbers)
					print("  ops =", ops)
					# bail out early so you can inspect state
					return
				result = a / b
	
			# replace a and remove next number and op
			numbers[idx] = result
			numbers.remove_at(idx + 1)
			ops.remove_at(idx)
			# do not increment idx so next op at same index is rechecked
		else:
			idx += 1
	
	# 2) now do + and - left-to-right
	var resposta_calculada: float = float(numbers[0])
	for j in range(ops.size()):
		var op2: String = str(ops[j])
		var val: float = float(numbers[j + 1])
		if op2 == "+":
			resposta_calculada += val
		elif op2 == "-":
			resposta_calculada -= val
		else:
			push_error("unexpected operator: %s" % op2)
			print("  remaining numbers:", numbers)
			print("  remaining ops:", ops)
			return
	
	self.respostaFinal = resposta_calculada
	
	############################
	# evaluating time to solve #
	############################
	var op_times = {"+": 1.0, "-": 2.5, "*": 5, "/": 5}
	total_time = 15
	
	for duplet in equacao_duplets:
		if duplet[0] in op_times:
			total_time += op_times[duplet[0]]
	
	return












func structure_to_text(duplets: Array) -> String:
	var s: String = ""
	
	for i in range(duplets.size()):
		var op: String = str(duplets[i][0])
		var n: int = int(duplets[i][1])
		
		if op == '-1':
			s += str(n)
		elif op == '*':
			s += ' x ' + str(n)
		else:
			s += ' ' + op + ' ' + str(n)
	
	return s










func recebeResposta(input: String):
	var difRespostas = abs(float(input) - float(respostaFinal))
	if !(difRespostas <= tolerancia_resposta):
		return
	
	print("reposta certa!!")
	Global.play_sound("enemydamaged")
	
	var op_weights = {"+": 0.7, "-": 0.8, "*": 1.1, "/": 1.2}
	var valor_pontos = float(difficulty * 1.5 + complexidade * 2 + equacao_duplets.size() * 0.3)
	
	for duplet in equacao_duplets:
		if duplet[0] in op_weights:
			valor_pontos += op_weights[duplet[0]]
	
	TelaJogo.addpontos(valor_pontos, difficulty, complexidade)
	
	###################
	var dead_particles = TipoDeadEnemyParticles.instantiate()
	self.get_parent().add_child(dead_particles)
	###################
	
	self.queue_free()








func _on_timer_to_attack_timeout() -> void:
	TelaJogo.atacado()
	
