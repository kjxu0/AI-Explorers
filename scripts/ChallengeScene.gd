extends Control

const QUESTIONS_PER_RUN := 10

# K-2 only for now
const QUESTIONS_PATH := "res://data/k2_questions.json"

var all_questions: Array = []
var run_questions: Array = []
var current_i := 0

var treats: float = 0.0
var score_correct := 0
var is_retrying := false

@onready var story_label: Label = $MarginContainer/VBoxContainer/StoryLabel
@onready var question_label: Label = $MarginContainer/VBoxContainer/QuestionLabel
@onready var answers_box: VBoxContainer = $MarginContainer/VBoxContainer/AnswersBox
@onready var feedback_label: Label = $MarginContainer/VBoxContainer/FeedbackLabel
@onready var wrong_row: HBoxContainer = $MarginContainer/VBoxContainer/WrongOptionsRow
@onready var retrain_btn: Button = $MarginContainer/VBoxContainer/WrongOptionsRow/RetrainButton
@onready var skip_btn: Button = $MarginContainer/VBoxContainer/WrongOptionsRow/SkipButton
@onready var continue_btn: Button = $MarginContainer/VBoxContainer/ContinueButton
@onready var title_label: Label = $MarginContainer/VBoxContainer/TitleLabel

func start_challenge() -> void:
	visible = true
	_pick_run_questions()
	_show_question()

func _ready() -> void:
	retrain_btn.pressed.connect(_on_retrain)
	skip_btn.pressed.connect(_on_skip)
	continue_btn.pressed.connect(_on_continue)

	visible = false  # keep hidden until the mage starts it
	_load_questions()

func _load_questions() -> void:
	var f := FileAccess.open(QUESTIONS_PATH, FileAccess.READ)
	if f == null:
		push_error("Could not open: " + QUESTIONS_PATH)
		return

	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_ARRAY:
		push_error("JSON is not an array: " + QUESTIONS_PATH)
		return

	all_questions = parsed

func _pick_run_questions() -> void:
	if all_questions.is_empty():
		return

	var pool = all_questions.duplicate()
	pool.shuffle()

	run_questions.clear()
	for i in range(QUESTIONS_PER_RUN):
		run_questions.append(pool[i % pool.size()])

	current_i = 0
	treats = 0.0
	score_correct = 0

func _show_question() -> void:
	feedback_label.text = ""
	wrong_row.visible = false
	continue_btn.visible = false
	is_retrying = false

	if current_i >= run_questions.size():
		_show_completion()
		return

	var q: Dictionary = run_questions[current_i]
	story_label.text = str(q.get("story", ""))
	question_label.text = str(q.get("prompt", ""))

	for child in answers_box.get_children():
		child.queue_free()

	var answers: Array = q.get("answers", [])
	for idx in range(answers.size()):
		var b := Button.new()
		b.text = str(answers[idx])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): _on_answer(idx))
		answers_box.add_child(b)

func _on_answer(chosen_index: int) -> void:
	for child in answers_box.get_children():
		if child is Button:
			child.disabled = true

	var q: Dictionary = run_questions[current_i]
	var correct_index := int(q.get("correct_index", -1))

	if chosen_index == correct_index:
		if is_retrying:
			treats += 0.5
			feedback_label.text = "Nice retrain! +0.5 treat"
		else:
			treats += 1.0
			score_correct += 1
			feedback_label.text = "Correct! +1 treat"
		continue_btn.visible = true
	else:
		feedback_label.text = "Not quite!"
		wrong_row.visible = true

func _on_retrain() -> void:
	is_retrying = true
	wrong_row.visible = false
	feedback_label.text = "Try again!"
	for child in answers_box.get_children():
		if child is Button:
			child.disabled = false

func _on_skip() -> void:
	wrong_row.visible = false
	feedback_label.text = "Moving on…"
	continue_btn.visible = true

func _on_continue() -> void:
	current_i += 1
	_show_question()

func _show_completion() -> void:
	for child in answers_box.get_children():
		child.queue_free()
	wrong_row.visible = false
	continue_btn.visible = false

	var passing := score_correct >= 7
	var msg := "Challenge Complete!\n"
	msg += "Correct: %d / %d\n" % [score_correct, run_questions.size()]
	msg += "Treats: %s\n" % [str(treats)]
	if passing:
		msg += "Enemy defeated!"
	else:
		msg += "Not enough training yet!"

	story_label.text = ""
	question_label.text = msg
	feedback_label.text = ""
