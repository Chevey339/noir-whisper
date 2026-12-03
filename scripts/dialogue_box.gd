extends CanvasLayer

@onready var name_label: Label = $Panel/NameLabel
@onready var text_label: Label = $Panel/TextLabel
@onready var line_edit: LineEdit = $Panel/Question
@onready var llm_client: Node = $LLMClient

var is_open := false
var _profile: Dictionary = {}
var _busy := false


func _ready() -> void:
	add_to_group("dialogue_box")
	hide()
	line_edit.text_submitted.connect(_on_question_submitted)


func open_dialogue(npc_profile: Dictionary) -> void:
	_profile = npc_profile
	is_open = true
	_busy = false
	show()
	name_label.text = str(_profile.get("name", "???"))
	text_label.text = "What would you like to ask?"
	line_edit.text = ""
	line_edit.editable = true
	line_edit.grab_focus()


func close_dialogue() -> void:
	is_open = false
	_busy = false
	hide()
	line_edit.editable = false
	line_edit.release_focus()


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("ui_cancel"):
		close_dialogue()
		get_viewport().set_input_as_handled()


func _on_question_submitted(question: String) -> void:
	if not is_open or _busy:
		return
	var trimmed := question.strip_edges()
	if trimmed.is_empty():
		return
	_busy = true
	line_edit.editable = false
	text_label.text = "..."
	var reply: String = await llm_client.ask(_profile, trimmed)
	if not is_open:
		return
	text_label.text = reply
	line_edit.text = ""
	line_edit.editable = true
	_busy = false
	line_edit.grab_focus()
