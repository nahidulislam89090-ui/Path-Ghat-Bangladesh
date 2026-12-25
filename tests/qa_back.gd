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
	game.open_map()
	await process_frame
	check(game.map_open and game.overlay.visible,"map opens")
	var back: Button
	for child in game.overlay.get_children():
		if child is Button and child.text.contains("ফিরুন"):
			back = child
	check(is_instance_valid(back),"visible back button")
	if is_instance_valid(back):
		back.pressed.emit()
	check(not game.map_open and not game.paused_game and not game.overlay.visible,"button returns")
	game.open_map()
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not game.paused_game and not game.map_open,"Android back returns")
	game.open_photo()
	game.overlay.visible = false
	game.hud.visible = false
	game.photo_preview()
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.hud.visible and not game.paused_game,"photo back restores HUD")
	game.queue_free()
	await process_frame
	print("Back failures: ",failures)
	quit(0 if failures.is_empty() else 1)
