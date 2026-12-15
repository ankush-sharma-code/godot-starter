extends GutTest

var _player: Player


func before_each() -> void:
	_player = preload("res://scenes/player.tscn").instantiate()


func after_each() -> void:
	for action in ["jump", "dash", "move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)


func test_jump_leaves_ground() -> void:
	add_child_autofree(_static_rect(Vector2(80, 100), Vector2(200, 16), 1))
	add_child_autofree(_player)
	_player.global_position = Vector2(80, 92)
	await _until_floor()
	var start_y := _player.global_position.y
	Input.action_press("jump")
	await wait_physics_frames(6)
	assert_false(_player.is_on_floor())
	assert_lt(_player.global_position.y, start_y)


func test_wall_dir_detected_without_moving() -> void:
	add_child_autofree(_static_rect(Vector2(80, 120), Vector2(240, 16), 1))
	add_child_autofree(_static_rect(Vector2(120, 96), Vector2(8, 48), 1))
	add_child_autofree(_player)
	_player.global_position = Vector2(112, 112)
	await _until_floor()
	var x := _player.global_position.x
	await wait_physics_frames(8)
	assert_eq(_player.wall_dir, 1)
	assert_almost_eq(_player.global_position.x, x, 0.5)
	assert_true(_player.is_on_floor())


func test_spike_tile_emits_died() -> void:
	add_child_autofree(_static_rect(Vector2(40, 48), Vector2(160, 16), 1))
	var map := _spike_map()
	map.position = Vector2(0, 32)
	add_child_autofree(map)
	add_child_autofree(_player)
	_player.global_position = Vector2(48, 40)
	await _until_floor()
	watch_signals(_player)
	_player.global_position = Vector2(4, 40)
	await wait_physics_frames(3)
	assert_signal_emitted(_player, "died")


func _until_floor() -> void:
	for _i in 40:
		await wait_physics_frames(1)
		if _player.is_on_floor():
			return
	assert_true(_player.is_on_floor(), "player should land on the floor")


func _static_rect(center: Vector2, size: Vector2, layer: int) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = layer
	body.collision_mask = 0
	body.position = center
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	return body


func _spike_map() -> TileMapLayer:
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.9, 0.25, 0.3))
	var texture := ImageTexture.create_from_image(image)
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(8, 8)
	tiles.add_physics_layer()
	tiles.set_physics_layer_collision_layer(0, 1)
	tiles.set_physics_layer_collision_mask(0, 0)
	tiles.add_physics_layer()
	tiles.set_physics_layer_collision_layer(1, 4)
	tiles.set_physics_layer_collision_mask(1, 0)
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(8, 8)
	var source_id := tiles.add_source(source)
	source.create_tile(Vector2i.ZERO)
	var data := source.get_tile_data(Vector2i.ZERO, 0)
	data.add_collision_polygon(1)
	data.set_collision_polygon_points(1, 0, PackedVector2Array([
		Vector2(-4, -4), Vector2(4, -4), Vector2(4, 4), Vector2(-4, 4),
	]))
	var map := TileMapLayer.new()
	map.tile_set = tiles
	map.set_cell(Vector2i.ZERO, source_id, Vector2i.ZERO)
	return map
