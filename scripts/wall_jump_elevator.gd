class_name WallJumpElevator extends Node2D

var plat: PackedScene = preload("res://objects/elevator_platform.tscn")
@onready var platform1: WallJumpElevatorPlatform = $p1
@onready var platform2: WallJumpElevatorPlatform = $p2

@export var step_distance: float = 200
@export var max_steps: int = 5

@export var platform_offset: Vector2 = Vector2(200, 200)

var platform1_moving = false
var platform2_moving = false
var resetting = false
var inactive_time: float = 0
var platform_fall_velocity = 0

var platform1_step_number = 0
var platform2_step_number = 0

# sin(phase) is used to calculate the y-position, from 0-PI/2
var platform1_movement_phase = 0 
var platform2_movement_phase = 0

var movement_speed = PI

const MAX_INACTIVE_TIME: float = 4


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Elevator ready.")
	
	platform1.top_level = true
	platform2.top_level = true
	
	platform1.position = Vector2(position.x + platform_offset.x * -1, position.y + platform_offset.y + ((platform1_step_number + sin(platform1_movement_phase)) * step_distance * -1))
	platform2.position = Vector2(position.x + platform_offset.x, position.y + platform_offset.y + ((platform2_step_number + sin(platform2_movement_phase) + 0.5) * step_distance * -1))
	print("Platform 1 Local:", platform1.position)
	print("Platform 1 Global:", platform1.global_position)
	print("Platform 2 Local:", platform2.position)
	print("Platform 2 Global:", platform2.global_position)
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if resetting:
		platform_fall_velocity += delta * 300
		var platform1_bottom_y = (position.y - platform_offset.y)
		var platform2_bottom_y = (position.y + platform_offset.y + (step_distance/2))
		
		if platform1.y > platform1_bottom_y:
			platform1.position.y = platform1_bottom_y
		if platform2.y > platform2_bottom_y:
			platform1.position.y = platform2_bottom_y
			
		#if pla
		
	if platform1_moving:
		platform1_movement_phase += movement_speed * delta
		if platform1_movement_phase >= PI/2:
			platform1_movement_phase = 0
			platform1_step_number += 1
			platform1_moving = false
		
		platform1.position = Vector2(position.x + platform_offset.x * -1, position.y + platform_offset.y + ((platform1_step_number + sin(platform1_movement_phase)) * step_distance * -1))
		
	if platform2_moving:
		platform2_movement_phase += movement_speed * delta
		if platform2_movement_phase >= PI/2:
			platform2_movement_phase = 0
			platform2_step_number += 1
			platform2_moving = false
		
		platform2.position = Vector2(position.x + platform_offset.x, position.y + platform_offset.y + ((platform2_step_number + sin(platform2_movement_phase) + 0.5) * step_distance * -1))
		
	if inactive_time < MAX_INACTIVE_TIME:
		inactive_time += delta
	elif not resetting:
		resetting = true
		platform1_moving = false
		platform2_moving = false

# When the elevator recieves a ping from one platform, move the other one.
func ping(name: String) -> void:
	print("Ping ", name)
	if name == "p1":
		if (not platform2_moving) and platform2_step_number < max_steps and platform2_step_number < platform1_step_number:
			platform2_moving = true
	elif name == "p2":
		if (not platform1_moving) and platform1_step_number < max_steps and platform1_step_number <= platform2_step_number:
			platform1_moving = true
		pass
		
		
func start_moving_platform(number: int):
	if number == 1:	# Start moving the first platform.
		platform1_moving = true
		pass
	elif number == 2:# Start moving the second platform.
		platform2_moving = true
		pass
