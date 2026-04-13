class_name WallJumpElevatorPlatform extends SplineTerrain
	
func _ready() -> void:
	super()
	print("Elevator platform first point: ", get_point(0))
	
# When a player jumps off the wall, send a signal to the parent elevator object.
func on_character_collision(character: CircleCharacter, edge_index: int, position: Vector2) -> void:
	if (name == "p1" and normal_of_edge(edge_index).x > 0) or (name == "p2" and normal_of_edge(edge_index).x < 0):
		get_parent().ping(name)
