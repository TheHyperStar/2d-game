class_name SwingingPlatform extends SplineTerrain

@export var radius: float = 300
@export var angle_span: float = 90.0
@export var cycle_frequency: float = 0.25	# The frequency of cycles, in hZ.

@export var cycle_angle: float = 0	# The angle used to calculate your current rotation, in radians.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotation_degrees = (sin(cycle_angle) * angle_span/2.0)
	
	cycle_angle += 2*PI*delta * cycle_frequency
	if cycle_angle >= 2*PI:
		cycle_angle -= 2*PI
		
	pass

func velocity_at_position(position: Vector2):
	var angular_velocity = cycle_frequency*cos(cycle_angle * cycle_frequency) * (angle_span/2.0)
	
	return Vector2.ZERO
