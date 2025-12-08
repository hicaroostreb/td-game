extends Tower
class_name Neutrofilo

@export var blast_radius: float = 80.0
@export var max_targets: int = 3

func _ready() -> void:
	tower_name = "Neutrófilo"
	damage = 8
	fire_rate = 0.5
	detection_range = 200.0
	
	super._ready()
	
	# Bonus de dano contra Vírus
	bonus_damage_types = ["virus"]
	bonus_damage_multiplier = 1.5  # 8 * 1.5 = 12 contra vírus

# SOBRESCREVE ataque do pai para fazer AOE
func _attack_target(target: Node) -> void:
	if not is_instance_valid(target):
		_enemies_in_range.erase(target)
		current_target = null
		return
	
	print("[Neutrófilo] EXPLOSÃO AOE no ", target.name)
	
	# Pega inimigos em área de explosão
	var targets_in_blast = _get_enemies_in_blast(target.global_position)
	
	# Ataca todos (até max_targets)
	for enemy in targets_in_blast:
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			var final_damage = damage
			
			# Aplica bonus contra vírus
			if enemy.has_method("get_enemy_type"):
				var enemy_type = enemy.get_enemy_type()
				if enemy_type in bonus_damage_types:
					final_damage = int(damage * bonus_damage_multiplier)
					print("[Neutrófilo] BONUS Anti-Vírus! ", final_damage, " dmg")
			
			enemy.take_damage(final_damage)
	
	# Procura novo alvo
	if not is_instance_valid(current_target):
		_find_new_target()

func _get_enemies_in_blast(center: Vector2) -> Array:
	var nearby = []
	
	for enemy in _enemies_in_range:
		if is_instance_valid(enemy):
			var distance = enemy.global_position.distance_to(center)
			if distance <= blast_radius:
				nearby.append(enemy)
	
	# Limita a max_targets
	if nearby.size() > max_targets:
		nearby = nearby.slice(0, max_targets)
	
	return nearby
