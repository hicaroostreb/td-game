extends Control
class_name TowerSelectionMenu

signal tower_selected(tower_type: String)
signal cancelled

@onready var macrofago_btn: Button = $VBoxContainer/MacrofagoBtn
@onready var neutrofilo_btn: Button = $VBoxContainer/NeutrofiloBtn
@onready var eosinofilo_btn: Button = $VBoxContainer/EosinofiloBtn

const TOWER_COSTS = {
	"macrofago": 50,
	"neutrofilo": 70,
	"eosinofilo": 75
}

func _ready() -> void:
	if macrofago_btn == null:
		push_error("[TowerMenu] MacrofagoBtn é NULL!")
		return
	if neutrofilo_btn == null:
		push_error("[TowerMenu] NeutrofiloBtn é NULL!")
		return
	if eosinofilo_btn == null:
		push_error("[TowerMenu] EosinofiloBtn é NULL!")
		return
	
	macrofago_btn.pressed.connect(_on_macrofago_pressed)
	neutrofilo_btn.pressed.connect(_on_neutrofilo_pressed)
	eosinofilo_btn.pressed.connect(_on_eosinofilo_pressed)
	
	hide()

func show_at_position(pos: Vector2) -> void:
	global_position = Vector2(pos.x - size.x / 2, pos.y - size.y - 10)
	_update_buttons()
	show()

func _update_buttons() -> void:
	var gold = GameManager.gold
	macrofago_btn.disabled = (gold < TOWER_COSTS["macrofago"])
	neutrofilo_btn.disabled = (gold < TOWER_COSTS["neutrofilo"])
	eosinofilo_btn.disabled = (gold < TOWER_COSTS["eosinofilo"])

func _on_macrofago_pressed() -> void:
	print("[TowerMenu] Macrófago selecionado")
	tower_selected.emit("macrofago")
	hide()

func _on_neutrofilo_pressed() -> void:
	print("[TowerMenu] Neutrófilo selecionado")
	tower_selected.emit("neutrofilo")
	hide()

func _on_eosinofilo_pressed() -> void:
	print("[TowerMenu] Eosinófilo selecionado")
	tower_selected.emit("eosinofilo")
	hide()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		await get_tree().process_frame
		
		var mouse_pos = get_global_mouse_position()
		var menu_rect = get_global_rect()
		
		if not menu_rect.has_point(mouse_pos):
			cancelled.emit()
			hide()
			get_viewport().set_input_as_handled()
