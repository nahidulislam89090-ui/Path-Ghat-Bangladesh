extends SceneTree
var failures := 0
func _initialize():
	call_deferred("run")
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.close_menu()
	var rng := RandomNumberGenerator.new()
	rng.seed = 15
	var candidate_count := 0
	var start := Time.get_ticks_usec()
	for i in range(1500):
		var p := Vector3(rng.randf_range(-325,325),0,rng.randf_range(-840,935))
		var bounds := AABB(p-Vector3(2,0,2),Vector3(4,1.6,4))
		var nearby: Array = game.nearby_obstacles(bounds)
		candidate_count += nearby.size()
		for obstacle in game.obstacles:
			if obstacle.intersects(bounds) and not nearby.has(obstacle):
				failures += 1
		var target := p+Vector3(rng.randf_range(-7,7),3,rng.randf_range(-7,7))
		var focus := p+Vector3.UP*1.5
		var segment_bounds := AABB(focus,target-focus).abs().grow(0.5)
		var segment_candidates: Array = game.nearby_obstacles(segment_bounds)
		for obstacle in game.obstacles:
			if obstacle.intersects_segment(focus,target) != null and not segment_candidates.has(obstacle):
				failures += 1
	print("Grid checks: 3000; missing: ",failures,"; average candidates: ",float(candidate_count)/1500," / ",game.obstacles.size(),"; elapsed ms: ",(Time.get_ticks_usec()-start)/1000.0)
	game.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
