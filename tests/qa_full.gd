extends SceneTree
var failures: Array = []
var checks := 0
func check(condition: bool, message: String):
	checks += 1
	if not condition:
		failures.append(message)
func _initialize():
	call_deferred("run")
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	if not game.has_method("start_trip"):
		print("FAIL: script did not load")
		quit(1)
		return
	game.close_menu()
	check(game.places.size()==20,"journal locations")
	check(game.nav.get_point_count()>20,"road graph")
	for index in range(game.trip_routes.size()):
		game.start_trip(index)
		check(game.guide_path.size()>=2,"route path "+str(index))
		for place_id in game.trip_routes[index][1]:
			game.pos = game.places[place_id].pos
			game.velocity = 0
			match game.trip_kind():
				"photo":
					game.lighting = (int(game.trip_routes[index][3])+1)%3
					check(not game.photo_matches_trip(),"wrong light")
					game.lighting = int(game.trip_routes[index][3])
					check(game.photo_matches_trip(),"photo target")
					game.advance_trip()
				"delivery":
					game.deliver_item()
				_:
					await physics_frame
					await physics_frame
		check(game.completed_trips.has(str(index)),"completed "+str(index))
	check(game.active_trip==-1,"trip stopped")
	game.open_paints()
	check(game.paused_game,"paint menu")
	game.set_paint(3)
	check(game.paint==3,"paint")
	game.select_vehicle(true)
	check(game.bike,"bike")
	game.toggle_walk()
	check(not game.driving,"walk")
	game.toggle_walk()
	check(game.driving,"enter")
	game.select_vehicle(false,2)
	check(game.vehicle_variant==2,"pickup")
	game.select_vehicle(false,3)
	check(game.vehicle_variant==3,"hatchback")
	game.reset_position()
	var start: Vector3 = game.pos
	game.held["forward"] = true
	for i in range(120):
		await physics_frame
	game.held.clear()
	check(start.distance_to(game.pos)>10,"driving")
	game.open_map()
	check(game.overlay.visible,"map")
	game.close_menu()
	game.save_progress()
	check(FileAccess.file_exists(game.SAVE_PATH),"save")
	game.queue_free()
	await process_frame
	print("Checks: ",checks," failures: ",failures)
	quit(0 if failures.is_empty() else 1)
