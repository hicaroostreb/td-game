extends CanvasLayer
class_name HUD

@onready var gold_label: Label = $MarginContainer/VBoxContainer/TopBar/GoldLabel
@onready var lives_label: Label = $MarginContainer/VBoxContainer/TopBar/LivesLabel
@onready var wave_label: Label = $MarginContainer/VBoxContainer/TopBar/WaveLabel
@onready var start_wave_button: Button = $MarginContainer/VBoxContainer/StartWaveButton

func _ready() -> void:
	_connect_signals()
	_update_all_ui()
	print("[HUD] Inicializada")

func _connect_signals() -> void:
	# Conectar sinais do GameManager
	GameManager.gold_changed.connect(_on_gold_changed)
	GameManager.lives_changed.connect(_on_lives_changed)
	GameManager.wave_changed.connect(_on_wave_changed)
	GameManager.game_over.connect(_on_game_over)
	GameManager.wave_timer_tick.connect(_on_wave_timer_tick)
	
	# Conectar botão
	start_wave_button.pressed.connect(_on_start_wave_pressed)

func _update_all_ui() -> void:
	_on_gold_changed(GameManager.gold)
	_on_lives_changed(GameManager.lives)
	_on_wave_changed(GameManager.current_wave)

# Callbacks dos sinais
func _on_gold_changed(new_amount: int) -> void:
	gold_label.text = "Gold: %d" % new_amount

func _on_lives_changed(new_amount: int) -> void:
	lives_label.text = "Lives: %d" % new_amount

func _on_wave_changed(new_wave: int) -> void:
	var total_waves := WavesConfig.get_total_waves()
	wave_label.text = "Wave: %d/%d" % [new_wave, total_waves]
	
	# Desabilitar botão durante wave ativa
	start_wave_button.disabled = GameManager.is_wave_active
	if GameManager.is_wave_active:
		start_wave_button.text = "Wave Active..."
	else:
		start_wave_button.text = "Start Wave"

func _on_game_over() -> void:
	start_wave_button.disabled = true
	start_wave_button.text = "GAME OVER"
	print("[HUD] Game Over exibido")

func _on_start_wave_pressed() -> void:
	print("[HUD] Botão Start Wave pressionado")
	GameManager.request_next_wave()

func _on_wave_timer_tick(seconds_left: float) -> void:
	if seconds_left > 0.0:
		start_wave_button.text = "Next Wave (%.0fs)" % seconds_left
		start_wave_button.disabled = false
	else:
		start_wave_button.text = "Start Wave"
		start_wave_button.disabled = false
