class_name CirclePlayer extends CircleCharacter

var forward_velocity: float = 0
var vertical_velocity: float = 0

var directional_input: float
var jump_acceleration_time_left: float = 0
var jump_remember_time_left: float = 0
var ground_remember_time_left = 0
var wall_remember_time_left = 0

var crouching: bool = false

const ACCELERATION: float = 1200
const GROUND_ACCELERATION: float = 1200
const GROUND_STOP_ACCELERATION: float = 2000
const AIR_ACCELERATION: float = 1200

const MAX_SPEED: float = 1000
const GRAVITY: float = 1500.0
const JUMP_SPEED: float = -400
const JUMP_ACCELERATION: float = -3000
const JUMP_ACCELERATION_TIME: float = 0.15
const SLIDE_ACCELERATION: float = 1600
const SLIDE_MAX_SPEED = 1000
const WALL_JUMP_SPEED: float = 600
const WALL_JUMP_VELOCITY: Vector2 = Vector2(600, -300)
const SLOPE_ACCELERATION_FACTOR: float = 0

var slide_factor: float = 0.25

var stored_snap_normal: Vector2
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	pass # Replace with function body.

func jump() -> void:
	print("Jump! --------------------------------------------")
	if snap_object != null:
		unsnap()
	position.y -= 1
	vertical_velocity += clamp(JUMP_SPEED - vertical_velocity, 0, JUMP_SPEED)
	jump_acceleration_time_left = JUMP_ACCELERATION_TIME
	#snap_normal = Vector2(0.0, -1.0)
	
func wall_jump(normal: Vector2) -> void:
	print("Wall jump! ---------------------------------------")
	if snap_object != null:
		unsnap()
	position += normal
	forward_velocity = sign(normal.x) * WALL_JUMP_VELOCITY.x
	vertical_velocity = WALL_JUMP_VELOCITY.y
	jump_acceleration_time_left = JUMP_ACCELERATION_TIME
	#snap_normal = Vector2(0.0, -1.0)
	
	
func unsnap(conserve_velocity: bool = true) -> void:
	stored_snap_normal = snap_normal
	
	var velocity_to_use = forward_velocity if snap_mode == SnapMode.GROUND else (vertical_velocity * sign(stored_snap_normal.x))
	var old_snap_object = snap_object
	var old_snap_normal = snap_normal
	var old_snap_position: Vector2 = GameMath.position_on_terrain_edge(snap_object, snap_index, snap_offset, radius, snap_edge_length, snap_normal)
	super()
	
	#if conserve_velocity:
	var momentum = old_snap_object.velocity_at_position(old_snap_position)
	#var momentum = (position - old_position) * (1.0 / get_process_delta_time())
	#forward_velocity += (old_snap_normal.y * -1 * velocity_to_use) + momentum.x
	#vertical_velocity += (old_snap_normal.x * sign(old_snap_normal.x) * velocity_to_use) + momentum.y
	#forward_velocity += momentum.x
	#vertical_velocity += momentum.y
	
	forward_velocity = velocity_to_use * old_snap_normal.y * -1
	vertical_velocity = velocity_to_use * old_snap_normal.x
		# FIXME: In the future, give each child of SplineTerrain a unique variant of velocity calculation.
		#if snap_object is MovingPlatform:
		#	print("Moving platform! ---------------------------------------")
		#	var direction_vector: Vector2 = (old_snap_object.point2 - old_snap_object.point1).normalized()
		#	forward_velocity += direction_vector.x * old_snap_object.speed * old_snap_object.direction
		#	vertical_velocity += direction_vector.y * old_snap_object.speed * old_snap_object.direction
		#	print(direction_vector * old_snap_object.speed)
		#	pass
		#elif old_snap_object is SwingingPlatform:
		#	# Calculate velocity for swinging platform.
		#	pass
	
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func character_process(delta: float) -> void:
	directional_input = Input.get_axis("left", "right")
	if Input.is_action_just_pressed("jump"):
		jump_remember_time_left = 0.1
	
	if (Input.get_action_raw_strength("down") > 0.25):
		crouching = true
		print(Input.get_action_raw_strength("down"))
	else:
		crouching = false
		
	if snap_mode == SnapMode.GROUND:
		if directional_input > 0:
			if forward_velocity < 0:
				forward_velocity += GROUND_STOP_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
			elif forward_velocity < MAX_SPEED:
				forward_velocity += GROUND_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
		
		elif directional_input < 0:
			if forward_velocity > 0:
				forward_velocity -= GROUND_STOP_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
			elif forward_velocity > MAX_SPEED * -1:
				forward_velocity -= GROUND_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
				
		else:
			if forward_velocity > 0:
				forward_velocity -= GROUND_STOP_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
				if forward_velocity < 0:
					forward_velocity = 0
			elif forward_velocity < 0:
				forward_velocity += GROUND_STOP_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
				if forward_velocity > 0:
					forward_velocity = 0

	elif snap_mode == SnapMode.NONE:
		if directional_input > 0:
			if forward_velocity < MAX_SPEED:
				forward_velocity += AIR_ACCELERATION * delta
		elif directional_input < 0:
			if forward_velocity > MAX_SPEED * -1:
				forward_velocity -= AIR_ACCELERATION * delta
		
	#else:
	#	if snap_normal.x > 0:
	#		if forward_velocity < SLIDE_MAX_SPEED:
	#			forward_velocity += SLIDE_ACCELERATION * snap_normal.x * delta
	#	else:
	#		if forward_velocity > SLIDE_MAX_SPEED * -1:
	#			forward_velocity += SLIDE_ACCELERATION * snap_normal.x * delta
		
		
		
	match snap_mode:
		SnapMode.NONE:
			vertical_velocity += (GRAVITY * delta)
			if jump_remember_time_left > 0:
				if ground_remember_time_left > 0:
					jump()
					jump_remember_time_left = 0
					ground_remember_time_left = 0
				elif wall_remember_time_left > 0:
					wall_jump(stored_snap_normal)
					jump_remember_time_left = 0
					wall_remember_time_left = 0
				
			if jump_acceleration_time_left > 0:
				if Input.is_action_pressed("jump"):
					vertical_velocity += JUMP_ACCELERATION * delta
				else:
					jump_acceleration_time_left = 0
		
				
			move_in_air(forward_velocity * delta, vertical_velocity * delta)
			# If you land on the ground, increase your velocity using your vertical velocity.
			if snap_mode == SnapMode.GROUND:
				forward_velocity += vertical_velocity * snap_normal.x * slide_factor
				
		SnapMode.GROUND:
			if jump_remember_time_left > 0:
				jump()
				ground_remember_time_left = 0
				jump_remember_time_left = 0
			else:
				vertical_velocity = 0.0
				move_along_floor(forward_velocity * delta)
			ground_remember_time_left = 0.1
			
		SnapMode.WALL:
			if jump_remember_time_left > 0:
				wall_jump(snap_normal)
				wall_remember_time_left = 0
				jump_remember_time_left = 0
			elif sign(directional_input) == sign(snap_normal.x):
				unsnap()
				position += stored_snap_normal
				
			else:
				vertical_velocity += (200.0 * delta)
				move_along_wall(vertical_velocity * delta)
			wall_remember_time_left = 0.1
			
	if jump_acceleration_time_left > 0: jump_acceleration_time_left -= delta
	if wall_remember_time_left > 0: wall_remember_time_left -= delta
	if ground_remember_time_left > 0: ground_remember_time_left -= delta
	
	if hit_wall:
		forward_velocity = 0
	if hit_floor:
		vertical_velocity = 0
	if hit_ceiling:
		vertical_velocity = 100
		
	#print("End of player process!")
	
