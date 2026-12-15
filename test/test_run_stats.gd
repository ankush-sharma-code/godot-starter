extends GutTest


func test_deaths_stay_on_their_room() -> void:
	var stats := RunStats.new(2)
	stats.start_room(0, false)
	stats.record_death()
	stats.start_room(1, true)
	stats.record_death()
	stats.record_death()
	assert_eq(stats.rooms[0].deaths, 1)
	assert_eq(stats.rooms[1].deaths, 2)
	assert_eq(stats.total_deaths(), 3)


func test_only_the_active_room_timer_ticks() -> void:
	var stats := RunStats.new(2)
	stats.start_room(0, false)
	stats.tick(0.5)
	stats.start_room(1, false)
	stats.tick(0.25)
	assert_almost_eq(stats.rooms[0].time_sec, 0.5, 0.001)
	assert_almost_eq(stats.rooms[1].time_sec, 0.25, 0.001)
	assert_almost_eq(stats.total_time(), 0.75, 0.001)


func test_collectible_counts_only_when_the_room_is_cleared_with_it() -> void:
	var missed := RunStats.new(2)
	missed.start_room(0, true)
	missed.record_death()
	missed.complete_room(false)
	assert_false(missed.rooms[0].collected)
	missed.start_room(1, true)
	missed.complete_room(true)
	assert_true(missed.rooms[1].collected)
	assert_eq(missed.collected_count(), 1)

	var plain := RunStats.new(1)
	plain.start_room(0, false)
	plain.complete_room(true)
	assert_false(plain.rooms[0].collected)
	assert_eq(plain.collected_count(), 0)
