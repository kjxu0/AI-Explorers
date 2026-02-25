extends Node2D

@export var follow_speed := 180.0
@export var stop_distance := 18.0
@export var follow_offset := Vector2(-24, 10)

@export var target_path: NodePath
var target: Node2D

func _ready() -> void:
	target = get_node_or_null(target_path) as Node2D
	print("FOX target =", target)

func _process(delta: float) -> void:
	if target == null:
		return

	var desired := target.global_position + follow_offset
	if global_position.distance_to(desired) <= stop_distance:
		return

	global_position = global_position.move_toward(desired, follow_speed * delta)
