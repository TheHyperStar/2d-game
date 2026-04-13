class_name CirclePlayer extends CircleCharacter

var forward_velocity: float = 0
var vertical_velocity: float = 0

var directional_input: float
var jump_acceleration_time_left: float = 0
var jump_remember_time_left: float = 0
var ground_remember_time_left = 0
var wall_remember_time_left = 0

var crouching: bool = false

const ACCELERATION: float = 2000
const GROUND_ACCELERATION: float = 2000
const GROUND_STOP_ACCELERATION: float = 5000
const AIR_ACCELERATION: float = 1200
const AIR_STOP_ACCELERATION: float = 3000

const MAX_SPEED: float = 1500
const GRAVITY: float = 2500.0
const JUMP_SPEED: float = -900
const JUMP_ACCELERATION: float = -3000
const JUMP_ACCELERATION_TIME: float = 0.15
const SLIDE_ACCELERATION: float = 1600
const SLIDE_MAX_SPEED = 1000
const WALL_JUMP_SPEED: float = 875
const WALL_JUMP_VELOCITY: Vector2 = Vector2(600, -600)
const WALL_JUMP_NORMAL = Vector2(cos(deg_to_rad(40)), sin(deg_to_rad(40)) * -1)
const SLOPE_ACCELERATION_FACTOR: float = 0.5
const IMPACT_BOOST_FACTOR: float = 0.5
const WALL_SLOWDOWN: float = 600.0
const WALL_RUN_DEADZONE: float = 20.0   # If you slow down to this velocity while wall-running, stop wall-running.

const SPEED_TO_JUMP_STRENGTH: float = 0.05	# For every unit of forward velocity you have, you gain this much jump strength.

# The drag coefficients used to slow down the player.  Higher coefficient = more drag.
const GROUND_DRAG: float = 0.0003 # Used most of the time when running on the ground.
const GROUND_STOP_DRAG: float = 0.003 # Used when skidding to a stop on the ground.  Higher drag than usual.
const SLIDE_DRAG: float = 0.0001 # Used when sliding on the ground.  Much lower drag than usual.
const AIR_DRAG: float = 0.0002 # Used when moving in the air.  Much lower drag than the ground.


var slide_factor: float = 0.25

var stored_snap_normal: Vector2
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	pass # Replace with function body.

func jump() -> void:
	var old_snap_normal = snap_normal
	
	if snap_object != null:
		unsnap()
	
	var total_jump_strength = JUMP_SPEED - (SPEED_TO_JUMP_STRENGTH * abs(forward_velocity))
	vertical_velocity += old_snap_normal.y * total_jump_strength * -1
	forward_velocity += old_snap_normal.x * total_jump_strength * -1
	position += old_snap_normal
	move_in_air(forward_velocity * get_process_delta_time(), vertical_velocity * get_process_delta_time())
	#position += Vector2(forward_velocity * get_process_delta_time(), vertical_velocity * get_process_delta_time())
	
	jump_acceleration_time_left = JUMP_ACCELERATION_TIME
	
func wall_jump(normal: Vector2) -> void:
	#print("Wall jump! ---------------------------------------")
	if snap_object != null:
		#stored_snap_normal = Vector2(WALL_JUMP_NORMAL.x * sign(normal.x), WALL_JUMP_NORMAL.y)
		unsnap()
	
	position += normal
	forward_velocity = normal.x * WALL_JUMP_SPEED	
	vertical_velocity = min(normal.y * WALL_JUMP_SPEED, vertical_velocity + (normal.y * WALL_JUMP_SPEED))
	vertical_velocity += normal.y * WALL_JUMP_SPEED
	#forward_velocity = sign(normal.x) * WALL_JUMP_VELOCITY.x
	#vertical_velocity = WALL_JUMP_VELOCITY.y
	jump_acceleration_time_left = JUMP_ACCELERATION_TIME
	#snap_normal = Vector2(0.0, -1.0)
		
func snap(terrain: SplineTerrain, index: int, offset: float, mode: SnapMode = SnapMode.NULL) -> void:
	super(terrain, index, offset, mode)
	
	if mode == SnapMode.GROUND:
		forward_velocity += terrain.normal_of_edge(index).x * vertical_velocity * IMPACT_BOOST_FACTOR
		
	if mode == SnapMode.WALL:
		vertical_velocity *= 0.333
		
func unsnap(conserve_velocity: bool = true) -> void:
	stored_snap_normal = snap_normal
	
	var velocity_to_use = forward_velocity if snap_mode == SnapMode.GROUND else (vertical_velocity * sign(stored_snap_normal.x))
	var old_snap_object = snap_object
	var old_snap_normal = snap_normal
	#print("Unsnapping from: ", snap_index)
	var old_snap_position: Vector2 = GameMath.position_on_terrain_edge(snap_object, snap_index, snap_offset, radius, snap_edge_length, snap_normal)
	#print("Old snap position: ", old_snap_position)
	super()
	
	#if conserve_velocity:
	var momentum = old_snap_object.velocity_at_position(old_snap_position)
	
	forward_velocity = (velocity_to_use * old_snap_normal.y * -1) + momentum.x
	vertical_velocity = (velocity_to_use * old_snap_normal.x) + momentum.y
	
	#print("Position after unsnap: ", position)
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
		#print(Input.get_action_raw_strength("down"))
	else:
		crouching = false
		
	# Handle velocity changes on ground. -----------------------------------------------------
	if snap_mode == SnapMode.GROUND:
		# Moving to the RIGHT.  Positive X ground normal makes you go faster.
		if directional_input > 0:
			if forward_velocity < 0:
				forward_velocity += GROUND_STOP_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
			else:
				forward_velocity += GROUND_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
		
		# Moving to the LEFT.  Negative X ground normal makes you go faster.
		elif directional_input < 0:
			if forward_velocity > 0:
				forward_velocity -= GROUND_STOP_ACCELERATION * delta * (1 - (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
			else:
				forward_velocity -= GROUND_ACCELERATION * delta * (1 - (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
				
		# Trying to stop.
		else:
			# Stop by accelerating LEFT while going right.
			if forward_velocity > 0:
				forward_velocity -= GROUND_STOP_ACCELERATION * delta * (1 - (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
				if forward_velocity < 0:
					forward_velocity = 0
			# Stop by accelerating RIGHT while going left.
			elif forward_velocity < 0:
				forward_velocity += GROUND_STOP_ACCELERATION * delta * (1 + (snap_normal.x * SLOPE_ACCELERATION_FACTOR))
				if forward_velocity > 0:
					forward_velocity = 0

		var drag_to_use = GROUND_DRAG if not (sign(forward_velocity) == sign(directional_input) * -1) else GROUND_STOP_DRAG
		forward_velocity -= (forward_velocity * forward_velocity) * drag_to_use * sign(forward_velocity) * delta
		
	# Handle velocity changes in air --------------------------------------
	elif snap_mode == SnapMode.NONE:
		var acceleration_to_use = AIR_ACCELERATION if not (sign(directional_input) == sign(forward_velocity * -1)) else AIR_STOP_ACCELERATION
		if directional_input > 0:
			forward_velocity += acceleration_to_use * delta
		elif directional_input < 0:
			forward_velocity -= acceleration_to_use * delta
		
		forward_velocity -= (forward_velocity * forward_velocity) * AIR_DRAG * sign(forward_velocity) * delta
		
	# Handle movement and jumping -----------------------------------------------------
	match snap_mode:
		SnapMode.NONE:
			vertical_velocity += (GRAVITY * delta)
			if jump_remember_time_left > 0:
				if ground_remember_time_left > 0:
					jump()
					jump_remember_time_left = 0
					ground_remember_time_left = 0
				elif wall_remember_time_left > 0:
					wall_jump(WALL_JUMP_NORMAL * Vector2(sign(stored_snap_normal.x), 1.0))
					jump_remember_time_left = 0
					wall_remember_time_left = 0
				
			# Accelerate ----------------------
			if jump_acceleration_time_left > 0:
				if Input.is_action_pressed("jump"):
					forward_velocity += JUMP_ACCELERATION * delta * stored_snap_normal.x * -1
					vertical_velocity += JUMP_ACCELERATION * delta * stored_snap_normal.y * -1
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
				
			if snap_mode == SnapMode.GROUND and abs(forward_velocity) < WALL_RUN_DEADZONE:
				if snap_object.is_overhang(snap_index):
					unsnap()
				elif snap_object.slope_of_edge(snap_index) > WALL_SLOPE:
					snap_mode = SnapMode.WALL
			ground_remember_time_left = 0.1
			
			
			
		SnapMode.WALL:
			if vertical_velocity < 0:
				vertical_velocity += WALL_SLOWDOWN * delta
			if jump_remember_time_left > 0:
				wall_jump(WALL_JUMP_NORMAL * Vector2(sign(snap_normal.x), 1.0))
				wall_remember_time_left = 0
				jump_remember_time_left = 0
			elif sign(directional_input) == sign(snap_normal.x):
				unsnap()
				position += stored_snap_normal
				
			else:
				vertical_velocity += (200.0 * delta)
				move_along_wall(vertical_velocity * delta)
			wall_remember_time_left = 0.1
			
	if jump_remember_time_left > 0: jump_remember_time_left -= delta
	if wall_remember_time_left > 0: wall_remember_time_left -= delta
	if jump_acceleration_time_left > 0: jump_acceleration_time_left -= delta
	if ground_remember_time_left > 0: ground_remember_time_left -= delta
	
	if hit_wall:
		forward_velocity = 0
	if hit_floor:
		vertical_velocity = 0
	if hit_ceiling:
		vertical_velocity = 100
		
	#match snap_mode:
	#	SnapMode.GROUND:
	#		print("Ground")
	#	SnapMode.NONE:
	#		print("None")
	#	SnapMode.WALL:
	#		print("Wall")
		
	#print(position)
	#print("")
	#print("End of player process!")
	
