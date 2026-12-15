class_name InputSnap
extends RefCounted

static func eight_way(v: Vector2, deadzone: float = 0.4) -> Vector2i:
	if v.length() < deadzone:
		return Vector2i.ZERO
	var sector := roundi(v.angle() / (PI / 4.0))
	var dir := Vector2.RIGHT.rotated(float(sector) * PI / 4.0)
	return Vector2i(roundi(dir.x), roundi(dir.y))
