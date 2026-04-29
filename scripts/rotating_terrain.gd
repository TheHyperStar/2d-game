class_name RotatingTerrain extends SplineTerrain

@export var rotation_speed = 90

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotation_degrees += rotation_speed * delta
