class_name SequenceTerrain extends SplineTerrain

enum ActivationMode {STEP, WALL, ANY}

@export var activation_mode: ActivationMode = ActivationMode.STEP
var leader: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	sense_collisions = true
	top_level = true

# When a player activates the platform, advance the sequence.
func on_character_collision(character: CircleCharacter, edge_index: int, position: Vector2) -> void:
	if not (self == get_parent().leader) or not character is CirclePlayer: return
	
	var edge_slope: float = slope_of_edge(edge_index)
	var edge_normal: Vector2 = normal_of_edge(edge_index)
	
	var proper_activation: bool = (activation_mode == ActivationMode.ANY) or (activation_mode == ActivationMode.STEP and abs(edge_slope) < CircleCharacter.WALL_SLOPE and edge_normal.y < 0) or (activation_mode == ActivationMode.WALL and abs(edge_slope) >= CircleCharacter.WALL_SLOPE )    
	if not proper_activation: return
	
	var parent = get_parent()
	if parent is Sequence:
		if not parent.at_end():
			parent.advance_sequence()
		parent.reset_timer()
