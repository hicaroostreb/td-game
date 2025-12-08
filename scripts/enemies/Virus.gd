extends Enemy
class_name Virus

func _ready() -> void:
	speed = 150.0
	max_health = 15
	gold_reward = 10
	enemy_type = "virus"
	
	super._ready()
	
	# Só configura se sprite existir
	if sprite:
		sprite.modulate = Color(1.0, 0.2, 0.2)  # Vermelho
		sprite.scale = Vector2(0.8, 0.8)
