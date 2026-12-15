extends GutTest


func test_moving_platform_ping_pongs_and_resets() -> void:
	var platform := MovingPlatform.new()
	platform.travel = Vector2(40, 0)
	platform.period = 0.5
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(32, 8)
	shape.shape = rect
	platform.add_child(shape)
	platform.position = Vector2(20, 40)
	add_child_autofree(platform)
	await wait_physics_frames(1)
	platform.reset()
	var start := platform.position
	await wait_physics_frames(30)
	assert_almost_eq(platform.position.x, start.x + 40.0, 3.0)
	await wait_physics_frames(30)
	assert_almost_eq(platform.position.x, start.x, 3.0)
	platform.reset()
	assert_almost_eq(platform.position.x, start.x, 2.0)
	assert_almost_eq(platform.position.y, start.y, 2.0)


func test_crumble_platform_returns_after_it_drops() -> void:
	var platform := CrumblePlatform.new()
	platform.position = Vector2(80, 100)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 8)
	shape.shape = rect
	platform.add_child(shape)
	var top := Area2D.new()
	top.name = "Top"
	var top_shape := CollisionShape2D.new()
	var top_rect := RectangleShape2D.new()
	top_rect.size = Vector2(36, 6)
	top_shape.shape = top_rect
	top_shape.position = Vector2(0, -4)
	top.add_child(top_shape)
	platform.add_child(top)
	add_child_autofree(platform)
	var player := preload("res://scenes/player.tscn").instantiate() as Player
	player.tuning = preload("res://tuning/movement_tuning.tres").duplicate()
	player.position = Vector2(80, 94)
	add_child_autofree(player)
	await wait_physics_frames(30)
	assert_true(shape.disabled, "collision drops after the shake")
	await wait_physics_frames(130)
	assert_false(shape.disabled, "collision comes back")
	assert_almost_eq(platform.position.x, 80.0, 0.5)
	assert_almost_eq(platform.position.y, 100.0, 0.5)
