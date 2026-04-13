class_name WallJumpElevatorNew extends Node2D

@onready var platform1: WallJumpElevatorPlatform = $p1
@onready var platform2: WallJumpElevatorPlatform = $p2

@export var step_distance: float = 200
@export var max_steps: int = 5
@export var platform_offset: float = 500

var platform1_moving = false
var platform2_moving = false
var resetting = false
var inactive_time: float = 0
var platform_fall_velocity = 0

var platform1_step_number = 0
var platform2_step_number = 0
var platform1_phase = 0
var platform2_phase = 0

const movement_speed = PI
const MAX_INACTIVE_TIME: float = 4

func calculate_platform1_y(step: int = platform1_step_number, phase: float = platform1_phase) -> float:
	return position.y + ((step - sin(1-phase) + 0.5) * step_distance)

func calculate_platform2_y(step: int = platform2_step_number, phase: float = platform2_phase) -> float:
	return position.y + ((step - sin(1-phase)) * step_distance)
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	platform1.top_level = true
	platform2.top_level = true
	
	platform1.position.y = calculate_platform1_y()
	platform2.position.y = calculate_platform2_y()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	# If not resetting: 
	# - If platforms are moving, increase their phase.
	# - If platform's phase reaches 1, set MOVING to FALSE.
	
	# Else:
	# - Accelerate platforms downward until they reach the bottom.
	# - When BOTH are at the bottom, set RESETTING to FALSE, STARTED to FALSE, both STEPS and PHASES to ZERO.
	pass
