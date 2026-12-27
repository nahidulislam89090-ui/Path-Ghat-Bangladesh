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
	press.position = game.joystick.get_global_rect().get_center()
	game._input(press)
	check(game.joystick.is_touching and game.joystick.axis == Vector2.ZERO, "joystick touch start")
	var drag := InputEventScreenDrag.new()
	drag.index = 7
	drag.position = press.position+Vector2(game.joystick.size.x*0.28,0)
	game._input(drag)
	check(game.joystick.axis.x > 0.99, "joystick drag right")
	var release := InputEventScreenTouch.new()
	release.index = 7
	release.pressed = false
	game._input(release)
	check(not game.joystick.is_touching and game.joystick.axis.x > 0.0, "joystick release returns smoothly")
	game.joystick._process(1.0)
	check(game.joystick.axis == Vector2.ZERO, "joystick returns to center")
	game._input(press)
	game.open_menu()
	check(not game.joystick.is_touching and game.joystick.axis == Vector2.ZERO, "pause clears joystick")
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
