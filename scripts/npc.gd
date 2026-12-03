extends Area2D

@export var npc_name: String = "Innkeeper Mabel"
@export_multiline var personality: String = "Warm, talkative innkeeper who notices everything but pretends not to."
@export_multiline var secret: String = "She hid a bloodied handkerchief behind the bar on the night of the crime."

@onready var prompt: Label = $Prompt


var _player_in_range := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if prompt:
		prompt.visible = false


func get_profile() -> Dictionary:
	return {
		"name": npc_name,
		"personality": personality,
		"secret": secret,
	}


func _unhandled_input(event: InputEvent) -> void:
	if not _player_in_range:
		return
	if not event.is_action_pressed("interact"):
		return
	var dialogue := get_tree().get_first_node_in_group("dialogue_box")
	if dialogue == null:
		return
	if dialogue.get("is_open"):
		return
	dialogue.open_dialogue(get_profile())
	get_viewport().set_input_as_handled()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		if prompt:
			prompt.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		if prompt:
			prompt.visible = false
