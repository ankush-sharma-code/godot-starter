class_name ResultsScreen
extends Control

signal restart_pressed

var _rows: VBoxContainer
var _total: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.05, 0.06, 0.09, 0.94)
	add_child(backdrop)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 8.0
	column.offset_top = 8.0
	column.offset_right = -8.0
	column.offset_bottom = -8.0
	add_child(column)
	var heading := Label.new()
	heading.text = "Results"
	heading.add_theme_font_size_override("font_size", 16)
	column.add_child(heading)
	_rows = VBoxContainer.new()
	_rows.name = "Rows"
	column.add_child(_rows)
	_total = Label.new()
	_total.name = "Total"
	_total.add_theme_font_size_override("font_size", 10)
	column.add_child(_total)
	var restart := Button.new()
	restart.name = "Restart"
	restart.text = "Restart"
	restart.custom_minimum_size = Vector2(0, 28)
	restart.pressed.connect(func() -> void: restart_pressed.emit())
	column.add_child(restart)


func show_stats(stats: RunStats) -> void:
	visible = true
	for child in _rows.get_children():
		child.free()
	for index in stats.rooms.size():
		var room := stats.rooms[index]
		var gem := "-"
		if room.has_collectible:
			gem = "yes" if room.collected else "no"
		var row := Label.new()
		row.name = "RoomRow"
		row.add_theme_font_size_override("font_size", 10)
		row.text = "Room %d   deaths %d   %.1fs   gem %s" % [index + 1, room.deaths, room.time_sec, gem]
		_rows.add_child(row)
	_total.text = "Total   deaths %d   %.1fs   gems %d" % [
		stats.total_deaths(), stats.total_time(), stats.collected_count()
	]
