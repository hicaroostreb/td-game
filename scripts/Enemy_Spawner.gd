extends Node2D
class_name EnemySpawner

@export var spawn_path: Path2D

# Scenes dos inimigos
const ENEMY_SCENES = {
	"virus": preload("res://scenes/enemies/Virus.tscn"),
	"bacteria": preload("res://scenes/enemies/Bacteria.tscn"),
	"fungo": preload("res://scenes/enemies/Fungo.tscn")
}

var _current_wave_data: WaveData = null
var _spawn_queue: Array[String] = []
var _enemies_spawned: int = 0
var _spawn_timer: float = 0.0
var _is_spawning: bool = false

func _ready() -> void:
	_validate_configuration()
	print("[EnemySpawner] Pronto e aguardando start_wave()")

func _validate_configuration() -> void:
	if spawn_path == null:
		push_error("[EnemySpawner] spawn_path não configurada!")

func start_wave(wave_number: int) -> void:
	_current_wave_data = WavesConfig.get_wave(wave_number)
	
	if _current_wave_data == null:
		push_error("[EnemySpawner] Wave %d não existe!" % wave_number)
		return
	
	if _current_wave_data.is_empty():
		push_error("[EnemySpawner] Wave %d está vazia!" % wave_number)
		return
	
	# Prepara fila de spawn
	_spawn_queue = _current_wave_data.get_enemy_spawn_list()
	_enemies_spawned = 0
	_spawn_timer = 0.0
	_is_spawning = true
	
	print("[EnemySpawner] ===== INICIANDO ", _current_wave_data.get_description(), " =====")
	GameManager.start_wave(wave_number)

func _process(delta: float) -> void:
	if not _is_spawning:
		return
	
	# Spawn de inimigos
	if not _spawn_queue.is_empty():
		_spawn_timer += delta
		if _spawn_timer >= _current_wave_data.spawn_interval:
			_spawn_next_enemy()
			_spawn_timer = 0.0
	else:
		# Todos spawnados, para de spawnar
		_finish_spawning()

func _spawn_next_enemy() -> void:
	if _spawn_queue.is_empty():
		return
	
	var enemy_type = _spawn_queue.pop_front()
	_spawn_enemy(enemy_type)

func _spawn_enemy(enemy_type: String) -> void:
	if not ENEMY_SCENES.has(enemy_type):
		push_error("[EnemySpawner] Tipo desconhecido: ", enemy_type)
		return
	
	if spawn_path == null:
		return
	
	var enemy_scene = ENEMY_SCENES[enemy_type]
	var enemy := enemy_scene.instantiate() as Enemy
	
	spawn_path.add_child(enemy)
	
	# Aplica multiplicadores da wave
	if _current_wave_data.speed_multiplier != 1.0:
		enemy.speed *= _current_wave_data.speed_multiplier
	
	if _current_wave_data.health_multiplier != 1.0:
		enemy.max_health = int(enemy.max_health * _current_wave_data.health_multiplier)
		enemy.current_health = enemy.max_health
	
	_enemies_spawned += 1
	enemy.name = "%s_%d_%d" % [enemy_type.capitalize(), _current_wave_data.wave_number, _enemies_spawned]
	
	
func _finish_spawning() -> void:
	_is_spawning = false
	print("[EnemySpawner] Todos inimigos spawnados! Aguardando eliminação...")
	
	# Monitora quando todos morrerem
	await get_tree().create_timer(0.5).timeout
	_check_wave_completion()

func _check_wave_completion() -> void:
	# Espera todos inimigos serem eliminados
	while true:
		var remaining_enemies := get_tree().get_nodes_in_group("enemies")
		
		if remaining_enemies.is_empty():
			print("[EnemySpawner] ===== WAVE ", _current_wave_data.wave_number, " CONCLUÍDA! =====")
			GameManager.end_wave()
			_current_wave_data = null
			break
		
		await get_tree().create_timer(0.5).timeout

func get_current_wave() -> int:
	if _current_wave_data:
		return _current_wave_data.wave_number
	return 0

func get_enemies_remaining() -> int:
	return _spawn_queue.size() + get_tree().get_nodes_in_group("enemies").size()
