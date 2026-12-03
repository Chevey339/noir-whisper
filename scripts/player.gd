extends CharacterBody2D

const SPEED := 80.0


func _ready() -> void:
	add_to_group("player")


func _physics_process(_delta: float) -> void:
	var dialogue := get_tree().get_first_node_in_group("dialogue_box")
	if dialogue != null and dialogue.get("is_open"):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
