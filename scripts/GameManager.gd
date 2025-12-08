extends Node

# Estado do jogo
var gold: int = 100
var lives: int = 20
var current_wave: int = 0
var is_wave_active: bool = false

# Timer entre waves
var wave_end_timer: float = 0.0
var is_waiting_next_wave: bool = false
const WAVE_DELAY: float = 5.0

# Sinais para UI reagir
signal gold_changed(new_amount: int)
signal lives_changed(new_amount: int)
signal wave_changed(new_wave: int)
signal game_over
signal game_won
signal wave_completed
signal wave_timer_tick(seconds_left: float)
signal next_wave_ready

func _ready() -> void:
	print("[GameManager] Inicializado")
	print("[GameManager] Ouro: ", gold, " | Vidas: ", lives)
	print("[GameManager] Clique em Start Wave para começar")

func _process(delta: float) -> void:
	if is_waiting_next_wave:
		wave_end_timer -= delta
		wave_timer_tick.emit(max(0.0, wave_end_timer))
		
		if wave_end_timer <= 0.0:
			is_waiting_next_wave = false
			print("[GameManager] Timer acabou - próxima wave disponível")
			next_wave_ready.emit()

func _input(event: InputEvent) -> void:
	# Tecla ESPAÇO inicia próxima wave
	if event.is_action_pressed("ui_accept"):
		if not is_wave_active and not is_waiting_next_wave:
			request_next_wave()
		elif is_waiting_next_wave:
			# Pula timer se jogador apertar espaço
			skip_wave_timer()

# Controle de ouro
func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)
	print("[GameManager] +", amount, " ouro. Total: ", gold)

func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		gold_changed.emit(gold)
		print("[GameManager] -", amount, " ouro. Total: ", gold)
		return true
	else:
		print("[GameManager] Ouro insuficiente! (Tem: ", gold, " Precisa: ", amount, ")")
		return false

# Controle de vidas
func lose_life(amount: int = 1) -> void:
	lives -= amount
	lives_changed.emit(lives)
	print("[GameManager] -", amount, " vida(s). Total: ", lives)
	
	if lives <= 0:
		_trigger_game_over()

func take_damage(amount: int) -> void:
	# Alias para compatibilidade com Enemy.gd
	lose_life(amount)

# Controle de waves
func start_wave(wave_number: int) -> void:
	current_wave = wave_number
	is_wave_active = true
	is_waiting_next_wave = false
	wave_changed.emit(current_wave)
	print("[GameManager] ===== WAVE ", current_wave, " INICIADA =====")

func end_wave() -> void:
	if not is_wave_active:
		return  # Evita chamar múltiplas vezes
	
	is_wave_active = false
	wave_completed.emit()
	print("[GameManager] ===== WAVE ", current_wave, " CONCLUÍDA =====")
	
	# Verificar se há mais waves
	var total_waves := WavesConfig.get_total_waves()
	
	if current_wave >= total_waves:
		_trigger_victory()
		return
	
	# Iniciar timer para próxima wave
	wave_end_timer = WAVE_DELAY
	is_waiting_next_wave = true
	print("[GameManager] Próxima wave em %.0fs (ou pressione ESPAÇO)" % WAVE_DELAY)
	next_wave_ready.emit()

func request_next_wave() -> void:
	if is_wave_active:
		print("[GameManager] Wave já está ativa!")
		return
	
	var next_wave := current_wave + 1
	var total_waves := WavesConfig.get_total_waves()
	
	if next_wave > total_waves:
		print("[GameManager] Todas as waves já foram completadas!")
		return
	
	print("[GameManager] Requisitando wave ", next_wave, "/", total_waves)
	
	var spawner := get_tree().get_first_node_in_group("enemy_spawner")
	if spawner and spawner.has_method("start_wave"):
		spawner.start_wave(next_wave)
	else:
		push_error("[GameManager] EnemySpawner não encontrado!")

func skip_wave_timer() -> void:
	if is_waiting_next_wave:
		print("[GameManager] Timer pulado pelo jogador!")
		is_waiting_next_wave = false
		wave_end_timer = 0.0
		request_next_wave()

# Game Over
func _trigger_game_over() -> void:
	print("[GameManager] ===== GAME OVER! =====")
	is_wave_active = false
	is_waiting_next_wave = false
	game_over.emit()
	
	# Pausa o jogo
	get_tree().paused = true

# Vitória
func _trigger_victory() -> void:
	print("[GameManager] ===== VITÓRIA! TODAS AS WAVES COMPLETADAS! =====")
	print("[GameManager] Ouro final: ", gold, " | Vidas restantes: ", lives)
	is_wave_active = false
	is_waiting_next_wave = false
	game_won.emit()
	
	# Pausa o jogo
	get_tree().paused = true

# Reset (para testar ou restart)
func reset_game() -> void:
	gold = 100
	lives = 20
	current_wave = 0
	is_wave_active = false
	is_waiting_next_wave = false
	wave_end_timer = 0.0
	
	get_tree().paused = false
	
	print("[GameManager] ===== JOGO RESETADO =====")
	print("[GameManager] Ouro: ", gold, " | Vidas: ", lives)
	
	gold_changed.emit(gold)
	lives_changed.emit(lives)
	wave_changed.emit(current_wave)

# Getters úteis
func get_current_wave() -> int:
	return current_wave

func get_total_waves() -> int:
	return WavesConfig.get_total_waves()

func is_final_wave() -> bool:
	return current_wave >= WavesConfig.get_total_waves()

func get_wave_progress() -> String:
	return "%d/%d" % [current_wave, WavesConfig.get_total_waves()]
