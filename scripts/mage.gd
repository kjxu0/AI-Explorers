extends Area2D

@export var dialog_ui_path: NodePath
@export var npc_name := "Mage Mira"

var dialog_ui: Control
var player_in_range := false

var lines := [
	"Welcome to Logic Valley!",
	"Answer my questions to train your AI buddy.",
	"Ready to begin?"
]
var line_index := 0
var dialog_open := false

func _ready() -> void:
	dialog_ui = get_node(dialog_ui_path) as Control
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if not player_in_range:
		return

	if Input.is_action_just_pressed("interact"):
		if not dialog_open:
			_open_dialog()
		else:
			_next_line()

func _on_body_entered(body: Node) -> void:
	# If your player node is named Girl, this is enough for prototype
	if body.name == "Girl":
		player_in_range = true
		_show_hint(true)

func _on_body_exited(body: Node) -> void:
	if body.name == "Girl":
		player_in_range = false
		_close_dialog()
		_show_hint(false)

func _open_dialog() -> void:
	dialog_open = true
	line_index = 0
	_set_dialog_visible(true)
	_set_text(lines[line_index])

func _next_line() -> void:
	line_index += 1

	if line_index >= lines.size():
		_close_dialog()

		# Start the challenge UI overlay
		get_node("../CanvasLayer/Challenge UI").start_challenge()

		return

	_set_text(lines[line_index])


func _close_dialog() -> void:
	dialog_open = false
	_set_dialog_visible(false)

func _set_text(text: String) -> void:
	dialog_ui.get_node("Panel/VBoxContainer/NameLabel").text = npc_name
	dialog_ui.get_node("Panel/VBoxContainer/BodyLabel").text = text

func _set_dialog_visible(v: bool) -> void:
	dialog_ui.visible = v

func _show_hint(v: bool) -> void:
	# Hint label exists even when dialog is hidden; optional
	var hint = dialog_ui.get_node("Panel/VBoxContainer/HintLabel") as Label
	hint.text = "Press E to talk"
	hint.visible = v and not dialog_open
