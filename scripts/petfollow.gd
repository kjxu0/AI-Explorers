extends Node2D
# If your Pet root is not Node2D (maybe CharacterBody2D), tell me and I’ll adapt it.

@export var target_path: NodePath
@export var follow_speed := 220.0      # higher = faster catch-up
@export var stop_distance := 14.0      # how close before it stops
@export var follow_offset := Vector2(-24, 10)  # sits slightly behind/side

var target: Node2D

func _ready() -> void:
	if target_path != NodePath():
		target = get_node(target_path) as Node2D

func _process(delta: float) -> void:
	if target == null:
		return

	var desired_pos = target.global_position + follow_offset
	var to_desired = desired_pos - global_position
	var dist = to_desired.length()

	if dist <= stop_distance:
		return

	# Smooth chase
	var step = follow_speed * delta
	global_position += to_desired.normalized() * min(step, dist)

	# Optional: flip pet sprite based on movement direction
	# If your pet has an AnimatedSprite2D child named "AnimatedSprite2D", uncomment:
	# if abs(to_desired.x) > 1:
	#     $AnimatedSprite2D.flip_h = (to_desired.x < 0)
