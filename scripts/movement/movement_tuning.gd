class_name MovementTuning
extends Resource

@export_range(200, 3000, 1) var gravity := 900.0
@export_range(1, 4, 0.05) var fall_gravity_multiplier := 1.8
@export_range(1, 5, 0.05) var jump_release_gravity_multiplier := 2.5
@export_range(-500, -80, 1) var jump_velocity := -230.0
@export_range(60, 600, 1) var max_fall_speed := 240.0
@export_range(30, 300, 1) var run_speed := 100.0
@export_range(100, 5000, 1) var run_accel := 1200.0
@export_range(100, 5000, 1) var run_decel := 1600.0
@export_range(0.1, 1.5, 0.05) var air_accel_multiplier := 0.75
@export_range(80, 600, 1) var dash_speed := 260.0
@export_range(0.04, 0.4, 0.01) var dash_duration := 0.14
@export_range(0, 400, 1) var dash_end_speed := 150.0
@export_range(0, 0.3, 0.01) var coyote_time := 0.10
@export_range(0, 0.3, 0.01) var jump_buffer := 0.10
@export_range(0, 200, 1) var wall_slide_max_speed := 40.0
@export_range(40, 400, 1) var wall_jump_h_speed := 130.0
@export_range(0, 0.4, 0.01) var wall_jump_lock_time := 0.12
