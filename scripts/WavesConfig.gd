extends Node

var waves: Array[WaveData] = []

func _ready() -> void:
	_create_waves()
	print("[WavesConfig] ", waves.size(), " waves configuradas")

func _create_waves() -> void:
	# Wave 1: Tutorial - Só Vírus (rápidos e fracos)
	var wave1 := WaveData.new()
	wave1.wave_number = 1
	wave1.virus_count = 10
	wave1.bacteria_count = 0
	wave1.fungo_count = 0
	wave1.spawn_interval = 1.5
	wave1.speed_multiplier = 0.8  # 20% mais lentos
	wave1.health_multiplier = 1.0
	waves.append(wave1)
	
	# Wave 2: Introduz Bactérias
	var wave2 := WaveData.new()
	wave2.wave_number = 2
	wave2.virus_count = 8
	wave2.bacteria_count = 6
	wave2.fungo_count = 0
	wave2.spawn_interval = 1.2
	wave2.speed_multiplier = 1.0
	wave2.health_multiplier = 1.0
	waves.append(wave2)
	
	# Wave 3: Introduz Fungos (Boss Wave)
	var wave3 := WaveData.new()
	wave3.wave_number = 3
	wave3.virus_count = 10
	wave3.bacteria_count = 8
	wave3.fungo_count = 3
	wave3.spawn_interval = 1.0
	wave3.speed_multiplier = 1.0
	wave3.health_multiplier = 1.2  # 20% mais vida
	waves.append(wave3)
	
	# Wave 4: Rush de Vírus
	var wave4 := WaveData.new()
	wave4.wave_number = 4
	wave4.virus_count = 25
	wave4.bacteria_count = 0
	wave4.fungo_count = 0
	wave4.spawn_interval = 0.5
	wave4.speed_multiplier = 1.3  # 30% mais rápidos!
	wave4.health_multiplier = 0.8
	waves.append(wave4)
	
	# Wave 5: Boss Final - Muitos Fungos
	var wave5 := WaveData.new()
	wave5.wave_number = 5
	wave5.virus_count = 15
	wave5.bacteria_count = 10
	wave5.fungo_count = 8
	wave5.spawn_interval = 0.8
	wave5.speed_multiplier = 1.0
	wave5.health_multiplier = 1.5  # 50% mais vida!
	waves.append(wave5)

func get_wave(wave_number: int) -> WaveData:
	if wave_number > 0 and wave_number <= waves.size():
		return waves[wave_number - 1]
	return null

func get_total_waves() -> int:
	return waves.size()
