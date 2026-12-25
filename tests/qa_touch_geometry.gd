extends SceneTree
var failures: Array = []
func check(ok: bool, name: String):
	if not ok: failures.append(name)
func _initialize():
	call_deferred("run")
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.close_menu()
	await process_frame
	var keys = ["left","right","back","forward"]
	for i in range(keys.size()):
		for j in range(i+1,keys.size()):
			check(not game.touch_buttons[keys[i]].get_global_rect().intersects(game.touch_buttons[keys[j]].get_global_rect()),"button overlap")
	var press := InputEventScreenTouch.new()
	press.index = 1
	press.pressed = true
	press.position = game.touch_buttons["forward"].get_global_rect().get_center()
	game._input(press)
	check(game.pressed("forward"),"forward")
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = Vector2(400,300)
	drag.relative = Vector2(40,0)
	game._input(drag)
	var orbit_before: float = game.orbit
	game._unhandled_input(drag)
	check(game.orbit==orbit_before,"control drag moves camera")
	drag.index = 2
	game._unhandled_input(drag)
	check(game.orbit!=orbit_before,"camera drag")
	press.pressed = false
	game._input(press)
	check(game.control_fingers.is_empty() and game.touch_keys.is_empty(),"release")
	game.queue_free()
	await process_frame
	print("Touch geometry failures: ",failures)
	quit(0 if failures.is_empty() else 1)
