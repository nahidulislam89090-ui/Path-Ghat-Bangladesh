extends Node3D

const SAVE_PATH = "user://progress.json"
const PHOTO_DIR = "user://photos"
const ROAD_Z = 50.0
const CROSS_ROADS = [-700,-480,-200,-20,100,300,480,650,760]
var player := Node3D.new()
var camera := Camera3D.new()
var body := Node3D.new()
var traffic: Array = []
var places = [
	{"name":"শহরের বাজার", "pos":Vector3(-16,0,650)},
	{"name":"গ্রামের সড়ক", "pos":Vector3(15,0,100)},
	{"name":"মজু চৌধুরীর হাট ঘাট", "pos":Vector3(-20,0,-820)},
	{"name":"বাসস্ট্যান্ড", "pos":Vector3(210,0,-187)},
	{"name":"দালাল বাজার জমিদার বাড়ি", "pos":Vector3(-48,0,690)},
	{"name":"খোয়া সাগর দিঘি", "pos":Vector3(65,0,460)},
	{"name":"কামানখোলা জমিদার বাড়ি", "pos":Vector3(-150,0,-213)},
	{"name":"চায়ের দোকান", "pos":Vector3(145,0,113)},
	{"name":"নৌকার ঘাট", "pos":Vector3(18,0,-837)},
	{"name":"কারপাড়া জমিদার বাড়ি", "pos":Vector3(-140,0,313)},
	{"name":"রায়পুর চন্নু মিয়া জমিদার বাড়ি", "pos":Vector3(120,0,493)},
	{"name":"দক্ষিণের মোড়", "pos":Vector3(-285,0,-467)},
	{"name":"নদীপাড়ের পথ", "pos":Vector3(285,0,-687)},
	{"name":"তিতা খান জামে মসজিদ", "pos":Vector3(-80,0,-7)},
	{"name":"উত্তরের সড়ক", "pos":Vector3(180,0,773)},
	{"name":"বাজারের মোড়", "pos":Vector3(-285,0,313)},
	{"name":"পুকুরপাড়", "pos":Vector3(285,0,113)},
	{"name":"মন্দারি জামে মসজিদ", "pos":Vector3(150,0,-467)},
	{"name":"দিঘির পথ", "pos":Vector3(-130,0,493)},
	{"name":"পূর্বের বাসস্টপ", "pos":Vector3(285,0,-187)}
]
var discovered: Dictionary = {}
var album: Array = []
var photo_metadata: Dictionary = {}
var tutorial_done := false
var pos := Vector3(-3,0,840)
var heading := 0.0
var velocity := 0.0
var impact_cooldown := 0.0
var driving := true
var bike := false
var vehicle_variant := 0
var orbit := 0.0
var pitch := 0.24
var paused_game := false
var map_open := false
var photo_bar: CanvasLayer
var held: Dictionary = {}
var lighting := 1
var sun := DirectionalLight3D.new()
var hud := CanvasLayer.new()
var status := Label.new()
var overlay := ColorRect.new()
var menu_box: VBoxContainer
var controls := Control.new()
var batches: Dictionary = {}
var rng := RandomNumberGenerator.new()
var last_checkpoint := false
var camera_ready := false
var camera_yaw := 0.0
var cam_shake := false
var quality := 1
var font := SystemFont.new()
var obstacles: Array = []
const OBSTACLE_CELL := 40.0
var obstacle_grid: Dictionary = {}
var save_timer := 0.0
var engine_audio := AudioStreamPlayer.new()
var ambience := AudioStreamPlayer.new()
var volume := 0.65
var text_scale := 1.0
var pedestrians: Array = []
var material_cache: Dictionary = {}
var box_mesh := BoxMesh.new()
var foliage: Array = []
var foliage_colors: Array[Color] = []
var control_fingers: Dictionary = {}
var mini_map = null
var mini_map_elapsed := 0.0
var performance_visible := false
var performance_label := Label.new()
var frame_times: Array[float] = []
var sample_elapsed := 0.0
var session_frames := 0
var session_slow_frames := 0
var session_worst_ms := 0.0
var touch_presses := 0
var active_trip := -1
var trip_step := 0
var completed_trips: Dictionary = {}
var paint := 0
var trip_routes = [
	["বাজার থেকে ঘাট",[0,4,1,8,2]],
	["পল্লীর সকাল",[1,9,10,17,13]],
	["দিঘির পথ",[4,5,18,7]],
	["বাসস্ট্যান্ড যাত্রা",[0,3,19,11]],
	["পশ্চিমের পথ",[15,17,6,11]],
	["পুকুরের পাশে",[7,16,10,5]],
	["উত্তরের পথ",[14,0,4,5]],
	["নদীর পাড়ের পথ",[12,8,2,6]],
	["বাজারের চারপাশ",[9,1,7,0]],
	["গ্রামের বাড়ি",[13,17,9,1]],
	["দক্ষিণের ঘাট",[11,12,2,8]],
	["সড়ক ভ্রমণ",[14,19,3,16,15]],
	["দালাল বাজারের সকাল",[0,4,5],"photo",0],
	["ঘাটের বিকেলের ছবি",[8,2,12],"photo",2],
	["পুরোনো বাড়ির দুপুর",[6,9,10],"photo",1],
	["স্থাপনার সকাল",[13,17,4],"photo",0],
	["পুকুরের সন্ধ্যা",[16,5,18],"photo",2],
	["বাজারের আলোকচিত্র",[15,0,7],"photo",1],
	["উত্তরের সন্ধ্যা",[14,19,3],"photo",2],
	["গ্রামের ভোর",[1,11,9],"photo",0],
	["সড়কের দুপুর",[18,10,16],"photo",1],
	["ঘাট ও বাজারের সকাল",[2,8,0],"photo",0],
	["চায়ের সরবরাহ",[0,7,3],"delivery"],
	["বাজারের সবজি",[9,1,0],"delivery"],
	["ঘাটের মালপত্র",[3,11,8],"delivery"],
	["পল্লীর ডাক",[14,19,15],"delivery"],
	["দিঘির পথে পার্সেল",[7,5,18],"delivery"],
	["বাসস্ট্যান্ডের নথি",[0,3,19],"delivery"],
	["পশ্চিমের সরবরাহ",[11,15,9],"delivery"],
	["উত্তরের চিঠি",[17,13,14],"delivery"],
	["গ্রামের বই",[3,1,10],"delivery"],
	["নদীপাড়ের বাজার",[12,8,2,7],"delivery"]
]
var pedestrian_time := 0.0
var audio_speed := 0.0
var nav := AStar2D.new()
var nav_edges: Array = []
var guide_path: PackedVector2Array = []
var guide_timer := 0.0
var paint_colors := ["e2b65c","729ca9","cb876b","79a77e"]
var guide_label := Label.new()
var waypoint := Label3D.new()
var roof_transforms: Array = []
var heritage_centers := [
	Vector3(-48,0,710),Vector3(-150,0,-232),Vector3(-140,0,335),
	Vector3(120,0,515),Vector3(-80,0,14),Vector3(150,0,-446)
]
var trip_action := Button.new()
var joystick: VirtualJoystick
var joystick_touch_id := -1
var joystick_mouse_active := false
var joystick_reference_yaw := 0.0

func trip_kind() -> String:
	if active_trip<0:
		return ""
	return str(trip_routes[active_trip][2]) if trip_routes[active_trip].size()>2 else "drive"

func advance_trip():
	if active_trip<0:
		return
	var route: Array = trip_routes[active_trip][1]
	trip_step += 1
	if trip_step>=route.size():
		completed_trips[str(active_trip)] = true
		active_trip = -1
		trip_step = 0
		guide_path.clear()
		waypoint.visible = false
		notify("ভ্রমণ সম্পন্ন · নতুন রং আনলক হতে পারে")
	else:
		notify("পরের গন্তব্য · "+str(places[route[trip_step]].name))
	guide_timer = 0
	save_progress()

func deliver_item():
	if active_trip<0 or trip_kind()!="delivery":
		return
	var destination: Vector3 = places[trip_routes[active_trip][1][trip_step]].pos
	if pos.distance_to(destination)<25 and abs(velocity)<1.0:
		advance_trip()

func photo_matches_trip() -> bool:
	if active_trip<0 or trip_kind()!="photo":
		return false
	var goal: Vector3 = places[trip_routes[active_trip][1][trip_step]].pos
	return pos.distance_to(goal)<25 and lighting==int(trip_routes[active_trip][3])

func traffic_cell(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x/16),floori(point.z/16))

func build_navigation():
	var xs = [-300,0,300]
	var zs: Array = [-840]
	zs.append_array(CROSS_ROADS)
	zs.append(930)
	zs.sort()
	for ix in range(xs.size()):
		for iz in range(zs.size()):
			var id := ix*zs.size()+iz
			nav.add_point(id,Vector2(xs[ix],zs[iz]))
			if iz>0:
				nav.connect_points(id-1,id)
				nav_edges.append([id-1,id])
			if ix>0 and zs[iz] in CROSS_ROADS:
				var other := (ix-1)*zs.size()+iz
				nav.connect_points(other,id)
				nav_edges.append([other,id])
	waypoint.font = font
	waypoint.font_size = 44
	waypoint.pixel_size = 0.012
	waypoint.modulate = Color("ffd26e")
	waypoint.outline_size = 8
	waypoint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	waypoint.visible = false
	add_child(waypoint)

func closest_road(point: Vector2) -> Array:
	var best := INF
	var result: Array = []
	for edge in nav_edges:
		var projected := Geometry2D.get_closest_point_to_segment(point,nav.get_point_position(edge[0]),nav.get_point_position(edge[1]))
		var distance := point.distance_squared_to(projected)
		if distance<best:
			best = distance
			result = [projected,edge]
	return result

func update_guide(destination: Vector3):
	var start := Vector2(pos.x,pos.z)
	var end := Vector2(destination.x,destination.z)
	var a := closest_road(start)
	var b := closest_road(end)
	if a.is_empty() or b.is_empty():
		return
	nav.add_point(1000,a[0])
	nav.add_point(1001,b[0])
	for id in a[1]:
		nav.connect_points(1000,id)
	for id in b[1]:
		nav.connect_points(1001,id)
	if a[1]==b[1]:
		nav.connect_points(1000,1001)
	guide_path = PackedVector2Array([start])
	guide_path.append_array(nav.get_point_path(1000,1001))
	guide_path.append(end)
	nav.remove_point(1000)
	nav.remove_point(1001)
	for point in guide_path:
		if point.distance_to(start)>22:
			waypoint.position = Vector3(point.x,4.5,point.y)
			waypoint.text = "◆ "+str(places[trip_routes[active_trip][1][trip_step]].name)
			waypoint.visible = true
			break

func open_trips():
	panel_start("ভ্রমণসূচি")
	menu_box.add_child(make_label("ঐচ্ছিক পথ বেছে নিন। মানচিত্রে পরের গন্তব্য দেখাবে।",18))
	for i in range(trip_routes.size()):
		var suffix := " ✓" if completed_trips.has(str(i)) else ""
		menu_box.add_child(make_button(str(trip_routes[i][0])+suffix,start_trip.bind(i)))
	if active_trip>=0:
		menu_box.add_child(make_button("ভ্রমণ বন্ধ করুন",stop_trip))
	add_close()

func start_trip(index: int):
	active_trip = index
	trip_step = 0
	guide_timer = 0
	update_guide(places[trip_routes[index][1][0]].pos)
	close_menu()
	save_progress()

func stop_trip():
	active_trip = -1
	trip_step = 0
	guide_path.clear()
	waypoint.visible = false
	close_menu()
	save_progress()

func open_paints():
	panel_start("গাড়ির রং")
	var unlocked := 1
	if completed_trips.size()>=1: unlocked = 2
	if completed_trips.size()>=3: unlocked = 3
	if completed_trips.size()>=6: unlocked = 4
	var names = ["সোনালি","নীল","মাটির রং","সবুজ"]
	for i in range(unlocked):
		menu_box.add_child(make_button(names[i],set_paint.bind(i)))
	menu_box.add_child(make_label("ভ্রমণ সম্পন্ন করলে নতুন রং খুলবে।",18))
	add_close()

func set_paint(index: int):
	paint = index
	build_player()
	close_menu()
	save_progress()

func _ready():
	rng.seed = 91234
	font.font_names = PackedStringArray(["Noto Sans Bengali", "Nirmala UI", "Vrinda", "sans-serif"])
	build_world()
	index_obstacles()
	build_navigation()
	add_child(player)
	player.add_child(body)
	build_player()
	add_child(camera)
	camera.current = true
	camera.fov = 65
	load_progress()
	build_ui()
	build_audio()
	set_light()
	update_camera(1.0)
	if not tutorial_done:
		show_intro()

func index_obstacles():
	obstacle_grid.clear()
	for i in range(obstacles.size()):
		var bounds: AABB = obstacles[i]
		var first := Vector2i(floori(bounds.position.x/OBSTACLE_CELL),floori(bounds.position.z/OBSTACLE_CELL))
		var last := Vector2i(floori(bounds.end.x/OBSTACLE_CELL),floori(bounds.end.z/OBSTACLE_CELL))
		for x in range(first.x,last.x+1):
			for z in range(first.y,last.y+1):
				var cell := Vector2i(x,z)
				if not obstacle_grid.has(cell):
					obstacle_grid[cell] = []
				obstacle_grid[cell].append(i)

func nearby_obstacles(bounds: AABB) -> Array:
	var first := Vector2i(floori(bounds.position.x/OBSTACLE_CELL),floori(bounds.position.z/OBSTACLE_CELL))
	var last := Vector2i(floori(bounds.end.x/OBSTACLE_CELL),floori(bounds.end.z/OBSTACLE_CELL))
	var found: Dictionary = {}
	for x in range(first.x,last.x+1):
		for z in range(first.y,last.y+1):
			for index in obstacle_grid.get(Vector2i(x,z),[]):
				found[index] = true
	var indices := found.keys()
	indices.sort()
	var result: Array = []
	for index in indices:
		result.append(obstacles[index])
	return result

func vehicle_intersects_obstacle(center: Vector3, half_width: float, half_length: float, obstacle: AABB) -> bool:
	var forward := Vector2(-sin(heading),-cos(heading))
	var side := Vector2(forward.y,-forward.x)
	var offset := Vector2(center.x-obstacle.position.x-obstacle.size.x*0.5,center.z-obstacle.position.z-obstacle.size.z*0.5)
	var obstacle_half := Vector2(obstacle.size.x*0.5,obstacle.size.z*0.5)
	var radius_x := abs(side.x)*half_width+abs(forward.x)*half_length
	var radius_z := abs(side.y)*half_width+abs(forward.y)*half_length
	if abs(offset.x)>obstacle_half.x+radius_x or abs(offset.y)>obstacle_half.y+radius_z:
		return false
	if abs(offset.dot(side))>half_width+obstacle_half.x*abs(side.x)+obstacle_half.y*abs(side.y):
		return false
	return abs(offset.dot(forward))<=half_length+obstacle_half.x*abs(forward.x)+obstacle_half.y*abs(forward.y)

func vehicle_intersects_circle(center: Vector3, half_width: float, half_length: float, point: Vector3, radius: float) -> bool:
	var forward := Vector2(-sin(heading),-cos(heading))
	var side := Vector2(forward.y,-forward.x)
	var offset := Vector2(point.x-center.x,point.z-center.z)
	var local_side := clampf(offset.dot(side),-half_width,half_width)
	var local_forward := clampf(offset.dot(forward),-half_length,half_length)
	var closest := side*local_side+forward*local_forward
	return offset.distance_to(closest)<radius

func traffic_collision_radius(item: Dictionary) -> float:
	return [1.25,0.72,1.1,1.1,1.9][clampi(int(item.get("kind",0)),0,4)]

func traffic_contact_at(center: Vector3, half_width: float, half_length: float) -> Dictionary:
	if not driving:
		return {}
	for item in traffic:
		if vehicle_intersects_circle(center,half_width,half_length,item.node.position,traffic_collision_radius(item)):
			return item
	return {}

func apply_traffic_impact(item: Dictionary, center: Vector3):
	if impact_cooldown>0:
		return
	var forward := Vector3(-sin(heading),0,-cos(heading))
	var normal := Vector3(center.x-item.node.position.x,0,center.z-item.node.position.z)
	if normal.length_squared()<0.0001:
		normal = -forward
	else:
		normal = normal.normalized()
	var traffic_state: Array = route_sample(float(item.t)+1.0,bool(item.get("local",true)),int(item.get("route_id",0)))
	var player_motion := forward*velocity
	var traffic_motion: Vector3 = traffic_state[1]*float(item.speed)
	var closing_speed := -(player_motion-traffic_motion).dot(normal)
	if closing_speed<=0.15:
		return
	var player_mass := [1300.0,180.0,1900.0,1050.0][vehicle_variant] if driving else 75.0
	var traffic_mass := [1000.0,180.0,550.0,650.0,2100.0][clampi(int(item.get("kind",0)),0,4)]
	var impulse_share := traffic_mass/(player_mass+traffic_mass)
	var impacted_velocity := player_motion+normal*closing_speed*1.08*impulse_share
	velocity = impacted_velocity.dot(forward)
	if abs(velocity)<0.45:
		velocity = 0
	item.speed = maxf(0.0,float(item.speed)-closing_speed*(1.0-impulse_share)*0.35)
	impact_cooldown = 0.45

func vehicle_position_blocked(center: Vector3, half_width: float, half_length: float) -> bool:
	var extent := Vector3(abs(cos(heading))*half_width+abs(sin(heading))*half_length,0,abs(sin(heading))*half_width+abs(cos(heading))*half_length)
	if abs(center.x)+extent.x>325.0 or center.z-extent.z<=-845.0 or center.z+extent.z>=940.0:
		return true
	var probe := AABB(center-extent,Vector3(extent.x*2,1.6,extent.z*2))
	for obstacle in nearby_obstacles(probe):
		if vehicle_intersects_obstacle(center,half_width,half_length,obstacle):
			return true
	if driving:
		for item in pedestrians:
			if vehicle_intersects_circle(center,half_width,half_length,item.node.position,0.45):
				return true
		if not traffic_contact_at(center,half_width,half_length).is_empty():
			return true
	return false

func move_vehicle_safely(motion: Vector3, half_width: float, half_length: float):
	var distance := Vector2(motion.x,motion.z).length()
	var steps := maxi(1,ceili(distance/0.4))
	var step_motion := motion/float(steps)
	for i in range(steps):
		var candidate := pos+step_motion
		if not vehicle_position_blocked(candidate,half_width,half_length):
			pos = candidate
			continue
		var traffic_contact := traffic_contact_at(candidate,half_width,half_length)
		if not traffic_contact.is_empty():
			apply_traffic_impact(traffic_contact,candidate)
			return
		var extent_z := abs(sin(heading))*half_width+abs(cos(heading))*half_length
		if candidate.z-extent_z<=-845.0:
			pos = Vector3(-3,0,-825)
			velocity = 0
			notify("নিরাপদ স্থানে ফিরে এসেছেন")
			return
		var moved := false
		for axis_motion in [Vector3(step_motion.x,0,0),Vector3(0,0,step_motion.z)]:
			if axis_motion.length_squared()<=0.000001:
				continue
			candidate = pos+axis_motion
			if not vehicle_position_blocked(candidate,half_width,half_length):
				pos = candidate
				moved = true
		if not moved:
			velocity = 0
			break
		velocity *= 0.72

func material_for(hex: String) -> StandardMaterial3D:
	if material_cache.has(hex):
		return material_cache[hex]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = 0.88
	material_cache[hex] = m
	return m

func part(parent: Node3D, size: Vector3, at: Vector3, color: String) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = box_mesh
	item.scale = size
	item.material_override = material_for(color)
	item.position = at
	parent.add_child(item)
	return item

func tile(size: Vector3, at: Vector3, color: String):
	var key := "%s:%d:%d" % [color,floori(at.x/300),floori(at.z/300)]
	if not batches.has(key):
		batches[key] = []
	batches[key].append(Transform3D(Basis.from_scale(size), at))
	if size.y > 2.5 and size.x > 5 and size.z > 5:
		obstacles.append(AABB(at-size*0.5,size))

func flush_tiles():
	for key in batches:
		var color: String = key.split(":")[0]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var cube := BoxMesh.new()
		cube.size = Vector3.ONE
		cube.material = material_for(color)
		mm.mesh = cube
		mm.instance_count = batches[key].size()
		for i in range(mm.instance_count):
			mm.set_instance_transform(i, batches[key][i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = mm
		add_child(instance)
	batches.clear()

func sign_at(text: String, at: Vector3):
	var label := Label3D.new()
	label.text = text
	label.font = font
	label.font_size = 48
	label.pixel_size = 0.009
	label.modulate = Color("fff1be")
	label.outline_size = 8
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = false
	label.position = at
	add_child(label)

func build_world():
	# Condensed fictional district, 1 unit = 1 metre.
	tile(Vector3(2600,0.5,2700),Vector3(0,-0.32,0),"83a96d")
	tile(Vector3(2600,0.22,320),Vector3(0,0,-1030),"539eaa")
	tile(Vector3(2400,0.12,18),Vector3(0,0.04,-860),"c6af78")
	tile(Vector3(19,0.12,1800),Vector3(0,0.02,50),"b7a680")
	tile(Vector3(14,0.12,1800),Vector3(0,0.10,50),"555f5c")
	for rz in CROSS_ROADS:
		tile(Vector3(660,0.11,17),Vector3(0,0.04,rz),"b7a680")
		tile(Vector3(660,0.11,12),Vector3(0,0.13,rz),"555f5c")
		for xx in range(-325,326,8):
			if abs(xx)>12:
				tile(Vector3(3,0.02,0.13),Vector3(xx,0.20,rz),"ded6a9")
	for xx in [-300,300]:
		tile(Vector3(17,0.11,1800),Vector3(xx,0.04,50),"b7a680")
		tile(Vector3(12,0.11,1800),Vector3(xx,0.14,50),"555f5c")
		for zz in range(-840,950,8):
			tile(Vector3(0.13,0.02,3),Vector3(xx,0.22,zz),"ded6a9")
	for zz in range(-840,950,8):
		if not near_cross(zz,13):
			tile(Vector3(0.14,0.02,3),Vector3(0,0.18,zz),"ded6a9")
	# Town frontage and market stalls, with clear road corridors.
	var palette = ["d6a273","85b6a1","d28d76","aeb981","9db7c1"]
	for zz in range(580,900,19):
		for side in [-1,1]:
			for row in range(2):
				var xx = side*(24+row*19+rng.randf_range(0,2))
				if near_cross(zz,15) or near_heritage(Vector3(xx,0,zz)):
					continue
				var height = rng.randf_range(4,10)
				var col: String = palette[rng.randi_range(0,4)]
				tile(Vector3(11,height,13),Vector3(xx,height/2,zz),col)
				tile(Vector3(12,0.45,14),Vector3(xx,height+0.2,zz),"526e69")
				tile(Vector3(11.8,0.35,3),Vector3(xx,3,zz-7),"d49257")
				for wx in [-3,0,3]:
					tile(Vector3(1.5,1.5,0.12),Vector3(xx+wx,2,zz-6.6),"36535a")
				var facing := -1 if side>0 else 1
				var front_x: float = xx+facing*5.55
				tile(Vector3(0.16,2.4,2.2),Vector3(front_x,1.2,zz),"52655e")
				for dz in [-4,4]:
					tile(Vector3(0.18,1.5,2.5),Vector3(front_x,2.0,zz+dz),"36535a")
					tile(Vector3(0.22,0.15,2.8),Vector3(front_x,1.2,zz+dz),"d5b77e")
				tile(Vector3(2.2,0.22,12.5),Vector3(front_x+facing,3.3,zz),"c77e48")
				for stripe in range(-5,6,2):
					tile(Vector3(2.2,0.04,0.7),Vector3(front_x+facing,3.43,zz+stripe),"e2c586")
				tile(Vector3(1.4,0.12,12),Vector3(front_x+facing*0.6,0.08,zz),"958e73")
				for crate in [-3,3]:
					tile(Vector3(0.8,0.6,1.2),Vector3(front_x+facing*1.1,0.3,zz+crate),"a77842")
					tile(Vector3(0.7,0.16,1.1),Vector3(front_x+facing*1.1,0.65,zz+crate),"70904d")
	# Rural homes, ponds, trees and roadside utility poles.
	for zz in range(-770,560,42):
		if near_cross(zz,18):
			continue
		for side in [-1,1]:
			var xx = side*rng.randf_range(23,65)
			if near_heritage(Vector3(xx,0,zz)):
				continue
			tile(Vector3(9,3.6,10),Vector3(xx,1.8,zz),"bca57d")
			tile(Vector3(10,0.65,11),Vector3(xx,3.8,zz),"6e827a")
			roof_transforms.append(Transform3D(Basis.from_scale(Vector3(10.4,1.8,11.4)),Vector3(xx,4.05,zz)))
			tile(Vector3(1.8,2.1,0.16),Vector3(xx,1.05,zz-5.05),"68583e")
			for dx in [-3,3]:
				tile(Vector3(1.2,1.2,0.18),Vector3(xx+dx,2.1,zz-5.05),"3f5e5d")
			if rng.randf()>0.45:
				tile(Vector3(13,0.05,16),Vector3(xx+side*15,0.01,zz),"619eaa")
	for zz in range(-830,950,23):
		if near_cross(zz,15):
			continue
		for side in [-1,1]:
			var xx = side*rng.randf_range(12,95)
			if near_heritage(Vector3(xx,0,zz)):
				continue
			tile(Vector3(0.5,4,0.5),Vector3(xx,2,zz),"73573b")
			var crown_size := rng.randf_range(2.8,4.2)
			foliage.append(Transform3D(Basis.from_scale(Vector3(crown_size,crown_size*rng.randf_range(0.82,1.18),crown_size)),Vector3(xx,4.8,zz)))
			foliage_colors.append([Color("497d4c"),Color("568650"),Color("638b52"),Color("3f7049")][rng.randi_range(0,3)])
			tile(Vector3(0.25,7,0.25),Vector3(side*9,3.5,zz),"706955")
			tile(Vector3(2,0.18,0.2),Vector3(side*9,6.5,zz),"706955")
			if not near_cross(zz+11.5,18):
				tile(Vector3(0.035,0.035,23),Vector3(side*9,6.5,zz+11.5),"55574c")
	# Checkpoint and river landing.
	for xx in [-8,8]:
		tile(Vector3(0.7,2.4,0.7),Vector3(xx,1.2,470),"e29b47")
		tile(Vector3(2.4,1.1,0.4),Vector3(xx,2.6,470),"d7d5b5")
	for xx in range(-6,7,2):
		tile(Vector3(1,0.02,0.35),Vector3(xx,0.20,470),"ded6a9")
	tile(Vector3(38,0.3,18),Vector3(0,0.18,-855),"9a8769")
	tile(Vector3(20,3,7),Vector3(-18,1.5,-847),"b9aa86")
	tile(Vector3(21,0.4,8),Vector3(-18,3.2,-847),"537771")
	tile(Vector3(4,0.35,45),Vector3(0,0.15,-880),"927956")
	tile(Vector3(10,1.1,32),Vector3(28,0.25,-902),"d3b675")
	tile(Vector3(8,2,20),Vector3(28,1.8,-902),"e2dbbc")
	# An interpretive gateway inspired by the heritage site.
	tile(Vector3(20,0.35,15),Vector3(-48,0.12,690),"baaa85")
	for xx in [-55,-41]:
		tile(Vector3(2.2,5,2.2),Vector3(xx,2.5,690),"c89975")
	tile(Vector3(17,1.3,2.6),Vector3(-48,5.1,690),"ae805f")
	# Scenic ponds and roadside shelters.
	for p in [Vector3(65,0,450),Vector3(-115,0,475),Vector3(265,0,-680)]:
		tile(Vector3(24,0.06,16),p,"619eaa")
	for i in range(180):
		var rx := rng.randf_range(-600,600)
		var rz := rng.randf_range(-1120,-890)
		tile(Vector3(rng.randf_range(1.5,5),0.018,0.10),Vector3(rx,0.125,rz),"82b5b6")
	for p in places:
		var at: Vector3 = p.pos
		if at.z not in [-837,690,650,100]:
			tile(Vector3(4,0.12,4),at+Vector3(0,0.12,0),"bdac80")
	# Bus shelter and tea stall beside the carriageway.
	for xx in [202,218]:
		tile(Vector3(0.35,3.5,0.35),Vector3(xx,1.75,-183),"6c7566")
	tile(Vector3(18,0.35,5),Vector3(210,3.6,-183),"537771")
	tile(Vector3(13,0.45,1.2),Vector3(210,0.8,-182),"a58b65")
	tile(Vector3(7,2.6,4),Vector3(145,1.3,119),"bf9569")
	tile(Vector3(8,0.4,5),Vector3(145,2.8,119),"567b71")
	# Roadside structures for the journal viewpoints.
	for loc in [Vector3(-140,0,320),Vector3(120,0,500),Vector3(-80,0,-1)]:
		tile(Vector3(8,3.1,5),loc+Vector3(0,1.55,0),"bba478")
		tile(Vector3(9,0.5,6),loc+Vector3(0,3.3,0),"668179")
	for loc in [Vector3(-150,0,-212),Vector3(150,0,-213)]:
		for side in [-1,1]:
			tile(Vector3(0.35,1.2,7),loc+Vector3(side*4,0.6,0),"b7ac8b")
	add_heritage_scenes()
	flush_tiles()
	add_rural_roofs()
	add_boats()
	var leaves := MultiMesh.new()
	leaves.transform_format = MultiMesh.TRANSFORM_3D
	var canopy := SphereMesh.new()
	canopy.radial_segments = 7
	canopy.rings = 4
	var leaf_material := material_for("ffffff")
	leaf_material.vertex_color_use_as_albedo = true
	canopy.material = leaf_material
	leaves.mesh = canopy
	leaves.use_colors = true
	leaves.instance_count = foliage.size()
	for i in range(foliage.size()):
		leaves.set_instance_transform(i,foliage[i])
		leaves.set_instance_color(i,foliage_colors[i])
	var trees := MultiMeshInstance3D.new()
	trees.multimesh = leaves
	add_child(trees)
	sign_at("বাজার",Vector3(-14,4,680))
	sign_at("চেকপোস্ট",Vector3(0,5,470))
	sign_at("নদীর ঘাট",Vector3(-12,5,-840))
	sign_at("বাসস্ট্যান্ড",Vector3(210,4,-200))
	sign_at("দালাল বাজার জমিদার বাড়ি",Vector3(-48,7,690))
	sign_at("খোয়া সাগর দিঘি",Vector3(65,3,460))
	for i in range(10):
		var zz := 600+i*28
		sign_at(["চা দোকান","বাজার","মুদি দোকান","খাবার"][i%4],Vector3(-24,3.5,zz))
	# Lighting and sky.
	add_child(sun)
	sun.rotation_degrees = Vector3(-52,-32,0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 65
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a9cfd7")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("dbe9e8")
	env.ambient_light_energy = 0.82
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.08
	env.tonemap_white = 5.0
	env.fog_enabled = true
	env.fog_light_color = Color("c1d9d5")
	env.fog_density = 0.0009
	world.environment = env
	add_child(world)
	for i in range(64):
		var npc := Node3D.new()
		add_child(npc)
		make_vehicle(npc, i%5)
		var phase := float(i)*112.0
		var initial: Array = route_sample(phase,i%4!=0,i)
		npc.position = initial[0]
		traffic.append({"node":npc,"t":phase,"kind":i%5,"speed":0.0,"local":i%4!=0,"route_id":i})
	for i in range(64):
		var person := Node3D.new()
		add_child(person)
		var district_z: float = [730,650,100,-200,300,480,-480,-700][i%8]
		var district_x: float = [0,0,0,200,-140,120,-70,50][i%8]
		person.position = Vector3(district_x+rng.randf_range(-18,18),0,district_z+10+rng.randf_range(0,3))
		pedestrians.append({"node":person,"origin":person.position,"phase":rng.randf_range(0,6.28),"cross":i%5==0,"cross_z":district_z,"cross_x":district_x+22})
		part(person,Vector3(0.42,0.9,0.35),Vector3(0,1.05,0),palette[(i*3+i/5)%5])
		part(person,Vector3(0.3,0.3,0.3),Vector3(0,1.65,0),["a87752","bf9069","916145","c19472"][i%4])
		part(person,Vector3(0.3,0.65,0.3),Vector3(0,0.33,0),"465451")
		for side in [-1,1]:
			part(person,Vector3(0.13,0.65,0.14),Vector3(side*0.28,1.0,0),palette[(i*3+i/5)%5])
		if i%4==0:
			part(person,Vector3(0.34,0.12,0.34),Vector3(0,1.83,0),"e5ddbd")

func make_vehicle(parent: Node3D, kind: int):
	if kind == 1:
		wheel(parent,Vector3(0,0.32,-0.8),0.32)
		wheel(parent,Vector3(0,0.32,0.8),0.32)
		part(parent,Vector3(0.34,0.35,1.35),Vector3(0,0.55,0),"585f59")
		part(parent,Vector3(0.48,0.38,0.55),Vector3(0,0.86,-0.25),paint_colors[paint] if parent==body and paint>0 else "d76c4f")
		part(parent,Vector3(0.4,0.14,0.65),Vector3(0,0.85,0.38),"303b39")
		part(parent,Vector3(0.85,0.1,0.1),Vector3(0,1.07,-0.68),"afb9ae")
	elif kind == 2 or kind == 3:
		var col = "65a88e" if kind==2 else "42875b"
		part(parent,Vector3(1.18,0.4,2.35),Vector3(0,0.55,0),col)
		part(parent,Vector3(1.05,0.55,0.8),Vector3(0,1.0,0.6),"bd7950")
		part(parent,Vector3(1.35,0.22,1.65),Vector3(0,1.9,0.25),"537b8d" if kind==2 else col)
		for xx in [-0.53,0.53]:
			part(parent,Vector3(0.08,1.2,0.08),Vector3(xx,1.28,0.9),"596b60")
			wheel(parent,Vector3(xx,0.3,0.75),0.3)
		wheel(parent,Vector3(0,0.3,-0.95),0.3)
	else:
		var w := 2.4 if kind==4 else 1.7
		var l := 7.0 if kind==4 else (4.3 if kind==5 else 3.1 if kind==6 else 3.6)
		var h := 2.15 if kind==4 else 0.65
		var col = "dfa356" if kind==4 else "729ca9" if kind==5 else "cb876b" if kind==6 else "e2b65c"
		if parent==body and paint>0:
			col = paint_colors[paint]
		part(parent,Vector3(w,h,l),Vector3(0,0.4+h/2,0),col)
		if kind==4:
			for zz in range(-3,4):
				part(parent,Vector3(w+0.02,0.75,0.72),Vector3(0,2.05,zz*0.92),"34505a")
		else:
			var cabin_z := -0.65 if kind==5 else 0.1
			part(parent,Vector3(1.45,0.55,1.45 if kind==6 else 1.65),Vector3(0,1.29,cabin_z),"34505a")
			part(parent,Vector3(1.5,0.1,1.5 if kind==6 else 1.7),Vector3(0,1.6,cabin_z),col)
			if kind==5:
				part(parent,Vector3(1.4,0.08,1.35),Vector3(0,1.08,1.35),"455c56")
		for xx in [-1,1]:
			for zz in [-1,1]:
				wheel(parent,Vector3(xx*w*0.48,0.32,zz*l*0.32),0.32)

func wheel(parent: Node3D, at: Vector3, radius: float):
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.22
	mesh.radial_segments = 10
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = material_for("303b39")
	item.rotation.z = PI/2
	item.position = at
	parent.add_child(item)

func build_player():
	for child in body.get_children():
		child.queue_free()
	if driving:
		make_vehicle(body,player_kind())
	else:
		part(body,Vector3(0.45,0.9,0.35),Vector3(0,1.0,0),"d29560")
		part(body,Vector3(0.3,0.3,0.3),Vector3(0,1.65,0),"a87752")
		part(body,Vector3(0.32,0.65,0.3),Vector3(0,0.33,0),"465451")

var parked: Node3D
var parked_pos := Vector3.ZERO
var parked_heading := 0.0

func _process(delta: float):
	if is_instance_valid(mini_map) and not paused_game:
		mini_map_elapsed += delta
		if mini_map_elapsed >= 0.1:
			mini_map_elapsed = 0.0
			update_mini_map()
	if paused_game or delta <= 0:
		return
	var ms := delta * 1000.0
	session_frames += 1
	if ms > 33.34:
		session_slow_frames += 1
	session_worst_ms = maxf(session_worst_ms, ms)
	if performance_visible:
		frame_times.append(ms)
		if frame_times.size() > 120:
			frame_times.pop_front()
		sample_elapsed += delta
		if sample_elapsed >= 0.5:
			sample_elapsed = 0.0
			var total := 0.0
			var worst := 0.0
			for duration in frame_times:
				total += duration
				worst = maxf(worst, duration)
			var mean := total / maxf(1.0, frame_times.size())
			performance_label.text = "FPS %.1f | %.1f ms | max %.1f ms" % [1000.0 / maxf(mean, 0.01), mean, worst]

func update_mini_map():
	if not is_instance_valid(mini_map):
		return
	mini_map.world_position = pos
	mini_map.yaw = heading
	mini_map.route = guide_path
	var nearest_distance := 90.0
	var location := "গ্রামের সড়ক"
	if pos.z>580:
		location = "শহরের বাজার এলাকা"
	elif pos.z < -700:
		location = "ঘাটের পথ"
	for place in places:
		var distance: float = pos.distance_to(place.pos)
		if distance<nearest_distance:
			nearest_distance = distance
			location = place.name
	mini_map.location_name = location
	mini_map.destination_distance = -1.0
	if active_trip>=0 and trip_step<trip_routes[active_trip][1].size():
		mini_map.destination_distance = pos.distance_to(places[trip_routes[active_trip][1][trip_step]].pos)
	mini_map.queue_redraw()

func toggle_performance():
	performance_visible = not performance_visible
	performance_label.visible = performance_visible
	frame_times.clear()
	sample_elapsed = 0.0

func open_diagnostics():
	panel_start("পরীক্ষার তথ্য")
	var slow_percent := 100.0 * session_slow_frames / maxf(1.0, session_frames)
	menu_box.add_child(make_label("ফ্রেম %d | ৩৩.৩ ms-এর বেশি %.1f%%" % [session_frames, slow_percent], 19))
	menu_box.add_child(make_label("সর্বোচ্চ ফ্রেম সময় %.1f ms | টাচ %d" % [session_worst_ms, touch_presses], 19))
	menu_box.add_child(make_button("FPS দেখান / লুকান", func(): toggle_performance(); close_menu()))
	menu_box.add_child(make_button("পরিমাপ আবার শুরু", func():
		session_frames = 0
		session_slow_frames = 0
		session_worst_ms = 0.0
		touch_presses = 0
		frame_times.clear()
		open_diagnostics()))
	add_close()

func open_playtest_notes():
	panel_start("খেলার মতামত")
	menu_box.add_child(make_label("টাচ, মানচিত্র বা খেলার সমস্যা লিখুন। ব্যক্তিগত তথ্য দেবেন না।",18))
	var note := TextEdit.new()
	note.custom_minimum_size = Vector2(480,130)
	note.placeholder_text = "আপনার মতামত"
	menu_box.add_child(note)
	menu_box.add_child(make_button("মতামত সংরক্ষণ",func():
		if note.text.strip_edges().is_empty():
			return
		if save_playtest_note(note.text.strip_edges()):
			close_menu()
			notify("মতামত সংরক্ষিত হয়েছে")
		else:
			notify("সংরক্ষণ করা যায়নি")))
	add_close()

func save_playtest_note(note: String) -> bool:
	const NOTES_PATH := "user://playtest_notes.json"
	var notes: Array = []
	if FileAccess.file_exists(NOTES_PATH):
		var existing = JSON.parse_string(FileAccess.get_file_as_string(NOTES_PATH))
		if typeof(existing)==TYPE_ARRAY:
			notes = existing
		else:
			return false
	notes.append({"date":Time.get_datetime_string_from_system(),"note":note.left(1000),
		"frames":session_frames,"slow_frames":session_slow_frames,"worst_ms":session_worst_ms,
		"touch_presses":touch_presses,"completed_trips":completed_trips.size()})
	var file := FileAccess.open(NOTES_PATH,FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(JSON.stringify(notes))
	return true

func _physics_process(delta):
	if not paused_game:
		if active_trip>=0:
			var route: Array = trip_routes[active_trip][1]
			var destination: Vector3 = places[route[trip_step]].pos
			if pos.distance_to(destination)<25 and trip_kind()=="drive":
				advance_trip()
			guide_timer -= delta
			if active_trip>=0 and guide_timer<=0:
				guide_timer = 1.0
				update_guide(places[trip_routes[active_trip][1][trip_step]].pos)
		pedestrian_time += delta
		for item in pedestrians:
			var person: Node3D = item.node
			var origin: Vector3 = item.origin
			var phase: float = pedestrian_time*0.24 + float(item.phase)
			if item.cross:
				var crossing := sin(phase*0.7)
				if abs(float(item.cross_x))<12:
					person.position = Vector3(crossing*11,0,float(item.cross_z)+12)
					person.rotation.y = -PI/2 if cos(phase*0.7)>0 else PI/2
				else:
					person.position = Vector3(float(item.cross_x),0,float(item.cross_z)+crossing*11)
					person.rotation.y = PI if cos(phase*0.7)>0 else 0
			else:
				person.position.z = origin.z + sin(phase)*3.0
				person.rotation.y = 0 if cos(phase)<0 else PI
		var throttle := -joystick.axis.y
		var steer := joystick.axis.x
		if pressed("forward"): throttle = maxf(throttle,1.0)
		if pressed("back"): throttle = minf(throttle,-1.0)
		if pressed("right"): steer = maxf(steer,1.0)
		if pressed("left"): steer = minf(steer,-1.0)
		if not driving and joystick.is_touching and joystick.axis.length() > 0.08:
			var target_heading := joystick_reference_yaw-atan2(joystick.axis.x,-joystick.axis.y)
			heading = lerp_angle(heading,target_heading,1.0-exp(-delta*14.0))
			orbit = joystick_reference_yaw-heading
			throttle = joystick.axis.length()
			steer = 0.0
		var maximum: float = [13.0,18.0,11.5,14.5][vehicle_variant] if driving else 3.5
		var acceleration: float = [7.5,10.0,6.0,8.0][vehicle_variant] if driving else 8.0
		var braking: float = [22.0,16.0,16.0,24.0][vehicle_variant] if driving else 12.0
		var rolling_drag: float = [1.7,1.2,1.9,2.1][vehicle_variant] if driving else 7.0
		if throttle==0:
			velocity = move_toward(velocity,0.0,rolling_drag*delta)
		elif abs(velocity)>0.15 and sign(velocity)!=sign(throttle):
			velocity = move_toward(velocity,0.0,braking*delta)
		else:
			var target_speed := throttle*maximum*(0.45 if throttle<0 and driving else 1.0)
			velocity = move_toward(velocity,target_speed,acceleration*delta)
		if driving:
			var speed_grip := clampf(abs(velocity)/2.5,0.0,1.0)
			heading -= steer*delta*[1.0,1.5,0.72,1.12][vehicle_variant]*speed_grip*sign(velocity)
		else:
			heading -= steer * delta * 2.3
		var direction := Vector3(-sin(heading),0,-cos(heading))
		var half_width := (0.48 if bike else 0.85) if driving else 0.3
		var half_length := 0.3
		if driving:
			half_length = 1.0 if bike else [1.8,0.95,2.15,1.55][vehicle_variant]
		var motion := direction*velocity*delta
		impact_cooldown = maxf(0.0,impact_cooldown-delta)
		move_vehicle_safely(motion,half_width,half_length)
		save_timer += delta
		if save_timer > 10:
			save_timer = 0
			save_progress()
		if pos.z > -850 and abs(pos.x)<8 and abs(pos.z-470)<3 and not last_checkpoint:
			last_checkpoint = true
			notify("চেকপোস্ট · ধীরে এগিয়ে যান")
		if abs(pos.z-470)>12:
			last_checkpoint = false
	player.position = pos
	player.rotation.y = heading
	if is_instance_valid(engine_audio) and engine_audio.playing:
		engine_audio.volume_db = linear_to_db(max(0.001,volume*(0.08+abs(velocity)/18.0)*0.35)) if driving and not paused_game else -60.0
		engine_audio.pitch_scale = (1.15 if bike else 0.85) + abs(velocity)*0.025
	# Use a spatial grid to limit nearby vehicle and pedestrian checks.
	var occupied: Dictionary = {}
	var people_grid: Dictionary = {}
	for item in traffic:
		var node: Node3D = item.node
		var cell := traffic_cell(node.position)
		if not occupied.has(cell):
			occupied[cell] = []
		occupied[cell].append(node)
	for item in pedestrians:
		var person: Node3D = item.node
		var cell := traffic_cell(person.position)
		if not people_grid.has(cell):
			people_grid[cell] = []
		people_grid[cell].append(person)
	for i in range(traffic.size()):
		var item: Dictionary = traffic[i]
		var node: Node3D = item.node
		var phase: float = item.t
		var sample := route_sample(phase, i%4!=0, i)
		var ahead := route_sample(phase+7.0, i%4!=0, i)
		var blocked := false
		if not paused_game:
			var forward: Vector3 = ahead[1]
			if pos.distance_to(ahead[0])<4.0:
				blocked = true
			var center := traffic_cell(ahead[0])
			for cx in range(-1,2):
				for cz in range(-1,2):
					var cell := center+Vector2i(cx,cz)
					for other in occupied.get(cell,[]):
						if other==node:
							continue
						var offset: Vector3 = other.position-node.position
						var ahead_distance := offset.dot(forward)
						var lateral := (offset-forward*ahead_distance).length()
						if (ahead_distance>0 and ahead_distance<10 and lateral<2.5) or ahead[0].distance_to(other.position)<3.8:
							blocked = true
					for person in people_grid.get(cell,[]):
						if ahead[0].distance_to(person.position)<3.2:
							blocked = true
			var target_speed := 0.0 if blocked else 5.0+float(item.kind)*0.65
			item.speed = move_toward(float(item.speed),target_speed,delta*(12.0 if blocked else 2.0))
			if not blocked:
				item.t = phase + delta * float(item.speed)
		node.position = sample[0]
		node.visible = node.position.distance_to(pos)<110
		var direction: Vector3 = sample[1]
		node.rotation.y = atan2(-direction.x,-direction.z)
	update_camera(delta)
	for i in range(boats.size()):
		var boat: Node3D = boats[i].node
		var origin: Vector3 = boats[i].origin
		boat.position.x = origin.x + sin(pedestrian_time*0.035+i)*18
		boat.position.y = origin.y + sin(pedestrian_time*0.9+i)*0.035
	for item in pedestrians:
		var person: Node3D = item.node
		person.visible = person.position.distance_to(pos)<90
	status.text = "Pathghat · লক্ষ্মীপুর    |    %s    |    %d km/h    |    %d/%d" % [
		("মোটরসাইকেল" if bike else "গাড়ি") if driving else "পায়ে হাঁটা",
		roundi(abs(velocity)*3.6),discovered.size(),places.size()]
	if active_trip>=0:
		var goal: Vector3 = places[trip_routes[active_trip][1][trip_step]].pos
		guide_label.text = "%s · %s · %d m" % [trip_routes[active_trip][0],places[trip_routes[active_trip][1][trip_step]].name,roundi(pos.distance_to(goal))]
		if trip_kind()=="photo":
			guide_label.text += " · ছবি: "+["সকাল","দিন","সন্ধ্যা"][trip_routes[active_trip][3]]
		guide_label.visible = true
		trip_action.visible = trip_kind()=="delivery" and pos.distance_to(goal)<25 and abs(velocity)<1
		trip_action.text = "মাল নিন" if trip_step==0 else "পৌঁছে দিন"
	else:
		guide_label.visible = false
		trip_action.visible = false

func pressed(key: String) -> bool:
	if held.get(key,false):
		return true
	match key:
		"forward": return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
		"back": return Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
		"left": return Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
		"right": return Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	return false

func update_camera(delta: float):
	var yaw := heading + orbit
	var behind := Vector3(sin(yaw),0,cos(yaw))
	var distance := 7.0 if driving else 4.0
	var target := pos + behind * distance + Vector3.UP * (3.2+pitch*5.0)
	var focus := pos+Vector3.UP*1.5
	var camera_bounds := AABB(focus,target-focus).abs().grow(0.5)
	for obstacle in nearby_obstacles(camera_bounds):
		var hit = obstacle.intersects_segment(focus,target)
		if hit != null and hit is Vector3:
			target = hit + (focus-hit).normalized()*0.35
	if not camera_ready:
		camera.position = target
		camera_ready = true
	else:
		camera.position = camera.position.lerp(target,1.0-exp(-delta*8.0))
	camera.look_at(pos + Vector3(0,1.1,0) - behind*1.5,Vector3.UP)

func toggle_walk():
	if paused_game:
		return
	if driving:
		parked_pos = pos
		parked_heading = heading
		parked = Node3D.new()
		add_child(parked)
		parked.position = pos
		parked.rotation.y = heading
		make_vehicle(parked,player_kind())
		pos.x += cos(heading)*2.5
		pos.z -= sin(heading)*2.5
		driving = false
	else:
		if is_instance_valid(parked) and pos.distance_to(parked_pos)>6:
			notify("গাড়ির কাছে যান")
			return
		if is_instance_valid(parked):
			pos = parked_pos
			heading = parked_heading
			parked.queue_free()
			parked = null
		driving = true
	velocity = 0
	build_player()
	save_progress()

func player_kind() -> int:
	return [0,1,5,6][vehicle_variant]

func select_vehicle(use_bike: bool, variant: int = 0):
	if is_instance_valid(parked):
		parked.queue_free()
		parked = null
	bike = use_bike
	vehicle_variant = 1 if use_bike else clampi(variant,0,3)
	driving = true
	velocity = 0
	build_player()
	close_menu()
	save_progress()

func _unhandled_input(event):
	if event is InputEventScreenDrag and not paused_game and not control_fingers.has(event.index):
		var drag_orbit_delta := -event.relative.x*0.006
		orbit += drag_orbit_delta
		if joystick.is_touching: joystick_reference_yaw += drag_orbit_delta
		pitch = clamp(pitch + event.relative.y*0.002,0.0,0.7)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not paused_game:
		var mouse_orbit_delta := -event.relative.x*0.006
		orbit += mouse_orbit_delta
		if joystick.is_touching: joystick_reference_yaw += mouse_orbit_delta
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E: toggle_walk()
			KEY_P: open_photo()
			KEY_ESCAPE:
				if paused_game: close_menu()
				else: open_menu()

func set_light():
	match lighting:
		0:
			sun.light_color = Color("ffe0af")
			sun.light_energy = 1.0
			sun.rotation_degrees = Vector3(-32,-35,0)
		1:
			sun.light_color = Color("fff3dc")
			sun.light_energy = 1.1
			sun.rotation_degrees = Vector3(-52,-32,0)
		2:
			sun.light_color = Color("ffc18f")
			sun.light_energy = 0.85
			sun.rotation_degrees = Vector3(-23,35,0)

func make_label(t: String, size: int = 22) -> Label:
	var label := Label.new()
	label.text = t
	label.add_theme_font_override("font",font)
	label.add_theme_font_size_override("font_size",roundi(size*text_scale))
	return label

func make_button(t: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = t
	button.add_theme_font_override("font",font)
	button.add_theme_font_size_override("font_size",roundi(22*text_scale))
	button.custom_minimum_size = Vector2(90,48)
	button.pressed.connect(action)
	return button

func place_control(node: Control, anchor: Vector2, offset: Vector2, size: Vector2):
	controls.add_child(node)
	node.anchor_left = anchor.x
	node.anchor_right = anchor.x
	node.anchor_top = anchor.y
	node.anchor_bottom = anchor.y
	node.offset_left = offset.x
	node.offset_top = offset.y
	node.offset_right = offset.x+size.x
	node.offset_bottom = offset.y+size.y

func resize_joystick():
	var viewport_size := get_viewport().get_visible_rect().size
	var diameter := clampf(minf(viewport_size.x,viewport_size.y)*0.27,136.0,184.0)
	joystick.offset_left = 20
	joystick.offset_top = -diameter-20
	joystick.offset_right = 20+diameter
	joystick.offset_bottom = -20

func build_ui():
	add_child(hud)
	hud.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	performance_label.add_theme_font_override("font",font)
	performance_label.add_theme_font_size_override("font_size",18)
	performance_label.add_theme_color_override("font_outline_color",Color("17363a"))
	performance_label.add_theme_constant_override("outline_size",5)
	performance_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_control(performance_label,Vector2(0,1),Vector2(18,-115),Vector2(450,30))
	performance_label.visible = false
	status.add_theme_font_override("font",font)
	status.add_theme_font_size_override("font_size",24)
	status.add_theme_color_override("font_outline_color",Color("17363a"))
	status.add_theme_constant_override("outline_size",6)
	place_control(status,Vector2.ZERO,Vector2(18,12),Vector2(760,45))
	guide_label.add_theme_font_override("font",font)
	guide_label.add_theme_font_size_override("font_size",20)
	guide_label.add_theme_color_override("font_outline_color",Color("17363a"))
	guide_label.add_theme_constant_override("outline_size",6)
	place_control(guide_label,Vector2.ZERO,Vector2(18,52),Vector2(760,35))
	guide_label.visible = false
	trip_action.text = "পৌঁছে দিন"
	trip_action.add_theme_font_override("font",font)
	trip_action.add_theme_font_size_override("font_size",22)
	trip_action.pressed.connect(deliver_item)
	place_control(trip_action,Vector2(0.5,1),Vector2(-80,-85),Vector2(160,55))
	trip_action.visible = false
	var menu_button := make_button("☰",open_menu)
	menu_button.custom_minimum_size = Vector2(60,48)
	place_control(menu_button,Vector2.RIGHT,Vector2(-75,10),Vector2(60,48))
	place_control(make_button("গাড়ি / হাঁটা",toggle_walk),Vector2.RIGHT,Vector2(-180,68),Vector2(165,48))
	place_control(make_button("ছবি",open_photo),Vector2.RIGHT,Vector2(-180,122),Vector2(165,48))
	place_control(make_button("মানচিত্র",open_map),Vector2.RIGHT,Vector2(-180,176),Vector2(165,48))
	joystick = VirtualJoystick.new()
	joystick.name = "VirtualJoystick"
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	place_control(joystick,Vector2(0,1),Vector2(20,-204),Vector2(184,184))
	get_viewport().size_changed.connect(resize_joystick)
	resize_joystick()
	mini_map = preload("res://minimap.gd").new()
	mini_map.places = places
	mini_map.cross_roads = CROSS_ROADS
	mini_map.map_font = font
	mini_map.map_requested.connect(open_map)
	place_control(mini_map,Vector2.RIGHT,Vector2(-370,12),Vector2(170,145))
	update_mini_map()
	hud.add_child(overlay)
	overlay.color = Color(0.04,0.13,0.15,0.93)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false

func clear_overlay():
	for child in overlay.get_children():
		overlay.remove_child(child)
		child.queue_free()

func panel_start(title: String):
	map_open = false
	paused_game = true
	held.clear()
	reset_joystick()
	control_fingers.clear()
	clear_overlay()
	overlay.visible = true
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(550,470)
	center.add_child(scroll)
	menu_box = VBoxContainer.new()
	menu_box.custom_minimum_size = Vector2(525,0)
	menu_box.add_theme_constant_override("separation",12)
	scroll.add_child(menu_box)
	menu_box.add_child(make_label(title,32))

func close_menu():
	map_open = false
	hud.visible = true
	if is_instance_valid(photo_bar) and not photo_bar.is_queued_for_deletion():
		photo_bar.queue_free()
	photo_bar = null
	overlay.visible = false
	paused_game = false
	held.clear()
	reset_joystick()
	control_fingers.clear()

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			if paused_game: return
			touch_presses += 1
			if joystick_touch_id < 0 and joystick.get_global_rect().has_point(event.position):
				joystick_touch_id = event.index
				joystick_reference_yaw = heading+orbit
				control_fingers[event.index] = true
				joystick.set_pointer_from_screen(event.position)
				get_viewport().set_input_as_handled()
		elif event.index == joystick_touch_id:
			joystick.release_stick()
			joystick_touch_id = -1
			control_fingers.erase(event.index)
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == joystick_touch_id:
		joystick.set_pointer_from_screen(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and not paused_game and joystick.get_global_rect().has_point(event.position):
			joystick_mouse_active = true
			joystick_reference_yaw = heading+orbit
			joystick.set_pointer_from_screen(event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and joystick_mouse_active:
			joystick_mouse_active = false
			joystick.release_stick()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and joystick_mouse_active:
		joystick.set_pointer_from_screen(event.position)
		get_viewport().set_input_as_handled()

func reset_joystick():
	if is_instance_valid(joystick):
		joystick.release_stick(true)
	joystick_touch_id = -1
	joystick_mouse_active = false

func add_close():
	menu_box.add_child(make_button("বন্ধ করুন",close_menu))

func show_intro():
	panel_start("Pathghat Bangladesh")
	menu_box.add_child(make_label("লক্ষ্মীপুর অনুপ্রাণিত অনুসন্ধান অঞ্চল",22))
	menu_box.add_child(make_label("WASD / তীরচিহ্ন দিয়ে চলুন। E দিয়ে নামুন বা উঠুন। P দিয়ে ছবি তুলুন।",20))
	menu_box.add_child(make_button("খেলা শুরু করুন",finish_intro))

func finish_intro():
	tutorial_done = true
	save_progress()
	close_menu()

func open_menu():
	panel_start("বিরতি ও সেটিংস")
	menu_box.add_child(make_button("গাড়ি নির্বাচন",func(): select_vehicle(false)))
	menu_box.add_child(make_button("মোটরসাইকেল নির্বাচন",func(): select_vehicle(true)))
	menu_box.add_child(make_button("পিকআপ নির্বাচন",func(): select_vehicle(false,2)))
	menu_box.add_child(make_button("ছোট গাড়ি নির্বাচন",func(): select_vehicle(false,3)))
	menu_box.add_child(make_button("ছবির অ্যালবাম",open_album))
	menu_box.add_child(make_button("ছবির জার্নাল",open_journal))
	menu_box.add_child(make_button("ভৌগোলিক তথ্য মানচিত্র",func(): save_progress(); get_tree().change_scene_to_file("res://atlas.tscn")))
	menu_box.add_child(make_button("N809 ভৌগোলিক পথে চালান",func():
		save_progress()
		get_tree().change_scene_to_file("res://corridor.tscn")))
	menu_box.add_child(make_button("ভ্রমণসূচি",open_trips))
	menu_box.add_child(make_button("গাড়ির রং",open_paints))
	menu_box.add_child(make_button("পরীক্ষার তথ্য ও FPS",open_diagnostics))
	menu_box.add_child(make_button("খেলার মতামত",open_playtest_notes))
	menu_box.add_child(make_button("নিয়ন্ত্রণ দেখুন",show_intro))
	menu_box.add_child(make_button("আলো পরিবর্তন",func(): lighting = (lighting+1)%3; set_light(); save_progress()))
	menu_box.add_child(make_button("গ্রাফিক্স পরিবর্তন",func(): quality = 1-quality; apply_quality()))
	menu_box.add_child(make_button("লেখার আকার পরিবর্তন",func():
		text_scale = 1.25 if text_scale<1.2 else 1.0
		open_menu()))
	menu_box.add_child(make_label("শব্দের মাত্রা"))
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 1
	slider.step = 0.05
	slider.value = volume
	slider.value_changed.connect(func(v):
		volume = v
		ambience.volume_db = linear_to_db(max(0.001,volume*0.25))
		save_progress())
	menu_box.add_child(slider)
	menu_box.add_child(make_button("নিরাপদ স্থানে ফিরুন",reset_position))
	add_close()

func apply_quality():
	get_viewport().scaling_3d_scale = 0.75 if quality == 0 else 1.0
	sun.shadow_enabled = quality != 0

func reset_position():
	if is_instance_valid(parked):
		parked.queue_free()
		parked = null
	pos = Vector3(-3,0,840)
	heading = 0
	velocity = 0
	driving = true
	build_player()
	close_menu()
	save_progress()

func notify(text: String):
	var note := make_label(text,24)
	note.add_theme_color_override("font_outline_color",Color("17363a"))
	note.add_theme_constant_override("outline_size",6)
	place_control(note,Vector2(0.5,0),Vector2(-170,65),Vector2(340,40))
	get_tree().create_timer(2.5).timeout.connect(note.queue_free)

func open_photo():
	if paused_game:
		return
	panel_start("ছবি মোড")
	menu_box.add_child(make_label("দৃশ্য সাজাতে ক্যামেরা ঘোরান।",20))
	var slider := HSlider.new()
	slider.min_value = -1.5
	slider.max_value = 1.5
	slider.step = 0.05
	slider.value = orbit
	slider.value_changed.connect(func(v): orbit = v)
	menu_box.add_child(slider)
	menu_box.add_child(make_button("দৃশ্য দেখুন",func(): overlay.visible = false; hud.visible = false; photo_preview()))
	menu_box.add_child(make_button("ছবি সংরক্ষণ",capture_photo))
	add_close()

func photo_preview():
	var bar := CanvasLayer.new()
	photo_bar = bar
	bar.layer = 10
	add_child(bar)
	var button := make_button("ছবি তুলুন",func():
		bar.queue_free()
		hud.visible = true
		capture_photo())
	bar.add_child(button)
	button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	button.position -= Vector2(90,60)
	var back := make_button("ফিরুন",func():
		bar.queue_free()
		hud.visible = true
		open_photo_again())
	bar.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	back.position += Vector2(12,-60)

func open_photo_again():
	paused_game = false
	open_photo()

func capture_photo():
	if album.size()>=50:
		hud.visible = true
		close_menu()
		notify("অ্যালবামের ৫০ ছবির সীমা পূর্ণ")
		return
	overlay.visible = false
	hud.visible = false
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(PHOTO_DIR)
	var filename := "%s_%s.png" % [int(Time.get_unix_time_from_system()),Time.get_ticks_usec()]
	if image != null and not image.is_empty() and image.save_png(PHOTO_DIR+"/"+filename)==OK:
		album.append(filename)
		var place_name := "অনুসন্ধান অঞ্চল"
		for i in range(places.size()):
			if pos.distance_to(places[i].pos)<35:
				discovered[str(i)] = true
				place_name = places[i].name
				break
		photo_metadata[filename] = {"place":place_name,"district":"লক্ষ্মীপুর","light":["সকাল","দিন","সন্ধ্যা"][lighting],"date":Time.get_date_string_from_system()}
		if photo_matches_trip():
			advance_trip()
		save_progress()
		hud.visible = true
		close_menu()
		notify("ছবি সংরক্ষিত")
	else:
		hud.visible = true
		close_menu()
		notify("ছবি সংরক্ষণ করা যায়নি")

func open_journal():
	panel_start("ছবির জার্নাল")
	for i in range(places.size()):
		menu_box.add_child(make_label(("✓ " if discovered.has(str(i)) else "○ ")+places[i].name))
	add_close()

func open_album():
	panel_start("ছবির অ্যালবাম")
	if album.is_empty():
		menu_box.add_child(make_label("এখনও কোনো ছবি নেই।"))
	for filename in album:
		var image := Image.load_from_file(PHOTO_DIR+"/"+filename)
		if image != null:
			var thumb := TextureRect.new()
			thumb.texture = ImageTexture.create_from_image(image)
			thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			thumb.custom_minimum_size = Vector2(480,230)
			menu_box.add_child(thumb)
			var meta: Dictionary = photo_metadata.get(filename,{})
			menu_box.add_child(make_label("%s · %s · %s" % [meta.get("place","লক্ষ্মীপুর"),meta.get("light",""),meta.get("date","")],18))
			menu_box.add_child(make_button("ছবি মুছুন",confirm_delete.bind(filename)))
	add_close()

func confirm_delete(filename: String):
	panel_start("ছবিটি মুছবেন?")
	menu_box.add_child(make_button("হ্যাঁ, মুছুন",delete_photo.bind(filename)))
	menu_box.add_child(make_button("ফিরুন",open_album))

func delete_photo(filename: String):
	if filename in album and filename == filename.get_file() and filename.ends_with(".png"):
		DirAccess.remove_absolute(PHOTO_DIR+"/"+filename)
		album.erase(filename)
		photo_metadata.erase(filename)
		save_progress()
	open_album()

func open_map():
	panel_start("এলাকার মানচিত্র")
	map_open = true
	var map_view := DistrictMap.new()
	map_view.places = places
	map_view.player_pos = pos
	map_view.path = guide_path
	map_view.custom_minimum_size = Vector2(510,340)
	menu_box.add_child(map_view)
	menu_box.add_child(make_label("হলুদ · দর্শনীয় স্থান   নীল · আপনার অবস্থান",18))
	menu_box.add_child(make_label("গেমের মানচিত্র সংকুচিত ও কাল্পনিক সড়ক বিন্যাস। বাস্তব স্থানাঙ্কের জন্য নিচের রেফারেন্স দেখুন।",18))
	menu_box.add_child(make_label("দালাল বাজার জমিদার বাড়ি · 22.9683, 90.8044\nমজু চৌধুরীর হাট · 22.87389, 90.78389",18))
	add_close()
	var back := make_button("← খেলায় ফিরুন",close_menu)
	back.custom_minimum_size = Vector2(185,48)
	overlay.add_child(back)
	back.anchor_left = 1
	back.anchor_right = 1
	back.offset_left = -201
	back.offset_right = -16
	back.offset_top = 12
	back.offset_bottom = 60

class DistrictMap extends Control:
	var places: Array
	var player_pos: Vector3
	var path: PackedVector2Array
	func point(v: Vector3) -> Vector2:
		return Vector2(255+v.x*0.70,165+v.z*0.16)
	func _draw():
		draw_rect(Rect2(0,0,510,340),Color("83a96d"))
		draw_rect(Rect2(0,23,510,18),Color("539eaa"))
		draw_line(point(Vector3(0,0,-850)),point(Vector3(0,0,950)),Color("555f5c"),8)
		for z in CROSS_ROADS:
			draw_line(point(Vector3(-330,0,z)),point(Vector3(330,0,z)),Color("555f5c"),6)
		for x in [-300,300]:
			draw_line(point(Vector3(x,0,-850)),point(Vector3(x,0,950)),Color("555f5c"),5)
		for p in places:
			draw_circle(point(p.pos),5,Color("f3d365"))
		for i in range(maxi(0,path.size()-1)):
			draw_line(point(Vector3(path[i].x,0,path[i].y)),point(Vector3(path[i+1].x,0,path[i+1].y)),Color("ed9c38"),3)
		draw_circle(point(player_pos),6,Color("205dc0"))

func save_progress():
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version":1,"x":pos.x,"z":pos.z,"heading":heading,"bike":bike,"variant":vehicle_variant,"discovered":discovered,"album":album,"photo_metadata":photo_metadata,"tutorial_done":tutorial_done,"light":lighting,"quality":quality,"volume":volume,"text_scale":text_scale,"trip":active_trip,"step":trip_step,"completed":completed_trips,"paint":paint}))

func load_progress():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(data)!=TYPE_DICTIONARY or data.get("version",0)!=1:
		return
	pos = Vector3(clamp(float(data.get("x",-3)),-324,324),0,clamp(float(data.get("z",840)),-844,939))
	heading = float(data.get("heading",0))
	bike = bool(data.get("bike",false))
	vehicle_variant = clampi(int(data.get("variant",1 if bike else 0)),0,3)
	bike = vehicle_variant==1
	discovered = data.get("discovered",{})
	album = data.get("album",[])
	photo_metadata = data.get("photo_metadata",{})
	tutorial_done = bool(data.get("tutorial_done",false))
	active_trip = clampi(int(data.get("trip",-1)),-1,trip_routes.size()-1)
	trip_step = int(data.get("step",0))
	if active_trip>=0:
		trip_step = clampi(trip_step,0,trip_routes[active_trip][1].size()-1)
	completed_trips = data.get("completed",{})
	paint = clampi(int(data.get("paint",0)),0,3)
	lighting = clampi(int(data.get("light",1)),0,2)
	quality = clampi(int(data.get("quality",1)),0,1)
	volume = clamp(float(data.get("volume",0.65)),0.0,1.0)
	text_scale = clamp(float(data.get("text_scale",1.0)),1.0,1.25)
	build_player()
	apply_quality()


func route_sample(distance: float, local: bool, route_id: int = 0) -> Array:
	var points: Array
	if local:
		var pairs = [[100,-200],[300,100],[480,300],[650,480],[-200,-480],[-480,-700],[760,650],[-20,-200]]
		var pair = pairs[route_id%pairs.size()]
		var top: float = pair[0]
		var bottom: float = pair[1]
		var side: float = 300.0 if route_id%3 else -300.0
		if side>0:
			points = [Vector3(-3,0,top+3),Vector3(-3,0,bottom-3),Vector3(303,0,bottom-3),Vector3(303,0,top+3),Vector3(-3,0,top+3)]
		else:
			points = [Vector3(-3,0,top+3),Vector3(-3,0,bottom+3),Vector3(-297,0,bottom+3),Vector3(-297,0,top-3),Vector3(-3,0,top-3),Vector3(-3,0,top+3)]
	else:
		points = [Vector3(-3,0,925),Vector3(-3,0,-839),Vector3(3,0,-839),Vector3(3,0,925),Vector3(-3,0,925)]
	var total := 0.0
	for i in range(points.size()-1):
		total += points[i].distance_to(points[i+1])
	var remaining := fposmod(distance,total)
	for i in range(points.size()-1):
		var length: float = points[i].distance_to(points[i+1])
		if remaining<=length:
			var direction: Vector3 = (points[i+1]-points[i]).normalized()
			return [points[i]+direction*remaining,direction]
		remaining -= length
	return [points[0],Vector3.FORWARD]

func near_cross(z: float, margin: float) -> bool:
	for rz in CROSS_ROADS:
		if abs(z-rz)<margin:
			return true
	return false

func build_audio():
	var rate := 22050
	var count := rate*2
	var motor := PackedByteArray()
	var nature := PackedByteArray()
	motor.resize(count*2)
	nature.resize(count*2)
	var noise := RandomNumberGenerator.new()
	noise.seed = 123
	var wind := 0.0
	for i in range(count):
		var t := float(i)/rate
		var engine_wave := sin(TAU*55*t)*0.40 + sin(TAU*110*t)*0.21 + sin(TAU*165*t)*0.10
		motor.encode_s16(i*2,int(engine_wave*22000))
		wind = wind*0.965 + noise.randf_range(-1,1)*0.035
		var pulse := pow(max(0.0,sin(TAU*1.5*t)),18)
		var bird := sin(TAU*(1600*t+90*sin(TAU*4*t)))*pulse*0.07
		nature.encode_s16(i*2,int(clamp(wind*0.75+bird,-1,1)*25000))
	var motor_stream := AudioStreamWAV.new()
	motor_stream.format = AudioStreamWAV.FORMAT_16_BITS
	motor_stream.mix_rate = rate
	motor_stream.data = motor
	motor_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	motor_stream.loop_end = count
	engine_audio.stream = motor_stream
	engine_audio.volume_db = -25
	add_child(engine_audio)
	if DisplayServer.get_name() != "headless":
		engine_audio.play()
	var nature_stream := AudioStreamWAV.new()
	nature_stream.format = AudioStreamWAV.FORMAT_16_BITS
	nature_stream.mix_rate = rate
	nature_stream.data = nature
	nature_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	nature_stream.loop_end = count
	ambience.stream = nature_stream
	ambience.volume_db = linear_to_db(max(0.001,volume*0.25))
	add_child(ambience)
	if DisplayServer.get_name() != "headless":
		ambience.play()

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		if paused_game:
			close_menu()
		else:
			open_menu()
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if is_node_ready():
			held.clear()
			reset_joystick()
			control_fingers.clear()
			save_progress()
			paused_game = true
			if is_instance_valid(overlay):
				overlay.visible = true
				if is_instance_valid(menu_box):
					panel_start("বিরতি")
					add_close()

func _exit_tree():
	if is_instance_valid(engine_audio):
		engine_audio.stop()
		engine_audio.stream = null
	if is_instance_valid(ambience):
		ambience.stop()
		ambience.stream = null
func add_rural_roofs():
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vertices = [
		Vector3(-0.5,0,-0.5),Vector3(0,1,-0.5),Vector3(0,1,0.5),
		Vector3(-0.5,0,-0.5),Vector3(0,1,0.5),Vector3(-0.5,0,0.5),
		Vector3(0,1,-0.5),Vector3(0.5,0,-0.5),Vector3(0.5,0,0.5),
		Vector3(0,1,-0.5),Vector3(0.5,0,0.5),Vector3(0,1,0.5)
	]
	for v in vertices:
		surface.add_vertex(v)
	surface.generate_normals()
	var mesh := surface.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("72817b")
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0,mat)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = roof_transforms.size()
	for i in range(mm.instance_count):
		mm.set_instance_transform(i,roof_transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = mm
	add_child(instance)

var boats: Array = []

func add_boats():
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim = [Vector3(0,0,-5),Vector3(1.1,0,-3),Vector3(1.1,0,3.5),Vector3(0,0,5),Vector3(-1.1,0,3.5),Vector3(-1.1,0,-3)]
	for i in range(rim.size()):
		var a: Vector3 = rim[i]
		var b: Vector3 = rim[(i+1)%rim.size()]
		var low_a := Vector3(a.x*0.55,-0.7,a.z*0.88)
		var low_b := Vector3(b.x*0.55,-0.7,b.z*0.88)
		for v in [a,b,low_b,a,low_b,low_a,Vector3.ZERO,b,a]:
			surface.add_vertex(v)
	surface.generate_normals()
	var hull := surface.commit()
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("875f3d")
	wood.cull_mode = BaseMaterial3D.CULL_DISABLED
	hull.surface_set_material(0,wood)
	for i in range(4):
		var boat := Node3D.new()
		add_child(boat)
		boat.position = Vector3(-110+i*65,0.3,-910-i*32)
		boat.rotation.y = PI/2
		var shell := MeshInstance3D.new()
		shell.mesh = hull
		boat.add_child(shell)
		part(boat,Vector3(1.6,0.18,5.8),Vector3(0,0.14,0),"bc955a")
		part(boat,Vector3(1.5,1.3,2.8),Vector3(0,0.83,0.8),"d5c49b")
		part(boat,Vector3(1.8,0.18,3.1),Vector3(0,1.55,0.8),"597f7c")
		boats.append({"node":boat,"origin":boat.position})
func near_heritage(point: Vector3) -> bool:
	for center in heritage_centers:
		if point.distance_to(center)<23:
			return true
	return false

func add_heritage_scenes():
	# Interpretive architecture. These are original, simplified models.
	for i in range(heritage_centers.size()):
		var at: Vector3 = heritage_centers[i]
		tile(Vector3(25,0.18,17),at+Vector3(0,0.03,0),"b3a27c")
		if i<4:
			var wall := "c69a75" if i%2 else "b88768"
			tile(Vector3(19,5.8,8),at+Vector3(0,2.9,2),wall)
			tile(Vector3(20,0.42,9),at+Vector3(0,5.9,2),"957254")
			tile(Vector3(20.5,0.35,9.5),at+Vector3(0,6.3,2),"d0ac83")
			for x in range(-8,9,4):
				tile(Vector3(0.55,4.8,0.55),at+Vector3(x,2.4,-4.5),"d0ac83")
				tile(Vector3(2.0,2.6,0.12),at+Vector3(x,1.8,-2.05),"52635b")
				tile(Vector3(2.3,0.24,0.22),at+Vector3(x,3.2,-2.1),"d0ac83")
			tile(Vector3(20,0.42,3.4),at+Vector3(0,4.9,-3.6),"af805b")
		else:
			tile(Vector3(17,3.7,9),at+Vector3(0,1.85,1),"d7c6a0")
			tile(Vector3(18,0.35,10),at+Vector3(0,3.8,1),"b7aa88")
			for x in [-6,-3,0,3,6]:
				tile(Vector3(1.25,2.2,0.12),at+Vector3(x,1.5,-3.55),"687a6b")
			var dome := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 2.5
			sphere.height = 5.0
			sphere.radial_segments = 16
			sphere.rings = 8
			dome.mesh = sphere
			dome.material_override = material_for("c6b78e")
			dome.position = at+Vector3(0,4,1)
			dome.scale.y = 0.75
			add_child(dome)
			for side in [-1,1]:
				var tower := MeshInstance3D.new()
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 0.65
				cylinder.bottom_radius = 0.85
				cylinder.height = 6.2
				cylinder.radial_segments = 10
				tower.mesh = cylinder
				tower.material_override = material_for("c9b58e")
				tower.position = at+Vector3(side*7,3.1,-3)
				add_child(tower)
		var place_id: int = [4,6,9,10,13,17][i]
		sign_at(str(places[place_id].name)+"\nঅনুপ্রাণিত দৃশ্য",at+Vector3(0,8,0))



