extends Control

const DATA_PATH := "res://lakshmipur_map.json"
const BBS_SOURCE := "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-bbs-lakshmipur/2024/12/c83a7a4e482b49d8a614a79e0ea4cea5.pdf"
var map_data: Dictionary = {}
var entries: Array[Dictionary] = []
var visible_entries: Array[Dictionary] = []
var map_view: MapView
var details := Label.new()
var source_button := Button.new()
var search := LineEdit.new()
var selected := 0
var entry_list := ItemList.new()
var count_label := Label.new()

class MapView extends Control:
	var data: Dictionary = {}
	var entries: Array[Dictionary] = []
	var selected_point := Vector2.ZERO
	var has_selection := false
	var zoom := 1.0
	var pan := Vector2.ZERO
	var dragging := false
	var moved := false
	var pressed_at := Vector2.ZERO
	var bounds := Rect2(90.6473,22.4934,0.3701,0.6733)
	signal picked(index: int)

	func _ready():
		resized.connect(func(): update_entry_positions(); queue_redraw())

	func set_dataset(value: Dictionary):
		data = value
		var points: Array = []
		for ring in data.get("district", {}).get("rings", []):
			points.append_array(ring.get("points", []))
		if not points.is_empty():
			var min_lon := INF
			var max_lon := -INF
			var min_lat := INF
			var max_lat := -INF
			for p in points:
				min_lon = minf(min_lon, float(p[0])); max_lon = maxf(max_lon, float(p[0]))
				min_lat = minf(min_lat, float(p[1])); max_lat = maxf(max_lat, float(p[1]))
			bounds = Rect2(min_lon,min_lat,max_lon-min_lon,max_lat-min_lat)
			zoom = 0.93
		queue_redraw()

	func project(lon: float, lat: float) -> Vector2:
		var usable := size - Vector2(34,34)
		var lat_scale := cos(deg_to_rad(bounds.position.y + bounds.size.y * 0.5))
		var world_w := bounds.size.x * lat_scale
		var fit := minf(usable.x / maxf(world_w,0.001), usable.y / maxf(bounds.size.y,0.001))
		var base := Vector2((lon-bounds.position.x)*lat_scale, bounds.end.y-lat) * fit
		return Vector2(17,17) + base * zoom + pan + (usable - Vector2(world_w,bounds.size.y)*fit*zoom) * 0.5

	func projected_line(points: Array) -> PackedVector2Array:
		var result := PackedVector2Array()
		for p in points:
			result.append(project(float(p[0]),float(p[1])))
		return result

	func _draw():
		draw_rect(Rect2(Vector2.ZERO,size),Color("e8eee5"))
		for ring in data.get("district", {}).get("rings", []):
			var poly := projected_line(ring.get("points", []))
			if poly.size() >= 3:
				draw_colored_polygon(poly,Color("f4f0dc"))
		for water in data.get("waterbodies", []):
			var poly := projected_line(water.get("points", []))
			if poly.size() >= 3:
				draw_colored_polygon(poly,Color("a9d5dc"))
		for waterway in data.get("waterways", []):
			var line := projected_line(waterway.get("points", []))
			if line.size() >= 2:
				draw_polyline(line,Color("6eabbc"),1.15,true)
		for road in data.get("roads", []):
			var line := projected_line(road.get("points", []))
			if line.size() < 2:
				continue
			var kind := str(road.get("tags", {}).get("highway", ""))
			var color := Color("c7b591")
			var width := 0.75
			if kind in ["primary","trunk"]:
				color = Color("bd684a"); width = 2.4
			elif kind == "secondary":
				color = Color("d09159"); width = 1.75
			elif kind == "tertiary":
				color = Color("c8a66f"); width = 1.25
			draw_polyline(line,color,width,true)
		for upazila in data.get("upazilas", []):
			for ring in upazila.get("rings", []):
				var line := projected_line(ring.get("points", []))
				if line.size() >= 2:
					line.append(line[0])
					draw_polyline(line,Color("8a8a7a",0.8),1.0,true)
		for ring in data.get("district", {}).get("rings", []):
			var line := projected_line(ring.get("points", []))
			if line.size() >= 2:
				line.append(line[0])
				draw_polyline(line,Color("404d43"),2.2,true)
		for i in range(entries.size()):
			var point: Vector2 = entries[i].get("screen_point",Vector2.ZERO)
			var radius := 5.0 if i == selected_index() else 2.6
			if i == selected_index():
				draw_circle(point,8,Color("f7f1e3"))
			draw_circle(point,radius,Color("a34c31") if i == selected_index() else Color("315f66"))
		if has_selection:
			draw_circle(selected_point,9,Color("a34c31"),false,2)

	var current_selection := 0
	func selected_index() -> int:
		return current_selection

	func update_entry_positions():
		for entry in entries:
			entry["screen_point"] = project(float(entry.point[0]),float(entry.point[1]))

	func change_zoom(factor: float):
		zoom = clampf(zoom*factor,0.93,18.0)
		update_entry_positions()
		queue_redraw()

	func pick(at: Vector2):
		var nearest := -1
		var best := 13.0
		for i in range(entries.size()):
			var distance: float = entries[i].screen_point.distance_to(at)
			if distance < best:
				best = distance; nearest = i
		if nearest >= 0:
			picked.emit(nearest)

	func _gui_input(event):
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
				change_zoom(1.25)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
				change_zoom(0.8)
			elif event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed:
					dragging = true; moved = false; pressed_at = event.position
				else:
					if dragging and not moved: pick(event.position)
					dragging = false
		elif event is InputEventMouseMotion and dragging:
			if event.position.distance_to(pressed_at) > 5: moved = true
			if moved:
				pan += event.relative; update_entry_positions(); queue_redraw()
		elif event is InputEventScreenTouch:
			if event.pressed:
				pressed_at = event.position; moved = false
			elif not moved:
				pick(event.position)
		elif event is InputEventScreenDrag:
			moved = true; pan += event.relative; update_entry_positions(); queue_redraw()

func _ready():
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Noto Sans Bengali","Nirmala UI","Vrinda","sans-serif"])
	var ui_theme := Theme.new(); ui_theme.default_font = font; theme = ui_theme
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Lakshmipur map data failed to load")
		return
	map_data = parsed
	for upazila in map_data.get("upazilas", []):
		var point := average_ring_point(upazila.get("rings", []))
		entries.append({"name":upazila.get("name",""),"name_en":upazila.get("name_en",""),"point":point,"kind":"উপজেলা","tags":{}})
	for place in map_data.get("places", []):
		var tags: Dictionary = place.get("tags", {})
		var name := str(tags.get("name:bn",tags.get("name","নাম নেই")))
		entries.append({"name":name,"name_en":str(tags.get("name:en","")),"point":place.point,"kind":place_kind(tags),"tags":tags})
	var background := ColorRect.new(); background.color = Color("18383d"); add_child(background); background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new(); add_child(margin); margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left","margin_right","margin_top","margin_bottom"]: margin.add_theme_constant_override(side,12)
	var column := VBoxContainer.new(); margin.add_child(column)
	var header := HBoxContainer.new(); column.add_child(header)
	var title := Label.new(); title.text = "লক্ষ্মীপুর জেলা · বাস্তব ভৌগোলিক মানচিত্র"; title.add_theme_font_size_override("font_size",24); title.size_flags_horizontal = Control.SIZE_EXPAND_FILL; header.add_child(title)
	var back := Button.new(); back.text = "← খেলায় ফিরুন"; back.pressed.connect(return_to_game); header.add_child(back)
	var row := HBoxContainer.new(); row.size_flags_vertical = Control.SIZE_EXPAND_FILL; column.add_child(row)
	map_view = MapView.new(); map_view.set_dataset(map_data); map_view.entries = entries; map_view.update_entry_positions(); map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL; map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL; map_view.clip_contents = true; map_view.picked.connect(select_map_entry); row.add_child(map_view)
	var sidebar := VBoxContainer.new(); sidebar.custom_minimum_size.x = 280; row.add_child(sidebar)
	search.placeholder_text = "স্থান খুঁজুন…"; search.text_changed.connect(filter_entries); sidebar.add_child(search)
	entry_list.custom_minimum_size.y = 190; entry_list.item_selected.connect(select_entry); sidebar.add_child(entry_list)
	count_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sidebar.add_child(count_label)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sidebar.add_child(details)
	source_button.text = "BBS জেলা রিপোর্ট"; source_button.pressed.connect(func(): OS.shell_open(BBS_SOURCE)); sidebar.add_child(source_button)
	var bar := HBoxContainer.new(); column.add_child(bar)
	for item in [["বড় করুন",func(): map_view.change_zoom(1.35)],["ছোট করুন",func(): map_view.change_zoom(0.74)],["কেন্দ্রে ফিরুন",reset_map],["খেলায় ফিরুন",return_to_game]]:
		var button := Button.new(); button.text = item[0]; button.pressed.connect(item[1]); bar.add_child(button)
	var legend := Label.new(); legend.text = "গাঢ় রেখা: জেলা সীমা · ধূসর: উপজেলা সীমা · লাল/কমলা: প্রধান সড়ক · নীল: পানি · BBS 2022: ৫ উপজেলা, ৪ পৌরসভা, ৫৮ ইউনিয়ন, ৫৩৩ মৌজা, ৫২২ গ্রাম · © OpenStreetMap contributors (ODbL)"; legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; column.add_child(legend)
	visible_entries = entries.duplicate(); refresh_list()

func average_ring_point(rings: Array) -> Array:
	if rings.is_empty() or rings[0].get("points",[]).is_empty(): return [90.842,22.92]
	var points: Array = rings[0].points; var lon := 0.0; var lat := 0.0
	for point in points: lon += float(point[0]); lat += float(point[1])
	return [lon/points.size(),lat/points.size()]

func place_kind(tags: Dictionary) -> String:
	if tags.has("place"): return str(tags.place)
	if tags.has("amenity"): return str(tags.amenity)
	if tags.has("tourism"): return str(tags.tourism)
	if tags.has("historic"): return str(tags.historic)
	if tags.has("shop"): return str(tags.shop)
	return "স্থান"

func filter_entries(_text: String):
	var query := search.text.strip_edges().to_lower()
	visible_entries.clear()
	for entry in entries:
		var haystack := (str(entry.name)+" "+str(entry.name_en)+" "+str(entry.kind)).to_lower()
		if query.is_empty() or haystack.contains(query): visible_entries.append(entry)
	refresh_list()

func refresh_list():
	entry_list.clear()
	for entry in visible_entries: entry_list.add_item(str(entry.name)+(" · "+str(entry.kind) if entry.kind != "স্থান" else ""))
	count_label.text = "%dটি প্রদর্শিত নাম · OSM ডেটা %s" % [visible_entries.size(),str(map_data.get("sources",{}).get("osm_timestamp",""))]
	if not visible_entries.is_empty():
		entry_list.select(0); select_entry(0)

func select_entry(index: int):
	if index < 0 or index >= visible_entries.size(): return
	var entry: Dictionary = visible_entries[index]
	selected = index; map_view.current_selection = entries.find(entry)
	map_view.selected_point = map_view.project(float(entry.point[0]),float(entry.point[1])); map_view.has_selection = true
	map_view.queue_redraw()
	details.text = "%s\n%s\n%s\n%.5f, %.5f" % [entry.name,entry.name_en,entry.kind,float(entry.point[1]),float(entry.point[0])]

func select_map_entry(index: int):
	var entry: Dictionary = entries[index]
	var visible_index := visible_entries.find(entry)
	if visible_index >= 0:
		entry_list.select(visible_index)
		select_entry(visible_index)

func reset_map():
	map_view.pan = Vector2.ZERO; map_view.zoom = 0.93; map_view.update_entry_positions(); map_view.queue_redraw()

func return_to_game(): get_tree().change_scene_to_file("res://main.tscn")

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE: return_to_game()

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready(): return_to_game()
