class_name Hud
extends Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(4, 2)
	add_theme_font_size_override("font_size", 8)
	add_theme_color_override("font_color", Color(1, 1, 1, 1))
	add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	add_theme_constant_override("outline_size", 3)


func set_run(room_number: int, room_count: int, deaths: int, time_sec: float) -> void:
	text = "Room %d/%d   deaths %d   %.1fs" % [room_number, room_count, deaths, time_sec]
