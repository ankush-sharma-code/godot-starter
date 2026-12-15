class_name Player
extends CharacterBody2D

signal died

@export var tuning: MovementTuning

var state := MoveState.fresh(1)
var wall_dir := 0

var _jump_was := false
var _dash_was := false
var _dead := false
var _shake_left := 0.0


func _ready() -> void:
	$Hurtbox.body_entered.connect(_on_hurtbox_body_entered)


func _physics_process(delta: float) -> void:
	if tuning == null:
		return
	var feet_before := global_position
	var raw := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var jump_down := Input.is_action_pressed("jump")
	var dash_down := Input.is_action_pressed("dash")
	var i := MoveInput.new()
	i.dir = InputSnap.eight_way(raw)
	i.jump_pressed = jump_down and not _jump_was
	i.jump_held = jump_down
	i.dash_pressed = dash_down and not _dash_was
	_jump_was = jump_down
	_dash_was = dash_down

	var c := Contacts.new()
	c.on_floor = is_on_floor()
	c.wall_dir = _sense_wall()
	wall_dir = c.wall_dir

	state = Movement.step(state, i, c, tuning, delta)
	velocity = state.velocity
	move_and_slide()
	state.velocity = velocity
	for node in get_tree().get_nodes_in_group("moving_platform"):
		var platform := node as MovingPlatform
		if platform != null and platform.covers_feet(feet_before):
			global_position += platform.frame_shift
	$Figure.sync(state, delta)
	_decay_shake(delta)


func respawn_at(p: Vector2) -> void:
	global_position = p
	velocity = Vector2.ZERO
	state = MoveState.fresh(state.facing)
	_dead = false
	_jump_was = Input.is_action_pressed("jump")
	_dash_was = Input.is_action_pressed("dash")
	_shake_left = 0.0
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		cam.offset = Vector2.ZERO


func _sense_wall() -> int:
	var left := test_move(global_transform, Vector2(-2, 0))
	var right := test_move(global_transform, Vector2(2, 0))
	if left and not right:
		return -1
	if right and not left:
		return 1
	return 0


func _on_hurtbox_body_entered(_body: Node) -> void:
	if _dead:
		return
	_dead = true
	$Figure.flash()
	_shake_left = 0.18
	died.emit()


func _decay_shake(delta: float) -> void:
	if _shake_left <= 0.0:
		return
	_shake_left = maxf(_shake_left - delta, 0.0)
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	if _shake_left <= 0.0:
		cam.offset = Vector2.ZERO
	else:
		cam.offset = Vector2(randf_range(-2.0, 2.0), randf_range(-1.5, 1.5))
