extends SceneTree
var failures: Array = []
func check(condition: bool, message: String):
	if not condition:
		failures.append(message)
func _initialize():
	call_deferred("run")
func run():
	var corridor = load("res://corridor.tscn").instantiate()
	root.add_child(corridor)
	await process_frame
	check(corridor.points.size() > 50, "geographic vertices")
	check(corridor.length > 1000, "route length")
	check(corridor.cumulative.size() == corridor.points.size(), "distance index")
	for i in range(1,corridor.cumulative.size()):
		check(corridor.cumulative[i] > corridor.cumulative[i-1], "monotonic distance")
	var first: Array = corridor.sample(0)
	var last: Array = corridor.sample(corridor.length)
	check(first[0].distance_to(corridor.points[0]) < 0.01, "start")
	check(last[0].distance_to(corridor.points[-1]) < 0.01, "end")
	var middle: Array = corridor.sample(corridor.length/2)
	check(middle[0] is Vector3, "midpoint")
	var event := InputEventScreenTouch.new()
	event.index = 1
	event.pressed = true
	event.position = corridor.joystick.get_global_rect().get_center()
	corridor._input(event)
	check(corridor.joystick.is_touching, "joystick touch start")
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = event.position-Vector2(0,corridor.joystick.size.y*0.28)
	corridor._input(drag)
	check(corridor.joystick.axis.y < -0.99, "joystick forward")
	event.pressed = false
	corridor._input(event)
	check(corridor.joystick_touch_id == -1 and not corridor.joystick.is_touching, "joystick release")
	corridor.distance = corridor.length
	corridor._physics_process(0.016)
	check(corridor.finished, "finish")
	corridor.queue_free()
	await process_frame
	print("Corridor failures: ", failures)
	quit(0 if failures.is_empty() else 1)
