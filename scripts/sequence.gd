class_name Sequence extends Node2D

# This is a Sequence object.
# Two of its children will be active at once.  When you jump on the second active child,
# the previous one deactivates, and the next one activates.

var sequence_index: int = 0  # The index of the first platform.

var sequence_length: int = 0

var leader: SequenceTerrain

@export var reset_time: float = 8
@export var warning_time: float = 6

var timer = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sequence_length = get_child_count()
	reset_sequence()

# Advance the sequence.
func advance_sequence() -> void:
	get_child(sequence_index).deactivate()
	get_child(sequence_index+2).activate()
	leader = get_child(sequence_index+2)
	sequence_index += 1
	
# Deactivate all platforms.  Activate the first two, and set the leader to the first.
func reset_sequence() -> void:
	get_child(sequence_index).deactivate()
	get_child(sequence_index+1).deactivate()
	get_child(0).activate()
	get_child(1).activate()
	leader = get_child(1)
	sequence_index = 0
	
	
func at_beginning() -> bool:
	return sequence_index == 0
	
func at_end() -> bool:
	return sequence_index >= sequence_length - 2

func reset_timer() -> void:
	timer = 0
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not at_beginning():
		timer += delta
		if timer >= reset_time:
			reset_sequence()
			reset_timer()
