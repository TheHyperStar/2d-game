class_name RoundPlayer extends RoundCharacter

const ACCELERATION = 3000
const AIR_ACCELERATION = 2000
const MAX_SPEED = 500
const JUMP_VELOCITY = -500

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	pass # Replace with function body.

func jump() -> void:
	unsnap()
	position.y -= 5
	vertical_velocity = JUMP_VELOCITY
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#print("Snap Mode: ", snap_mode)
	var input = Input.get_axis("left", "right")
	#print("")
	var accel = ACCELERATION if snapped else AIR_ACCELERATION
	
	if input > 0:
		if forward_velocity < MAX_SPEED:
			forward_velocity += accel * delta
	elif input < 0:
		if forward_velocity > MAX_SPEED * -1:
			forward_velocity -= accel  * delta
		
	else:
		if forward_velocity > 0:
			forward_velocity -= accel * delta
			if forward_velocity < 0:
				forward_velocity = 0
				
		elif forward_velocity < 0:
			forward_velocity += accel * delta
			if forward_velocity > 0:
				forward_velocity = 0
	
	match snap_mode:
		SnapMode.NONE:
			vertical_velocity += 1000.0 * delta
			print("Airrrrrr!")
			move_in_air(forward_velocity * delta, vertical_velocity * delta)
		SnapMode.GROUND:
			if Input.is_action_just_pressed("jump"):
				jump()
			else:
				print("Grounddddd!")
				move_on_ground(forward_velocity * delta)
		SnapMode.WALL:
			vertical_velocity += 400.0 * delta
			move_on_wall(vertical_velocity * delta)
			print("Wallllll!")
		
		
	#if snap_mode == SnapMode.NONE:
	#	vertical_velocity += 1000.0 * delta
	#	move_in_air(forward_velocity * delta, vertical_velocity * delta)
	#else:
	#	if Input.is_action_just_pressed("jump"):
	#		jump()
	#	else:
	#		move_on_ground(forward_velocity * delta)
