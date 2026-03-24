class_name PointPositionTest extends Node

var shape: SS2D_Shape
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	shape = get_parent()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	print(shape.get_point_at_index(0).position.y)
	shape.position.y -= 50 * delta
