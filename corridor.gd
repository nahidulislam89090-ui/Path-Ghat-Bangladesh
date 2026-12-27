extends Node3D

const SCALE := 0.22
const METERS_PER_DEGREE := 111320.0
const ROAD_HALF_WIDTH := 5.0
const CAR_HALF_WIDTH := 0.85
const CAR_HALF_LENGTH := 1.75
const COLLISION_CELL := 16.0
var points: Array[Vector3] = []
var cumulative: Array[float] = []
var distance := 0.0
var lateral := -1.5
var lateral_speed := 0.0
var speed := 0.0
var length := 0.0
var car := Node3D.new()
var camera := Camera3D.new()
var hud := Label.new()
var buttons: Dictionary = {}
var joystick: VirtualJoystick
var joystick_touch_id := -1
var joystick_mouse_active := false
var finished := false
var notice := ""
var notice_time := 0.0
var roadside_grid: Dictionary = {}
var edge_contact := false

func _ready():
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://n809_route.json"))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("N809 route unavailable")
		return
	var coords: Array = data.coordinates
	var origin: Array = coords[0]
	for coord in coords:
		var east := (float(coord[0])-float(origin[0]))*METERS_PER_DEGREE*cos(deg_to_rad(float(origin[1])))
		var north := (float(coord[1])-float(origin[1]))*METERS_PER_DEGREE
		points.append(Vector3(east*SCALE,0,-north*SCALE))
	cumulative.append(0.0)
	for i in range(1,points.size()):
		length += points[i].distance_to(points[i-1])
		cumulative.append(length)
	build_land()
	build_car()
	add_child(camera)
	camera.current = true
	build_controls()
	place_car(1.0)

func material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func box(size: Vector3, at: Vector3, color: Color, parent: Node3D):
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material(color)
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = at
	parent.add_child(item)

func direction_at(i: int) -> Vector3:
	var before := points[maxi(0,i-1)]
	var after := points[mini(points.size()-1,i+1)]
	return (after-before).normalized()

func collision_cell(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x/COLLISION_CELL),floori(point.z/COLLISION_CELL))

func add_roadside_obstacle(point: Vector3, radius: float):
	var cell := collision_cell(point)
	if not roadside_grid.has(cell):
		roadside_grid[cell] = []
	roadside_grid[cell].append({"position":point,"radius":radius})

func car_hits_roadside_obstacle(center: Vector3, forward: Vector3) -> bool:
	var side := Vector3(-forward.z,0,forward.x)
	var extent_x := abs(side.x)*CAR_HALF_WIDTH+abs(forward.x)*CAR_HALF_LENGTH+2.5
	var extent_z := abs(side.z)*CAR_HALF_WIDTH+abs(forward.z)*CAR_HALF_LENGTH+2.5
	var first := collision_cell(center-Vector3(extent_x,0,extent_z))
	var last := collision_cell(center+Vector3(extent_x,0,extent_z))
	for x in range(first.x,last.x+1):
		for z in range(first.y,last.y+1):
			for obstacle in roadside_grid.get(Vector2i(x,z),[]):
				var offset := Vector2(obstacle.position.x-center.x,obstacle.position.z-center.z)
				var side_offset := offset.dot(Vector2(side.x,side.z))
				var forward_offset := offset.dot(Vector2(forward.x,forward.z))
				var closest := Vector2(clampf(side_offset,-CAR_HALF_WIDTH,CAR_HALF_WIDTH),clampf(forward_offset,-CAR_HALF_LENGTH,CAR_HALF_LENGTH))
				if Vector2(side_offset,forward_offset).distance_to(closest)<=float(obstacle.radius):
					return true
	return false

func corridor_position_blocked(at_distance: float, at_lateral: float) -> bool:
	if abs(at_lateral)>ROAD_HALF_WIDTH-CAR_HALF_WIDTH-0.1:
		return true
	var state := sample(at_distance)
	var direction: Vector3 = state[1]
	var side := Vector3(-direction.z,0,direction.x)
	var center: Vector3 = state[0]+side*at_lateral
	return car_hits_roadside_obstacle(center,direction)

func ribbon(half_width: float, height: float, color: Color):
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(points.size()-1):
		var da := direction_at(i)
		var db := direction_at(i+1)
		var ra := Vector3(-da.z,0,da.x)*half_width
		var rb := Vector3(-db.z,0,db.x)*half_width
		var a := points[i]+ra+Vector3.UP*height
		var b := points[i]-ra+Vector3.UP*height
		var c := points[i+1]+rb+Vector3.UP*height
		var d := points[i+1]-rb+Vector3.UP*height
		for vertex in [a,c,b,b,c,d]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	var item := MeshInstance3D.new()
	item.mesh = surface.commit()
	item.material_override = material(color)
	add_child(item)

func build_land():
	roadside_grid.clear()
	var min_x := INF
	var max_x := -INF
	var min_z := INF
	var max_z := -INF
	for p in points:
		min_x = minf(min_x,p.x)
		max_x = maxf(max_x,p.x)
		min_z = minf(min_z,p.z)
		max_z = maxf(max_z,p.z)
	var plane := PlaneMesh.new()
	plane.size = Vector2(max_x-min_x+700,max_z-min_z+700)
	plane.material = material(Color("83a468"))
	var ground := MeshInstance3D.new()
	ground.mesh = plane
	ground.position = Vector3((min_x+max_x)/2,-0.14,(min_z+max_z)/2)
	add_child(ground)
	ribbon(5.0,0.0,Color("b5a583"))
	ribbon(3.7,0.025,Color("505b5b"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 809
	# Decorative scenery is illustrative and kept clear of the road.
	var trees := MultiMesh.new()
	trees.transform_format = MultiMesh.TRANSFORM_3D
	var crown := SphereMesh.new()
	crown.radius = 1.0
	crown.height = 2.0
	crown.radial_segments = 6
	crown.rings = 3
	crown.material = material(Color("4c8055"))
	trees.mesh = crown
	var transforms: Array[Transform3D] = []
	for i in range(points.size()-1):
		var dir := direction_at(i)
		var side := Vector3(-dir.z,0,dir.x)
		var count := ceili(points[i].distance_to(points[i+1])/13.0)
		for j in range(count):
			var center := points[i].lerp(points[i+1],float(j)/maxi(count,1))
			for sign_side in [-1,1]:
				var loc := center+side*float(sign_side)*rng.randf_range(5.2,55)
				var size := rng.randf_range(1.0,2.3)
				add_roadside_obstacle(Vector3(loc.x,0,loc.z),maxf(0.75,size*0.72))
				loc.y = size+0.7
				transforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(size,size*1.3,size)),loc))
	trees.instance_count = transforms.size()
	for i in range(transforms.size()):
		trees.set_instance_transform(i,transforms[i])
	var forest := MultiMeshInstance3D.new()
	forest.multimesh = trees
	add_child(forest)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50,-35,0)
	sun.light_energy = 1.1
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a9d2de")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d8e9ee")
	env.ambient_light_energy = 0.65
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	marker(points[0],"মজু চৌধুরীর হাট দিক")
	marker(points[-1],"লক্ষ্মীপুর দিক")

func marker(at: Vector3, title: String):
	var label := Label3D.new()
	label.text = title
	label.position = at+Vector3.UP*4
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 48
	label.pixel_size = 0.015
	add_child(label)

func build_car():
	add_child(car)
	box(Vector3(1.7,0.6,3.5),Vector3(0,0.65,0),Color("dca653"),car)
	box(Vector3(1.4,0.6,1.6),Vector3(0,1.2,0.15),Color("385864"),car)
	box(Vector3(1.45,0.12,1.65),Vector3(0,1.55,0.15),Color("dca653"),car)
	for x in [-0.8,0.8]:
		for z in [-1.05,1.05]:
			box(Vector3(0.25,0.55,0.55),Vector3(x,0.3,z),Color("303b39"),car)

func sample(at: float) -> Array:
	var d := clampf(at,0,length)
	var low := 0
	var high := cumulative.size()-1
	while high-low>1:
		var mid := (low+high)/2
		if cumulative[mid]<=d:
			low = mid
		else:
			high = mid
	var span := cumulative[high]-cumulative[low]
	var t := (d-cumulative[low])/maxf(span,0.001)
	var dir := (points[high]-points[low]).normalized()
	return [points[low].lerp(points[high],t),dir]

func place_car(delta: float):
	var state := sample(distance)
	var dir: Vector3 = state[1]
	var side := Vector3(-dir.z,0,dir.x)
	car.position = state[0]+side*lateral+Vector3.UP*0.04
	car.rotation.y = atan2(-dir.x,-dir.z)
	var target := car.position-dir*7+Vector3.UP*3.6
	camera.position = camera.position.lerp(target,1.0-exp(-delta*8))
	camera.look_at(car.position+dir*2+Vector3.UP,Vector3.UP)

func pressed(action: String) -> bool:
	match action:
		"forward": return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
		"back": return Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
		"left": return Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
		"right": return Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	return false

func _physics_process(delta):
	if points.size()<2:
		return
	notice_time = maxf(0.0,notice_time-delta)
	var throttle := -joystick.axis.y
	if pressed("forward"): throttle = maxf(throttle,1.0)
	if pressed("back"): throttle = minf(throttle,-1.0)
	if throttle==0:
		speed = move_toward(speed,0.0,delta*1.5)
	elif abs(speed)>0.12 and sign(speed)!=sign(throttle):
		speed = move_toward(speed,0.0,delta*8.0)
	else:
		speed = move_toward(speed,throttle*5.5,delta*3.5)
	var steer := joystick.axis.x
	if pressed("right"): steer = maxf(steer,1.0)
	if pressed("left"): steer = minf(steer,-1.0)
	var lateral_target := steer*2.8
	var lateral_response := 11.0 if steer!=0 else 5.0
	lateral_speed = move_toward(lateral_speed,lateral_target,delta*lateral_response)
	var distance_motion := speed*delta
	var lateral_motion := lateral_speed*delta
	var steps := maxi(1,ceili(maxf(abs(distance_motion),abs(lateral_motion))/0.25))
	for i in range(steps):
		var next_distance := clampf(distance+distance_motion/float(steps),0.0,length)
		var next_lateral := lateral+lateral_motion/float(steps)
		if corridor_position_blocked(next_distance,next_lateral):
			if abs(next_lateral)>ROAD_HALF_WIDTH-CAR_HALF_WIDTH-0.1:
				lateral = sign(next_lateral)*(ROAD_HALF_WIDTH-CAR_HALF_WIDTH-0.1)
				lateral_speed = 0
				speed *= 0.72
				if not edge_contact:
					notice = "সড়কের কিনারায় ধাক্কা"
					notice_time = 1.4
				edge_contact = true
			else:
				lateral_speed *= -0.15
				speed *= 0.55
				notice = "পাশের গাছে ধাক্কা"
				notice_time = 1.4
			break
		distance = next_distance
		lateral = next_lateral
		edge_contact = false
	if distance>=length:
		speed = 0
		finished = true
	elif distance<length-3:
		finished = false
	place_car(delta)
	hud.text = "N809 · %.1f / %.1f km · %d km/h" % [distance/SCALE/1000,length/SCALE/1000,roundi(abs(speed)/SCALE*3.6)]
	if notice_time>0:
		hud.text += " · "+notice
	if finished:
		hud.text += " · শেষ"

func build_controls():
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.add_theme_font_size_override("font_size",24)
	hud.add_theme_constant_override("outline_size",5)
	hud.add_theme_color_override("font_outline_color",Color("203438"))
	hud.position = Vector2(20,12)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	var info := Label.new()
	info.text = "সড়কের রেখা ভৌগোলিক · দৃশ্য ও দূরত্ব সংকুচিত · BBS / Wikimedia"
	info.position = Vector2(20,48)
	info.add_theme_constant_override("outline_size",5)
	layer.add_child(info)
	var button := Button.new()
	button.text = "ফিরুন"
	button.add_theme_font_size_override("font_size",22)
	layer.add_child(button)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.offset_left = -115
	button.offset_top = 12
	button.offset_right = -15
	button.offset_bottom = 56
	buttons["exit"] = button
	button.pressed.connect(return_to_game)
	joystick = VirtualJoystick.new()
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(joystick)
	joystick.anchor_left = 0.0
	joystick.anchor_right = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	get_viewport().size_changed.connect(resize_joystick)
	resize_joystick()
	if OS.has_feature("mobile"):
		RenderingServer.set_default_clear_color(Color("a9d2de"))

func resize_joystick():
	var viewport_size := get_viewport().get_visible_rect().size
	var diameter := clampf(minf(viewport_size.x,viewport_size.y)*0.27,136.0,184.0)
	joystick.offset_left = 20
	joystick.offset_top = -diameter-20
	joystick.offset_right = 20+diameter
	joystick.offset_bottom = -20

func return_to_game():
	get_tree().change_scene_to_file("res://main.tscn")

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE,KEY_B]:
		return_to_game()
	if event is InputEventScreenTouch:
		if event.pressed and joystick_touch_id < 0 and joystick.get_global_rect().has_point(event.position):
			joystick_touch_id = event.index
			joystick.set_pointer_from_screen(event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == joystick_touch_id:
			joystick_touch_id = -1
			joystick.release_stick()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == joystick_touch_id:
		joystick.set_pointer_from_screen(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and joystick.get_global_rect().has_point(event.position):
			joystick_mouse_active = true
			joystick.set_pointer_from_screen(event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and joystick_mouse_active:
			joystick_mouse_active = false
			joystick.release_stick()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and joystick_mouse_active:
		joystick.set_pointer_from_screen(event.position)
		get_viewport().set_input_as_handled()


func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		return_to_game()
