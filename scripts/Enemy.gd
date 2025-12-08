extends PathFollow2D
class_name Enemy

@export var speed: float = 100.0
@export var max_health: int = 50
@export var gold_reward: int = 10

# OPCIONAL - pode não existir
@onready var sprite: AnimatedSprite2D = $EnemySprite if has_node("EnemySprite") else null
@onready var detection_area: CharacterBody2D = $DetectionArea if has_node("DetectionArea") else null
@onready var health_bar_container: Control = $HealthBar if has_node("HealthBar") else null
@onready var green_fill: ColorRect = $HealthBar/GreenFill if has_node("HealthBar/GreenFill") else null

var current_health: int
var enemy_type: String = "generic"

func _ready() -> void:
	current_health = max_health
	_setup_detection_area()
	_update_health_bar()
	
	if health_bar_container:
		health_bar_container.top_level = true
	
	print("[", enemy_type.capitalize(), "] Spawned - HP:", max_health, " Speed:", speed)

func _process(delta: float) -> void:
	progress += speed * delta
	
	if health_bar_container:
		health_bar_container.global_position = global_position + Vector2(-20, -30)
	
	if progress_ratio >= 1.0:
		_reached_end()

func _setup_detection_area() -> void:
	if detection_area:
		detection_area.add_to_group("enemies")

func take_damage(amount: int) -> void:
	current_health -= amount
	_update_health_bar()
	
	print("[", enemy_type.capitalize(), "] -", amount, " HP (", current_health, "/", max_health, ")")
	
	if current_health <= 0:
		_die()

func _update_health_bar() -> void:
	if not green_fill:
		return
	
	var hp_percent = float(current_health) / float(max_health)
	hp_percent = clamp(hp_percent, 0.0, 1.0)
	
	green_fill.anchor_right = hp_percent

func _die() -> void:
	print("[", enemy_type.capitalize(), "] Morreu!")
	GameManager.add_gold(gold_reward)
	
	_on_death()
	
	queue_free()

func _on_death() -> void:
	# Virtual - sobrescrito nas classes filhas
	pass

func _reached_end() -> void:
	print("[", enemy_type.capitalize(), "] Chegou ao fim!")
	GameManager.lose_life(1)
	queue_free()

func get_enemy_type() -> String:
	return enemy_type
