extends Resource
class_name WaveData

@export var wave_number: int = 1

# Contadores de cada tipo de inimigo
@export var virus_count: int = 0
@export var bacteria_count: int = 0
@export var fungo_count: int = 0

@export var spawn_interval: float = 1.0

# Stats base para cada tipo (opcional - cada inimigo já tem seus stats)
@export var speed_multiplier: float = 1.0  # Multiplica velocidade base
@export var health_multiplier: float = 1.0  # Multiplica vida base

func get_total_enemies() -> int:
	return virus_count + bacteria_count + fungo_count

func get_description() -> String:
	return "Wave %d: %d inimigos (V:%d B:%d F:%d)" % [
		wave_number, 
		get_total_enemies(),
		virus_count,
		bacteria_count,
		fungo_count
	]

func is_empty() -> bool:
	return get_total_enemies() == 0

# Retorna lista de inimigos para spawnar (embaralhada)
func get_enemy_spawn_list() -> Array[String]:
	var spawn_list: Array[String] = []
	
	# Adiciona vírus
	for i in range(virus_count):
		spawn_list.append("virus")
	
	# Adiciona bactérias
	for i in range(bacteria_count):
		spawn_list.append("bacteria")
	
	# Adiciona fungos
	for i in range(fungo_count):
		spawn_list.append("fungo")
	
	# Embaralha para variar ordem
	spawn_list.shuffle()
	
	return spawn_list
