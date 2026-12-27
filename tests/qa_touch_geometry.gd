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
	var joystick_rect: Rect2 = game.joystick.get_global_rect()
	check(joystick_rect.size.x == joystick_rect.size.y,"joystick square")
	var viewport_size: Vector2 = game.get_viewport().get_visible_rect().size
	check(joystick_rect.position.x >= 0 and joystick_rect.end.x <= viewport_size.x,"joystick horizontal bounds")
	check(joystick_rect.position.y >= 0 and joystick_rect.end.y <= viewport_size.y,"joystick vertical bounds")
	check(not joystick_rect.intersects(game.mini_map.get_global_rect()),"joystick avoids minimap")
	var press := InputEventScreenTouch.new()
	press.index = 1
	press.pressed = true
	press.position = joystick_rect.get_center()
	game._input(press)
	check(game.joystick.is_touching,"joystick touch start")
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = press.position+Vector2(game.joystick.size.x*0.28/sqrt(2.0),-game.joystick.size.y*0.28/sqrt(2.0))
	drag.relative = Vector2(40,0)
	game._input(drag)
	check(game.joystick.axis.x > 0.6 and game.joystick.axis.y < -0.6 and game.joystick.axis.length() <= 1.01,"joystick diagonal")
	var orbit_before: float = game.orbit
	game._unhandled_input(drag)
	check(game.orbit==orbit_before,"joystick drag does not move camera")
	drag.index = 2
	var reference_before: float = game.joystick_reference_yaw
	game._unhandled_input(drag)
	check(game.orbit!=orbit_before,"camera drag")
	check(game.joystick_reference_yaw!=reference_before,"walking joystick follows camera yaw")
	game.driving = true
	game.heading = 0.0
	game.orbit = 0.0
	game.joystick.axis = Vector2(0.5,-1.0).normalized()
	game.joystick_reference_yaw = 0.0
	game._physics_process(0.1)
	check(game.velocity > 0.0 and game.heading < 0.0,"driving analog throttle and steering")
	game.driving = false
	game.heading = 0.0
	game.orbit = 0.0
	game.velocity = 0.0
	game.joystick.axis = Vector2.RIGHT
	game.joystick.is_touching = true
	game.joystick_reference_yaw = 0.0
	var walk_start: Vector3 = game.pos
	game._physics_process(0.1)
	check(game.pos.x > walk_start.x and game.heading < 0.0,"walking camera-relative right movement")
	press.pressed = false
	game._input(press)
	check(game.control_fingers.is_empty() and game.joystick_touch_id == -1,"release")
	game.queue_free()
	await process_frame
	print("Touch geometry failures: ",failures)
	quit(0 if failures.is_empty() else 1)
