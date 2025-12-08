extends Tower
class_name Eosinofilo

@export var poison_damage: int = 2
@export var poison_duration: float = 4.0

func _ready() -> void:
	tower_name = "Eosinófilo"
	damage = 12
	fire_rate = 1.2
	detection_range = 220.0
	
	super._ready()
	
	# Bonus MASSIVO contra Fungo
	bonus_damage_types = ["fungo"]
	bonus_damage_multiplier = 2.0  # 12 * 2 = 24 contra fungo!

# SOBRESCREVE ataque para adicionar poison
func _attack_target(target: Node) -> void:
	if not is_instance_valid(target):
		_enemies_in_range.erase(target)
		current_target = null
		return
	
	# Calcular dano com bonus
	var final_damage = damage
	
	if target.has_method("get_enemy_type"):
		var enemy_type = target.get_enemy_type()
		
		if enemy_type in bonus_damage_types:
			final_damage = int(damage * bonus_damage_multiplier)
			print("[Eosinófilo] BONUS ANTI-FUNGO! ", damage, " x", bonus_damage_multiplier, " = ", final_damage)
	
	# Aplica dano direto
	target.take_damage(final_damage)
	
	# Aplica veneno
	_apply_poison(target)
	
	# Se morreu, procura novo alvo
	if not is_instance_valid(target):
		current_target = null
		_find_new_target()

func _apply_poison(target: Node) -> void:
	if not is_instance_valid(target):
		return
	
	# Se já está envenenado, não aplica de novo
	if target.has_meta("poisoned"):
		return
	
	target.set_meta("poisoned", true)
	print("[Eosinófilo] Aplicou VENENO em ", target.name)
	
	var poison_timer = Timer.new()
	target.add_child(poison_timer)
	poison_timer.wait_time = 1.0
	poison_timer.one_shot = false
	
	# Usa array para modificar dentro da lambda
	var ticks_remaining = [int(poison_duration)]
	
	poison_timer.timeout.connect(func():
		if is_instance_valid(target) and target.has_method("take_damage"):
			print("[Veneno] ", target.name, " -", poison_damage, " HP")
			target.take_damage(poison_damage)
			ticks_remaining[0] -= 1
			
			if ticks_remaining[0] <= 0:
				target.remove_meta("poisoned")
				poison_timer.queue_free()
				print("[Veneno] Efeito acabou em ", target.name)
		else:
			poison_timer.queue_free()
	)
	
	poison_timer.start()
