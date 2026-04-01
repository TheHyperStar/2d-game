class_name BouncyBall extends CircleCharacter


var velocity: Vector2 = Vector2.ZERO
@export var bounciness = 0.75

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	pass # Replace with function body.

func collide_and_bounce(amount_x, amount_y) -> void:
	var collision = get_collisions(amount_x, amount_y)
	
	if collision.does_collide:
		var edge_normal: Vector2 = collision.collision_object.normal_of_edge(collision.collision_index)
		var speed_magnitude = Vector2(amount_x, amount_y).length()
		
		var edge_normal_angle = edge_normal.angle()
		var movement_angle = Vector2(amount_x, amount_y).angle()
		var bounce_angle = edge_normal_angle + (edge_normal_angle - movement_angle)
		
		velocity.x = cos(bounce_angle) * -1 * speed_magnitude
	
	# return [does_collide, collision_object, collision_index, collision_position]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func character_process(delta: float) -> void:
	
	super(delta)
