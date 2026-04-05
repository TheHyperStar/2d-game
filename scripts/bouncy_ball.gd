class_name BouncyBall extends CircleCharacter


var velocity: Vector2 = Vector2.ZERO
@export var bounciness = 0.75

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	pass # Replace with function body.

func collide_and_bounce(amount_x, amount_y) -> void:
	var collision = get_collisions(amount_x, amount_y)
	
	if collision[COLLISION_DOES_COLLIDE]:
		var edge_normal: Vector2 = collision[COLLISION_OBJECT].normal_of_edge(collision[COLLISION_INDEX])
		var speed_magnitude = Vector2(velocity.x, velocity.y).length()
		
		# Find bounce direction by reflecting velocity vector around the ground normal.
		var edge_normal_angle = (edge_normal).angle()
		var movement_angle = Vector2(amount_x, amount_y).angle()
		var bounce_angle = edge_normal_angle + (edge_normal_angle - movement_angle)
		
		velocity.x = cos(bounce_angle) * speed_magnitude * -1
		velocity.y = sin(bounce_angle) * speed_magnitude * -1
		
		snap_at_position(collision[COLLISION_OBJECT], collision[COLLISION_INDEX], collision[COLLISION_POSITION], SnapMode.NULL)
		#position.x = collision[COLLISION_POSITION].x - (cos(bounce_angle) * (radius + 1))
		#position.y = collision[COLLISION_POSITION].y - (sin(bounce_angle) * (radius + 1))
	else:
		position.x += amount_x
		position.y += amount_y
		
	
	# return [does_collide, collision_object, collision_index, collision_position]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func character_process(delta: float) -> void:
	velocity.y += 1600 * delta
	collide_and_bounce(velocity.x * delta, velocity.y * delta)
	super(delta)
