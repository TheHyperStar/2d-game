class_name GameMath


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

# Returns IF two line segments should intersect, and WHERE they would, in an array.
static func get_line_segments_intersection(start1: Vector2, end1: Vector2, start2: Vector2, end2: Vector2) -> Array:
	var slope_intercept_1 = slope_intercept_from_points(start1, end1)
	var slope_intercept_2 = slope_intercept_from_points(start2, end2)
	#print(slope_intercept_1, slope_intercept_2)
	
	# Get the bounds which the intersection point must be within.
	var left_bound_1 = start1.x if start1.x < end1.x else end1.x
	var right_bound_1 = end1.x if start1.x < end1.x else start1.x
	var left_bound_2 = start2.x if start2.x < end2.x else end2.x
	var right_bound_2 = end2.x if start2.x < end2.x else start2.x
	
	var upper_bound_1 = start1.y if start1.y < end1.y else end1.y
	var lower_bound_1 = end1.y if start1.y < end1.y else start1.y
	var upper_bound_2 = start2.y if start2.y < end2.y else end2.y
	var lower_bound_2 = end2.y if start2.y < end2.y else start2.y
	# Get the intersection point and see if it's within the bounds of both line segments.

	var intersection_point: Vector2 = line_functions_intersection_point(slope_intercept_1.x, slope_intercept_1.y, slope_intercept_2.x, slope_intercept_2.y)
	
	#print(intersection_point)
	var within_x_bounds = intersection_point.x >= left_bound_1 and intersection_point.x >= left_bound_2 and intersection_point.x <= right_bound_1 and intersection_point.x <= right_bound_2
	var within_y_bounds = intersection_point.y >= upper_bound_1 and intersection_point.y >= upper_bound_2 and intersection_point.y <= lower_bound_1 and intersection_point.y <= lower_bound_2
	#print("Left bounds: ", left_bound_1, " ", left_bound_2)
	#print("Right bounds: ", right_bound_1, " ", right_bound_2)
	#print("Top bounds: ", upper_bound_1, " ", upper_bound_2)
	#print("Bottom bounds: ", lower_bound_1, " ", lower_bound_2)
	#print("Intersection point: ", intersection_point)
	#zprint(within_x_bounds, within_y_bounds)
	#print()
	return [within_x_bounds and within_y_bounds, intersection_point]
	
static func segment_and_line_intersection(line_point_1: Vector2, line_point_2: Vector2, segment_point_1: Vector2, segment_point_2: Vector2) -> Array:
	var line_slope_intercept = GameMath.slope_intercept_from_points(line_point_1, line_point_2)
	var segment_slope_intercept = GameMath.slope_intercept_from_points(segment_point_1, segment_point_2)
	
	var left_bound = segment_point_1.x if segment_point_1.x < segment_point_2.x else segment_point_2.x
	var right_bound = segment_point_2.x if segment_point_1.x < segment_point_2.x else segment_point_1.x
	
	var upper_bound = segment_point_1.y if segment_point_1.y < segment_point_2.y else segment_point_2.y
	var lower_bound = segment_point_2.y if segment_point_1.y < segment_point_2.y else segment_point_1.y

	var intersection_point: Vector2 = line_functions_intersection_point(line_slope_intercept.x, line_slope_intercept.y, segment_slope_intercept.x, segment_slope_intercept.y)
	
	var within_x_bounds = intersection_point.x >= left_bound and intersection_point.x <= right_bound
	var within_y_bounds = intersection_point.y >= upper_bound and intersection_point.y <= lower_bound
	
	return [within_x_bounds and within_y_bounds, intersection_point]
	
	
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
	
static func direction_of_segment(start: Vector2, end: Vector2) -> Vector2:
	return Vector2(end.x - start.x, end.y - start.y).normalized()
	
static func normal_of_segment(start: Vector2, end: Vector2):
	var w = end.x - start.x
	var h = end.y - start.y
	
	return Vector2(h, w * -1).normalized()
	
static func position_on_terrain_edge(terrain: SplineTerrain, index: int, offset: float, radius: float, len: float = NAN, norm: Vector2 = Vector2(NAN, NAN)) -> Vector2:
	if not terrain.edge_exists(index): return Vector2(NAN, NAN)
	var edge = terrain.get_edge(index)
	
	# Calculate the edge's length and normal if they aren't provided.
	var length = len if not is_nan(len) else edge[0].distance_to(edge[1])
	var normal: Vector2
	if is_nan(norm.x):
		normal = normal_of_segment(edge[0], edge[1])
	else:
		normal = norm
		
	# The position where the player's hitcircle touches the edge.
	var snap_position = lerp(edge[0], edge[1], offset / length)
	var final_position = snap_position + (normal * radius)
	
	return final_position

# Two line segments have the same start position and same direction.
# See if END_NEW is closer to the start than END_OLD.

static func segment_is_shorter(start: Vector2, end_old: Vector2, end_new: Vector2):
	var old_dist: float
	var new_dist: float
	# Since segments have same direction, you only need to use ONE axis, not calculate length.
	# Vertical segment
	if end_old.x == start.x:
		old_dist = abs(end_old.y - start.y)
		new_dist = abs(end_new.y - start.y)
	else:
		old_dist = abs(end_old.x - start.x)
		new_dist = abs(end_new.x - start.x)

	return new_dist < old_dist
	
static func position_inside_rect(position: Vector2, rect_center: Vector2, rect_width: float, rect_height: float):
	#print("Inside Rect? ",abs(position.x - rect_center.x) <= (rect_width/2) and abs(position.y - rect_center.y) <= (rect_height/2))
	return abs(position.x - rect_center.x) <= (rect_width/2) and abs(position.y - rect_center.y) <= (rect_height/2)

static func angle_radian_difference(angle1: float, angle2: float):
	var difference = abs(angle2 - angle1)
	if difference > PI:
		difference -= 2*PI
	return difference
	

static func angle_degree_difference(angle1: float, angle2: float):
	var difference = abs(angle2 - angle1)
	if difference > 180.0:
		difference = 360.0 - difference
	return difference
