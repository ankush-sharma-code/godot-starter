extends GutTest

var _main: Node2D
var _player: Player

func before_each() -> void:
	_main = preload("res://scenes/main.tscn").instantiate()
	add_child_autofree(_main)
	_player = _main.get_node("Player")

func after_each() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("jump")

func test_spike_respawns_at_checkpoint() -> void:
	var checkpoint := _main.get_node("Level/Checkpoint") as Area2D
	var spike := _main.get_node("Level/Spike") as Area2D
	_player.velocity = Vector2.ZERO
	_player.global_position = checkpoint.global_position
	await wait_physics_frames(3)
	_player.velocity = Vector2.ZERO
	_player.global_position = spike.global_position
	await _wait_for_respawn(checkpoint.global_position)
	assert_eq(_player.global_position, checkpoint.global_position)
	assert_eq(_player.velocity, Vector2.ZERO)

func test_spike_before_checkpoint_respawns_at_spawn() -> void:
	var spawn := _main.get_node("Level/PlayerSpawn") as Marker2D
	var spike := _main.get_node("Level/Spike") as Area2D
	_player.velocity = Vector2.ZERO
	_player.global_position = spike.global_position
	await _wait_for_respawn(spawn.global_position)
	assert_eq(_player.global_position, spawn.global_position)
	assert_eq(_player.velocity, Vector2.ZERO)

func _wait_for_respawn(expected: Vector2) -> void:
	for _i in 4:
		await wait_physics_frames(1)
		if _player.global_position == expected and _player.velocity == Vector2.ZERO:
			return
