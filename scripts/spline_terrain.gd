class_name SplineTerrain extends Node2D
# This class creates terrain from a series of vertices.  The edges will run clockwise.

@export var link_ends: bool = true # If true, an extra edge connects the end and start.
@export var relative_position: bool = false # If true, points have their position stored RELATIVE to the origin.  Should ONLY be false for static terrain.
@export var semisolid_platform: bool = false # If true, the player can jump up from this platform from beneath.  
# The array of points.
var points: Array[Vector2]

# The meshes for the inside and outer edges of the object.
var edge_mesh: Mesh
var fill_mesh: Mesh

var spline_material: SplineMaterial


func _ready() -> void:
	build_from_curve($path.curve)
	
# Build the spline terrain from a 2D curve.
func build_from_curve(curve: Curve2D):
	
	#if not relative_position:
	for point in curve.get_baked_points():
		points.append(point)
		
	#else:
	#	for point in curve.get_baked_points():
	#		points.append(Vector2(point.x - position.x, point.y - position.y))
	
# Builds the mesh, using the material.
func build_meshes(mat: SplineMaterial) -> void:
	pass
	
	
# Returns the absolute location of a point in the list, using position and rotation.
func get_point(index: int) -> Vector2:
	var ind: int = index
	if ind >= get_point_count() and link_ends: ind = 0
	
	var final_point: Vector2 = points[ind]
	
	# FIXME: Change based on rotation.
	if rotation != 0:
		final_point.x = (points[ind].x * cos(rotation)) - (points[ind].y * sin(rotation))
		final_point.y = (points[ind].x * sin(rotation)) + (points[ind].y * cos(rotation))
		
	if relative_position:
		final_point.x += position.x
		final_point.y += position.y
	
	return final_point
	
# Advances from the current index.
# If ends are linked, it will loop around.
# Otherwise, return -1 to indicate falling off the edge.
func advance_indeces(current: int, increase: int):
	var next_index = current + increase
	if next_index > get_point_count()-1:	# Loop from end back to zero.
		if link_ends:
			while next_index > get_point_count()-1:
				next_index -= get_point_count()
		else:
			next_index = -1
	elif next_index < 0:	# Loop from zero back to the end.
		if link_ends:
			while next_index < 0:
				next_index += get_point_count()
		else:
			next_index = -1
			
	return next_index
	
func next_index(current: int):
	if link_ends and current == get_edge_count():
		return 0
	return current + 1
	
func previous_index(current: int):
	if link_ends and current == 0:
		return get_edge_count()
	return current - 1
	
# The amount of points.
func get_point_count() -> int:
	return len(points)
	
# The amount of edges.
func get_edge_count() -> int:
	if link_ends:
		return len(points)
	return len(points)-1
	
# Gets the two points of an edge at an index.
# NAN Vector2's indicate OUT OF BOUNDS.
func get_edge(index: int) -> Array:
	if index == get_edge_count() and link_ends:
		return [get_point(index), get_point(0)]
	if index > -1 and index < get_edge_count():
		return [get_point(index), get_point(index+1)]
	return [Vector2(NAN, NAN), Vector2(NAN, NAN)]

# Checks if an edge exists.  Good for safeguarding.
func edge_exists(index):
	return (index == get_edge_count() and link_ends) or (index > -1 and index < get_edge_count())
	
func normal_of_edge(index: int) -> Vector2:
	if not edge_exists(index): return Vector2(NAN, NAN)
	var edge = get_edge(index)
	var direction: Vector2 = (edge[1] - edge[0]).normalized()
	return Vector2(direction.y, direction.x * -1)
	
func length_of_edge(index: int) -> float:
	if not edge_exists(index): return NAN
	var edge = get_edge(index)
	return edge[0].distance_to(edge[1])
	
func position_on_edge(index: int, offset: float) -> Vector2:
	if not edge_exists(index): return Vector2(NAN, NAN)
	var edge = get_edge(index)
	
	return lerp(edge[0], edge[1], offset / length_of_edge(index))
	
# Get just the SLOPE of an edge.
func slope_of_edge(index: int) -> float:
	if not edge_exists(index): return NAN
	var edge = get_edge(index)
	return (edge[1].y - edge[0].y) / (edge[1].x - edge[0].x)
		
# Get the SLOPE/INTERCEPT FORM of an edge.
func slope_intercept_of_edge(index: int) -> Vector2:
	if not edge_exists(index): return Vector2(NAN, NAN)
	var edge = get_edge(index)
	
	return GameMath.slope_intercept_from_points(edge[0], edge[1])
	
func is_overhang(index: int) -> bool:
	if not edge_exists(index): return NAN
	var edge = get_edge(index)
	return edge[0].x > edge[1].x
	
func is_left_facing_ledge(index: int) -> bool:
	if not edge_exists(index): return NAN
	return normal_of_edge(index).x < 0 and (is_overhang(index) or slope_intercept_of_edge(index).x < RoundCharacter.WALL_SLOPE * -1)
	
func is_wall(index: int) -> bool:
	if not edge_exists(index): return NAN
	return abs(slope_intercept_of_edge(index).x) > RoundCharacter.WALL_SLOPE
	
func is_right_facing_ledge(index: int) -> bool:
	return normal_of_edge(index).x > 0 and (is_overhang(index) or slope_intercept_of_edge(index).x > RoundCharacter.WALL_SLOPE)
	
func is_ceiling(index: int) -> bool:
	return is_overhang(index) and not is_wall(index)
	
func is_ground(index: int) -> bool:
	return not(is_overhang(index) or is_wall(index))
	
func is_at_end(index: int) -> bool:
	return !link_ends or (index == 0 or index == get_edge_count()-1)
	
# Calculate the velocity at the given point.  To be used in child classes.
func velocity_at_position(position: Vector2):
	return Vector2.ZERO
	
func is_closed() -> bool:
	return link_ends
# Draws the terrain as alternate-color edges.
func _draw() -> void:
	for i in range(get_edge_count()-1):
		var color = Color(1,1,1) if i & 1 == 1 else Color(1,0,0) if not semisolid_platform else Color(0,0,1)
		draw_line(points[i], points[i+1], color)
	if link_ends:	# Draw linking edge in yellow.
		draw_line(points[get_edge_count()-1], points[0], Color(1,1,0))
	
		#if i & 1 == 1:
		#	draw_line(points[i], points[i+1], Color(1,1,1))
		#else:
		#	draw_line(points[i], points[i+1], Color(1,0,0))
