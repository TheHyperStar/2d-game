class_name SplineMaterial extends Material

@export var atlas: Texture2D

# Plug these in, and their bounds will be used to generate the mesh.
@export var texture_ground: 	AtlasTexture
@export var texture_wall_right: AtlasTexture
@export var texture_wall_left:	AtlasTexture
@export var texture_ceiling: 	AtlasTexture

@export var texture_outer_corner_top_right: 	AtlasTexture
@export var texture_outer_corner_top_left: 		AtlasTexture
@export var texture_outer_corner_bottom_right: 	AtlasTexture
@export var texture_outer_corner_bottom_left: 	AtlasTexture

@export var texture_inner_corner_top_right: 	AtlasTexture
@export var texture_inner_corner_top_left: 		AtlasTexture
@export var texture_inner_corner_bottom_right: 	AtlasTexture
@export var texture_inner_corner_bottom_left: 	AtlasTexture

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
