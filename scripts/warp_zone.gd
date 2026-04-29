class_name WarpZone extends Node2D

var warp_position: Vector2
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	warp_position = get_child(0).position
