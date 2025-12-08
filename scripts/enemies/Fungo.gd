extends Enemy
class_name Fungo

@export var regen_rate: float = 2.0
var regen_timer: float = 0.0

func _ready() -> void:
	speed = 50.0
	max_health = 100
	gold_reward = 25
	enemy_type = "fungo"
	
	super._ready()
	
	if sprite:
		sprite.modulate = Color(0.55, 0.27, 0.07)  # Marrom
		sprite.scale = Vector2(1.5, 1.5)

func _process(delta: float) -> void:
	super._process(delta)
	_regenerate(delta)

func _regenerate(delta: float) -> void:
	regen_timer += delta
	
	if regen_timer >= 1.0:
		if current_health < max_health:
			var regen_amount = int(regen_rate)
			current_health += regen_amount
			
			if current_health > max_health:
				current_health = max_health
			
			_update_health_bar()
			print("[Fungo] Regenerou +", regen_amount, " HP (", current_health, "/", max_health, ")")
		
		regen_timer = 0.0

func take_damage(amount: int) -> void:
	regen_timer = 0.0
	super.take_damage(amount)
