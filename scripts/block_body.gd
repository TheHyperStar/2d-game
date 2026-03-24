class_name BlockBody extends Node2D

var bounding_box: Vector2

var velocity: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	bounding_box = $rect.size


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
