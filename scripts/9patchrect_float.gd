extends NinePatchRect

@export var float_amplitude := 3.0   # pixels
@export var float_speed := 6.0        # higher = faster

var time := 0.0
var start_pos: Vector2

func _ready():
	start_pos = position

func _process(delta):
	time += delta
	position.y = start_pos.y + sin(time * float_speed) * float_amplitude
