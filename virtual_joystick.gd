class_name VirtualJoystick
extends Control

var axis := Vector2.ZERO
var is_touching := false

func _ready():
	resized.connect(queue_redraw)

func set_pointer_from_screen(screen_position: Vector2):
	is_touching = true
	var pointer := get_global_transform_with_canvas().affine_inverse() * screen_position
	var travel := minf(size.x,size.y)*0.28
	var raw := (pointer-size*0.5)/maxf(travel,1.0)
	var strength := minf(raw.length(),1.0)
	axis = Vector2.ZERO if strength <= 0.08 else raw.normalized()*((strength-0.08)/0.92)
	queue_redraw()

func release_stick(immediate := false):
	is_touching = false
	if immediate:
		axis = Vector2.ZERO
	queue_redraw()

func _process(delta: float):
	if not is_touching and axis.length() > 0.001:
		axis = axis.lerp(Vector2.ZERO,1.0-exp(-delta*14.0))
		if axis.length() <= 0.01:
			axis = Vector2.ZERO
		queue_redraw()

func _draw():
	var diameter := minf(size.x,size.y)
	var center := size*0.5
	var base_radius := diameter*0.45
	var knob_radius := diameter*0.17
	var knob_center := center+axis*diameter*0.28
	draw_circle(center,base_radius,Color(0.05,0.12,0.13,0.46))
	draw_arc(center,base_radius,0.0,TAU,64,Color("e7dfcb",0.55),2.0,true)
	draw_arc(center,base_radius*0.72,0.0,TAU,64,Color("e7dfcb",0.11),1.0,true)
	draw_circle(knob_center,knob_radius,Color("e8e3d5",0.88))
	draw_arc(knob_center,knob_radius,0.0,TAU,48,Color("17383d",0.62),2.0,true)
