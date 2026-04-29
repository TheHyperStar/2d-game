class_name Zone extends Node2D

var collider: CollisionShape2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Globals.zones.append(self)
	for child in get_children():
		if child is CollisionShape2D:
			collider = child

# Checks if a position is inside the collider.
func position_inside_collider(position: Vector2) -> bool:
	if collider.shape is RectangleShape2D:
		return GameMath.position_inside_rect(position, collider.position, collider.shape.size.x, collider.shape.size.y)
	return false 
	#if collider.shape is CircleShape2D:
	
	#	pass
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for character in Globals.characters:
		if position_inside_collider(character.position):
			pass
	pass
