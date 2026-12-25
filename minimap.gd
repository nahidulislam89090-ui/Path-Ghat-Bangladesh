extends Control

signal map_requested
var world_position := Vector3.ZERO
var yaw := 0.0
var places: Array = []
var cross_roads: Array = []
var route := PackedVector2Array()
var map_font: Font
var destination_distance := -1.0
var location_name := "গ্রামের সড়ক"
const SCALE := 0.30

func project_point(p: Vector2) -> Vector2:
	return Vector2(size.x/2,(size.y+1)/2) + (p-Vector2(world_position.x,world_position.z))*SCALE

func map_bounds() -> Rect2:
	return Rect2(4,21,maxf(1,size.x-8),maxf(1,size.y-43))

func clip_line(a: Vector2, b: Vector2, rect: Rect2) -> PackedVector2Array:
	var d := b-a
	var low := 0.0
	var high := 1.0
	var ps := [-d.x,d.x,-d.y,d.y]
	var qs := [a.x-rect.position.x,rect.end.x-a.x,a.y-rect.position.y,rect.end.y-a.y]
	for i in range(4):
		var p: float = ps[i]
		var q: float = qs[i]
		if absf(p)<0.00001:
			if q<0: return PackedVector2Array()
		else:
			var t := q/p
			if p<0: low = maxf(low,t)
			else: high = minf(high,t)
			if low>high: return PackedVector2Array()
	return PackedVector2Array([a+d*low,a+d*high])

func line_on_map(a: Vector2, b: Vector2, color: Color, width: float):
	var clipped := clip_line(project_point(a),project_point(b),map_bounds())
	if clipped.size()==2:
		draw_line(clipped[0],clipped[1],color,width,true)

func _draw():
	var font := map_font if map_font!=null else ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO,size),Color("18383d"))
	draw_rect(map_bounds(),Color("789b71"))
	var road := Color("53615c")
	for x in [-300,0,300]:
		line_on_map(Vector2(x,-850),Vector2(x,950),road,5 if x==0 else 3)
	for z in cross_roads:
		line_on_map(Vector2(-330,z),Vector2(330,z),road,3)
	for i in range(route.size()-1):
		line_on_map(route[i],route[i+1],Color("ffd174"),3)
	for place in places:
		var pos: Vector3 = place.pos
		var point := project_point(Vector2(pos.x,pos.z))
		if map_bounds().grow(-3).has_point(point):
			draw_circle(point,2.5,Color("f7d077"),true,-1,true)
	var center := project_point(Vector2(world_position.x,world_position.z))
	var forward := Vector2(-sin(yaw),-cos(yaw))
	var side := Vector2(-forward.y,forward.x)
	var arrow := PackedVector2Array([center+forward*9,center-forward*6+side*5,center-forward*3,center-forward*6-side*5])
	draw_colored_polygon(arrow,Color("65dcff"))
	var outline := arrow.duplicate()
	outline.append(arrow[0])
	draw_polyline(outline,Color("163c4b"),1.5,true)
	draw_rect(Rect2(Vector2.ZERO,size),Color("b4c6ac"),false,1)
	var heading_text := "N ↑  ·  ম্যাপ ↗"
	if destination_distance>=0:
		heading_text = "N ↑  ·  %d m" % roundi(destination_distance)
	draw_string(font,Vector2(7,16),heading_text,HORIZONTAL_ALIGNMENT_LEFT,size.x-14,14,Color("f2efdb"))
	var caption := location_name
	while caption.length()>1 and font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x>size.x-14:
		caption = caption.left(caption.length()-1)
	if caption!=location_name:
		caption += "…"
	draw_string(font,Vector2(7,size.y-6),caption,HORIZONTAL_ALIGNMENT_LEFT,size.x-14,13,Color("f2efdb"))

func _gui_input(event):
	if event is InputEventScreenTouch and event.pressed and OS.has_feature("mobile"):
		map_requested.emit()
		accept_event()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and not OS.has_feature("mobile"):
		map_requested.emit()
		accept_event()
