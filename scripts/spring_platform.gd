class_name SpringPlatform extends BouncyTerrain

# This method runs upon character collision, before the character snaps.
func on_character_collision(character: CircleCharacter, edge_index: int, position: Vector2) -> void:
	super(character, edge_index, position)
	
