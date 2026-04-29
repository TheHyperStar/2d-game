class_name BouncyTerrain extends SplineTerrain

@export var bounce_strength: float = 800
@export var mode: BouncyTerrainMode = BouncyTerrainMode.ADD

enum BouncyTerrainMode {SET, ADD}

func after_character_collision(character: CircleCharacter, edge_index: int, position: Vector2) -> void:
	if character is CirclePlayer:
		var normal = normal_of_edge(edge_index)
		character.unsnap()
		character.position += normal
		if mode == BouncyTerrainMode.ADD:
			character.queue_change_velocity(normal.x * bounce_strength, normal.y * bounce_strength)
		else:
			character.queue_set_velocity(normal.x * bounce_strength, normal.y * bounce_strength)
		#character.forward_velocity += normal.x * bounce_strength
		#character.vertical_velocity += normal.y * bounce_strength
		print("Vertical velocity: ", character.vertical_velocity)
		#character.move_in_air(character.forward_velocity * get_process_delta_time(), character.vertical_velocity * get_process_delta_time())
