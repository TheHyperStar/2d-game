class_name Globals

static var characters: Array[CircleCharacter]
static var terrain_objects: Array[SplineTerrain]

static var camera_zones: Array[CameraZone]

static var zones: Array[Zone]

static var player: CirclePlayer
static var camera: GameCamera
static var active_camera_zone: CameraZone
#static var active_camera_zone_stack: Array[CameraZone]  # In the future, add nested camera zones.

static func add_character(character: CircleCharacter):
	characters.append(character)
	
static func remove_character(character: CircleCharacter):
	for i in range(len(characters)):
		if characters[i] == character:
			characters.remove_at(i)
			i = len(characters)

static func clear_characters():
	characters.clear()
	
static func add_terrain_object(terrain: SplineTerrain):
	terrain_objects.append(terrain)

static func remove_terrain_object(terrain: SplineTerrain):
	for i in range(len(terrain_objects)):
		if terrain_objects[i] == terrain:
			terrain_objects.remove_at(i)
			i = len(terrain_objects)
			
			
static func clear_terrain_objects():
	terrain_objects.clear()

static func add_camera_zone(zone: CameraZone):
	camera_zones.append(zone)
	
static func remove_camera_zone(zone: CameraZone):
	for i in range(len(camera_zones)):
		if camera_zones[i] == zone:
			camera_zones.remove_at(i)
			i = len(camera_zones)

static func set_active_camera_zone(zone: CameraZone):
	active_camera_zone = zone
	camera.apply_zone_constraints(zone)
	
static func leave_camera_zone():
	active_camera_zone = null
	camera.remove_zone_constraints()
