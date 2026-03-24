class_name GamePhysics

const CORNER_TOP_LEFT = 0
const CORNER_TOP_RIGHT = 1
const CORNER_BOTTOM_LEFT = 1
const CORNER_BOTTOM_RIGHT = 2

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


static func slope_intercept_from_points(point1: Vector2, point2: Vector2) -> Vector2:
	if point1.x == point2.x:
		if point1.y != point2.y:
			return Vector2(INF, point1.x)
		else:
			return Vector2(NAN, NAN)
		
	var slope = (point2.y - point1.y) / (point2.x - point1.x)
	var intercept = point1.y - (slope * point1.x)
	return Vector2(slope, intercept)
	


# Return TRUE if Segment 1 Length < Segment 2 Length
static func segment_is_shorter(start1: Vector2, end1: Vector2, start2: Vector2, end2: Vector2) -> bool:
	if start2 == null:
		return true
	if start1.x == end1.x:
		return abs(end1.y - start1.y) < abs(end2.y - start2.y)
		
	return abs(end1.x - start1.x) < abs(end2.x - start2.x)
