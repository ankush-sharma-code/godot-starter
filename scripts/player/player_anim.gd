class_name PlayerAnim
extends RefCounted

static func pick(s: MoveState) -> StringName:
	if s.mode == MoveState.Mode.DASH:
		return &"dash"
	if s.mode == MoveState.Mode.WALL_SLIDE:
		return &"wall_slide"
	if s.mode == MoveState.Mode.GROUND:
		if s.velocity.x != 0.0:
			return &"run"
		return &"idle"
	if s.velocity.y < 0.0:
		return &"jump"
	return &"fall"
