class_name Globals

static var characters: Array[Character]
static var terrain_objects: Array[SplineTerrain]

func add_character(character: Character):
	characters.append(character)
	
func clear_characters():
	characters.clear()
	
func add_terrain_object(terrain: SplineTerrain):
	terrain_objects.append(terrain)
