extends GutTest


func test_picks_each_animation() -> void:
	var idle := MoveState.fresh(1)
	idle.mode = MoveState.Mode.GROUND
	idle.velocity = Vector2.ZERO
	assert_eq(PlayerAnim.pick(idle), &"idle")

	var run := idle.copy()
	run.velocity.x = 40.0
	assert_eq(PlayerAnim.pick(run), &"run")

	var jump := MoveState.fresh(1)
	jump.mode = MoveState.Mode.AIR
	jump.velocity.y = -80.0
	assert_eq(PlayerAnim.pick(jump), &"jump")

	var fall := jump.copy()
	fall.velocity.y = 40.0
	assert_eq(PlayerAnim.pick(fall), &"fall")

	var dash := MoveState.fresh(1)
	dash.mode = MoveState.Mode.DASH
	dash.velocity = Vector2(200, 10)
	assert_eq(PlayerAnim.pick(dash), &"dash")

	var slide := MoveState.fresh(1)
	slide.mode = MoveState.Mode.WALL_SLIDE
	slide.velocity.y = 30.0
	assert_eq(PlayerAnim.pick(slide), &"wall_slide")
