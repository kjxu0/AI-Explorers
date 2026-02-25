extends CharacterBody2D

const SPEED := 200.0

func _physics_process(_delta: float) -> void:
	# Get 2D input (left, right, up, down)
	var input_vector := Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	# Move in all directions
	velocity = input_vector * SPEED

	move_and_slide()
