extends SceneTree
var failures: Array = []
func check(ok: bool, title: String):
	if not ok:
		failures.append(title)
func _initialize():
	call_deferred("run")
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.close_menu()
	game.toggle_performance()
	check(game.performance_visible and game.performance_label.visible, "performance toggle")
	game._process(0.04)
	check(game.session_frames > 0 and game.session_slow_frames > 0, "slow frame")
	var press := InputEventScreenTouch.new()
	press.index = 7
	press.pressed = true
	press.position = game.touch_buttons["forward"].get_global_rect().get_center()
	game._input(press)
	check(game.pressed("forward"), "touch press")
	var release := InputEventScreenTouch.new()
	release.index = 7
	release.pressed = false
	game._input(release)
	check(not game.touch_keys.has(7), "touch release")
	game._input(press)
	game.open_menu()
	check(game.touch_keys.is_empty(), "pause clears touch")
	game.open_diagnostics()
	check(game.paused_game, "diagnostics menu")
	game.close_menu()
	game.open_map()
	check(game.overlay.visible, "map")
	game.close_menu()
	game.queue_free()
	await process_frame
	print("Additional failures: ", failures)
	quit(0 if failures.is_empty() else 1)
