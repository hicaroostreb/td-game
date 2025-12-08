extends Node2D
class_name Tower

@export var tower_name: String = "Torre"
@export var damage: int = 5
@export var fire_rate: float = 1.0
@export var detection_range: float = 250.0

var bonus_damage_types: Array[String] = []
var bonus_damage_multiplier: float = 1.0

@onready var detection_area: Area2D = $DetectionArea if has_node("DetectionArea") else null
@onready var detection_shape: CollisionShape2D = $DetectionArea/CollisionShape2D if has_node("DetectionArea/CollisionShape2D") else null

var _enemies_in_range: Array[Enemy] = []
var current_target: Enemy = null
var attack_timer: float = 0.0
var can_attack: bool = true

# Sistema de range visual
var range_indicator: Line2D = null
var is_selected: bool = false

func _ready() -> void:
	print("[", tower_name, "] Inicializada - DMG:", damage, " FR:", fire_rate, " Range:", detection_range)
	
	if detection_shape and detection_shape.shape is CircleShape2D:
		detection_shape.shape.radius = detection_range
	
	if detection_area:
		detection_area.monitoring = true
		detection_area.monitorable = true
		detection_area.collision_layer = 1 << 1          # layer 2
		detection_area.collision_mask = 0x7FFFFFFF       # enxerga tudo
		
		detection_area.body_entered.connect(_on_detection_area_body_entered)
		detection_area.body_exited.connect(_on_detection_area_body_exited)
		detection_area.input_event.connect(_on_click_tower)
	
	_create_range_indicator()
	add_to_group("towers")

func _process(delta: float) -> void:
	if not can_attack:
		attack_timer += delta
		if attack_timer >= fire_rate:
			can_attack = true
			attack_timer = 0.0
	
	if current_target and is_instance_valid(current_target) and can_attack:
		_attack_target(current_target)
		can_attack = false
		attack_timer = 0.0

func _on_detection_area_body_entered(body: Node2D) -> void:
	var enemy: Enemy = null
	
	if body is Enemy:
		enemy = body
	elif body.get_parent() and body.get_parent() is Enemy:
		enemy = body.get_parent() as Enemy
	
	if enemy == null:
		return
	
	if enemy not in _enemies_in_range:
		_enemies_in_range.append(enemy)
	if current_target == null:
		current_target = enemy

func _on_detection_area_body_exited(body: Node2D) -> void:
	var enemy: Enemy = null
	
	if body is Enemy:
		enemy = body
	elif body.get_parent() and body.get_parent() is Enemy:
		enemy = body.get_parent() as Enemy
	
	if enemy == null:
		return
	
	_enemies_in_range.erase(enemy)
	if enemy == current_target:
		current_target = null
		_find_new_target()

func _attack_target(target: Enemy) -> void:
	if not is_instance_valid(target):
		_enemies_in_range.erase(target)
		current_target = null
		return
	
	var final_damage = damage
	
	if target.has_method("get_enemy_type"):
		var enemy_type = target.get_enemy_type()
		if enemy_type in bonus_damage_types:
			final_damage = int(damage * bonus_damage_multiplier)
			print("[", tower_name, "] BONUS x", bonus_damage_multiplier, " contra ", enemy_type)
	
	target.take_damage(final_damage)
	
	if not is_instance_valid(target):
		current_target = null
		_find_new_target()

func _find_new_target() -> void:
	current_target = null
	for enemy in _enemies_in_range:
		if is_instance_valid(enemy):
			current_target = enemy
			return

# ========================================
# SISTEMA DE RANGE VISUAL
# ========================================

func _create_range_indicator() -> void:
	range_indicator = Line2D.new()
	range_indicator.width = 3.0
	range_indicator.default_color = Color(0.0, 0.803, 0.084, 0.8)
	range_indicator.visible = false
	range_indicator.z_index = -1
	add_child(range_indicator)
	
	var points = PackedVector2Array()
	var segments = 64
	for i in range(segments + 1):
		var angle = (PI * 2.0 * i) / float(segments)
		var point = Vector2(cos(angle), sin(angle)) * detection_range
		points.append(point)
	
	range_indicator.points = points

# Detecta clique na torre
func _on_click_tower(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_toggle_selection()

func _toggle_selection() -> void:
	is_selected = !is_selected
	
	if range_indicator:
		range_indicator.visible = is_selected
	
	if is_selected:
		print("[", tower_name, "] SELECIONADA")
		_deselect_other_towers()
	else:
		print("[", tower_name, "] Desselecionada")

func _deselect_other_towers() -> void:
	var all_towers = get_tree().get_nodes_in_group("towers")
	for tower in all_towers:
		if tower != self and tower.has_method("deselect"):
			tower.deselect()

func deselect() -> void:
	is_selected = false
	if range_indicator:
		range_indicator.visible = false

func _enter_tree() -> void:
	add_to_group("towers")
