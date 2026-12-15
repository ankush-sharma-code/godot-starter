class_name Movement
extends RefCounted

## Pure step. Order is fixed: timers, refill, dash, horizontal, jump, gravity, wall slide, cap, mode.
static func step(s: MoveState, i: MoveInput, c: Contacts, t: MovementTuning, dt: float) -> MoveState:
	var n := s.copy()

	if c.on_floor:
		n.coyote_left = t.coyote_time
	else:
		n.coyote_left = maxf(n.coyote_left - dt, 0.0)
	if i.jump_pressed:
		n.buffer_left = t.jump_buffer
	else:
		n.buffer_left = maxf(n.buffer_left - dt, 0.0)
	n.wall_lock_left = maxf(n.wall_lock_left - dt, 0.0)

	if c.on_floor and n.mode != MoveState.Mode.DASH:
		n.can_dash = true

	if i.dash_pressed and n.can_dash:
		var d := Vector2(i.dir)
		if d == Vector2.ZERO:
			d = Vector2(n.facing, 0.0)
		else:
			d = d.normalized()
		n.dash_dir = d
		n.velocity = d * t.dash_speed
		n.dash_left = t.dash_duration
		n.can_dash = false
		n.mode = MoveState.Mode.DASH

	if n.mode == MoveState.Mode.DASH:
		n.dash_left -= dt
		if n.dash_left <= 0.0:
			n.velocity = n.dash_dir * t.dash_end_speed
		else:
			n.velocity = n.dash_dir * t.dash_speed
			return n

	var target := float(i.dir.x) * t.run_speed
	if n.wall_lock_left > 0.0:
		target = n.velocity.x
	var rate := _horizontal_rate(n.velocity.x, target, t)
	if not c.on_floor:
		rate *= t.air_accel_multiplier
	n.velocity.x = move_toward(n.velocity.x, target, rate * dt)

	if n.buffer_left > 0.0 and n.coyote_left > 0.0:
		n.velocity.y = t.jump_velocity
		n.buffer_left = 0.0
		n.coyote_left = 0.0
	elif n.buffer_left > 0.0 and c.wall_dir != 0 and not c.on_floor:
		n.velocity.y = t.jump_velocity
		n.velocity.x = -float(c.wall_dir) * t.wall_jump_h_speed
		n.facing = -c.wall_dir
		n.wall_lock_left = t.wall_jump_lock_time
		n.buffer_left = 0.0

	var g := t.gravity
	if n.velocity.y > 0.0:
		g *= t.fall_gravity_multiplier
	elif n.velocity.y < 0.0 and not i.jump_held:
		g *= t.jump_release_gravity_multiplier
	n.velocity.y += g * dt

	var sliding := false
	if not c.on_floor and c.wall_dir != 0 and i.dir.x == c.wall_dir and n.velocity.y > 0.0:
		n.velocity.y = minf(n.velocity.y, t.wall_slide_max_speed)
		sliding = true

	n.velocity.y = minf(n.velocity.y, t.max_fall_speed)

	if c.on_floor:
		n.mode = MoveState.Mode.GROUND
	elif sliding:
		n.mode = MoveState.Mode.WALL_SLIDE
	else:
		n.mode = MoveState.Mode.AIR
	if i.dir.x != 0 and n.wall_lock_left <= 0.0:
		n.facing = i.dir.x
	return n


static func _horizontal_rate(vx: float, target: float, t: MovementTuning) -> float:
	var speeding := absf(target) > absf(vx) and (vx == 0.0 or signf(vx) == signf(target))
	return t.run_accel if speeding else t.run_decel
