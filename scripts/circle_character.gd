class_name CircleCharacter extends Node2D

enum SnapMode {NULL, NONE, GENERIC, GROUND, WALL}


var radius: float

#var snap_object: SS2D_Shape = null
var snap_object: SplineTerrain = null
var snap_index: int = 0
var snap_offset: float = 0.0
var snap_edge_length: float = 0.0
var snap_normal: Vector2

var snapped: bool = false
var snap_mode: SnapMode = SnapMode.NONE


const COLLISION_MANHATTAN_DISTANCE: float = 800
const COLLISION_FAR_MANATTAN_DISTANCE: float = 1600
const COLLISION_FURTHER_MANHATTAN_DISTANCE: float = 3200
const COLLISION_FURTHEST_MANHATTAN_DISTANCE: float = 6400
const WALL_SLOPE: float = 2.0

var old_position: Vector2 = position

# Signals:
var hit_wall = false
var hit_floor = false
var hit_ceiling = false

const COLLISION_DOES_COLLIDE = 0
const COLLISION_OBJECT = 1
const COLLISION_INDEX = 2
const COLLISION_POSITION = 3

const partition_collision_areas = [Vector2i(-1,-1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(0,0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	radius = $circle.shape.radius
	print("Radius: " + str(radius))

# Return TRUE if the player intersects with a specific edge, using the edge's normal.
# Tests if the player would impact edge# INDEX of TERRAIN when moving with MOVEMENT_VECTOR.
func intersects_edge_from_normal(terrain: SplineTerrain, index: int, movement_vector: Vector2) -> bool:
	var movement_slope_intercept: Vector2 = GameMath.slope_intercept_from_points(position, position + movement_vector)
	var edge_slope_intercept: Vector2 = GameMath.slope_intercept_from_points(terrain.point_absolute_position(index), terrain.point_absolute_position(index+1))
	var intersection_point = GameMath.line_functions_intersection_point(movement_slope_intercept.x, movement_slope_intercept.y, edge_slope_intercept.x, edge_slope_intercept.y)
	return true


# Snap to an edge.  If no snapmode is provided, you'll move up but not snap.
#func snap(terrain: SS2D_Shape, index: int, offset: float, mode: SnapMode = SnapMode.NULL) -> void:
func snap(terrain: SplineTerrain, index: int, offset: float, mode: SnapMode = SnapMode.NULL) -> void:

	if mode != SnapMode.NULL:
		snap_object = terrain
		snap_index = index
		snap_mode = mode
		snap_edge_length = terrain.length_of_edge(index)
		
	snap_offset = offset
	snap_normal = terrain.normal_of_edge(index)
	var contact_position: Vector2 = terrain.position_on_edge(index, offset)
	
	position = contact_position + (snap_normal * (radius+1.0))
	
func unsnap() -> void:
	snap_mode = SnapMode.NONE
	snap_object = null
	snap_index = -1
	
	#snap_mode = 
	
# Snap at an edge, given a contact position along the edge.
#func snap_at_position(terrain: SS2D_Shape, index: int, contact_position: Vector2, mode: SnapMode = SnapMode.NULL) -> void:
func snap_at_position(terrain: SplineTerrain, index: int, contact_position: Vector2, mode: SnapMode = SnapMode.NULL) -> void:

	var offset: float
	
	var edge = terrain.get_edge(index)
	if edge[0].x == edge[1].x:
		offset = abs((contact_position.y - edge[0].y) / (edge[1].y - edge[0].y)) * terrain.length_of_edge(index)
	else:
		offset = abs((contact_position.x - edge[0].x) / (edge[1].x - edge[0].x)) * terrain.length_of_edge(index)
		
	snap(terrain, index, offset, mode)
	
# This is used to make the player collide with terrain in the AIR.
# It projects a line out from the player's next position in the opposite direction of the terrain's NORMAL.
# Returns whether you collide, and where you would collide.

#func character_terrain_intersection(terrain: SS2D_Shape, index: int, rad: float, movement_vector: Vector2) -> Array:
func character_terrain_intersection(terrain: SplineTerrain, index: int, rad: float, movement_vector: Vector2) -> Array:

	var edge = terrain.get_edge(index)
	
	var terrain_normal = GameMath.normal_of_segment(edge[0], edge[1])
	var segments_intersection = [false, Vector2(0,0)]
	
	# If the player is moving faster, we'll have extra collision checks along their velocity vector.
	var collision_checks: int = clamp(ceil(movement_vector.length() / (radius * 2)), 1, 5)
	var loop_number = 0
	
	var divided_movement_vector = movement_vector / collision_checks
	
	print("Collision Checks: ", collision_checks)
	while loop_number <= collision_checks:
		segments_intersection = GameMath.get_line_segments_intersection(position + (divided_movement_vector * loop_number), position + (divided_movement_vector * loop_number) - (terrain_normal * rad), edge[0], edge[1])
		if terrain.semisolid_platform and movement_vector.y < 0:
			segments_intersection[0] = false
		if segments_intersection[0]:
			loop_number = collision_checks
			
		loop_number += 1
		
	# Project line from new position to terrain, in direction of edge's normal.
	#segments_intersection = GameMath.get_line_segments_intersection(position + movement_vector, position + movement_vector - (terrain_normal * rad), edge[0], edge[1])
	
	return segments_intersection
	
#func intersects_edge(terrain: SS2D_Shape, index: int, test_position: Vector2 = position) -> bool:
func intersects_edge(terrain: SplineTerrain, index: int, test_position: Vector2 = position) -> bool:

	var edge = terrain.get_edge(index)
	var edge_normal = terrain.normal_of_edge(index)
	var rad = edge_normal * radius
	#return GameMath.segment_and_line_intersection(test_position, test_position + rad, terrain.point_absolute_position(index), terrain.point_absolute_position(index+1))[0] or return GameMath.segment_and_line_intersection(test_position, test_position - rad, terrain.point_absolute_position(index), terrain.point_absolute_position(index+1))[0]
	return GameMath.get_line_segments_intersection(test_position, test_position + rad, terrain.point_absolute_position(index), terrain.point_absolute_position(index+1))[0] or GameMath.get_line_segments_intersection(test_position, test_position + (rad * -1), terrain.point_absolute_position(index), terrain.point_absolute_position(index+1))[0]
	
# Returns [whether you collide, collision_object, collision_index, collision_position]
func get_collisions(amount_forward, amount_vertical) -> Array:
	
	var next_position: Vector2 = position + Vector2(amount_forward, amount_vertical)
	#var collision_object: SS2D_Shape = null
	var collision_object: SplineTerrain = null
	var collision_index: int = 0
	var collision_position: Vector2 = Vector2(INF * sign(amount_forward), INF * sign(amount_vertical))
	var does_collide: bool = false
	
	
	#for terrain: SS2D_Shape in get_tree().get_nodes_in_group("terrain"):
	for terrain: SplineTerrain in get_tree().get_nodes_in_group("terrain"):
		
		# Ignore terrain object if you're too far away.
		if not terrain.scene_position_inside_partitions(position):
			print("Outside partitions.")
			continue
		
		var center_partition = terrain.cell_index_from_position(position)
		
		# Don't collide if there are no adjacent cells with edges inside.
		if terrain.cell_index_matrix[center_partition.x][center_partition.y] == -2:
			print("In -2 cell.")
			continue
			
		for partition_addition in partition_collision_areas:
			print("Colliding with cell ",partition_addition.x, ", ", partition_addition.y)
			var partition = center_partition + partition_addition
			
			# Index is outside?  Continue.
			if partition.x < 0 or partition.x > len(terrain.cell_index_matrix) - 1 or partition.y < 0 or partition.y > len(terrain.cell_index_matrix[0]) - 1:
				continue
				
			if terrain.cell_index_matrix[partition.x][partition.y] < 0:
				continue
				
			# Go through each edge in the current cell
			#var test_cell = terrain.occupied_cells[[partition.x][partition.y]]
			print("Got test cell!")
			for edge in terrain.cell_in_grid(Vector2i(partition.x, partition.y)).edges_inside:
			#for edge in terrain.occupied_cells[partition.x][partition.y].edges_inside:
				var new_collision = character_terrain_intersection(terrain, edge, radius, Vector2(amount_forward, amount_vertical)) # [collides?(T/F), position]
				if new_collision[0]:
					if not does_collide or GameMath.segment_is_shorter(next_position, collision_position, new_collision[1]):
						print("Collide!")
						collision_object = terrain
						collision_index = edge
						collision_position = new_collision[1]
						does_collide = true
			print("")
				
	return [does_collide, collision_object, collision_index, collision_position]
			
		#var loop_amount: int = terrain.get_edge_count() if terrain.is_closed() else terrain.get_edge_count() - 1
		
		#for i in range(loop_amount):
			
		#	var edge = terrain.get_edge(i)
		#	var edge_normal = terrain.normal_of_edge(i)
			
			# Skip multiple edges if you're far away in Manhattan distance.  This is for performance.
			
		#	var manhattan_distance = abs((edge[0].x - position.x) + (edge[0].y - position.y))
			#if manhattan_distance > COLLISION_FURTHER_MANHATTAN_DISTANCE:
			#	i += 3
			#	continue
		#	if manhattan_distance > COLLISION_FAR_MANATTAN_DISTANCE:
		#		i += 2
		#		continue
		#	if manhattan_distance > COLLISION_MANHATTAN_DISTANCE:
		#		i += 1
		#		continue
		#	if (terrain == snap_object and i == snap_index): #or intersects_edge(terrain, i) or (sign(amount_forward) == sign(edge_normal.x) and sign(amount_vertical) == sign(edge_normal.y)):
		#		continue
				
			# See if the character collides with the current edge, and if it's closer than the previous edge.
		#	var new_collision = character_terrain_intersection(terrain, i, radius, Vector2(amount_forward, amount_vertical)) # [collides?(T/F), position]
		#	if new_collision[0]:
		#		if not does_collide or GameMath.segment_is_shorter(next_position, collision_position, new_collision[1]):
		#			print("Collide!")
		#			collision_object = terrain
		#			collision_index = i
		#			collision_position = new_collision[1]
		#			does_collide = true
	#print("End of collision detection!")
	#return [does_collide, collision_object, collision_index, collision_position]
				
				

# Move in the AIR.
func move_in_air(amount_forward: float, amount_vertical: float) -> void:

	var terrain_collision = get_collisions(amount_forward, amount_vertical)
	var next_position: Vector2 = position + Vector2(amount_forward, amount_vertical)
	var does_collide = terrain_collision[COLLISION_DOES_COLLIDE]
	#var collision_object: SS2D_Shape = terrain_collision[COLLISION_OBJECT]
	var collision_object: SplineTerrain = terrain_collision[COLLISION_OBJECT]
	var collision_index = terrain_collision[COLLISION_INDEX]
	var collision_position = terrain_collision[COLLISION_POSITION]
	
	# If the character would collide with terrain, move up to it.
	if does_collide:
		print("Collision in air!")
		var new_snap_mode: SnapMode
		var slope_int: Vector2 = collision_object.slope_intercept_of_edge(collision_index)
		if abs(slope_int.x) >= WALL_SLOPE:
			hit_wall = true
			new_snap_mode = SnapMode.WALL
			print("Hit wall!")
		elif collision_object.is_overhang(collision_index):
			hit_ceiling = true
			new_snap_mode = SnapMode.NULL
		else:
			hit_floor = true
			new_snap_mode = SnapMode.GROUND
			
		snap_at_position(collision_object, collision_index, collision_position, new_snap_mode)
		print(snap_offset)
	else:
		
		position = next_position
		
	old_position = position
	

	
func move_up_to(blocking_object, blocking_index, amount, rad) -> void:
	print("Moving up to a block!")
	while(not character_terrain_intersection(blocking_object, blocking_index, rad, Vector2.ZERO)[0]):
		snap(snap_object, snap_index, snap_offset + (2 * sign(amount)))
		print("Offset as approaching: ", snap_offset)
	while(character_terrain_intersection(blocking_object, blocking_index, rad, Vector2.ZERO)[0]):
		snap(snap_object, snap_index, snap_offset - (1 * sign(amount)))
		print("Offset as backing out: ", snap_offset)
	#snap(snap_object, snap_index, snap_offset - (1 * sign(amount)))
	
# Move along the FLOOR.
func move_along_floor(amount: float) -> void:
	print("Moving on floor!")
	var next_offset: float = snap_offset + amount
	var terrain_normal = snap_object.normal_of_edge(snap_index)
	var next_position: Vector2 = position + Vector2(amount * terrain_normal.y * -1, amount * terrain_normal.x)
	
	# See where you collide with terrain.
	var terrain_collision = get_collisions(amount * terrain_normal.y * -1, amount * terrain_normal.x)
	var does_collide = terrain_collision[COLLISION_DOES_COLLIDE]
	var collision_object = terrain_collision[COLLISION_OBJECT]
	var collision_index = terrain_collision[COLLISION_INDEX]
	var collision_position = terrain_collision[COLLISION_POSITION]
	
	# If the character would collide with terrain, move up to it.
	# Otherwise, move normally.
	if does_collide:
		print("Collides on floor!")
		var new_snap_mode: SnapMode
		var slope_int: Vector2 = collision_object.slope_intercept_of_edge(collision_index)
		
		# Hit a wall.  Move towards it until you're on it.
		if abs(slope_int.x) >= WALL_SLOPE or collision_object.is_overhang(collision_index):
			hit_wall = true
			move_up_to(collision_object, collision_index, amount, radius)
			pass
			
		else:
			hit_floor = true
			new_snap_mode = SnapMode.GROUND
			snap_at_position(collision_object, collision_index, collision_position, SnapMode.GROUND)
		
	else:
		print("Doesn't collide on floor!")
		# Reach RIGHT of edge..
		if next_offset > snap_edge_length:
			
			if (not snap_object.is_closed() and snap_index == snap_object.get_edge_count()-1) or snap_object.is_right_facing_ledge(snap_index+1):	# No edge to the right?  Fall off.
				snap(snap_object, snap_index, next_offset)
				unsnap()
			else:	# Edge to the right?  Move along it.
				var excess = next_offset - snap_edge_length
				snap(snap_object, snap_object.next_index(snap_index), 0, SnapMode.GROUND)
				move_along_floor(excess)
		
		# Reach LEFT of edge.
		elif next_offset < 0:
			if (not snap_object.is_closed() and snap_index == 0) or snap_object.is_left_facing_ledge(snap_index-1):	# No edge to the left?  Fall off.
				snap(snap_object, snap_index, next_offset, SnapMode.NULL)
				unsnap()
			else:	# Edge to the left?  Move along it.
				var prev_index = snap_object.previous_index(snap_index)
				snap(snap_object, prev_index, snap_object.length_of_edge(prev_index), SnapMode.GROUND)
				move_along_floor(next_offset)
		else:
			snap(snap_object, snap_index, next_offset)
	

# Move along a WALL.
func move_along_wall(amount: float) -> void:
	print("Moving on wall!")
	var terrain_normal = snap_object.normal_of_edge(snap_index)
	var amount_to_use = amount if terrain_normal.x > 0 else amount * -1
	var next_offset: float = snap_offset + amount_to_use	
	var next_position: Vector2 = position + Vector2(amount_to_use * terrain_normal.y * -1, amount_to_use * terrain_normal.x)
	
	
	# See where you collide with terrain.
	var terrain_collision = get_collisions(amount_to_use * terrain_normal.y * -1, amount_to_use * terrain_normal.x)
	var does_collide = terrain_collision[COLLISION_DOES_COLLIDE]
	var collision_object = terrain_collision[COLLISION_OBJECT]
	var collision_index = terrain_collision[COLLISION_INDEX]
	var collision_position = terrain_collision[COLLISION_POSITION]
		
	if does_collide:
		print("Collides on wall!")
		var new_snap_mode: SnapMode
		var slope_int: Vector2 = collision_object.slope_intercept_of_edge(collision_index)
		if abs(slope_int.x) >= WALL_SLOPE:
			# If you hit WALL:
			# If the wall has the same orientation, snap to it.
			# Else, push out of it.
			var next_wall_normal = collision_object.normal_of_edge(collision_index)
			if sign(next_wall_normal.x) == sign(terrain_normal.x):
				snap_at_position(collision_object, collision_index, collision_position, SnapMode.WALL)
			else:
				pass
			
		elif collision_object.is_overhang(collision_index):
			print("Hit ceiling!")
			# If you hit ceiling, push down from it.
			# Movement amount should be NEGATIVE on right wall, POSITIVE on left wall.
			move_up_to(collision_object, collision_index,-1 * sign(collision_object.normal_of_edge(snap_index).x), radius)
			#move_up_to(collision_object, collision_index, amount, radius)
			hit_ceiling = true
		else:
			snap_at_position(collision_object, collision_index, collision_position, SnapMode.GROUND)
			hit_floor = true
			# If you hit floor, snap to it.
			pass
	else:
		# Reach END of edge.
		var next_index = snap_object.next_index(snap_index)
		if next_offset > snap_edge_length: # Next edge.
			print("Reached end of edge!")
			if terrain_normal.x > 0: # On right-facing wall.  Next edge is BELOW.
				# If next edge is CEILING, unsnap.
				if (not snap_object.is_closed() and snap_index == snap_object.get_edge_count()-1) or snap_object.is_ceiling(next_index):
					print("Fell under ceiling while on right-facing wall.")
					snap(snap_object, snap_index, next_offset, SnapMode.NULL)
					unsnap()
				# Otherwise, move to the next wall.
				else:
					print("Moved down to next right-facing wall.")
					var excess = next_offset - snap_edge_length
					snap(snap_object, next_index, 0, SnapMode.WALL)
					move_along_wall(excess)
				pass
			else: # On left facing wall.  Next edge is ABOVE.
				# If next edge is GROUND, unsnap.
				if (not snap_object.is_closed() and snap_index == snap_object.get_edge_count()-1) or snap_object.is_ground(next_index):
					print("Flew past ground while on left-facing wall.")
					snap(snap_object, snap_index, next_offset, SnapMode.NULL)
					unsnap()
				# Otherwise, move to the next wall.
				else:
					var excess = next_offset - snap_edge_length
					print(excess)
					print("Moved up to next left-facing wall.")
					snap(snap_object, next_index, 0, SnapMode.WALL)
					move_along_wall(excess * -1)
				pass
				
		# Reach BEGINNING of edge.
		elif next_offset < 0:
			print("Reached beginning of edge!")
			var prev_index = snap_object.previous_index(snap_index)
			if terrain_normal.x > 0: # Right-facing wall.  Previous edge is ABOVE.
				# If previous edge is GROUND, unsnap.
				
				if (not snap_object.is_closed() and snap_index == 0) or snap_object.is_ground(prev_index):
					print("Flew past ground on right-facing wall.")
					snap(snap_object, snap_index, next_offset, SnapMode.NULL)
					unsnap()
					
				# Else, move to previous wall.
				else:
					print("Moved up to previous right-facing wall.")
					
					snap(snap_object, prev_index, snap_object.length_of_edge(prev_index), SnapMode.WALL)
					move_along_wall(next_offset)
				
				
			else: # Left facing wall.  Previous edge is BELOW.
				# If previous edge is CEILING, unsnap.
				if (not snap_object.is_closed() and snap_index == 0) or snap_object.is_ceiling(prev_index):
					print("Fell below ceiling on left-facing wall.")
					snap(snap_object, snap_index, next_offset, SnapMode.NULL)
					unsnap()
					
				else: # Else, move to previous wall.
					print("Moved down to previous left-facing wall.")
					snap(snap_object, prev_index, snap_object.length_of_edge(prev_index), SnapMode.WALL)
					move_along_wall(next_offset * -1)
					
		else:
			snap(snap_object, snap_index, next_offset)
		pass
	pass
	
# The character's PROCESS functionality should be in here.
func character_process(delta: float) -> void:
	pass
	
# The PROCESS method.  Do not override.
func _process(delta: float) -> void:
	old_position = position
	character_process(delta)
	reset_flags()
	
# Resets signals.
func reset_flags() -> void:
	hit_ceiling = false
	hit_floor = false
	hit_wall = false
