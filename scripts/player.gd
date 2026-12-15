class_name Player
extends CharacterBody2D

const SPEED := 300.0
const JUMP_VELOCITY := -600.0

var respawn_position: Vector2
var input_enabled := true

func _ready() -> void:
	respawn_position = global_position

func _physics_process(delta: float) -> void:
	var gravity := float(ProjectSettings.get_setting("physics/2d/default_gravity"))
	velocity.y += gravity * delta
	if input_enabled:
		velocity.x = Input.get_axis("move_left", "move_right") * SPEED
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
	move_and_slide()

func set_checkpoint(pos: Vector2) -> void:
	respawn_position = pos

func respawn() -> void:
	global_position = respawn_position
	velocity = Vector2.ZERO
