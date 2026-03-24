class_name MovingPlatform extends SplineTerrain

var point1: Vector2
var point2: Vector2
@export var speed: float = 200.0

var path_length: float
var current_path_position: float = 0

var direction: float = 1.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	point1 = $point1.global_position
	point2 = $point2.global_position
	position = point1
	path_length = point1.distance_to(point2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	current_path_position += speed * direction * delta
	
	if current_path_position > path_length:
		current_path_position = path_length
		direction = -1.0
	elif current_path_position < 0:
		current_path_position = 0
		direction = 1.0
		
	position = lerp(point1, point2, current_path_position / path_length)

func velocity_at_position(position: Vector2):
	var direction_normalized: Vector2 = (point2 - point1).normalized() * direction
	return direction_normalized * speed
