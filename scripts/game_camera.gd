class_name GameCamera extends Camera2D

# This is the GAME CAMERA.  
# It will calculate the camera object zoom depending on the screen's resolution.
# That way, the view will always look the same no matter what display you use.

@export var camera_width: float = 1600 # The width of the camera's display, in distance units.

var default_limit_left: float
var default_limit_right: float
var default_limit_top: float
var default_limit_bottom: float

var default_smoothing_enabled: bool
var default_smoothing_speed: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().root.size_changed.connect(_on_viewport_size_changed)
	calculate_zoom()
	
	default_limit_left = limit_left
	default_limit_right = limit_right
	default_limit_top = limit_top
	default_limit_bottom = limit_bottom
	
	default_smoothing_enabled = position_smoothing_enabled
	default_smoothing_speed = position_smoothing_speed
	
	Globals.camera = self

func _on_viewport_size_changed() -> void:
	calculate_zoom()
	
# Calculate the zoom factor from camera_width and screen resolution.
func calculate_zoom() -> void:
	var zoom_amount = get_viewport_rect().size.x / camera_width
	zoom.x = zoom_amount
	zoom.y = zoom_amount
	
# Called when you enter a camera zone.  Applies the zone's properties to the camera.
func apply_zone_constraints(zone: CameraZone) -> void:
	limit_left = zone.position.x + zone.limit_left
	limit_right = zone.position.x + zone.limit_right
	limit_top = zone.position.y + zone.limit_top
	limit_bottom = zone.position.y + zone.limit_bottom
	
	print("Limit left: ", limit_left)
	print("Limit right: ", limit_right)
	print("Limit top: ", limit_top)
	print("Limit bottom: ", limit_bottom)
	
	position_smoothing_enabled = zone.position_smoothing_enabled
	position_smoothing_speed = zone.position_smoothing_speed
	
func remove_zone_constraints() -> void:
	limit_left = default_limit_left
	limit_right = default_limit_right
	limit_top = default_limit_top
	limit_bottom = default_limit_bottom
	
	position_smoothing_enabled = default_smoothing_enabled
	position_smoothing_speed = default_smoothing_speed
