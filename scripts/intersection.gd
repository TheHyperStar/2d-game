class_name Intersection

var point: Vector2
var does_intersect: bool
var offset: Vector2

var object: SS2D_Shape
var index: int
func _init(pt: Vector2, intersects: bool, obj: SS2D_Shape = null, ind: int = -1):
	point = pt
	does_intersect = intersects
	object = obj
	index = ind
	

func set_point(p: Vector2):
	point = p
	
func set_intersection(i: bool):
	does_intersect = i
