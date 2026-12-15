class_name MoveState
extends RefCounted

enum Mode { GROUND, AIR, WALL_SLIDE, DASH }

var mode := Mode.AIR
var velocity := Vector2.ZERO
var facing := 1
var coyote_left := 0.0
var buffer_left := 0.0
var can_dash := false
var dash_left := 0.0
var dash_dir := Vector2.ZERO
var wall_lock_left := 0.0


static func fresh(facing: int) -> MoveState:
	var s := MoveState.new()
	s.facing = facing
	s.can_dash = true
	return s


func copy() -> MoveState:
	var n := MoveState.new()
	n.mode = mode
	n.velocity = velocity
	n.facing = facing
	n.coyote_left = coyote_left
	n.buffer_left = buffer_left
	n.can_dash = can_dash
	n.dash_left = dash_left
	n.dash_dir = dash_dir
	n.wall_lock_left = wall_lock_left
	return n
