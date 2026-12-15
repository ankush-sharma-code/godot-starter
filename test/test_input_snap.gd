extends GutTest


func test_eight_directions() -> void:
	assert_eq(InputSnap.eight_way(Vector2.RIGHT), Vector2i(1, 0))
	assert_eq(InputSnap.eight_way(Vector2.LEFT), Vector2i(-1, 0))
	assert_eq(InputSnap.eight_way(Vector2.DOWN), Vector2i(0, 1))
	assert_eq(InputSnap.eight_way(Vector2.UP), Vector2i(0, -1))
	assert_eq(InputSnap.eight_way(Vector2(1, 1)), Vector2i(1, 1))
	assert_eq(InputSnap.eight_way(Vector2(1, -1)), Vector2i(1, -1))
	assert_eq(InputSnap.eight_way(Vector2(-1, 1)), Vector2i(-1, 1))
	assert_eq(InputSnap.eight_way(Vector2(-1, -1)), Vector2i(-1, -1))


func test_deadzone() -> void:
	assert_eq(InputSnap.eight_way(Vector2.ZERO), Vector2i.ZERO)
	assert_eq(InputSnap.eight_way(Vector2(0.39, 0.0)), Vector2i.ZERO)
	assert_eq(InputSnap.eight_way(Vector2(0.2, -0.2)), Vector2i.ZERO)
	assert_eq(InputSnap.eight_way(Vector2(0.4, 0.0)), Vector2i(1, 0))
	assert_eq(InputSnap.eight_way(Vector2(-0.2, -0.2)), Vector2i.ZERO)
	assert_eq(InputSnap.eight_way(Vector2(-1, -1).normalized() * 0.4), Vector2i(-1, -1))
