extends Enemy
class_name Bacteria

@export var can_divide: bool = true
@export var divide_chance: float = 0.5

func _ready() -> void:
	speed = 80.0
	max_health = 40
	gold_reward = 15
	enemy_type = "bacteria"
	
	super._ready()
	
	if sprite:
		sprite.modulate = Color(0.2, 1.0, 0.2)  # Verde

func _on_death() -> void:
	if can_divide and randf() < divide_chance:
		print("[Bacteria] DIVISÃO! Spawnando 2 bactérias menores")
		_spawn_division()

func _spawn_division() -> void:
	for i in range(2):
		var bacteria_scene = load("res://scenes/enemies/Bacteria.tscn")
		var new_bacteria = bacteria_scene.instantiate()
		
		new_bacteria.speed = speed * 1.2
		new_bacteria.max_health = int(max_health * 0.4)
		new_bacteria.can_divide = false
		new_bacteria.gold_reward = 5
		
		get_parent().add_child(new_bacteria)
		new_bacteria.progress = progress
		new_bacteria.progress += (i - 0.5) * 5.0
