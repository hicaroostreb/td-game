extends Tower
class_name Macrofago

func _ready() -> void:
	tower_name = "Macrófago"
	damage = 5
	fire_rate = 1.0
	detection_range = 250.0
	
	super._ready()
