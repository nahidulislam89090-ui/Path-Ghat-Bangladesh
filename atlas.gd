extends Control

var entries := [
	["মজু চৌধুরীর হাট",22.87389,90.78389,"এলাকার আনুমানিক কেন্দ্র","https://en.wikipedia.org/wiki/Moju_Chowdhury_Hat"],
	["দালাল বাজার জমিদার বাড়ি",22.968282,90.804414,"ছবির ক্যামেরার অবস্থান","https://commons.wikimedia.org/wiki/Category:Dalal_Bazar_Zamindar_Bari"],
	["তিতা খান জামে মসজিদ",22.9453,90.8330,"তৃতীয় পক্ষের আনুমানিক অবস্থান","https://ghurifiri.bd/en/places/tita-khan-jame-mosque"],
	["খোয়া সাগর দিঘি",22.9431,90.8350,"উৎসভেদে অবস্থান ভিন্ন হতে পারে","https://ghuraghuri.vercel.app/destinations/khoasagar-dighi"],
	["মন্দারি",22.9236,90.9007,"এলাকার কেন্দ্র, মসজিদের অবস্থান নয়","https://mapcarta.com/34912538"],
	["লক্ষ্মীপুর সদর",22.9500,90.8250,"উপজেলার রেফারেন্স পয়েন্ট","https://en.wikipedia.org/wiki/Lakshmipur_Sadar_Upazila"]
]
var map_view: MapView
var details := Label.new()
var source_button := Button.new()
var selected := 0
var entry_list := ItemList.new()

class MapView extends Control:
	var entries: Array
	var route: Array
	var selected := 0
	var zoom := 1.0
	var pan := Vector2.ZERO
	var dragging := false
	var moved := false
	var pressed_at := Vector2.ZERO
	signal picked(index: int)

	func project(lat: float, lon: float) -> Vector2:
		var scale_factor := minf(size.x/0.145,size.y/0.125)*zoom
		return size/2 + pan + Vector2((lon-90.842)*0.921,-(lat-22.92))*scale_factor

	func marker_pos(i: int) -> Vector2:
		return project(entries[i][1],entries[i][2])

	func _draw():
		draw_rect(Rect2(Vector2.ZERO,size),Color("e4eddf"))
		for i in range(907,912):
			var lon := float(i)/10.0
			var x := project(22.92,lon).x
			draw_line(Vector2(x,0),Vector2(x,size.y),Color("cad7c9"),1)
		for i in range(228,231):
			var lat := float(i)/10.0
			var y := project(lat,90.842).y
			draw_line(Vector2(0,y),Vector2(size.x,y),Color("cad7c9"),1)
		var line := PackedVector2Array()
		for coord in route:
			line.append(project(coord[1],coord[0]))
		if line.size()>1:
			draw_polyline(line,Color("4e777e"),4,true)
		for i in range(entries.size()):
			var point := marker_pos(i)
			draw_circle(point,12 if i==selected else 9,Color("b45b29") if i==selected else Color("285c68"),true,-1,true)
			draw_string(ThemeDB.fallback_font,point+Vector2(-5,5),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)

	func change_zoom(factor: float):
		zoom = clampf(zoom*factor,0.7,8)
		queue_redraw()

	func pick(at: Vector2):
		var nearest := -1
		var best := 20.0
		for i in range(entries.size()):
			var dist := marker_pos(i).distance_to(at)
			if dist<best:
				best = dist
				nearest = i
		if nearest>=0:
			picked.emit(nearest)

	func _gui_input(event):
		if event is InputEventMouse and OS.has_feature("mobile"):
			return
		if event is InputEventMouseButton:
			if event.button_index==MOUSE_BUTTON_WHEEL_UP and event.pressed:
				change_zoom(1.25)
			elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
				change_zoom(0.8)
			elif event.button_index==MOUSE_BUTTON_LEFT:
				if event.pressed:
					dragging = true
					moved = false
					pressed_at = event.position
				else:
					if dragging and not moved: pick(event.position)
					dragging = false
		elif event is InputEventMouseMotion and dragging:
			if event.position.distance_to(pressed_at)>5: moved = true
			if moved:
				pan += event.relative
				queue_redraw()
		elif event is InputEventScreenTouch:
			if event.pressed:
				pressed_at = event.position
				moved = false
			elif not moved:
				pick(event.position)
		elif event is InputEventScreenDrag:
			moved = true
			pan += event.relative
			queue_redraw()

func _ready():
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Noto Sans Bengali","Nirmala UI","Vrinda","sans-serif"])
	var ui_theme := Theme.new()
	ui_theme.default_font = font
	theme = ui_theme
	var background := ColorRect.new()
	background.color = Color("18383d")
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left","margin_right","margin_top","margin_bottom"]:
		margin.add_theme_constant_override(side,16)
	var column := VBoxContainer.new()
	margin.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text = "লক্ষ্মীপুর · ভৌগোলিক তথ্য"
	title.add_theme_font_size_override("font_size",28)
	header.add_child(title)
	var back := Button.new()
	back.text = "← খেলায় ফিরুন"
	back.pressed.connect(return_to_game)
	header.add_child(back)
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(row)
	map_view = MapView.new()
	map_view.entries = entries
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://n809_route.json"))
	if typeof(data)==TYPE_DICTIONARY:
		map_view.route = data.coordinates
	else:
		map_view.route = []
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_view.clip_contents = true
	map_view.picked.connect(select_entry)
	row.add_child(map_view)
	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size.x = 300
	row.add_child(sidebar)
	var list := entry_list
	list.custom_minimum_size.y = 210
	for entry in entries:
		list.add_item(entry[0])
	list.item_selected.connect(select_entry)
	sidebar.add_child(list)
	sidebar.add_child(details)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	source_button.text = "সূত্র দেখুন"
	source_button.pressed.connect(func(): OS.shell_open(entries[selected][4]))
	sidebar.add_child(source_button)
	var bar := HBoxContainer.new()
	column.add_child(bar)
	for item in [["বড় করুন",func(): map_view.change_zoom(1.4)],["ছোট করুন",func(): map_view.change_zoom(0.7)],["কেন্দ্রে ফিরুন",func(): map_view.pan = Vector2.ZERO; map_view.zoom = 1; map_view.queue_redraw()],["খেলায় ফিরুন",return_to_game]]:
		var button := Button.new()
		button.text = item[0]
		button.pressed.connect(item[1])
		bar.add_child(button)
	var legend := Label.new()
	legend.text = "নীল রেখা · N809 ডেটা  |  নম্বর · আনুমানিক স্থান  |  টেনে মানচিত্র সরান"
	column.add_child(legend)
	list.select(0)
	select_entry(0)

func select_entry(index: int):
	selected = index
	entry_list.select(index)
	map_view.selected = index
	map_view.queue_redraw()
	var entry: Array = entries[index]
	details.text = "%s\n%.5f, %.5f\n%s" % [entry[0],entry[1],entry[2],entry[3]]

func return_to_game():
	get_tree().change_scene_to_file("res://main.tscn")

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		return_to_game()

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		return_to_game()
