extends GutTest


func test_main_loads_into_title() -> void:
	var main := preload("res://scenes/main.tscn").instantiate() as Game
	add_child_autofree(main)
	assert_eq(main.screen, Game.Screen.TITLE)
	assert_null(main.get_node_or_null("Room"))
	assert_true(main.get_node("HUD/Title").visible)
