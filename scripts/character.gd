class_name Character extends Node2D


var forward_velocity: float		# How fast the player moves forward, relative to where they face.
var vertical_velocity: float	# How fast the player moves downward, in the air.

var bounding_box_size: Vector2		# The width and height of the bounding box.

enum SnapType {NONE, GROUND_EDGE, WALL_EDGE, GROUND_POINT, WALL_POINT}

var snap_mode: SnapType = SnapType.NONE
var snap_object: SplineTerrain
var snap_index: int = 0				# The index of the edge or point you're snapped to.
var snap_offset: float = 0			# Your offset on the edge you're snapped to.
var snap_edge_length: float = 0		# The length of the edge you're snapped to, so you don't have to recalculate it.
var snap_slope_intercept: Vector2	# The slope/intercept form of the edge you're on.
var jump_accelerate_time_left: float = 0

const JUMP_VELOCITY = -450
const JUMP_ACCELERATION = -2700
const SPEED = 600
const ACCELERATION = 3600
const AIR_ACCELERATION = 1800
const JUMP_ACCELERATE_DURATION = 0.15

const GROUND_SLOPE = 1.1 # The maximum slope that is considered GROUND.
const CEILING_SLOPE = 1.1 # The maximum slope that is considered CEILING, not WALL.

const COLLISION_MANHATTAN_DISTANCE = 150
const COLLISION_FAR_MANHATTAN_DISTANCE = 400

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	bounding_box_size = $rect.shape.size
	
# Check if a point is within a bounding box.
func point_is_in_box(point: Vector2):
	return 	(point.x > position.x - (bounding_box_size.x / 2)) and (point.x < position.x + (bounding_box_size.x / 2)) and (point.y > position.y - (bounding_box_size.y / 2)) and (point.y < position.y + (bounding_box_size.y / 2))


# Find WHERE two slope-intercept forms would intersect.  If no collision, return (NAN, NAN)
# If a slope is INFINITY, the X-intercept is returned.
static func line_functions_intersection_point(slope1: float, intercept1: float, slope2: float, intercept2: float) -> Vector2:
	if slope1 == slope2:	# Equal slopes, no intercection.
		return Vector2(NAN, NAN)
		
	# Infinity slope.  Intercept passed in is actually x-intercept.
	elif slope1 == INF:
		return Vector2(intercept1, (slope2 * intercept1) + intercept2)
	elif slope2 == INF:
		return Vector2(intercept2, (slope1 * intercept2) + intercept1)
		
	# Intersect normally.
	var x_pos = (intercept2 - intercept1) / (slope1 - slope2)
	return Vector2(x_pos, (slope1 * x_pos) + intercept1)
	
# Find slope-intercept form from two points.
# If slope is INFINITY, then return X-intercept instead of Y-intercept.
static func slope_intercept_from_points(point1: Vector2, point2: Vector2) -> Vector2:
	if point1.x == point2.x:
		if point1.y != point2.y:
			return Vector2(INF, point1.x)
		else:
			return Vector2(NAN, NAN)
		
	var slope = (point2.y - point1.y) / (point2.x - point1.x)
	var intercept = point1.y - (slope * point1.x)
	return Vector2(slope, intercept)

# Returns true if START is shorter than END.  
# Both are assumed to point in the same direction, so there's no length calculation.
static func segment_is_shorter(start1: Vector2, end1: Vector2, start2: Vector2, end2: Vector2) -> bool:
	if start2 == null:
		return true
	if start1.x == end1.x:
		return abs(end1.y - start1.y) < abs(end2.y - start2.y)
		
	return abs(end1.x - start1.x) < abs(end2.x - start2.x)
	

	
# Snaps to an edge on a SplineTerrain object at a certain location.  You can plug in the slope/intercept.
func snap_to_edge_at_point(terrain: SplineTerrain, index: int, location: Vector2, type: SnapType, slope_int: Vector2 = Vector2(NAN, NAN), len: float = NAN) -> void:
	# Calculate slope/intercept if it wasn't provided
	var slope_intercept: Vector2
	var length: float
	
	if is_nan(slope_int.x):
		slope_intercept = slope_intercept_from_points(terrain.points[index], terrain.points[index+1])
	else:
		slope_intercept = slope_int
		
	# Calculate length if it wasn't provided.
	if is_nan(len):
		length = terrain.points[index].distance_to(terrain.points[index+1])
		#print("snap_to_edge_at_point: Length calculated as: " + str(length))
	else:
		length = len
		#print("snap_to_edge_at_point: Length found normally.")
	
	# Calculate offset from location, endpoints, and length, with handling for vertical lines.
	var offset_factor: float
	if abs(slope_intercept.x) != INF:
		offset_factor = (location.x - terrain.points[index].x)/(terrain.points[index+1].x - terrain.points[index].x)
	else:
		offset_factor = (location.y - terrain.points[index].y)/(terrain.points[index+1].y - terrain.points[index].y)
		
	var offset: float = offset_factor * length
	
	snap_to_edge(terrain, index, offset, type, slope_intercept, length)
	
	
	
func snap_to_edge(terrain: SplineTerrain, index: int, off: float, type: SnapType, slope_int: Vector2 = Vector2(NAN, NAN), len: float = NAN):
	# Calculate slope/intercept if it wasn't provided
	var slope_intercept: Vector2
	var length: float
	var offset: float
	
	if is_nan(slope_int.x):
		slope_intercept = slope_intercept_from_points(terrain.points[index], terrain.points[index+1])
	else:
		slope_intercept = slope_int
		
	# Calculate length if it wasn't provided.
	if is_nan(len):
		length = terrain.points[index].distance_to(terrain.points[index+1])
	else:
		length = len
		
	if off < 0:
		offset = length
	else:
		offset = off
	
	snap_mode = type
	snap_object = terrain
	snap_index = index
	snap_offset = offset
	snap_edge_length = length
	snap_slope_intercept = slope_intercept
	
	
# Snaps to a point on the ground at a speficied location.
func snap_to_point_at_location(terrain: SplineTerrain, ind: int, location: Vector2) -> void:
	var index: float
	
	index = 1 if ind < 0 else ind
	
	var offset = position.x + (bounding_box_size.x/2) - location.x
	
	snap_to_point(terrain, index, offset)
	
	#snap_mode = SnapType.POINT
	#snap_object = terrain
	#snap_index = index
	#snap_offset = position.x + (bounding_box_size.x/2) - location.x
	#snap_edge_length = bounding_box_size.x
	
# Snaps to a point.
func snap_to_point(terrain: SplineTerrain, ind: int = -1, off: float = NAN) -> void:
	var index: int
	var offset: float
	
	index = 1 if ind < 0 else ind
	offset = bounding_box_size.x if is_nan(off) else off
	
	snap_mode = SnapType.POINT
	snap_object = terrain
	snap_index = index
	snap_offset = offset
	snap_edge_length = bounding_box_size.x
	
func unsnap() -> void:
	#var normal: Vector2 = Vector2(snap_object.get_point(snap_index+1).y - snap_object.get_point(snap_index).y, snap_object.get_point(snap_index+1).x - snap_object.get_point(snap_index).x).normalized()
	#position += normal*2
	snap_mode = SnapType.NONE
	snap_object = null
	
func jump(velocity) -> void:
	unsnap()
	vertical_velocity = velocity
	jump_accelerate_time_left = JUMP_ACCELERATE_DURATION
	
# Return Y-intercept from slope and a point on the line.  If INFINITY slope, return X-intercept instead.
static func intercept_from_slope_and_point(slope: float, point: Vector2) -> float:
	if abs(slope) == INF:
		return point.x

	return point.y - (slope * point.x)
		
		
# Return where two line segments would intersect, and if they actually do.
static func get_line_segments_intersection(line_1_start: Vector2, line_1_end: Vector2, line_2_start: Vector2, line_2_end: Vector2, slope_intercept_1: Vector2 = Vector2(NAN, NAN), slope_intercept_2: Vector2 = Vector2(NAN, NAN)) -> Intersection:
	
	# If slope intercepts weren't provided, calculate them here.
	if is_nan(slope_intercept_1.x):
		slope_intercept_1 = slope_intercept_from_points(line_1_start, line_1_end)
	if is_nan(slope_intercept_2.x):
		slope_intercept_2 = slope_intercept_from_points(line_2_start, line_2_end)
	
	# Find intersection point.  See if it's in between the endpoints' x-positions on each line.
	var intersection_point: Vector2 = line_functions_intersection_point(slope_intercept_1.x, slope_intercept_1.y, slope_intercept_2.x, slope_intercept_2.y)
	
	var does_intersect_x: bool
	var does_intersect_y: bool
	
	# Find where the left, right, top, and bottom of each line segment is.
	var left_x_1: float = line_1_start.x if line_1_start.x < line_1_end.x else line_1_end.x
	var left_x_2: float = line_2_start.x if line_2_start.x < line_2_end.x else line_2_end.x
	var right_x_1: float = line_1_end.x if line_1_start.x < line_1_end.x else line_1_start.x
	var right_x_2: float = line_2_end.x if line_2_start.x < line_2_end.x else line_2_start.x
	
	var top_y_1: float = line_1_start.y if line_1_start.y < line_1_end.y else line_1_end.y
	var top_y_2: float = line_2_start.y if line_2_start.y < line_2_end.y else line_2_end.y
	var bottom_y_1: float = line_1_end.y if line_1_start.y < line_1_end.y else line_1_start.y
	var bottom_y_2: float = line_2_end.y if line_2_start.y < line_2_end.y else line_2_start.y
	
	does_intersect_x = (!is_nan(intersection_point.x)) and (intersection_point.x >= left_x_1) and (intersection_point.x >= left_x_2) and (intersection_point.x <= right_x_1) and (intersection_point.x <= right_x_2)
	does_intersect_y = (!is_nan(intersection_point.y)) and (intersection_point.y >= top_y_1) and (intersection_point.y >= top_y_2) and (intersection_point.y <= bottom_y_1) and (intersection_point.y <= bottom_y_2)
	
	#print(does_intersect_x)
	#print(does_intersect_y)
	if does_intersect_x and does_intersect_y:
		#print("Segments " + str(line_1_start) + str(line_1_end) + " and " + str(line_2_start) + str(line_2_end) + " collide at " + str(intersection_point) + ", which is " + str(intersection_point - line_2_start) + " from Line 2's start.")
		pass
	elif !is_nan(intersection_point.x):
		#print("Line segments don't intersect.  They theoretically would at " + str(intersection_point))
		pass
	else:
		#print("Line segments could not possibly intersect")
		pass
		
	# Create a new INTERSECTION struct and return it.
	#print(" ")
	return Intersection.new(intersection_point, (does_intersect_x and does_intersect_y), intersection_point - line_2_start)
	
static func edge_is_overhang(start: Vector2, end: Vector2) -> bool:
	return end.x < start.x
	
func move() -> void:
	pass
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:

	var input = Input.get_axis("left", "right")
	if input == 0:
		if forward_velocity > 0:
			forward_velocity -= ACCELERATION * delta
			if forward_velocity < 0:
				forward_velocity = 0
		elif forward_velocity < 0:
			forward_velocity += ACCELERATION * delta
			if forward_velocity > 0:
				forward_velocity = 0
		
	if (input > 0 and forward_velocity < SPEED) or (input < 0 and forward_velocity > SPEED * -1):
		if snap_mode == SnapType.NONE:
			forward_velocity += AIR_ACCELERATION * input * delta
		else:
			forward_velocity += ACCELERATION * input * delta
	
	if snap_mode != SnapType.NONE:
		if Input.is_action_just_pressed("jump"):
			position.y -= 5
			jump(JUMP_VELOCITY)
			
	
		
		
	# Determine movement direction based on snap type.
	match snap_mode:
		SnapType.NONE:
			vertical_velocity += 1600 * delta
			
			if jump_accelerate_time_left > 0:
				if Input.is_action_pressed("jump"):
					vertical_velocity += JUMP_ACCELERATION * delta
					jump_accelerate_time_left -= delta
				else:
					jump_accelerate_time_left = 0
			
			move_in_air(Vector2(forward_velocity * delta, vertical_velocity * delta))
			pass
		SnapType.GROUND_POINT:
			move_on_point(forward_velocity * delta)
			pass
		SnapType.GROUND_EDGE:
			move_on_ground(forward_velocity * delta)
			pass
		SnapType.WALL_EDGE:
			if vertical_velocity < 100:
				vertical_velocity += 400 * delta
				
			#print(sign(input))
			#print(sign(snap_object.get_point(snap_index+1).y - snap_object.get_point(snap_index).y))
			#print(" ")
			if(sign(input) * sign(snap_object.get_point(snap_index+1).y - snap_object.get_point(snap_index).y) > 0):
				unsnap()
				position.x += 5 * sign(input)
				move_in_air(Vector2(forward_velocity * delta, vertical_velocity * delta))
			elif Input.is_action_pressed("jump"):
				jump(JUMP_VELOCITY)
			else:
				move_on_wall(vertical_velocity * delta)
			
			
func is_steep(point1: Vector2, point2: Vector2) -> bool:
	return abs(point2.y - point1.y) > abs(point2.x - point1.x)
	
# Move and collide while in the air.
func move_in_air(amount: Vector2):
	var slope: float = amount.y / amount.x
	
	var top_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * -0.5)
	var top_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * -0.5)
	var bottom_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * 0.5)
	var bottom_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * 0.5)
	var corners: Array[Vector2] = [top_left_corner, top_right_corner, bottom_left_corner, bottom_right_corner]
	
	var top_left_intercept = intercept_from_slope_and_point(slope, top_left_corner)
	var top_right_intercept = intercept_from_slope_and_point(slope, top_right_corner)
	var bottom_left_intercept = intercept_from_slope_and_point(slope, bottom_left_corner)
	var bottom_right_intercept = intercept_from_slope_and_point(slope, bottom_right_corner)
	var intercepts: Array[float] = [top_left_intercept, top_right_intercept, bottom_left_intercept, bottom_right_intercept]

	var intersection: Intersection = null
	var next_snap_object: SplineTerrain = null
	var next_snap_index: int = -1
	var next_snap_mode: SnapType = snap_mode
	
	for terrain: SplineTerrain in get_tree().get_nodes_in_group("terrain"):
		for i in range(terrain.points.size()):
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_MANHATTAN_DISTANCE:
				i += 3
				continue
				
			# Check edges for collision.
			if i < terrain.points.size()-1:
				# Get slope/intercept of edge.
				var edge_slope_intercept: Vector2 = slope_intercept_from_points(terrain.points[i], terrain.points[i+1])
				
				# Ground or steep slope.
				if not edge_is_overhang(terrain.points[i], terrain.points[i+1]):
					
					# Downward slope: slope > 0.  Collide with bottom-left corner.
					if edge_slope_intercept.x > 0:
						var new_intersection: Intersection = get_line_segments_intersection(terrain.points[i], terrain.points[i+1], bottom_left_corner, bottom_left_corner + amount, edge_slope_intercept, Vector2(slope, bottom_left_intercept))
						if new_intersection.does_intersect:
							var offset = new_intersection.point - bottom_left_corner
							if intersection == null or segment_is_shorter(Vector2(0,0), offset, Vector2(0,0), intersection.offset):
								intersection = new_intersection
								next_snap_object = terrain
								next_snap_index = i
								if is_steep(next_snap_object.get_point(i), next_snap_object.get_point(i+1)):
									next_snap_mode = SnapType.WALL_EDGE
								else:
									next_snap_mode = SnapType.GROUND_EDGE
						
					# Upward/flat slope: slope <= 0.  Collide with bottom-right corner.
					else:
						var new_intersection: Intersection = get_line_segments_intersection(terrain.points[i], terrain.points[i+1], bottom_right_corner, bottom_right_corner + amount, edge_slope_intercept, Vector2(slope, bottom_right_intercept))
						if new_intersection.does_intersect:
							var offset = new_intersection.point - bottom_right_corner
							if intersection == null or segment_is_shorter(Vector2(0,0), offset, Vector2(0,0), intersection.offset):
								intersection = new_intersection
								next_snap_object = terrain
								next_snap_index = i
								if is_steep(next_snap_object.get_point(i), next_snap_object.get_point(i+1)):
									next_snap_mode = SnapType.WALL_EDGE
								else:
									next_snap_mode = SnapType.GROUND_EDGE
								
		if next_snap_object != null:
			#pass
			snap_to_edge_at_point(next_snap_object, next_snap_index, intersection.point, next_snap_mode, Vector2(NAN, NAN), NAN)
			if snap_mode == SnapType.WALL_EDGE:
				vertical_velocity /= 2
			#print("Edge snap!")
		else:
			position += amount
			#print("Move in the air!")
			
	#print(" ")
	
# Move and collide while snapped to the ground.
func move_on_ground(amount: float):
	var next_offset: float = snap_offset + amount
	
	var ground_direction = (snap_object.get_point(snap_index+1) - snap_object.get_point(snap_index)) / snap_edge_length
	var slope = ground_direction.y / ground_direction.x
	
	var top_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * -0.5)
	var top_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * -0.5)
	var bottom_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * 0.5)
	var bottom_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * 0.5)
	
	var top_left_intercept = intercept_from_slope_and_point(slope, top_left_corner)
	var top_right_intercept = intercept_from_slope_and_point(slope, top_right_corner)
	var bottom_left_intercept = intercept_from_slope_and_point(slope, bottom_left_corner)
	var bottom_right_intercept = intercept_from_slope_and_point(slope, bottom_right_corner)
	
	var intersection: Intersection = null
	var next_snap_object: SplineTerrain = null
	var next_snap_index: int = -1
	var next_snap_mode: SnapType = snap_mode
	var final_amount = amount
	
	# Here, see if the player will collide with terrain.  First, just use the corner that isn't snapped.
	for terrain: SplineTerrain in get_tree().get_nodes_in_group("terrain"):
		for i in range(terrain.points.size()):
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_MANHATTAN_DISTANCE:
				i += 3
				continue
	
			# Check edges for collision.
			if i < terrain.points.size()-1:
				# Get slope/intercept of edge.
				var edge_slope_intercept: Vector2 = slope_intercept_from_points(terrain.points[i], terrain.points[i+1])
				
				# Ground or steep slope.
				if not edge_is_overhang(terrain.points[i], terrain.points[i+1]):
					# Only need to collide with non-snapped edge.
					# Upwards slope and moving left?  Collide with bottom-left corner.
					if snap_slope_intercept.x < 0 and amount < 0:
						var new_intersection: Intersection = get_line_segments_intersection(terrain.points[i], terrain.points[i+1], bottom_left_corner, bottom_left_corner + (final_amount * ground_direction), edge_slope_intercept, Vector2(slope, bottom_left_intercept))
						if new_intersection.does_intersect:
							var offset = new_intersection.point - bottom_left_corner
							if intersection == null or segment_is_shorter(Vector2(0,0), offset, Vector2(0,0), intersection.offset):
								#print("Bottom left intersection!")
								intersection = new_intersection
								next_snap_object = terrain
								next_snap_index = i
								if is_steep(next_snap_object.get_point(i), next_snap_object.get_point(i+1)):
									next_snap_mode = SnapType.WALL_EDGE
								else:
									next_snap_mode = SnapType.GROUND_EDGE
									
						
						
					# Downwards slope and moving right?  Collide with bottom-right corner.
					elif snap_slope_intercept.x >= 0 and amount > 0:
						var new_intersection: Intersection = get_line_segments_intersection(terrain.points[i], terrain.points[i+1], bottom_right_corner, bottom_right_corner + (final_amount * ground_direction), edge_slope_intercept, Vector2(slope, bottom_right_intercept))
						if new_intersection.does_intersect:
							var offset = new_intersection.point - bottom_right_corner
							if intersection == null or segment_is_shorter(Vector2(0,0), offset, Vector2(0,0), intersection.offset):
								#print("Bottom right intersection!")
								intersection = new_intersection
								next_snap_object = terrain
								next_snap_index = i
								if is_steep(next_snap_object.get_point(i), next_snap_object.get_point(i+1)):
									next_snap_mode = SnapType.WALL_EDGE
								else:
									next_snap_mode = SnapType.GROUND_EDGE
									
				
	# If the player hit something, move and snap.
	if(intersection != null):
		snap_to_edge_at_point(next_snap_object, next_snap_index, intersection.point, next_snap_mode)
		
	# Reach the right end of the edge.  Snap to that edge, and move the remaining amount along it.
	elif next_offset >= snap_edge_length:
		var new_amount = next_offset - snap_edge_length
		if snap_index == (snap_object.points.size()-2):
			print("Snapped to point!")
			snap_to_point(snap_object, snap_index+1, new_amount)
			move_on_point(new_amount)
		elif not is_steep(snap_object.get_point(snap_index+1), snap_object.get_point(snap_index+2)):
			snap_to_edge(snap_object, snap_index+1, 0, SnapType.GROUND_EDGE)
			move_on_ground(new_amount)
		else:
			snap_offset = snap_edge_length-1
			position = lerp(snap_object.get_point(snap_index), snap_object.get_point(snap_index+1), snap_offset/snap_edge_length)
			position += Vector2(sign(slope) * (bounding_box_size.x / 2.0), (bounding_box_size.y / -2.0))
		
	# Reach the left end of the edge.  Snap to that edge, and move the remaining amount along it.
	elif next_offset < 0:
		var new_amount = next_offset
		if snap_index == 1:
			snap_to_point(snap_object, snap_index-1, new_amount)
			move_on_point(new_amount)
		elif not is_steep(snap_object.get_point(snap_index-1), snap_object.get_point(snap_index)):
			snap_to_edge(snap_object, snap_index-1, -1, SnapType.GROUND_EDGE)
			move_on_ground(new_amount)
		else:
			snap_offset = 0
			position = lerp(snap_object.get_point(snap_index), snap_object.get_point(snap_index+1), snap_offset/snap_edge_length)
			position += Vector2(sign(slope) * (bounding_box_size.x / 2.0), (bounding_box_size.y / -2.0))
		
		
	else:
		snap_offset = next_offset
		position = lerp(snap_object.get_point(snap_index), snap_object.get_point(snap_index+1), snap_offset/snap_edge_length)
		position += Vector2(sign(slope) * (bounding_box_size.x / 2.0), (bounding_box_size.y / -2.0))
		
# There's so much code I have to put for both right-facing and left-facing walls, that I decided to split it into two separate methods.
func move_on_right_facing_wall(amount: float):
	var next_offset = snap_offset + amount
	var collision = null
	
	var ground_direction = (snap_object.get_point(snap_index+1) - snap_object.get_point(snap_index)) / snap_edge_length
	var slope = ground_direction.y / ground_direction.x
	
	var top_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * -0.5)
	var top_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * -0.5)
	var bottom_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * 0.5)
	var bottom_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * 0.5)
	
	var top_left_intercept: float = intercept_from_slope_and_point(slope, top_left_corner)
	var top_right_intercept: float = intercept_from_slope_and_point(slope, top_right_corner)
	var bottom_left_intercept: float = intercept_from_slope_and_point(slope, bottom_left_corner)
	var bottom_right_intercept: float = intercept_from_slope_and_point(slope, bottom_right_corner)
	
	
	
	# Check if you would collide.  This either causes you to snap somewhere else, or move to a different offset.
	# - NOTE: Don't collide with a bigger distance than would take you to the end of the edge.
	# If you do collide, and the current collision is closer than the previous one, set the collision to the new one.
	
	# If wall is an overhang, collide with the two bottom corners, the EXPOSED top corner, and the two sides going in the same direction.
	# If wall is not an overhang, collide with the top two corners, the EXPOSED bottom corner, and the two sides going in the same direction.
	for terrain: SplineTerrain in get_tree().get_nodes_in_group("terrain"):
		for i in range(terrain.points.size()):
			
			# Skip multiple loop instances if you're too far to theoretically collide.
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_FAR_MANHATTAN_DISTANCE:
				i += 8
				continue
			elif abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_MANHATTAN_DISTANCE:
				i += 3
				continue
				
			# Current edge is not an overhang.
			if not edge_is_overhang(terrain.get_points(snap_index), terrain.get_points(snap_index+1)):
				
			# Current edge is an overhang.
			else:
				
				
	# After you're done colliding with every terrain object:
	# - If the collision would have you snap to the ground:
	#	- Snap to the ground at that location.
	# - Otherwise...
	# 	- Get distance of collision.
	# 	- Add this to your offset to get the new offset.
	# 	- If you cross edge length or <0, snap to that edge and move along it.
	pass
	
func move_on_upward_wall(amount: float):
	var next_offset = snap_offset - amount
	pass
	
# Move and collide while on wall.
func move_on_wall(amount: float):
	
	# Positive movement is DOWNWARDS.  If the wall goes upwards, invert the amount.
	var next_offset: float = snap_offset - amount if snap_object.get_point(snap_index).y > snap_object.get_point(snap_index+1).y else snap_offset + amount
		
	var ground_direction = (snap_object.get_point(snap_index+1) - snap_object.get_point(snap_index)) / snap_edge_length
	var slope = ground_direction.y / ground_direction.x
	
	var top_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * -0.5)
	var top_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * -0.5)
	var bottom_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * 0.5)
	var bottom_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * 0.5)
	
	var top_left_intercept = intercept_from_slope_and_point(slope, top_left_corner)
	var top_right_intercept = intercept_from_slope_and_point(slope, top_right_corner)
	var bottom_left_intercept = intercept_from_slope_and_point(slope, bottom_left_corner)
	var bottom_right_intercept = intercept_from_slope_and_point(slope, bottom_right_corner)
	
	var intersection: Intersection = null
	var next_snap_object: SplineTerrain = null
	var next_snap_index: int = -1
	var next_snap_mode: SnapType = snap_mode
	var final_amount = amount
	
	
	for terrain: SplineTerrain in get_tree().get_nodes_in_group("terrain"):
		for i in range(terrain.points.size()):
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_MANHATTAN_DISTANCE:
				i += 3
				continue
				
				
			# Check edges for collision.
			if i < terrain.points.size()-1:
				# Get slope/intercept of edge.
				var edge_slope_intercept: Vector2 = slope_intercept_from_points(terrain.points[i], terrain.points[i+1])
				
				# Ground or steep slope.
				if not edge_is_overhang(terrain.points[i], terrain.points[i+1]):
					# Only need to collide with non-snapped edge.
					# Upwards slope and moving left?  Collide with bottom-left corner.
					if snap_slope_intercept.x < 0 and amount < 0:
						var new_intersection: Intersection = get_line_segments_intersection(terrain.points[i], terrain.points[i+1], bottom_left_corner, bottom_left_corner + (final_amount * ground_direction), edge_slope_intercept, Vector2(slope, bottom_left_intercept))
						if new_intersection.does_intersect:
							var offset = new_intersection.point - bottom_left_corner
							if intersection == null or segment_is_shorter(Vector2(0,0), offset, Vector2(0,0), intersection.offset):
								#print("Bottom left intersection!")
								intersection = new_intersection
								next_snap_object = terrain
								next_snap_index = i
								if is_steep(next_snap_object.get_point(i), next_snap_object.get_point(i+1)):
									pass
								else:
									next_snap_mode = SnapType.GROUND_EDGE
									
						
					# Downwards slope and moving right?  Collide with bottom-right corner.
					elif snap_slope_intercept.x >= 0 and amount > 0:
						var new_intersection: Intersection = get_line_segments_intersection(terrain.points[i], terrain.points[i+1], bottom_right_corner, bottom_right_corner + (final_amount * ground_direction), edge_slope_intercept, Vector2(slope, bottom_right_intercept))
						if new_intersection.does_intersect:
							var offset = new_intersection.point - bottom_right_corner
							if intersection == null or segment_is_shorter(Vector2(0,0), offset, Vector2(0,0), intersection.offset):
								#print("Bottom right intersection!")
								intersection = new_intersection
								next_snap_object = terrain
								next_snap_index = i
								if is_steep(next_snap_object.get_point(i), next_snap_object.get_point(i+1)):
									pass
								else:
									next_snap_mode = SnapType.GROUND_EDGE
									
	# If the player hit something, move and snap.
	if(intersection != null):
		snap_to_edge_at_point(next_snap_object, next_snap_index, intersection.point, next_snap_mode)
									
	# Reach the END of the wall's offset.
		# If the wall goes DOWN:
			# If the next edge is STEEP, snap to and move along that edge.
			# Else, if edge is GROUND, land on the ground with offset = 0
		# Else if the wall goes UP:
			# If the next edge is STEEP, snap to and move along that edge.
			# Else, if that edge is an overhang, move to offset length-1.
			# Else, unsnap.
	elif next_offset >= snap_edge_length:
		
		# Downwards wall.
		if snap_object.get_point(snap_index).y < snap_object.get_point(snap_index+1).y:
			print("Downward wall!")
			
			# Reach end point.  UNSNAP.
			if snap_index == (snap_object.points.size()-2):
				print("Nothing below the wall!")
				unsnap()
			# Another wall is beneath.
			elif is_steep(snap_object.get_point(snap_index+1), snap_object.get_point(snap_index+2)):
				print("Another wall below!")
				if snap_object.get_point(snap_index+1).x < snap_object.get_point(snap_index+2).x:
					snap_to_edge(snap_object, snap_index+1, next_offset - snap_edge_length, SnapType.WALL_EDGE)
					print("Sliding down wall!")
				else:
					unsnap()
			elif !edge_is_overhang(snap_object.get_point(snap_index+1), snap_object.get_point(snap_index+2)):
				snap_to_edge(snap_object, snap_index+1, 0, SnapType.GROUND_EDGE)
					
		# Upwards wall.  Reaching the top.
		else:
			print("Upward wall!")
			
			# Reach end point.  UNSNAP.
			if snap_index == (snap_object.points.size()-2):
				print("Nothing above the wall!")
				unsnap()
				
			# Another wall above.  Start moving along it.
			elif is_steep(snap_object.get_point(snap_index+1), snap_object.get_point(snap_index+2)):
				print("Another wall above!")
				snap_to_edge(snap_object, snap_index+1, next_offset - snap_edge_length, SnapType.WALL_EDGE)
			# Ground above.  Unsnap.
			else:
				unsnap()
		
			
	
	# Reach the BEGINNING of the wall's offset.
	elif next_offset < 0:
		# Downwards wall.  You slide up to the wall above.
		if snap_object.get_point(snap_index).y < snap_object.get_point(snap_index+1).y:
			print("Downward wall!")
			# If there's no wall above, unsnap.
			if snap_index == (snap_object.points.size()-2):
				print("Nothing above!")
				unsnap()
				
			
			elif not is_steep(snap_object.get_point(snap_index+1), snap_object.get_point(snap_index+2)):
				# If there's ground above, unsnap.
				if not edge_is_overhang(snap_object.get_point(snap_index+1), snap_object.get_point(snap_index+2)):
					unsnap()
					move_in_air(Vector2(0.0, final_amount))
				# If there's a ceiling above, move to the end of the wall.
				else:
					snap_offset = snap_edge_length-1
			
			# If the edge above is another wall, with the same sign of slope, snap to it.
			else:
				snap_index -= 1
				snap_to_edge()
			# LATER: If the edge above is another wall, with opposite sign of slope, do point snap.
			
		# Upward wall.  You slide down to the wall below.
		else:
			# If there's no wall below (previous index), unsnap.
			# If there's a ceiling below, unsnap.
			# If there's ground below, move to the ground and snap.
			# If the edge below is another wall, with same sign of slope, snap to it.
			# If the edge below is another wall, with opposite sign of slope, do point snap.
			pass
			
			
	else:
		snap_offset = next_offset
		position = lerp(snap_object.get_point(snap_index), snap_object.get_point(snap_index+1), snap_offset/snap_edge_length)
		position += Vector2(sign(slope) * (bounding_box_size.x / 2.0), (bounding_box_size.y / -2.0))
								
		
	
# Move and collide while on top of a point.
func move_on_point(amount: float):
	var new_offset = snap_offset + amount
	#snap_offset += amount
	
	# Move RIGHT off the point.
	if new_offset >= bounding_box_size.x:
		if snap_index == snap_object.points.size():
			unsnap()
			move_in_air(Vector2(new_offset - bounding_box_size.x, 0.0))
		else:
			snap_to_edge(snap_object, snap_index+1, new_offset - bounding_box_size.x, SnapType.GROUND_EDGE)
			
	elif new_offset < 0:
		if snap_index == 0:
			unsnap()
			move_in_air(Vector2(new_offset, 0.0))
		else:
			snap_to_edge(snap_object, snap_index-1, NAN, SnapType.GROUND_EDGE)
			
	else:
		snap_offset = new_offset
		position.x = snap_object.get_point(snap_index).x + (bounding_box_size.x / 2.0) + snap_offset
		position.y = snap_object.get_point(snap_index).y - (bounding_box_size.y/2.0)
		print(snap_offset)
	
	
	
	
	
	# If in the air, you should move horizontally with forward velocity, and vertically with vertical velocity.
	
	# If one of your corners collides with a ground edge, snap to that ground edge.
	# If your bottom edge collides with a point on a ridge /\, snap to that point.
	
	# If one of your corners collides with a steep edge, snap to that edge, with STEEP_EDGE snap mode.
	# If your left or right edge collides with a point jutting out the wall > <, collide without snapping.
	
	# Run multiple collision tests.  If one would have you move less, collide there instead.
	
	# WHEN ACTUALLY MOVING:
	# If you were in the air, move to your collision spot.
	# If you collided with an overhang edge, or a point jutting out, don't snap or anything.
	# If you were snapped to a ground edge, move along that edge.  If you reach the end:
	#   - If there's more ground, start moving along that edge.
	#   - If there's a wall, stop at the end.
	#   - Else, fall off the edge and un-snap.
	# If you're snapped to a steep edge, move down/up using vertical velocity.  If you reach the end:
	#   - If you hit the ground, snap to that ground edge.
	#   - If there's a ceiling above, stop at the top of the steep edge.
	#   - Else, fall off an un-snap.
	# When snapped to an edge, the slope is used to determine whether to snap with your bottom-left corner or bottom right.

func _draw() -> void:
	var top_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * -0.5)
	var top_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * -0.5)
	var bottom_left_corner: Vector2 = position + Vector2(bounding_box_size.x * -0.5, bounding_box_size.y * 0.5)
	var bottom_right_corner: Vector2 = position + Vector2(bounding_box_size.x * 0.5, bounding_box_size.y * 0.5)
	
	draw_line(top_left_corner, top_left_corner + (Vector2(forward_velocity, vertical_velocity)), Color(1,1,1))
	draw_line(top_right_corner, top_right_corner + (Vector2(forward_velocity, vertical_velocity)), Color(1,1,1))
	draw_line(bottom_left_corner, bottom_left_corner + (Vector2(forward_velocity, vertical_velocity)), Color(1,1,1))
	draw_line(bottom_right_corner, bottom_right_corner + (Vector2(forward_velocity, vertical_velocity)), Color(1,1,1))
