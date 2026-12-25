extends SceneTree
var failures: Array = []
func check(ok: bool, msg: String):
	if not ok: failures.append(msg)
func _initialize():
	call_deferred("run")
func run():
	var atlas = load("res://atlas.tscn").instantiate()
	root.add_child(atlas)
	await process_frame
	check(atlas.entries.size()==6,"entries")
	check(atlas.map_view.route.size()>50,"route")
	for i in range(atlas.entries.size()):
		atlas.select_entry(i)
		check(atlas.selected==i and atlas.map_view.selected==i,"selection")
		check(atlas.entry_list.is_selected(i),"list selection")
		check(not atlas.details.text.is_empty(),"details")
	atlas.map_view.change_zoom(100)
	check(atlas.map_view.zoom==8,"zoom maximum")
	atlas.map_view.change_zoom(0.001)
	check(atlas.map_view.zoom==0.7,"zoom minimum")
	atlas.queue_free()
	await process_frame
	print("Atlas failures: ",failures)
	quit(0 if failures.is_empty() else 1)
