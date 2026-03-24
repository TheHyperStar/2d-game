class_name RoundCharacter extends Node2D

enum SnapMode {NONE, GROUND, WALL}
var forward_velocity: float = 0.0
var vertical_velocity: float = 0.0

var radius: float

var snap_object: SS2D_Shape = null
var snap_index: int = 0
var snap_offset: float = 0.0
var snap_edge_length: float = 0.0
var snap_normal: Vector2

var snapped: bool = false
var snap_mode: SnapMode = SnapMode.NONE


const COLLISION_MANHATTAN_DISTANCE: float = 200
const COLLISION_FAR_MANATTAN_DISTANCE: float = 500
const WALL_SLOPE: float = 2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	radius = $circle.shape.radius
	print("Radius: " + str(radius))

static func slope(start: Vector2, end: Vector2):
	if start.x == end.x:
		return INF
	return (end.y - start.y) / (end.x - start.x)
	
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
	
# Return Y-intercept from slope and a point on the line.  If INFINITY slope, return X-intercept instead.
static func intercept_from_slope_and_point(slope: float, point: Vector2) -> float:
	if abs(slope) == INF:
		return point.x

	return point.y - (slope * point.x)
		
		
		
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
	
	
	
static func position_on_terrain_edge(terrain: SplineTerrain, index: int, offset: float, radius: float, len: float = NAN, norm: Vector2 = Vector2(NAN, NAN)) -> Vector2:
	
	# Calculate the edge's length and normal if they aren't provided.
	var length = len if not is_nan(len) else terrain.point_absolute_position(index).distance_to(terrain.point_absolute_position(index+1))
	var normal: Vector2
	if is_nan(norm.x):
		normal = normal_of_segment(terrain.point_absolute_position(index), terrain.point_absolute_position(index+1))
	else:
		normal = norm
		
	# The position where the player's hitcircle touches the edge.
	var snap_position = lerp(terrain.point_absolute_position(index), terrain.point_absolute_position(index+1), offset / length)
	var final_position = snap_position + (normal * radius)
	
	return final_position
	
# Snap to an edge.
func snap(object: SS2D_Shape, index: int, offset: float = -1):
	snapped = true
	snap_object = object
	snap_index = index
	snap_edge_length = object.length_of_edge(index)#object.point_absolute_position(index).distance_to(object.point_absolute_position(index+1))
	
	
	var edge_direction: Vector2 = (object.point_absolute_position(index+1) - object.point_absolute_position(index)).normalized()
	snap_normal = Vector2(edge_direction.y * -1, edge_direction.x * -1)
	
	if offset < 0:
		snap_offset = snap_edge_length
	else:
		snap_offset = offset
	
func unsnap() -> void:
	snapped = false
	snap_mode = SnapMode.NONE
	

	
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
	return 
	
	
func move_in_air(amount_x: float, amount_y: float):
	print("Moving in air!")
	var next_position: Vector2 = Vector2(position.x + amount_x, position.y + amount_y)
	
	for terrain: SS2D_Shape in get_tree().get_nodes_in_group("terrain"):
		print("Iterate!")
		var intersection: Intersection = null
		for i in range(terrain.get_point_count()-1):
			
			if abs((terrain.point_absolute_position(i).x - position.x) + (terrain.point_absolute_position(i).y - position.y)) > COLLISION_FAR_MANATTAN_DISTANCE:
				i += 5
				continue
			if abs((terrain.point_absolute_position(i).x - position.x) + (terrain.point_absolute_position(i).y - position.y)) > COLLISION_MANHATTAN_DISTANCE:
				i += 3
				continue
				
			var edge_direction: Vector2 = (terrain.point_absolute_position(i+1) - terrain.point_absolute_position(i)).normalized()
			var normal: Vector2 = terrain.normal_of_edge(i)
			#print(normal)
			
			intersection = get_line_segments_intersection(next_position, next_position + (normal * radius * -1), terrain.point_absolute_position(i), terrain.point_absolute_position(i+1))
			if intersection.does_intersect:# and sign(normal.y) == sign(position.y - intersection.point.y):
				var offset = intersection.point.distance_to(terrain.point_absolute_position(i))
				snap(terrain, i, offset)
				if abs(slope(terrain.point_absolute_position(i), terrain.point_absolute_position(i+1))) >= WALL_SLOPE:
					snap_mode = SnapMode.WALL
					print("Collided with wall!")
				elif not edge_is_overhang(terrain.point_absolute_position(i), terrain.point_absolute_position(i+1)):
					snap_mode = SnapMode.GROUND
					print("Collided with ground!")
				else:
					vertical_velocity = 30
					unsnap()
					print("Collided with ceiling!")
				#print("Snap!")
				
	if !snapped:
		position = next_position
			
# Calculates the offset of POINT between START and END.
static func offset_on_edge(start: Vector2, end: Vector2, point: Vector2, len = -1):
	
	# Calculate offset factor.
	var offset_factor: float
	if start.x == end.x:
		offset_factor = (point.y - start.y) / (end.y - start.y)
	else:
		offset_factor = (point.x - start.x) / (end.x - start.x)
		
	# Calculate segment length if it wasn't provided.
	var length: float = len if len > 0 else start.distance_to(end)
	
	return offset_factor * start.distance_to(end)
		
static func offset_on_terrain_edge(terrain: SS2D_Shape, index: int, point: Vector2):
	return offset_on_edge(terrain.point_absolute_position(index), terrain.point_absolute_position(index+1), point)
	
static func edge_is_overhang(start: Vector2, end: Vector2):
	return end.x < start.x
	
static func edge_is_ground(start: Vector2, end: Vector2):
	var slope = slope(start, end)
	return abs(slope) < WALL_SLOPE and not edge_is_overhang(start, end)
	
func move_along_ground(amount: float):
	var next_offset = snap_offset + amount
	var intersection: Intersection = null
	
	# Raycast from your next position in the direction you're moving, see if it intersects with the wall.
	# If so, store that intersection.
	
	# If you intersect:
	# - position_on_edge = collision_position + (wall_normal * radius) + (ground_normal * radius)
	pass
			
func move_along_wall(amount: float):
	var next_offset = snap_offset + amount
	var forward_segment = Vector2(snap_normal.y * -1, snap_normal.x * -1) * radius * sign(amount)
	var intersection: Intersection = null
	
	# Check if player collides with anything else.
	for terrain: SplineTerrain in get_tree().get_nodes_in_group("terrain"):
		
		for i in range(terrain.points.size()-1):
			
			# Skip multiple edges if you're far away.
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_FAR_MANATTAN_DISTANCE:
				i += 5
				continue
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_MANHATTAN_DISTANCE:
				i += 3
				continue
				
			# If player collides with the current edge:
				# Get the current collision.
				# If it's closer than the previous one, it's the new collision.
				
				
	# If a collision was found:
		# If the collision edge is GROUND:
			# Snap to it at the collision position.
		# If the collision edge is CEILING:
			# Move up to the ceiling.
		# If the collision edge is a WALL:
			# Move up to the wall.
			
# Returns true if START is shorter than END.  
# Both are assumed to point in the same direction, so there's no length calculation.
static func segment_is_shorter(start1: Vector2, end1: Vector2, start2: Vector2, end2: Vector2) -> bool:
	if start2 == null:
		return true
	if start1.x == end1.x:
		return abs(end1.y - start1.y) < abs(end2.y - start2.y)
		
	return abs(end1.x - start1.x) < abs(end2.x - start2.x)
	
static func normal_of_segment(start: Vector2, end: Vector2):
	var w = end.x - start.x
	var h = end.y - start.y
	
	return Vector2(h, w * -1).normalized()
	
static func normal_of_terrain_edge(terrain: SplineTerrain, index: int):
	return normal_of_segment(terrain.point_absolute_position(index), terrain.point_absolute_position(index+1))
	
func move_on_ground(amount: float):
	print("Moving on ground!")
	var next_offset = snap_offset + amount
	
	# Pre-calculate your next position.
	var lerp_factor = next_offset / snap_edge_length
	var rad = snap_normal * (radius + 1.0)
	var next_position = lerp(snap_object.point_absolute_position(snap_index), snap_object.point_absolute_position(snap_index+1), lerp_factor) + (rad)
	var intersection: Intersection = null
	
	# Project a line out in the direction of your velocity, with length RADIUS.
	# If it hits a WALL, stop moving there.
	
	var edge_direction: Vector2 = (snap_object.point_absolute_position(snap_index+1) - snap_object.point_absolute_position(snap_index)).normalized()
	var forward_segment = edge_direction * radius * sign(amount)
	for terrain: SS2D_Shape in get_tree().get_nodes_in_group("terrain"):
		
		for i in range(terrain.points.size()-1):
			
			# Skip multiple edges if you're far away.
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_FAR_MANATTAN_DISTANCE:
				i += 5
				continue
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_MANHATTAN_DISTANCE:
				i += 3
				continue
			
			var new_intersection = get_line_segments_intersection(next_position, next_position + forward_segment, terrain.point_absolute_position(i), terrain.point_absolute_position(i+1))
			if new_intersection.does_intersect:
				
				if intersection == null or segment_is_shorter(next_position, new_intersection.point, Vector2.ZERO, intersection.point):
					intersection = new_intersection
					intersection.object = terrain
					intersection.index = i
		
					
				
	if intersection != null and intersection.does_intersect:
		# Calculate offset from intersection position.
		var intersection_normal = intersection.object.normal_of_edge(intersection.index)
		position = intersection.point + (intersection_normal * radius)
		var ground_point = position - (snap_normal * radius)
		snap_offset = offset_on_edge(snap_object.point_absolute_position(snap_index), snap_object.point_absolute_position(snap_index+1), ground_point, snap_edge_length)
		forward_velocity = 0
		
	# Reach the end of the edge.
	elif next_offset > snap_edge_length:
		# Reach a ledge?  Fall off.
		if (snap_index == len(snap_object.points) - 2) or (abs((snap_object.point_absolute_position(snap_index+2).y - snap_object.point_absolute_position(snap_index+1).y) / (snap_object.point_absolute_position(snap_index+2).x - snap_object.point_absolute_position(snap_index+1).x)) > WALL_SLOPE):
			var excess = snap_edge_length - next_offset
			var old_forward_velocity = forward_velocity
			forward_velocity = edge_direction.x * old_forward_velocity
			vertical_velocity = edge_direction.y * old_forward_velocity
			unsnap()
			move_in_air(excess * edge_direction.x, excess * edge_direction.y)
		else:
			#print("Next edge!")
			var excess = next_offset - snap_edge_length
			snap(snap_object, snap_index+1, 0)
			move_on_ground(excess)
		
	elif next_offset < 0:
		if (snap_index == 0) or abs((snap_object.point_absolute_position(snap_index-1).y - snap_object.point_absolute_position(snap_index-2).y) / (snap_object.point_absolute_position(snap_index-1).x - snap_object.point_absolute_position(snap_index-2).x)) > WALL_SLOPE:
			var old_forward_velocity = forward_velocity
			forward_velocity = edge_direction.x * old_forward_velocity
			vertical_velocity = edge_direction.y * old_forward_velocity
			unsnap()
			move_in_air(next_offset, 0.0)
			#print("Fall left!")
		else:
			#print("Previous edge!")
			snap(snap_object, snap_index-1)
			move_on_ground(next_offset)
	
	else:
		#print("Move along edge.")
		snap_offset = next_offset
		
		position = next_position

# Slide up and down a wall.  Positive offset = move DOWN.
func move_on_wall(amount):
	
	# Points move upwards, so right-facing wall.
	if snap_object.point_absolute_position(snap_index+1).y < snap_object.point_absolute_position(snap_index).y:
		move_on_right_facing_wall(amount)
	else:
		move_on_left_facing_wall(amount)
	

# Right-facing wall (points go up)
func move_on_right_facing_wall(amount):
	print("Moving on right-facing wall!")
	var next_offset = snap_offset - amount
	
	# Pre-calculate your next position.
	var lerp_factor = next_offset / snap_edge_length
	var rad = snap_normal * (radius + 1.0)
	var next_position = lerp(snap_object.point_absolute_position(snap_index), snap_object.point_absolute_position(snap_index+1), lerp_factor) + (rad)
	var intersection: Intersection = null
	
	var edge_direction: Vector2 = (snap_object.point_absolute_position(snap_index+1) - snap_object.point_absolute_position(snap_index)).normalized()
	var forward_segment = edge_direction * radius * sign(amount)
	for terrain: SS2D_Shape in get_tree().get_nodes_in_group("terrain"):
		
		for i in range(terrain.points.size()-1):
			
			# Skip multiple edges if you're far away.
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_FAR_MANATTAN_DISTANCE:
				i += 5
				continue
			if abs((terrain.points[i].x - position.x) + (terrain.points[i].y - position.y)) > COLLISION_MANHATTAN_DISTANCE:
				i += 3
				continue
				
				
			var new_intersection = get_line_segments_intersection(next_position, next_position + forward_segment, terrain.point_absolute_position(i), terrain.point_absolute_position(i+1))
			if new_intersection.does_intersect:
				
				if intersection == null or segment_is_shorter(next_position, new_intersection.point, Vector2.ZERO, intersection.point):
					intersection = new_intersection
					intersection.object = terrain
					intersection.index = i
	
	print("Current offset: ", snap_offset, "Next offset: ", next_offset)
	# Hit the floor or ceiling.
	if intersection != null and intersection.does_intersect:
		# Calculate offset from intersection position.
		var intersection_normal = intersection.object.normal_of_edge(intersection.index)
		
		position = intersection.point + (intersection_normal * radius)
		if intersection.object.point_absolute_position(intersection.index+1).x > intersection.object.point_absolute_position(intersection.index).x:
			# Collided with ground.  Snap to it.
			snap(intersection.object, intersection.index, offset_on_terrain_edge(intersection.object, intersection.index, intersection.point))
			snap_mode = SnapMode.GROUND
			print("Snapped to ground after intersecting!")
		else:
			# Collided with ceiling.  Move up to it.
			var wall_point = position - (snap_normal * radius) # Point you should be snapped to on the wall.
			snap_offset = offset_on_edge(snap_object.point_absolute_position(snap_index), snap_object.point_absolute_position(snap_index+1), wall_point, snap_edge_length)
			vertical_velocity = 0
			print("Collided with ceiling!")
			pass
			
	# Reach end (top) of edge.
	elif next_offset > snap_edge_length:
		print("Reach top of right wall!")
		# Ground above?  No edge above?  Fly off.
		if (snap_index >= len(snap_object.points) - 2) or edge_is_ground(snap_object.point_absolute_position(snap_index+1), snap_object.point_absolute_position(snap_index+2)):
			print("Fly off!")
			var excess = snap_edge_length - next_offset
			var old_vertical_velocity = vertical_velocity
			forward_velocity = edge_direction.x * old_vertical_velocity
			vertical_velocity = edge_direction.y * old_vertical_velocity * -1
			unsnap()
			#move_in_air(excess * edge_direction.x, excess * edge_direction.y)
			pass
		# Else, slide to the next edge.
		else:
			print("Slide upwards!")
			var excess = next_offset - snap_edge_length
			snap(snap_object, snap_index+1, 0)
			move_on_right_facing_wall(excess)
		pass
	# Reach start (bottom) of edge.
	elif next_offset < 0:
		print("Reach bottom of right wall!")
		# Overhang below?  No edge below?  Fall down.
		if (snap_index <= 0) or (edge_is_overhang(snap_object.point_absolute_position(snap_index-1), snap_object.point_absolute_position(snap_index)) and abs(slope(snap_object.point_absolute_position(snap_index-1), snap_object.point_absolute_position(snap_index))) < WALL_SLOPE):
			print("Fall down from right wall!")
			var old_vertical_velocity = vertical_velocity
			forward_velocity = edge_direction.x * old_vertical_velocity
			vertical_velocity = edge_direction.y * old_vertical_velocity * -1
			unsnap()
			#move_in_air(next_offset * edge_direction.x, next_offset * edge_direction.y)
			pass
		# Else, slide to the previous edge.
		elif edge_is_ground(snap_object.point_absolute_position(snap_index-1), snap_object.point_absolute_position(snap_index)):
			print("Slide down to ground!")
			snap(snap_object, snap_index-1)
			snap_mode = SnapMode.GROUND
			move_on_ground(next_offset)
		else:
			print("Move down to next right wall!")
			snap(snap_object, snap_index-1)
			move_on_right_facing_wall(next_offset)
	else:
		print("Move on right wall!")
		snap_offset = next_offset
		position = next_position
	
	
	pass
	
# Left-facing wall (points go down)
func move_on_left_facing_wall(amount):
	
	pass
	
