class_name CameraZone extends Zone

@export var limit_left: float = -99999999
@export var limit_right: float = 99999999
@export var limit_top: float = -99999999
@export var limit_bottom: float = 99999999

@export var position_smoothing_enabled: bool = true
@export var position_smoothing_speed: float = 10.0
var hitbox: Rect2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	for node in get_children():
		if node is CollisionShape2D:
			hitbox = node.shape.get_rect()
			
	Globals.add_camera_zone(self)
	
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		Globals.remove_camera_zone(self)
