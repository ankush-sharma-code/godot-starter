class_name PlayerFigure
extends Node2D

var state := MoveState.fresh(1)
var _flash := 0.0

var _phase := 0.0
var _squash := Vector2.ONE
var _airborne := false


func sync(s: MoveState, dt: float) -> void:
	var anim := PlayerAnim.pick(s)
	var in_air := anim == &"jump" or anim == &"fall" or anim == &"dash" or anim == &"wall_slide"
	if anim == &"jump" and not _airborne:
		_squash = Vector2(0.8, 1.2)
	elif not in_air and _airborne:
		_squash = Vector2(1.2, 0.8)
	_airborne = in_air
	_squash = _squash.lerp(Vector2.ONE, clampf(dt / 0.1, 0.0, 1.0))
	_phase += dt * maxf(6.0, absf(s.velocity.x) * 0.12)
	_flash = maxf(_flash - dt * 6.0, 0.0)
	state = s
	queue_redraw()


func flash() -> void:
	_flash = 1.0
	queue_redraw()


func _draw() -> void:
	var anim := PlayerAnim.pick(state)
	var hair := Color(0.95, 0.45, 0.4) if not state.can_dash else Color(0.25, 0.85, 0.8)
	if _flash > 0.0:
		hair = hair.lerp(Color.WHITE, _flash)
	var ink := Color(0.12, 0.13, 0.16).lerp(Color.WHITE, _flash)
	var face := signf(float(state.facing))
	if anim == &"dash" and state.dash_dir.x != 0.0:
		face = signf(state.dash_dir.x)
	var lean := 0.0
	if anim == &"dash":
		lean = state.dash_dir.x * 1.6
	elif anim == &"wall_slide":
		lean = float(state.facing) * -0.8

	var head := _pt(lean, -8.1)
	draw_circle(head, 1.7 * _squash.x, hair)
	draw_arc(head, 1.7 * _squash.x, PI, TAU, 8, ink, 0.6, true)

	var shoulder := _pt(lean * 0.6, -6.4)
	var hip := _pt(0.0, -3.4)
	draw_line(shoulder, hip, ink, 1.2, true)

	var arm := sin(_phase) * (1.4 if anim == &"run" else 0.25)
	if anim == &"jump" or anim == &"fall":
		arm = -1.6
	elif anim == &"dash":
		arm = -0.4
	_limb(shoulder, _pt(1.5 * face, -5.2 + arm), _pt(2.4 * face, -3.6 + arm), ink)
	_limb(shoulder, _pt(-1.5 * face, -5.2 - arm), _pt(-2.4 * face, -3.8 - arm), ink)

	var swing := sin(_phase) * (2.0 if anim == &"run" else 0.35)
	if anim == &"jump":
		swing = 1.5
	elif anim == &"fall":
		swing = 0.6
	elif anim == &"wall_slide":
		swing = 1.1
	var foot_y := -0.4 if anim != &"jump" else -1.8
	_limb(hip, _pt(swing, -1.8), _pt(swing * 0.3, foot_y), ink)
	_limb(hip, _pt(-swing, -1.8), _pt(-swing * 0.3, foot_y), ink)


func _pt(x: float, y: float) -> Vector2:
	return Vector2(x * _squash.x, y * _squash.y)


func _limb(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	draw_line(a, b, color, 1.0, true)
	draw_line(b, c, color, 1.0, true)
