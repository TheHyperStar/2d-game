class_name TouchPlatform extends SplineTerrain

var moving: bool = false
var movement_phase: float = 0	# Used to move the platform, from 0-PI.
var origin: Vector2

@export var movement_amount: float = 500	# Amount the platform moves.  If you want it to move down, set this to negative.
@export var movement_time: float = 4		# Time required to complete moving up and down.


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	origin = position

func on_character_collision(character: CircleCharacter, edge_index: int, position: Vector2) -> void:
	if character is CirclePlayer and not moving:
		moving = true
		
func velocity_at_position(position: Vector2):
	if moving:
		return Vector2(0.0, cos(movement_phase) * movement_amount * -1.75)
	return Vector2.ZERO
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if moving:
		if movement_phase >= PI:
			movement_phase = 0
			moving = false
		else:
			movement_phase += (PI / movement_time) * delta
		position.y = origin.y + (sin(movement_phase) * movement_amount * -2)
