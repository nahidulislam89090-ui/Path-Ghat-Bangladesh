extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var failures: Array = []
	if quit_on_go_back: failures.append("automatic quit enabled")
	for scene in ["res://atlas.tscn","res://corridor.tscn"]:
		change_scene_to_file(scene)
		await process_frame
		await process_frame
		if current_scene==null:
			failures.append("missing scene")
			continue
		current_scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		await process_frame
		if current_scene==null or current_scene.scene_file_path!="res://main.tscn":
			failures.append("return from "+scene)
	print("Scene back failures: ",failures)
	quit(0 if failures.is_empty() else 1)
