extends SceneTree
var failures: Array = []
func check(ok: bool, msg: String):
	if not ok: failures.append(msg)
func _initialize():
	call_deferred("run")
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.close_menu()
	var mini = game.mini_map
	check(is_instance_valid(mini),"exists")
	check(mini.project_point(Vector2(game.pos.x,game.pos.z)).is_equal_approx(Vector2(mini.size.x/2,(mini.size.y+1)/2)),"center")
	check(mini.clip_line(Vector2(-10,50),Vector2(200,50),mini.map_bounds()).size()==2,"clip crossing")
	check(mini.clip_line(Vector2(-10,-10),Vector2(-5,-5),mini.map_bounds()).is_empty(),"clip outside")
	game.pos = game.places[4].pos
	game.heading = PI/2
	game.update_mini_map()
	check(mini.location_name==game.places[4].name,"location")
	check(is_equal_approx(mini.yaw,PI/2),"heading")
	game.start_trip(0)
	game.update_mini_map()
	check(mini.route.size()>1 and mini.destination_distance>=0,"route")
	mini.map_requested.emit()
	check(game.map_open and game.paused_game,"open map")
	game.close_menu()
	game.queue_free()
	await process_frame
	print("Minimap failures: ",failures)
	quit(0 if failures.is_empty() else 1)
