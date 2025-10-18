extends CPUParticles2D

@onready var particleGeneratorLife: int = 0

func _ready():
	self.emitting = true
	await get_tree().create_timer(lifetime).timeout
	queue_free()

#
#func _process(delta) -> void:
	##self.queue_free()
	#pass
