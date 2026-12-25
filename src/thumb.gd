extends Control
# Non-interactive artwork over the real localised Buttons, including the
# same hit areas for mouse, touch and mirrored layouts.
var symbol=""
var active=false
var ink=Color.WHITE

func mount(button,key,lit):
	symbol=key
	button.clip_text=true
	button.add_theme_font_size_override("font_size",1)
	for state in ["normal","pressed","hover","hover_pressed","focus"]:
		button.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	for state in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_outline_color"]:
		button.add_theme_color_override(state,Color.TRANSPARENT)
	button.add_child(self)
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.draw.connect(queue_redraw)
	light(lit)

func light(lit):
	active=lit
	queue_redraw()

func stroke(points,w=3.2):
	draw_polyline(PackedVector2Array(points),ink,w,true)

func _draw():
	var b=get_parent()
	var hot=active or b.is_pressed()
	ink=Color("101c24" if hot else "f7f6ef")
	var r=minf(size.x,size.y)*.47
	var c=size*.5
	draw_circle(c,r,Color("ffc56b" if hot else "091827b3"),true,-1,true)
	draw_arc(c,r-2.,0,TAU,64,Color("ffe7a9" if hot else "ffffff75"),1.5,true)
	draw_set_transform(c-Vector2(0,8),0,Vector2.ONE*r/46.)
	match symbol:
		"view":
			stroke([Vector2(-18,-11),Vector2(-7,-11),Vector2(-4,-15),Vector2(4,-15),Vector2(7,-11),Vector2(18,-11),Vector2(18,13),Vector2(-18,13),Vector2(-18,-12)],2.6)
			draw_circle(Vector2.ZERO,7,ink,false,2.7,true)
		"jump":
			draw_circle(Vector2(1,-16),4.7,ink,true,-1,true)
			stroke([Vector2(-14,-4),Vector2(-5,-10),Vector2(3,-8),Vector2(14,-18)])
			stroke([Vector2(0,-9),Vector2(-4,4),Vector2(-10,14),Vector2(-19,10)],4.)
			stroke([Vector2(-4,4),Vector2(10,0),Vector2(14,11)],4.)
		"low":
			draw_circle(Vector2(11,-9),5,ink,true,-1,true)
			stroke([Vector2(5,-4),Vector2(-11,6),Vector2(5,7),Vector2(10,17)],4.)
			stroke([Vector2(-9,6),Vector2(-4,16),Vector2(-19,16)],4.)
			stroke([Vector2(1,-1),Vector2(6,3),Vector2(17,3)])
		"run":
			draw_circle(Vector2(9,-15),5,ink,true,-1,true)
			stroke([Vector2(-12,-3),Vector2(-6,-10),Vector2(5,-8),Vector2(11,0),Vector2(19,-6)])
			stroke([Vector2(5,-8),Vector2(-4,4),Vector2(-12,13),Vector2(-23,11)],4.)
			stroke([Vector2(-4,4),Vector2(8,8),Vector2(6,18)],4.)
	draw_set_transform(Vector2.ZERO)
	draw_string(b.get_theme_font("font"),Vector2(0,c.y+r*.61),b.text,HORIZONTAL_ALIGNMENT_CENTER,size.x,16,ink)
