extends GutTest

const DT := 1.0 / 60.0

var tuning: MovementTuning


func before_each() -> void:
	tuning = preload("res://tuning/movement_tuning.tres").duplicate()


func test_resource_defaults() -> void:
	assert_almost_eq(tuning.gravity, 900.0, 0.001)
	assert_almost_eq(tuning.fall_gravity_multiplier, 1.8, 0.001)
	assert_almost_eq(tuning.jump_release_gravity_multiplier, 2.5, 0.001)
	assert_almost_eq(tuning.jump_velocity, -230.0, 0.001)
	assert_almost_eq(tuning.max_fall_speed, 240.0, 0.001)
	assert_almost_eq(tuning.run_speed, 100.0, 0.001)
	assert_almost_eq(tuning.run_accel, 1200.0, 0.001)
	assert_almost_eq(tuning.run_decel, 1600.0, 0.001)
	assert_almost_eq(tuning.air_accel_multiplier, 0.75, 0.001)
	assert_almost_eq(tuning.dash_speed, 260.0, 0.001)
	assert_almost_eq(tuning.dash_duration, 0.14, 0.001)
	assert_almost_eq(tuning.dash_end_speed, 150.0, 0.001)
	assert_almost_eq(tuning.coyote_time, 0.10, 0.001)
	assert_almost_eq(tuning.jump_buffer, 0.10, 0.001)
	assert_almost_eq(tuning.wall_slide_max_speed, 40.0, 0.001)
	assert_almost_eq(tuning.wall_jump_h_speed, 130.0, 0.001)
	assert_almost_eq(tuning.wall_jump_lock_time, 0.12, 0.001)


func test_run_accelerates_and_never_exceeds_run_speed() -> void:
	var s := MoveState.fresh(1)
	var i := _pad(Vector2i(1, 0))
	var c := _contacts(true)
	var first := _step(s, i, c)
	assert_almost_eq(first.velocity.x, tuning.run_accel * DT, 0.001)
	assert_eq(s.velocity, Vector2.ZERO)
	var near := MoveState.fresh(1)
	near.velocity.x = tuning.run_speed - 10.0
	var capped := _step(near, i, c)
	assert_almost_eq(capped.velocity.x, tuning.run_speed, 0.001)
	assert_lte(capped.velocity.x, tuning.run_speed)
	for _n in 40:
		s = _step(s, i, c)
		assert_lte(s.velocity.x, tuning.run_speed + 0.001)
	assert_almost_eq(s.velocity.x, tuning.run_speed, 0.001)


func test_release_decelerates_to_zero_within_bound() -> void:
	var s := MoveState.fresh(1)
	s.velocity.x = tuning.run_speed
	var i := _pad()
	var c := _contacts(true)
	var one := _step(s, i, c)
	assert_almost_eq(one.velocity.x, move_toward(tuning.run_speed, 0.0, tuning.run_decel * DT), 0.001)
	var limit := int(ceil(tuning.run_speed / tuning.run_decel * 60.0)) + 1
	var frames := 0
	while absf(s.velocity.x) > 0.001 and frames <= limit:
		s = _step(s, i, c)
		frames += 1
	assert_almost_eq(s.velocity.x, 0.0, 0.001)
	assert_lte(frames, limit)


func test_air_acceleration_is_scaled() -> void:
	var i := _pad(Vector2i(1, 0))
	var ground := _step(MoveState.fresh(1), i, _contacts(true))
	var air := _step(MoveState.fresh(1), i, _contacts(false))
	assert_almost_eq(air.velocity.x, ground.velocity.x * tuning.air_accel_multiplier, 0.001)
	assert_gt(ground.velocity.x, air.velocity.x)


func test_ground_jump_sets_jump_velocity() -> void:
	var s := MoveState.fresh(1)
	var before := s.velocity
	var out := _step(s, _pad(Vector2i.ZERO, true, true), _contacts(true))
	assert_eq(s.velocity, before)
	# Gravity integrates on the same step, after vy is set to jump_velocity.
	assert_almost_eq(out.velocity.y, tuning.jump_velocity + tuning.gravity * DT, 0.001)
	assert_eq(out.mode, MoveState.Mode.GROUND)
	assert_almost_eq(out.coyote_left, 0.0, 0.001)
	assert_almost_eq(out.buffer_left, 0.0, 0.001)


func test_holding_jump_peaks_higher_than_tapping() -> void:
	var held := _apex(true)
	var tapped := _apex(false)
	assert_gt(held, tapped)
	assert_gt(held, 24.0)
	assert_lt(held, 34.0)


func test_fall_multiplier_applies_when_falling() -> void:
	var i := _pad(Vector2i.ZERO, false, true)
	var rising := MoveState.fresh(1)
	rising.velocity.y = -50.0
	var falling := MoveState.fresh(1)
	falling.velocity.y = 50.0
	var up := _step(rising, i, _contacts(false))
	var down := _step(falling, i, _contacts(false))
	var rise_loss := up.velocity.y - rising.velocity.y
	var fall_gain := down.velocity.y - falling.velocity.y
	assert_almost_eq(rise_loss, tuning.gravity * DT, 0.001)
	assert_almost_eq(fall_gain, tuning.gravity * tuning.fall_gravity_multiplier * DT, 0.001)
	assert_gt(fall_gain, rise_loss)


func test_fall_speed_is_capped() -> void:
	var s := MoveState.fresh(1)
	s.velocity.y = 10000.0
	var out := _step(s, _pad(), _contacts(false))
	assert_almost_eq(out.velocity.y, tuning.max_fall_speed, 0.001)
	s.velocity.y = 0.0
	for _n in 120:
		s = _step(s, _pad(), _contacts(false))
		assert_lte(s.velocity.y, tuning.max_fall_speed + 0.001)
	assert_almost_eq(s.velocity.y, tuning.max_fall_speed, 0.001)


func test_coyote_jump() -> void:
	var inside := _coyote_jump(5)
	assert_lt(inside.velocity.y, 0.0)
	var outside := _coyote_jump(7)
	assert_gt(outside.velocity.y, 0.0)


func test_jump_buffer() -> void:
	var landed := _buffered_landing(5)
	assert_lt(landed.velocity.y, 0.0)
	var missed := _buffered_landing(7)
	assert_gt(missed.velocity.y, 0.0)


func test_no_double_jump() -> void:
	var s := _step(MoveState.fresh(1), _pad(Vector2i.ZERO, true, true), _contacts(true))
	s = _step(s, _pad(Vector2i.ZERO, false, true), _contacts(false))
	var jumped := _step(s, _pad(Vector2i.ZERO, true, true), _contacts(false))
	var coast := _step(s, _pad(Vector2i.ZERO, false, true), _contacts(false))
	assert_almost_eq(jumped.velocity.y, coast.velocity.y, 0.001)
	assert_gt(jumped.velocity.y, tuning.jump_velocity + tuning.gravity * DT)


func test_dash_eight_directions(dir = use_parameters([
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, 1),
	Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(-1, 1),
])) -> void:
	var i := _pad(dir)
	i.dash_pressed = true
	var out := _step(MoveState.fresh(1), i, _contacts(false))
	var expected := Vector2(dir).normalized() * tuning.dash_speed
	assert_almost_eq(out.velocity.x, expected.x, 0.001)
	assert_almost_eq(out.velocity.y, expected.y, 0.001)
	assert_eq(out.mode, MoveState.Mode.DASH)
	assert_false(out.can_dash)


func test_dash_with_no_direction_uses_facing() -> void:
	var left := MoveState.fresh(-1)
	var i := _pad()
	i.dash_pressed = true
	var out := _step(left, i, _contacts(false))
	assert_almost_eq(out.velocity.x, -tuning.dash_speed, 0.001)
	assert_almost_eq(out.velocity.y, 0.0, 0.001)
	assert_eq(out.dash_dir, Vector2.LEFT)


func test_dash_ignores_gravity_then_ends_at_end_speed() -> void:
	var s := MoveState.fresh(1)
	var i := _pad(Vector2i(1, 0))
	i.dash_pressed = true
	var full := 0
	while full < 30:
		s = _step(s, i, _contacts(false))
		i.dash_pressed = false
		if s.mode != MoveState.Mode.DASH:
			break
		assert_almost_eq(s.velocity.x, tuning.dash_speed, 0.001)
		assert_almost_eq(s.velocity.y, 0.0, 0.001)
		full += 1
	assert_ne(s.mode, MoveState.Mode.DASH)
	assert_gt(full, 0)
	assert_lte(float(full) * DT, tuning.dash_duration)
	assert_gt(float(full + 1) * DT, tuning.dash_duration)
	var expected_vx := move_toward(tuning.dash_end_speed, 0.0, tuning.run_decel * tuning.air_accel_multiplier * DT)
	assert_almost_eq(s.velocity.x, expected_vx, 0.001)
	assert_almost_eq(s.velocity.y, tuning.gravity * DT, 0.001)


func test_second_dash_in_air_does_nothing() -> void:
	var s := _spend_dash_in_air()
	assert_false(s.can_dash)
	var i := _pad(Vector2i(1, 0))
	i.dash_pressed = true
	var again := _step(s, i, _contacts(false))
	var coast := _step(s, _pad(Vector2i(1, 0)), _contacts(false))
	assert_ne(again.mode, MoveState.Mode.DASH)
	assert_almost_eq(again.velocity.x, coast.velocity.x, 0.001)
	assert_almost_eq(again.velocity.y, coast.velocity.y, 0.001)
	assert_false(again.can_dash)


func test_dash_refills_on_ground_but_not_while_dashing() -> void:
	var s := MoveState.fresh(1)
	var i := _pad(Vector2i(1, 0))
	i.dash_pressed = true
	var saw_dash := false
	for _n in 30:
		s = _step(s, i, _contacts(true))
		i.dash_pressed = false
		if s.mode == MoveState.Mode.DASH:
			saw_dash = true
			assert_false(s.can_dash)
		else:
			break
	assert_true(saw_dash)
	assert_false(s.can_dash)
	s = _step(s, i, _contacts(true))
	assert_true(s.can_dash)
	assert_eq(s.mode, MoveState.Mode.GROUND)
	var aired := _spend_dash_in_air()
	var landed_during := MoveState.fresh(1)
	var dash := _pad()
	dash.dash_pressed = true
	landed_during = _step(landed_during, dash, _contacts(false))
	dash.dash_pressed = false
	landed_during = _step(landed_during, dash, _contacts(true))
	assert_eq(landed_during.mode, MoveState.Mode.DASH)
	assert_false(landed_during.can_dash)
	assert_false(aired.can_dash)


func test_wall_slide_caps_only_when_pushing_into_wall() -> void:
	var s := MoveState.fresh(1)
	s.velocity.y = 200.0
	var wall := _contacts(false, 1)
	var pushing := _step(s, _pad(Vector2i(1, 0)), wall)
	assert_almost_eq(pushing.velocity.y, tuning.wall_slide_max_speed, 0.001)
	assert_eq(pushing.mode, MoveState.Mode.WALL_SLIDE)
	var idle := _step(s, _pad(), wall)
	assert_gt(idle.velocity.y, tuning.wall_slide_max_speed)
	assert_eq(idle.mode, MoveState.Mode.AIR)
	var away := _step(s, _pad(Vector2i(-1, 0)), wall)
	assert_gt(away.velocity.y, tuning.wall_slide_max_speed)
	assert_ne(away.mode, MoveState.Mode.WALL_SLIDE)


func test_wall_jump_velocity_and_facing() -> void:
	var i := _pad(Vector2i.ZERO, true, true)
	var out := _step(MoveState.fresh(1), i, _contacts(false, 1))
	assert_almost_eq(out.velocity.x, -tuning.wall_jump_h_speed, 0.001)
	assert_almost_eq(out.velocity.y, tuning.jump_velocity + tuning.gravity * DT, 0.001)
	assert_eq(out.facing, -1)
	assert_almost_eq(out.wall_lock_left, tuning.wall_jump_lock_time, 0.001)
	var left_wall := _step(MoveState.fresh(1), i, _contacts(false, -1))
	assert_almost_eq(left_wall.velocity.x, tuning.wall_jump_h_speed, 0.001)
	assert_eq(left_wall.facing, 1)


func test_wall_jump_lock_ignores_input() -> void:
	var jumped := _step(MoveState.fresh(1), _pad(Vector2i.ZERO, true, true), _contacts(false, 1))
	var locked_vx := jumped.velocity.x
	var toward := _pad(Vector2i(1, 0), false, true)
	var changed := false
	for _n in 30:
		var before := jumped.wall_lock_left
		jumped = _step(jumped, toward, _contacts(false))
		if before <= 0.0:
			break
		if jumped.wall_lock_left > 0.0:
			assert_almost_eq(jumped.velocity.x, locked_vx, 0.001)
		else:
			assert_gt(jumped.velocity.x, locked_vx)
			changed = true
			break
	assert_true(changed, "lock should expire and then accept input toward the wall")


func test_no_climbing() -> void:
	var s := MoveState.fresh(1)
	var i := _pad(Vector2i(1, -1))
	var c := _contacts(false, 1)
	for _n in 120:
		s = _step(s, i, c)
		assert_gte(s.velocity.y, 0.0)


func test_live_tuning_changes_next_step() -> void:
	var s := MoveState.fresh(1)
	s.velocity.y = 20.0
	var i := _pad()
	var c := _contacts(false)
	var before := _step(s, i, c)
	tuning.gravity = 2500.0
	var after := _step(s, i, c)
	assert_gt(after.velocity.y, before.velocity.y)
	assert_almost_eq(after.velocity.y - s.velocity.y, 2500.0 * tuning.fall_gravity_multiplier * DT, 0.001)


func test_jump_buffered_during_dash_fires_when_dash_ends() -> void:
	var s := MoveState.fresh(1)
	var i := _pad(Vector2i(1, 0))
	i.dash_pressed = true
	while true:
		s = _step(s, i, _contacts(true))
		i.dash_pressed = false
		if s.mode != MoveState.Mode.DASH or s.dash_left <= 2.0 * DT:
			break
	assert_eq(s.mode, MoveState.Mode.DASH)
	i = _pad(Vector2i(1, 0), true, true)
	s = _step(s, i, _contacts(true))
	assert_eq(s.mode, MoveState.Mode.DASH)
	assert_almost_eq(s.velocity.y, 0.0, 0.001)
	assert_gt(s.buffer_left, 0.0)
	i = _pad(Vector2i(1, 0), false, true)
	s = _step(s, i, _contacts(true))
	assert_ne(s.mode, MoveState.Mode.DASH)
	assert_almost_eq(s.velocity.y, tuning.jump_velocity + tuning.gravity * DT, 0.001)


func _step(s: MoveState, i: MoveInput, c: Contacts) -> MoveState:
	return Movement.step(s, i, c, tuning, DT)


func _pad(dir := Vector2i.ZERO, jump_pressed := false, jump_held := false) -> MoveInput:
	var i := MoveInput.new()
	i.dir = dir
	i.jump_pressed = jump_pressed
	i.jump_held = jump_held
	return i


func _contacts(on_floor: bool, wall_dir := 0) -> Contacts:
	var c := Contacts.new()
	c.on_floor = on_floor
	c.wall_dir = wall_dir
	return c


func _apex(hold: bool) -> float:
	var s := _step(MoveState.fresh(1), _pad(Vector2i.ZERO, true, true), _contacts(true))
	var height := -s.velocity.y * DT
	var i := _pad(Vector2i.ZERO, false, hold)
	for _n in 300:
		s = _step(s, i, _contacts(false))
		if s.velocity.y >= 0.0:
			break
		height += -s.velocity.y * DT
	return height


func _coyote_jump(air_frames: int) -> MoveState:
	var s := _step(MoveState.fresh(1), _pad(), _contacts(true))
	for n in air_frames:
		var press := n == air_frames - 1
		s = _step(s, _pad(Vector2i.ZERO, press, press), _contacts(false))
	return s


func _buffered_landing(gap: int) -> MoveState:
	var s := _step(MoveState.fresh(1), _pad(), _contacts(true))
	for _n in 20:
		s = _step(s, _pad(), _contacts(false))
	s = _step(s, _pad(Vector2i.ZERO, true, false), _contacts(false))
	for n in gap:
		var on_floor := n == gap - 1
		s = _step(s, _pad(), _contacts(on_floor))
	return s


func _spend_dash_in_air() -> MoveState:
	var s := MoveState.fresh(1)
	var i := _pad(Vector2i(1, 0))
	i.dash_pressed = true
	for _n in 30:
		s = _step(s, i, _contacts(false))
		i.dash_pressed = false
		if s.mode != MoveState.Mode.DASH:
			return s
	return s
