extends SceneTree
var failures: Array = []
func _initialize():
	call_deferred("run")
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.open_playtest_notes()
	if not game.paused_game: failures.append("menu")
	if not game.save_playtest_note("টাচ পরীক্ষা"): failures.append("save")
	var data = JSON.parse_string(FileAccess.get_file_as_string("user://playtest_notes.json"))
	if typeof(data)!=TYPE_ARRAY or data[-1].note!="টাচ পরীক্ষা": failures.append("read")
	game.queue_free()
	await process_frame
	print("Notes failures: ",failures)
	quit(0 if failures.is_empty() else 1)
