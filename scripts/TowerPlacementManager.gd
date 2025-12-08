extends Node2D
class_name TowerPlacementManager

@export var tilemap_layer: TileMapLayer

var tower_selection_menu
var occupied_tiles: Dictionary = {}
var selected_tile_pos: Vector2i = Vector2i(-1, -1)

const TOWER_SCENES = {
	"macrofago": preload("res://scenes/towers/Macrofago.tscn"),
	"neutrofilo": preload("res://scenes/towers/Neutrofilo.tscn"),
	"eosinofilo": preload("res://scenes/towers/Eosinofilo.tscn")
}

const TOWER_COSTS = {
	"macrofago": 50,
	"neutrofilo": 70,
	"eosinofilo": 75
}

func _ready() -> void:
	if tilemap_layer == null:
		push_error("[TowerPlacement] TileMapLayer não configurado!")
		return
	
	var menu_scene = load("res://scenes/ui/tower_selection_menu.tscn")
	if menu_scene == null:
		push_error("[TowerPlacement] Menu scene não encontrada!")
		return
	
	tower_selection_menu = menu_scene.instantiate()
	add_child(tower_selection_menu)
	
	if tower_selection_menu.has_signal("tower_selected"):
		tower_selection_menu.tower_selected.connect(_on_tower_selected)
	else:
		push_error("[TowerPlacement] Menu não tem sinal tower_selected!")
	
	if tower_selection_menu.has_signal("cancelled"):
		tower_selection_menu.cancelled.connect(_on_menu_cancelled)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		
		if tower_selection_menu and tower_selection_menu.visible:
			return
		
		var mouse_pos: Vector2 = get_global_mouse_position()
		var space_state := get_world_2d().direct_space_state
		
		var params := PhysicsPointQueryParameters2D.new()
		params.position = mouse_pos
		params.collide_with_areas = true
		params.collide_with_bodies = true
		
		var result := space_state.intersect_point(params)

		var clicked_on_tower := false
		for hit in result:
			var collider: Object = hit.get("collider")
			if collider == null:
				continue
			if collider.is_in_group("towers") or (collider.get_parent() and collider.get_parent().is_in_group("towers")):
				clicked_on_tower = true
				break
		
		if clicked_on_tower:
			return
		
		_deselect_all_towers()
		_try_open_menu()

func _deselect_all_towers() -> void:
	var towers = get_tree().get_nodes_in_group("towers")
	for t in towers:
		if t.has_method("deselect"):
			t.deselect()

func _try_open_menu() -> void:
	if tilemap_layer == null:
		return
	
	var mouse_pos := get_global_mouse_position()
	var tile_pos := tilemap_layer.local_to_map(tilemap_layer.to_local(mouse_pos))
	
	if not _is_tile_buildable(tile_pos):
		return
	
	if occupied_tiles.has(tile_pos):
		return
	
	selected_tile_pos = tile_pos
	tower_selection_menu.show_at_position(mouse_pos)

func _on_tower_selected(tower_type: String) -> void:
	if selected_tile_pos == Vector2i(-1, -1):
		return
	
	var cost = TOWER_COSTS[tower_type]
	
	if not GameManager.spend_gold(cost):
		return
	
	_build_tower(selected_tile_pos, tower_type)
	selected_tile_pos = Vector2i(-1, -1)

func _build_tower(tile_pos: Vector2i, tower_type: String) -> void:
	var tower_scene = TOWER_SCENES[tower_type]
	var tower = tower_scene.instantiate()
	
	get_parent().add_child(tower)
	
	var world_pos := tilemap_layer.to_global(tilemap_layer.map_to_local(tile_pos))
	tower.global_position = world_pos
	
	occupied_tiles[tile_pos] = tower

func _on_menu_cancelled() -> void:
	selected_tile_pos = Vector2i(-1, -1)

func _is_tile_buildable(tile_pos: Vector2i) -> bool:
	var tile_data := tilemap_layer.get_cell_tile_data(tile_pos)
	if tile_data == null:
		return false
	if not tile_data.has_custom_data("is_buildable"):
		return false
	return tile_data.get_custom_data("is_buildable")
