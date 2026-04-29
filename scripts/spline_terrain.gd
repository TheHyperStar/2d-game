class_name SplineTerrain extends Node2D
# This class creates terrain from a series of vertices.  The edges will run clockwise.

@export var link_ends: bool = true # If true, an extra edge connects the end and start.
@export var relative_position: bool = false # If true, points have their position stored RELATIVE to the origin.  Should ONLY be false for static terrain.
@export var semisolid_platform: bool = false # If true, the player can jump up from this platform from beneath.
@export var use_bounding_box: bool = false  
@export var bounding_box: Vector2 = Vector2(1000,1000) # An object must be in this bounding box to collide, if use_bunding_box = true.

@export var draw_debug_partitions: bool = false
@export var draw_debug_edges: bool = false

@export var sense_collisions: bool = false # If true, this object will sense character collisions and run a method based on them.

@export var ground_drag: float = 0.0003
@export var wall_velocity_multiplier: float = 0.33
@export var impact_boost_factor: float = 0.5

var colliding_characters: Array	# A list of all objects colliding with this terrain.

var had_collision: bool = false
var current_colliding_character: CircleCharacter
var current_collision_index: int
var current_collision_position: Vector2

# The array of points.
var points: Array[Vector2]

# The cell indeces.
var cell_index_matrix: Array[Array]

# The meshes for the inside and outer edges of the object.
var edge_mesh: Mesh
var fill_mesh: Mesh

var spline_material: SplineMaterial

var occupied_cells: Array[TerrainCell]

@export var active: bool = true

const GRID_CELL_SIZE: float = 150

var partition_origin: Vector2		# The top-left corner of the partitions.

const cell_surrounding_indeces: Array = [Vector2i(-1,-1), Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0)]

func _ready() -> void:
	build_from_curve($path.curve)
	
func add_colliding_character(character: CircleCharacter) -> void:
	colliding_characters.append(character)
	
func remove_colliding_character(character: CircleCharacter) -> void:
	for i in range(len(colliding_characters)):
		if character == colliding_characters[i]:
			colliding_characters[i].unsnap()
			colliding_characters.remove_at(i)
			return
			
func clear_colliding_characters() -> void:
	while not colliding_characters.is_empty():
		colliding_characters[0].unsnap()
		colliding_characters.remove_at(0)
		

# Build the spline terrain from a 2D curve.
# Also creates the collision cells.
func build_from_curve(curve: Curve2D):
	
	#if not relative_position:
	for point in curve.get_baked_points():
		points.append(point)
		
	create_spatial_partition()
	
# Bakes the spatial partitions.
func create_spatial_partition() -> void:
	print("Creating spatial partition for ", name)
	var top_bound: float = INF
	var bottom_bound: float = -INF
	var left_bound: float = INF
	var right_bound: float = -INF
	
	# Find the BOUNDS of the terrain.
	for i in range(len(points) - 1):
		var point = points[i]
	#for point in points:
		if point.y < top_bound:
			top_bound = point.y
		if point.y > bottom_bound:
			bottom_bound = point.y
			
		if point.x < left_bound:
			left_bound = point.x
		if point.x > right_bound:
			right_bound = point.x
			
	# Create the matrix to envelop the terrain.  Initialize it full of -1s.
	var terrain_width = right_bound - left_bound
	var terrain_height = bottom_bound - top_bound
	
	# Calculate the width and height of the matrix.  Add one pixel of padding to each side.
	var matrix_width = ceil(terrain_width/GRID_CELL_SIZE) + 2
	var matrix_height = ceil(terrain_height/GRID_CELL_SIZE) + 3
	
	print("Matrix width: ", matrix_width)
	print("Matrix height: ", matrix_height)
	# Fill the matrix with -2's.
	for i in range(matrix_width):
		cell_index_matrix.append([])
		for j in range(matrix_height):
			cell_index_matrix[i].append(-2)
		
	# Determine partition origin, in LOCAL coordinates.
	partition_origin = Vector2(left_bound - (GRID_CELL_SIZE * 1.5), top_bound - (GRID_CELL_SIZE * 1.5))
	
	# Add edge indeces to occupied cells.
	for i in range(len(points)):
		var cell_index = cell_index_from_local_position(points[i])
		# No cell?  Create a new one and reference it in the matrix.
		if cell_index_matrix[cell_index[0]][cell_index[1]] < 0:
			create_cell(cell_index[0], cell_index[1])
			
		# Now add the edge index to the cell.
		occupied_cells[ cell_index_matrix[cell_index[0]][cell_index[1]] ].add_edge(i)
	pass
	
# Create a new partitioning cell, and save a reference in the matrix.
func create_cell(x: int, y: int) -> TerrainCell:
	var cell = TerrainCell.new()
	occupied_cells.append(cell)		# Create cell
	cell_index_matrix[x][y] = len(occupied_cells) - 1	# Store cell's index in the matrix.
	print("Created cell ",len(occupied_cells)-1)
	for index in cell_surrounding_indeces:
		var actual_index_x = x + index.x
		var actual_index_y = y + index.y
		
		if actual_index_x < 0 or actual_index_x > len(cell_index_matrix) -1 or actual_index_y < 0 or actual_index_y > len(cell_index_matrix[0])-1:
			continue
			
		# Put a -1 in any adjacent empty cell.
		if cell_index_matrix[actual_index_x][actual_index_y] == -2:
			cell_index_matrix[actual_index_x][actual_index_y] = -1
			
		
		
	return cell
	
# Get the cell that a position is in.
func cell_index_from_local_position(local_position: Vector2) -> Vector2i:
	var x_index: int = floor((local_position.x - partition_origin.x) / GRID_CELL_SIZE)
	var y_index: int = floor((local_position.y - partition_origin.y) / GRID_CELL_SIZE)
	
	return Vector2i(x_index, y_index)
	
# See which partition a position lies in.
func cell_index_from_position(scene_position: Vector2) -> Vector2i:
	var local_x: float = scene_position.x - position.x
	var local_y: float = scene_position.y - position.y
	
	return cell_index_from_local_position(Vector2(local_x, local_y))
	
# See if a point is within any partition.  If not, it's not a candidate for collisions.
func scene_position_inside_partitions(scene_position: Vector2) -> bool:
	var x_in_grid = scene_position.x - position.x - partition_origin.x
	var y_in_grid = scene_position.y - position.y - partition_origin.y
	
	return x_in_grid >= 0 and x_in_grid <= (len(cell_index_matrix) * GRID_CELL_SIZE) and y_in_grid >= 0 and y_in_grid <= (len(cell_index_matrix[0]) * GRID_CELL_SIZE)
	
func get_cell_center(index: int) -> Vector2:
	return (occupied_cells[index].cell_position * GRID_CELL_SIZE) + partition_origin - Vector2(GRID_CELL_SIZE/2, GRID_CELL_SIZE/2)
	
func cell_in_grid(index: Vector2i) -> TerrainCell:
	return occupied_cells[cell_index_matrix[index.x][index.y]]
	
# Builds the mesh, using the material.
func build_meshes(mat: SplineMaterial) -> void:
	pass
	
func queue_character_collision(character: CircleCharacter, edge_index: int, position: Vector2) -> void:
	had_collision = true
	current_colliding_character = character
	current_collision_index = edge_index
	current_collision_position = position

# This method runs upon character collision, before the character snaps.
func on_character_collision(character: CircleCharacter, edge_index: int, position: Vector2) -> void:
	pass
	
# This methods runs upon character collision, AFTER the character snaps.
func after_character_collision(character: CircleCharacter, edge_index: int, position: Vector2) -> void:
	pass
	
# Runs while characters are snapped to the terrain.
func on_characters_stay() -> void:
	pass

func point_is_behind_edge(point: Vector2, index: int, slope_intercept: Vector2 = Vector2(NAN, NAN)) -> bool:
	var slope_intercept_to_use = slope_intercept if not is_nan(slope_intercept.x) else slope_intercept_of_edge(index)
	
	var edge = get_edge(index)
	
	# Vertical edge.
	if is_inf(slope_intercept.x):
		if edge[0].y < edge[1].y:	# Edge goes down, meaning ground is to the LEFT.
			return point.x <= slope_intercept_to_use.y
		return point.x >= slope_intercept_to_use.y	# Edge goes up, meaning ground is to the RIGHT.
		
	# Non-vertical edge.  Use the slope-intercept to see if the point is behind.
	if edge[0].x < edge[1].x:	# Edge goes right, meaning ground is below.
		return point.y >= (point.x * slope_intercept_to_use.x) + slope_intercept_to_use.y
	return point.y <= (point.x * slope_intercept_to_use.x) + slope_intercept_to_use.y # Edge goes left, meaning ground is above

	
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
	if link_ends and current == get_edge_count() - 1:
		return 0
	return current + 1
	
func previous_index(current: int):
	if link_ends and current == 0:
		return get_edge_count() - 1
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
	
# Get the radian angle of an edge.
func angle_radians_of_edge(index: int) -> float:
	if not edge_exists(index): return NAN
	var edge = get_edge(index)
	var angle = (edge[1]-edge[0]).angle()
	#if angle < 0:
	#	angle += 2 * PI
	return angle
	
# Get the degree angle of an edge.
func angle_degrees_of_edge(index: int) -> float:
	return rad_to_deg(angle_radians_of_edge(index))
	
#func angle_degree_difference(index1: int, index2: int) -> float:
#	return GameMath.angle_degree_difference(angle_degrees_of_edge(index1), angle_degrees_of_edge(index2))
	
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
	
	
func activate() -> void: 
	active = true
	queue_redraw()
	
	
func deactivate() -> void: 
	active = false
	queue_redraw()
	
# Calculate the velocity at the given point.  To be used in child classes.
func velocity_at_position(position: Vector2):
	return Vector2.ZERO
	
func is_closed() -> bool:
	return link_ends
	
	
# Draws the terrain as alternate-color edges.
func _draw() -> void:
	var edge_alpha = 0.33 if not active else 1.0
	
	if draw_debug_partitions:
		for i in range(len(cell_index_matrix)):
			
			for j in range(len(cell_index_matrix[0])):
				var entry = cell_index_matrix[i][j]
				var color = Color(0,0,0,0.25) if entry == -2 else Color(0.25, 0.25, 0.25, 0.25) if entry == -1 else Color(0.25, 0.5, 0.25, 0.25)
				draw_rect(Rect2(partition_origin + Vector2(i * GRID_CELL_SIZE, j * GRID_CELL_SIZE), Vector2(GRID_CELL_SIZE, GRID_CELL_SIZE)), color, true)
				
				
			#draw_line(partition_origin + Vector2(0.0, i * GRID_CELL_SIZE), partition_origin + Vector2(0.0, (i+1) * GRID_CELL_SIZE), Color(0.5, 0.5, 1))
			
			
	for i in range(get_edge_count()-1):
		var color = Color(1,1,1, edge_alpha) if i & 1 == 1 else Color(1,0,0, edge_alpha) if not semisolid_platform else Color(0,0,1, edge_alpha)
		draw_line(points[i], points[i+1], color)
	if link_ends:	# Draw linking edge in yellow.
		draw_line(points[get_edge_count()-1], points[0], Color(1,1,0, edge_alpha))
	
		#if i & 1 == 1:
		#	draw_line(points[i], points[i+1], Color(1,1,1))
		#else:
		#	draw_line(points[i], points[i+1], Color(1,0,0))
