class_name MovingPlatform extends SplineTerrain

var point1: Vector2
var point2: Vector2
@export var speed: float = 200.0
@export var movement_type: PlatformMovementType = PlatformMovementType.BASIC

var path_length: float
var current_path_position: float = 0

var direction: float = 1.0

var cosine_phase: float = 0

# BASIC - Platform moves at a constant rate.
# COSINE - Platform speeds up and slows down.
enum PlatformMovementType {BASIC, COSINE}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	point1 = $point1.global_position
	point2 = $point2.global_position
	position = point1
	path_length = point1.distance_to(point2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match movement_type:
		PlatformMovementType.BASIC:
			current_path_position += speed * direction * delta
			
			if current_path_position > path_length:
				current_path_position = path_length
				direction = -1.0
			elif current_path_position < 0:
				current_path_position = 0
				direction = 1.0
				
			position = lerp(point1, point2, current_path_position / path_length)
		
		PlatformMovementType.COSINE:
			cosine_phase += speed * direction * delta / path_length
			
			if cosine_phase >= PI:
				cosine_phase = PI
				direction = -1.0
			elif cosine_phase < 0:
				cosine_phase = 0
				direction = 1.0
				
			position = lerp(point1, point2, ((cos(cosine_phase) * -0.5) + 0.5))

# Calculate velocity as the derivative of the position.
func velocity_at_position(position: Vector2) -> Vector2:
	match movement_type:
		PlatformMovementType.BASIC:
			var direction_normalized: Vector2 = (point2 - point1).normalized() * direction
			return direction_normalized * speed
		PlatformMovementType.COSINE:
			var difference = (point2 - point1) * direction
			return 0.4 * difference * sin(cosine_phase) * speed / path_length
	return Vector2.ZERO
