class_name TestTerrain extends SS2D_Shape


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	position.y -= 100 * delta
	print(get_point_at_index(0).y)
	pass
