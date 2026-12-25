extends Node3D
const Case=preload("res://src/case.gd")
const District=preload("res://src/district.gd")
const Traffic=preload("res://src/traffic.gd")
const MapView=preload("res://src/map.gd")
const Lines=preload("res://src/board.gd")
const GOLD="f5b356"
const WHITE="f3efdf"
const FAINT="adc1c8"
const INK="0a171f"
const PANEL="132630"
const GREEN="75dfc6"
var career=preload("res://src/career.gd").new()
var drive=preload("res://src/drive.gd").new()
var night=preload("res://src/night.gd").new()
var entry
var yard=preload("res://src/yard.gd").new()
var pc=preload("res://src/workstation.gd").new()
var exhibits=preload("res://src/exhibits.gd").new()
var file=Case.new()
var district
var truck
var motorcycle
var traffic=Traffic.new()
var property_case=preload("res://src/property.gd").new()
var music=true
var score=preload("res://src/score.gd").new()
var sound=preload("res://src/sound.gd").new()
var regular=FontVariation.new()
var bold=FontVariation.new()
var player=CharacterBody3D.new()
var avatar
var portrait_fill=OmniLight3D.new()
var cam=Camera3D.new()
var ui=Control.new()
var page=""
var hindi=false
var slot=1
var special=false
var practice=false
var marker=""
var sensitivity=1.0
var boost=false
var held_buttons={}
var pad_label
var jump_button
var view_button
const Thumb=preload("res://src/thumb.gd")
var pad_home=Vector2.ZERO
var sprint_button
var crouch_button
var prefs_path="user://controls.cfg"
var nav=preload("res://src/field.gd").new()
var quality=1
var yaw=0.0
var pitch=-.24
var first=false
var chase=true
var joy=Vector2.ZERO
var origin=Vector2.ZERO
var stick_id=-1
var look_id=-1
var gait=preload("res://src/locomotion.gd").new()
var turn=0.0
var foot=preload("res://src/foot_controller.gd").new()
var clock=0.0
var gesture=0.0
var duty=false
var stage_label
var action
var minimap
var knob
var ring
var signal_label
var fps_limit=30
var sprint=false
var crouch=false
var last_error=""
var playing=false
var side=1
var profiles=["Casual|आसान","Realistic|यथार्थ","Expert|कठिन"]
func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case="):
			var pack=arg.trim_prefix("--case=")
			if pack.is_valid_identifier() and FileAccess.file_exists("res://data/"+pack+".json"):
				file=Case.new("res://data/"+pack+".json")
	nav.load_prefs(self)
	Engine.max_fps=fps_limit
	regular.base_font=preload("res://fonts/NotoSans-Regular.ttf")
	bold.base_font=preload("res://fonts/BarlowCondensed_700Bold.ttf")
	regular.fallbacks=[preload("res://fonts/NotoSansDevanagari-Regular.ttf")]
	bold.fallbacks=regular.fallbacks
	add_child(sound)
	score.enabled=music
	add_child(score)
	district=District.new(self)
	district.build(file.book)
	drive.build(self)
	night.build(self)
	district.lamp.shadow_enabled=quality==1
	file.book.places.merge(District.SITES)
	if file.book.has("recovery"):yard.create(self)
	truck=district.recovery_truck(self)
	motorcycle=district.bike(self)
	truck.visible=false
	motorcycle.visible=false
	add_child(player)
	var collision=CollisionShape3D.new()
	var capsule=CapsuleShape3D.new()
	capsule.radius=.31
	capsule.height=1.78
	collision.shape=capsule
	collision.position.y=.89
	player.add_child(collision)
	avatar=district.person(player,Vector3.ZERO,"c4a26e",true)
	avatar.set_meta("officer_motion",true)
	add_child(cam)
	add_child(portrait_fill)
	portrait_fill.light_color=Color("ffe9d5")
	portrait_fill.omni_range=2.5
	portrait_fill.light_energy=.75
	portrait_fill.visible=false
	cam.fov=63
	cam.near=.075
	for i in traffic.cars.size():
		var c=traffic.cars[i]
		c.model=district.car(self,["f9eee0","bb5340","d7cabb","305675","c9d1d4","da9238"][i%6],i==0)
		c.model.rotation.y=[-PI/2,PI/2,PI,0][c.lane]
		c.model.position=traffic.point(c)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_preset(Control.PRESET_CENTER)
	ui.offset_left=-640
	ui.offset_top=-360
	ui.offset_right=640
	ui.offset_bottom=360
	ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
	file.changed.connect(checkpoint)
	spawn()
	menu()
func t(s):
	var bits=s.split("|")
	return bits[1] if hindi and bits.size()>1 else bits[0]
func path():
	if career.enabled:return "user://career_%d.json"%slot
	if night.enabled:return "user://night42_%d.json"%slot
	if special:return "user://%s_inquiry_%d.json"%[file.book.id.validate_filename(),slot]
	return "user://%s_%d.json"%[file.book.id.validate_filename(),slot]
func checkpoint():
	if practice:return
	if night.enabled and not file.s.night.is_empty():file.s.night.stops=drive.strikes
	last_error=""
	if not file.save_to(path()):
		last_error=t("Save failed|सेव नहीं हुआ")
		push_error(last_error)
func spawn():
	foot=preload("res://src/foot_controller.gd").new()
	gait=preload("res://src/locomotion.gd").new()
	drive.reset(self)
	marker=""
	cam.fov=60
	avatar.visible=true
	crouch=false
	sprint=false
	gesture=0
	for key in district.actors:district.set_present(key,true)
	player.position=Vector3(-16,.01,-7.56)
	avatar.rotation.y=0
	player.velocity=Vector3.ZERO
	yaw=0
	pitch=-.19
	first=false
	duty=false
	traffic.reset(false)
func on_story():
	return file.s.phase==6 and not post_case() and not file.relief.active(file.s) and not file.s.season.is_empty()
func route():
	if marker!="" and marker in file.book.places:return marker
	return target()
func target():
	if career.enabled:return career.destination()
	if night.enabled and not file.s.night.is_empty():
		var sites=night.pending(file.s.night)
		return sites[0] if not sites.is_empty() else ""
	if yard.active(self):return yard.KEY
	if file.relief.active(file.s):
		var remaining=file.relief.pending(file.s.relief)
		return remaining[0] if not remaining.is_empty() else ""
	if on_story():
		var todo=file.season.pending(file.s)
		return todo[0] if not todo.is_empty() else ""
	if file.s.phase==3 and file.s.video_copy and "film" not in file.s.cards:return "terminal"
	if file.s.phase==3 and (file.s.difficulty==0 or file.s.hints>=2):
		var lead=file.missing()
		if not lead.is_empty():return lead[0]
	if post_case() and not file.s.property.examined:return file.s.property.spot
	return file.book.stages[file.s.phase][0]
func site_name(id):
	return pc.TITLE if pc.video_lead(self,id) else file.book.places[id][2]
func loc(id):
	var a=file.book.places["terminal" if pc.video_lead(self,id) else id]
	return Vector3(a[0],0,a[1])
func replay_pin():
	return marker=="terminal" and file.s.phase>3 and "film" in file.s.cards and not (career.enabled or night.enabled or on_story() or file.relief.active(file.s))
func nearest():
	if replay_pin() and pc.at_desk(self):return "terminal"
	var pool=file.book.places.keys() if file.s.phase==3 else [target()]
	if file.relief.active(file.s):pool=file.relief.pending(file.s.relief)
	if night.enabled:pool=night.pending(file.s.night)
	if on_story():pool=file.season.pending(file.s)
	if post_case() and file.s.property.examined:pool=property_case.data.people
	var best=""
	var distance=3.18
	for id in pool:
		if id=="":continue
		if file.s.phase==3 and (id in ["cross","owner",yard.KEY] or id in District.SITES or id in night.data.sites):continue
		var d=player.position.distance_to(loc(id))
		if (pc.video_lead(self,id) or (id=="terminal" and file.s.phase==3)) and not pc.at_desk(self):continue
		if d<distance and (id!="cross" or d<1.19):
			distance=d
			best=id
	return best

# Shared interface primitives use a 1280 x 720 safe frame on wider displays.
func skin(col,r=7,border=""):
	var style=StyleBoxFlat.new()
	style.bg_color=Color(col)
	style.set_corner_radius_all(r)
	if border!="":
		style.border_color=Color(border)
		style.set_border_width_all(1)
	return style
func put(n,x,y,w,h,parent=null):
	(parent if parent else ui).add_child(n)
	n.position=Vector2(x,y)
	n.size=Vector2(w,h)
	if not n is BaseButton:n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return n
func panel(x,y,w,h,col,r=7,parent=null):
	var n=Panel.new()
	n.add_theme_stylebox_override("panel",skin(col,r))
	return put(n,x,y,w,h,parent)
func label(words,x,y,w,h,sz=22,col=WHITE,heavy=false,center=false,parent=null):
	var n=Label.new()
	n.size=Vector2(w,h)
	n.text=t(words)
	n.add_theme_font_override("font",bold if heavy else regular)
	n.add_theme_font_size_override("font_size",sz)
	n.add_theme_color_override("font_color",Color(col))
	n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	if center:n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if sz>=44:
		n.autowrap_mode=TextServer.AUTOWRAP_OFF
	n.clip_text=sz<44
	return put(n,x,y,w,h,parent)
func btn(words,x,y,w,h,fn,primary=false,sz=21,parent=null):
	var b=Button.new()
	b.text=t(words)
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_override("font",regular)
	b.add_theme_font_size_override("font_size",sz)
	b.add_theme_color_override("font_color",Color(INK if primary else WHITE))
	b.add_theme_color_override("font_hover_color",Color(INK if primary else WHITE))
	b.add_theme_color_override("font_pressed_color",Color(INK))
	b.add_theme_stylebox_override("normal",skin(GOLD if primary else "19303df7",7,"f6c279" if primary else "48616c"))
	b.add_theme_stylebox_override("hover",skin("ffc76e" if primary else "264553"))
	b.add_theme_stylebox_override("pressed",skin(GREEN))
	b.pressed.connect(sound.play.bind("click"))
	b.pressed.connect(fn)
	return put(b,x,y,w,h,parent)
func clear(next):
	foot.reset_view()
	foot.reach=0.
	foot.arm_length=0.
	held_buttons.clear()
	boost=false
	var ops=file.season.ops
	ops.chimes.stop()
	if page in ["hall","statement"] and next not in ["hall","statement"]:
		career.hall.close()
		cam.fov=60
		camera_follow()
	if page=="lineup":
		career.lineup.close()
		cam.fov=60
		camera_follow()
	if page=="hearing":
		ops.hearing.close()
		cam.fov=60
		camera_follow()
	if page in ["shed","shed_zoom"] and next not in ["shed","shed_zoom"]:
		ops.shed.close()
		cam.fov=60
		camera_follow()
	if page=="drive":drive.release()
	if page=="van":
		drive.car.root.visible=true
		cam.fov=60
		camera_follow()
	if page=="recovery":
		cam.fov=60
		yard.refresh(self)
		camera_follow()
	if page in ["seal","lab","cctv"]:exhibits.close(self)
	if page=="computer":
		cam.fov=60.
		camera_follow()
	if page=="menu":
		portrait_fill.visible=false
		cam.fov=60
	if page=="interview":
		portrait_fill.visible=false
		cam.fov=60
		camera_follow()
	if page=="cctv":
		truck.visible=false
		motorcycle.visible=false
		for c in traffic.cars:c.model.visible=true
		for key in district.actors:district.set_present(key,true)
		for row in district.stroll:row[0].visible=true
		camera_follow()
	page=next
	score.set_scene(page)
	for n in ui.get_children():
		ui.remove_child(n)
		n.queue_free()
	stick_id=-1
	look_id=-1
	joy=Vector2.ZERO
	avatar.visible=true
func sheet(title,subtitle,back):
	clear("sheet")
	panel(-800,-600,3000,2000,"04111ac9",0)
	panel(83,52,1114,616,"0c1b24fa",13)
	panel(83,52,7,616,GOLD,3)
	label(subtitle,126,76,860,36,19,GOLD)
	label(title,126,111,903,67,47,WHITE,true)
	btn("Back|वापस",1030,88,124,58,back)
func menu():
	career.reset()
	practice=false
	night.reset(self)
	special=false
	for model in yard.bikes:model.visible=false
	district.weather(0)
	clear("menu")
	playing=false
	duty=false
	traffic.manual=false
	spawn()
	avatar.visible=true
	avatar.rotation.y=PI-.36
	gait=preload("res://src/locomotion.gd").new()
	gait.update(avatar,0,.02)
	portrait_fill.position=player.position+Vector3(.56,1.53,.93)
	portrait_fill.visible=true
	cam.fov=37
	cam.position=Vector3(-16,1.37,-5.72)
	cam.look_at(Vector3(-16.44,1.35,-7.56))
	panel(-770,-500,3000,2000,"08172832",0)
	panel(-770,-500,1310,1900,"081620e8",0)
	panel(59,71,55,5,GOLD)
	label("AK SOFTWARE LABS",59,89,400,35,21,GOLD,true)
	label("INDIAN COP",54,116,477,125,96,WHITE,true)
	label("CITY OF SECRETS",59,221,460,74,49,GOLD,true)
	label("SEASON 1     /     THE SURYANAGAR CONSPIRACY|सीज़न 1     /     सूर्यनगर की साज़िश",61,312,458,50,19,FAINT)
	var active=Case.new()
	if active.restore(path()):
		btn("Continue story|आगे खेलें",60,385,404,66,resume_save,true)
	btn("New game|नई शुरुआत",60,463,404,62,new_screen,not FileAccess.file_exists(path()))
	btn(t("Save slot  |सेव स्लॉट  ")+str(slot),60,540,195,57,cycle_slot)
	btn("हिन्दी|English",269,540,195,57,toggle_lang)
	btn("Investigation only|सिर्फ़ जाँच",60,610,206,58,quick_screen,false,18)
	btn("Night patrol|रात की गश्त",277,610,187,58,night.title.bind(self),true,19)
	btn("Career Mode|करियर मोड",906,524,310,71,career.enter.bind(self),true,23)
	btn("Chapter select|अध्याय चुनें",906,608,310,62,file.season.chapters.bind(self),false,20)
	label("OFFLINE     /     FIELD TEST    0.13",61,673,395,32,16,FAINT,true)
func quick_screen():
	special=true
	sheet("Investigation only|सिर्फ़ जाँच","17-A    /    "+t("INDEPENDENT SAVE|अलग सेव")+"   "+str(slot),menu)
	label("Meet Naina at the market and work the motorcycle case on Realistic. This skips the briefing and traffic duty. No traffic XP. Starting again replaces this separate case slot.|बाज़ार में नैना से मिलें और यथार्थ स्तर पर बाइक का केस जाँचें। ब्रीफ़िंग और ट्रैफ़िक ड्यूटी छोड़ेंगे। ट्रैफ़िक XP नहीं मिलेगा। दोबारा शुरू करने पर सिर्फ़ यह अलग सेव बदलेगा।",127,193,974,212,24)
	if Case.new().restore(path()):btn("Resume inquiry|जाँच जारी रखें",129,426,660,78,resume_save,true)
	btn("Start inquiry|जाँच शुरू करें",129,518,660,78,quick_start,not FileAccess.file_exists(path()))
func quick_start():
	special=true
	file.reset(1)
	file.s.phase=2
	spawn()
	player.position=Vector3(11,.01,-6.85)
	checkpoint()
	hud()
func toggle_lang():
	hindi=not hindi
	nav.save_prefs(self)
	menu()
func cycle_slot():
	slot=slot%3+1
	menu()
func resume_save():
	if file.restore(path()):
		spawn()
		if not file.s.season.is_empty():district.weather(file.season.current(file.s).light)
		hud()
func new_screen():
	sheet("First day on duty|ड्यूटी का पहला दिन","CONSTABLE    /    ARJUN RANA     •     01",menu)
	for i in 3:
		btn(profiles[i],126,220+108*i,232,76,start.bind(i),i==1)
		label(["One evidence link. More guidance.|एक कड़ी। ज़्यादा मदद।","Two corroborating links. Check both accounts.|दो कड़ियाँ। दोनों बयान जाँचें।","Four links including contradictions. Verify the alibi.|विरोधाभास सहित चार कड़ियाँ। सफ़ाई की जाँच करें।"][i],390,216+i*108,722,84,22)
	label(t("Starting replaces slot |इससे सेव स्लॉट बदलेगा ")+str(slot)+t("   •   Fictional police procedures and ranks.|   •   पुलिस प्रक्रिया और पद काल्पनिक हैं।"),126,560,970,67,20,GOLD)
func start(level):
	last_error=""
	file.reset(level)
	spawn()
	checkpoint()
	clear("intro")
	panel(-900,-500,3100,578,"08131c",0)
	panel(-900,543,3100,760,"08131c",0)
	label(file.book.intro,60,558,860,134,25)
	btn("Begin shift|ड्यूटी शुरू करें",969,595,232,68,hud,true)
	clock=0
	sound.play("radio")
func touch_icon(button,key,lit=false):
	var icon=Thumb.new()
	icon.name="Glyph"
	icon.mount(button,key,lit)

func move_pad(center):
	ring.position=center-Vector2(89,89)
	knob.position=center-Vector2(35,35)
	pad_label.position=Vector2(center.x-122,minf(center.y+89,677.))

func hud():
	if drive.riding:
		drive.hud(self)
		return
	clear("play")
	yard.refresh(self)
	playing=true
	district.set_present("driver",file.s.phase<5)
	var missing=file.s.season.get("i",-1) in [5,6]
	district.set_present("chief",not missing)
	panel(25,24,559,97,"091722cd",13)
	panel(25,24,5,97,GOLD)
	label((career.title(self) if career.enabled else t("SECTOR 17    /    |सेक्टर 17    /    ")+t(file.season.rank(file.s))+t("  RANA|  राणा"))+("     •     "+last_error if last_error!="" else ""),48,30,530,30,18,GOLD,true)
	stage_label=label("",47,59,523,56,20)
	minimap=MapView.new()
	minimap.game=self
	put(minimap,1102,22,150,150)
	btn("Map|नक्शा",1102,172,150,48,citymap)
	if career.enabled:btn("Career|करियर",610,24,158,56,career.roster.bind(self))
	elif practice:btn("Chapters|अध्याय",610,24,158,56,file.season.chapters.bind(self))
	elif night.enabled and file.s.night.choice==-1:btn("Hint|मदद",610,24,158,56,night.hint.bind(self))
	elif file.relief.active(file.s):
		btn("Radio • 17-C|रेडियो • 17-C",610,24,158,56,file.relief.screen.bind(self),true,18)
	elif file.s.phase==6 and special:
		btn("Radio • 17-C|रेडियो • 17-C",610,24,158,56,file.relief.screen.bind(self),true,18)
	elif file.s.phase==6:
		btn("Radio|रेडियो",610,24,158,56,incident,post_case())
		if not post_case():
			var caption="Chapter 2|अध्याय 2" if not on_story() else "Story • %02d|कहानी • %02d"
			btn(t(caption)%(file.s.season.i+2) if on_story() else caption,610,93,181,58,file.season.open.bind(self),true)
	elif file.s.phase==3:btn("Hint|मदद",610,24,158,56,hint)
	btn("Case file|केस फ़ाइल",786,24,145,56,notebook)
	btn("Menu|मेन्यू",942,24,121,56,pause_game)
	# Keep all top-bar destinations discoverable without filling the sky.
	for control in ui.get_children():
		if control is Button and control.position.y<=172 and control.get_theme_color("font_color")==Color(WHITE):
			control.add_theme_stylebox_override("normal",skin("091722c9",22,"ffffff48"))
	if duty:
		panel(214,487,852,178,"0a1823ed")
		signal_label=label("",232,498,816,67,21,WHITE,false,true)
		btn("East / West|पूर्व / पश्चिम",241,575,265,67,order.bind(0),true)
		btn("Stop all|सब रोकें",520,575,224,67,order.bind(-1))
		btn("North / South|उत्तर / दक्षिण",758,575,281,67,order.bind(1),true)
		return
	ring=panel(61,463,178,178,"0a18256b",89)
	ring.add_theme_stylebox_override("panel",skin("0a182563",89,"ffffff98"))
	pad_home=Vector2(150 if side>0 else 1130,552)
	knob=panel(0,0,70,70,"f9efcebb",35)
	knob.add_theme_stylebox_override("panel",skin("fff5d79b",35,"ffffffdd"))
	pad_label=label("MOVE|चलें",0,0,244,40,18,WHITE,true,true)
	pad_label.add_theme_constant_override("outline_size",5)
	pad_label.add_theme_color_override("font_outline_color",Color("081625c9"))
	move_pad(pad_home)
	view_button=btn("View|दृश्य",1154,583,96,96,view)
	crouch_button=btn("Rise|उठें" if crouch else "Crouch|झुकें",1049,601,96,96,toggle_crouch)
	sprint_button=btn("Auto|ऑटो" if sprint else "Sprint|दौड़ें",918,562,118,118,toggle_sprint)
	jump_button=btn("Jump|कूदें",1097,472,100,100,jump)
	touch_icon(view_button,"view",first)
	touch_icon(crouch_button,"low",crouch)
	touch_icon(sprint_button,"run",sprint)
	touch_icon(jump_button,"jump")
	action=btn("",853,394,384,70,interact,true)
	entry=btn("Enter SUV|गाड़ी में बैठें",948,317,289,67,drive.board.bind(self),true)
	if side<0:
		for n in ui.get_children():
			if n is Button and n.position.y>350:n.position.x=1280-n.position.x-n.size.x
	refresh()
func refresh():
	var id=target()
	var text=t(file.book.stages[file.s.phase][1])
	if career.enabled:text=career.text(self)
	elif night.enabled:text=drive_goal(false)
	elif file.relief.active(file.s):
		text="17-C   •   "+(t(site_name(id)) if id!="" else t("Open radio to review|रेडियो खोलकर जाँचें"))
	elif post_case():
		text=t("Interview all three claimants • Radio|तीनों से मिलें • रेडियो") if id=="" else t("Inspect item|सामान जाँचें")+"   /   "+t(site_name(id))
	elif on_story():
		text=t(site_name(id)) if id!="" else t("Open Story to review findings|नतीजे देखने के लिए कहानी खोलें")
		if file.season.ops.active(file.s):
			var op=file.season.ops.current(file.s)
			if op.mode=="escort":
				text=t("SUV → Rail parcels|SUV → रेल पार्सल") if id=="rail" else t("Om aboard → Clinic|ओम साथ है → क्लिनिक")
			elif id=="chief":text=t("Interview • Station desk|पूछताछ • थाना डेस्क")
			else:text=t("Investigate • |जाँच • ")+text
		if file.season.complete(file.s):text=t("Season complete • Patrol Sector 17|कहानी पूरी • गश्त करें")
	elif file.s.phase==3:
		if id!="":text=t(site_name(id))
		elif (file.s.difficulty==0 or file.s.hints>=2) and file.missing().is_empty():text=t("Case file • Connect evidence and request order|केस फ़ाइल • कड़ियाँ जोड़कर अनुमति लें")
	if file.s.phase==3 and id=="terminal" and file.s.video_copy and "film" not in file.s.cards:
		text=t("Review CCTV • Station computer|थाने के कंप्यूटर पर CCTV देखो")
	if file.s.phase==3 and marker=="" and id=="driver" and "denial" in file.s.cards and file.needs_reply():text=t("Revisit Dev • Challenge his statement|देव से दोबारा पूछताछ करें")
	if yard.active(self):text=t("Inspect the seized bikes at dispatch|डिस्पैच पर ज़ब्त बाइक जाँचें")
	if marker!="" and not replay_pin() and player.position.distance_to(loc(marker))<2.7:marker=""
	if marker!="":
		id=marker
		text=t("Pin  /  |निशान  /  ")+t(site_name(id))
	if id!="":text+="   •   %d m"%roundi(player.position.distance_to(loc(id)))
	stage_label.text=text
	minimap.queue_redraw()
	if duty:
		if career.enabled:
			signal_label.text=career.signal_status(self)
			return
		var state=t(["East / West|पूर्व / पश्चिम","North / South|उत्तर / दक्षिण","All stop|सब बंद"][traffic.active if traffic.active>=0 else 2])
		signal_label.text=state+"     •     "+t("Ambulance|एम्बुलेंस")+"  "+("OK" if traffic.emergency else t("WEST|पश्चिम"))+"     •     EW  %d/3     NS  %d/3"%[mini(3,traffic.passed[0]),mini(3,traffic.passed[1])]
		return
	var key=nearest()
	entry.visible=drive.near(self)
	action.visible=key!=""
	if key!="":
		var action_name=t(file.book.places[key][2])
		if career.enabled:action_name=t("Report in|ड्यूटी शुरू" if key=="cross" else "Check in|जाँचें")
		if on_story() and file.season.ops.active(file.s):
			action_name=t("Investigate|जाँच करें")
			if file.season.ops.current(file.s).mode=="escort":action_name=t("Collect Om|ओम को लें" if key=="rail" else "Sign handover|सुपुर्दगी दें")
		if replay_pin() and key=="terminal" or pc.video_lead(self,key) or (file.s.phase==3 and key=="terminal"):action_name=t("Use computer|कंप्यूटर चलाएँ")
		action.text=action_name+"   ›"
func drive_goal(distance=true):
	var dest=route()
	if dest=="" and career.enabled:return career.text(self)
	if dest=="":return t("Free patrol • Sector 17|खुली गश्त • सेक्टर 17") if night.enabled else t("Park and investigate on foot|गाड़ी रोककर पैदल जाँचें")
	var meters=player.position.distance_to(loc(dest))
	var nameplate=t(site_name(dest))
	if dest=="chief" and file.season.ops.active(file.s):nameplate=t("Station desk|थाना डेस्क")
	if not distance:return nameplate
	if on_story() and file.season.ops.active(file.s) and file.season.ops.current(file.s).mode=="escort" and meters<12:return nameplate+t(" • Stop and exit| • रुककर उतरें")
	if meters<8:return nameplate+t(" • Stop and exit| • रुककर उतरें")
	return nameplate+"   /   %d m"%roundi(meters)
func view():
	foot.reset_view()
	first=not first
	if is_instance_valid(view_button):view_button.get_node("Glyph").light(first)
func update_motion_labels():
	sprint_button.get_node("Glyph").light(sprint)
	crouch_button.get_node("Glyph").light(crouch)
	sprint_button.text=t("Auto|ऑटो" if sprint else "Sprint|दौड़ें")
	crouch_button.text=t("Rise|उठें" if crouch else "Crouch|झुकें")
func toggle_sprint():
	if duty:return
	sprint=not sprint
	boost=false
	crouch=false
	update_motion_labels()
func toggle_crouch():
	if duty:return
	crouch=not crouch
	boost=false
	sprint=false
	update_motion_labels()
func jump():
	if not duty and player.is_on_floor() and not crouch:player.velocity.y=4.4
func citymap():
	sheet("Sector 17|सेक्टर 17","SURYANAGAR    /    N ↑",hud)
	var m=MapView.new()
	m.game=self
	m.large=true
	put(m,133,183,449,449)
	nav.locations(self)
func set_route(id):
	marker=id
	hud()
func pause_game():
	sheet((career.rank(self) if career.enabled else t(file.season.rank(file.s)))+t(" Arjun Rana| अर्जुन राणा"),"CAREER    /    "+t(profiles[file.s.difficulty]),hud)
	label(stats(),128,179,967,93,23)
	btn("Resume|जारी रखें",126,300,304,65,hud,true)
	btn("Exit practice|अभ्यास छोड़ें" if practice else "Save and exit|सेव करके निकलें",455,300,309,65,exit_game)
	btn("हिन्दी / English",786,300,314,65,switch_in_game)
	btn("30 / 60 FPS   •   "+str(fps_limit),126,385,304,65,cycle_fps)
	btn(t("Shadows|छाया")+"   "+str(quality),455,385,309,65,toggle_quality)
	btn("Swap controls|कंट्रोल बदलें",786,385,314,65,swap)
	btn(t("Look speed|कैमरा गति")+"   "+str(sensitivity)+"×",127,471,322,66,nav.speed.bind(self))
	if career.enabled:btn("Career|करियर",469,471,285,66,career.roster.bind(self))
	elif practice:btn("Chapters|अध्याय",469,471,285,66,file.season.chapters.bind(self))
	elif night.enabled:btn("Night file|रात की फ़ाइल",469,471,285,66,night.notes.bind(self))
	else:btn("Case diary|केस डायरी",469,471,285,66,nav.diary.bind(self))
	btn("Reset SUV|गाड़ी वापस",781,471,315,66,reset_suv)
	btn("Music on|संगीत चालू" if music else "Music off|संगीत बंद",865,554,231,64,toggle_music)
	btn("Follow camera on|पीछे कैमरा चालू" if chase else "Follow camera off|पीछे कैमरा बंद",126,554,304,64,toggle_camera)
	label("Half stick to walk, rim to jog, beyond to sprint. Drag the other side to look.|आधा पैड चलें, किनारे तक हल्की दौड़, आगे तेज़ दौड़। दूसरी तरफ़ खींचकर देखें।",451,545,395,88,16,FAINT)
func toggle_camera():
	chase=not chase
	foot.reset_view()
	nav.save_prefs(self)
	pause_game()
func toggle_music():
	music=not music
	score.enabled=music
	nav.save_prefs(self)
	pause_game()
func reset_suv():
	var strikes=drive.strikes
	var was_driver=drive.riding
	drive.reset(self)
	drive.strikes=strikes
	if was_driver:
		player.position=drive.car.root.position+Vector3(0,.02,1.89)
		hud()
		drive.board(self)
	else:hud()
func stats():
	var s=file.s
	if career.enabled:return career.title(self)+"     •     %d XP     /     "%career.p.xp+career.active_time()
	if practice:return t("Chapter practice • No saves or career XP|अध्याय अभ्यास • सेव या करियर XP नहीं")
	if night.enabled:
		return t("Records %d/3     •     Vans checked %d/3     •     Hints %d/3\nCorrections %d     •     Hard contacts %d|रिकॉर्ड %d/3     •     वैन %d/3     •     मदद %d/3\nसुधार %d     •     टक्कर %d")%[s.night.seen.size(),s.night.views.size(),s.night.hints,s.night.errors,drive.strikes]
	return t("Trust %d     •     Integrity %d     •     Accuracy %d     •     XP %d\nTraffic %d/100      /      Hints %d      /      Revisions %d|भरोसा %d     •     ईमानदारी %d     •     सटीकता %d     •     XP %d\nट्रैफ़िक %d/100      /      मदद %d      /      संशोधन %d")%[s.trust,s.integrity,s.accuracy,s.xp,s.traffic,s.season.get("hints",s.hints),s.faults]
func switch_in_game():
	hindi=not hindi
	nav.save_prefs(self)
	pause_game()
func swap():
	side=-side
	nav.save_prefs(self)
	pause_game()
func cycle_fps():
	fps_limit=90-fps_limit
	nav.save_prefs(self)
	Engine.max_fps=fps_limit
	pause_game()
func toggle_quality():
	quality=1-quality
	nav.save_prefs(self)
	district.lamp.shadow_enabled=quality==1
	pause_game()
func exit_game():
	if practice:menu();return
	checkpoint()
	if last_error=="":menu()
	else:message("Save|सेव",last_error,hud)
func message(title,body,back,caption="Continue|आगे"):
	sheet(title,career.title(self) if career.enabled and not career.q.is_empty() else "SECTOR 17     /     %02d"%(file.s.season.get("i",-1)+2),back)
	label(body,130,207,976,262,27)
	btn(caption,128,532,472,75,back,true)
func interact():
	if page!="play" or duty:return
	var key=nearest()
	if key=="":return
	sound.play("radio")
	if key=="terminal" and replay_pin():
		marker=""
		pc.open(self)
		return
	if pc.video_lead(self,key):pc.open(self,key);return
	if career.enabled:career.visit(self,key);return
	if night.enabled:
		night.visit(self,key)
		return
	if file.relief.active(file.s):
		if file.relief.visit(file.s.relief,key):
			checkpoint()
			file.relief.screen(self)
		return
	if key==yard.KEY:
		yard.inspect(self)
		return
	if post_case():
		property_case.visit(file.s.property,key)
		checkpoint()
		incident()
		return
	if on_story():
		file.season.inspect(self,key)
		return
	match file.s.phase:
		0:
			portrait("chief",file.book.brief)
			btn("Accept duty|ड्यूटी लें",68,604,380,73,accept_duty,true)
		1:
			drive.reset(self)
			duty=true
			traffic.reset(true)
			player.position=Vector3.ZERO
			avatar.rotation.y=0
			hud()
		2:
			portrait("owner",file.book.complaint)
			btn("Take your time. I’ll write it down.|आराम से बताइए। मैं लिख लेता हूँ।",68,600,629,72,hear.bind(true),true,20)
			btn("Just give me the number.|बस नंबर बताइए।",715,600,498,72,hear.bind(false))
		3:
			if key=="camera":pc.pharmacy(self)
			elif key=="terminal":pc.open(self)
			elif key=="chief":notebook()
			else:question(key)
		4:
			sheet("Dev|देव","ORDER     /     17-A",hud)
			label("Malik has authorized this apprehension. The yard supervisor is here to witness the handover.|मलिक ने हिरासत की अनुमति दे दी है। यार्ड की सुपरवाइज़र गवाह हैं।",128,204,950,217,27)
			btn("Explain the order and take custody|आदेश समझाकर हिरासत में लें",128,506,759,72,serve,true)
		5:
			sheet("What happened to SN-618?|SN-618 के साथ क्या हुआ?", "REVIEW   /   17-A",hud)
			for i in file.book.findings.size():btn(file.book.findings[i],128,213+i*104,934,80,finish.bind(i))
func portrait(key,line):
	clear("interview")
	avatar.visible=false
	var npc=district.actors[key]
	var front=1 if npc.position.z<0 else -1
	npc.rotation.y=(PI if front==1 else 0)+.16
	var eye=npc.position+Vector3.UP*1.57*npc.scale.y
	cam.position=eye+Vector3(.19*front,-.034,1.84*front)
	portrait_fill.position=eye+Vector3(-.61*front,.44,.89*front)
	portrait_fill.visible=true
	cam.fov=37
	cam.look_at(eye+Vector3(.055*front,-.236,0))
	panel(-900,-850,3400,883,"051119e8",0)
	panel(-900,426,3400,1400,"07151ff5",0)
	label(file.book.places[key][2],68,439,980,52,28,GOLD,true)
	label(line,68,488,1142,98,23)
	btn("Back|वापस",1085,10,142,50,hud)
func accept_duty():
	file.brief()
	hud()
func hear(kind):
	file.complaint(kind)
	message(file.book.title,"Collect the pharmacy recording and review it at the station computer. Inspect the parking rail, speak to witnesses and visit dispatch.|मेडिकल स्टोर से रिकॉर्डिंग लेकर थाने के कंप्यूटर पर देखो। पार्किंग जाँचो, गवाहों से बात करो और यार्ड जाओ।",hud)
func order(axis):
	if career.enabled:career.order(self,axis)
	traffic.order(axis)
	gesture=1.12
	sound.play("whistle")
func serve():
	file.serve()
	district.set_present("driver",false)
	message("Custody recorded|हिरासत दर्ज","Dev hands over the yard key. Compare the three bikes by the yard shutter with Naina’s warranty.|देव ने यार्ड की चाबी दे दी। शटर के पास तीन बाइक नैना की वारंटी से मिलाएँ।",hud)
func finish(i):
	if file.submit(i):
		message("11 more|ग्यारह और",t(file.book.twist)+"\n\n"+stats(),hud,"Continue patrol|गश्त जारी रखें")
	else:message("Review returned|रिपोर्ट वापस","Your finding conflicts with the file. Review the evidence before filing again.|नतीजा रिकॉर्ड से मेल नहीं खाता। सबूत फिर से देखें।",hud)
func question(key):
	if key=="camera":pc.open(self);return
	sheet(file.book.places[key][2],"FIELD NOTES    /    17-A",hud)
	var j=0
	for a in file.book.actions.get(key,[]):
		if file.has_all(a[2]):
			var prefix="✓   " if a[1] in file.s.cards else ""
			btn(prefix+t(a[0]),125,218+j*96,964,74,record.bind(key,a[1]))
			j+=1
	if key=="driver" and "denial" in file.s.cards and file.book.has("interviews") and file.s.reply=="":
		btn("Challenge the statement|बयान पर सवाल करें",125,218+j*96,964,74,present.bind("driver"),true)
	if j<file.book.actions.get(key,[]).size():
		label("Return when you have more evidence.|और सबूत मिलने पर वापस आएँ।",128,507,910,89,22,FAINT)
func present(key):
	var q=file.book.interviews[key]
	sheet(file.book.places[key][2],"17-A    /    "+t("PRESENT EVIDENCE|सबूत दिखाएँ"),question.bind(key))
	label(q.claim,126,182,990,86,22)
	label(q.prompt,126,271,990,68,20,GOLD)
	var j=0
	for id in file.s.cards:
		if id==q.original:continue
		var row=file.book.evidence[id]
		btn(t(row[2]),126+j%3*337,355+int(j/3)*91,319,73,confront.bind(key,id),false,19)
		j+=1
func confront(key,id):
	var q=file.book.interviews[key]
	var ok=file.challenge(key,id)
	portrait(key,q.responses.get(id,q.other))
	if ok:btn("Record correction|सुधार दर्ज करें",67,608,490,71,confirm_statement.bind(key,id),true)
	else:btn("Review evidence|सबूत देखें",67,608,490,71,present.bind(key))
func confirm_statement(key,id):
	if not file.challenge(key,id):return
	if key=="tea":record_verified("tea","amend")
	else:
		file.revise(id)
		message("Amended statement|संशोधित बयान",file.book.interviews.driver.responses[id],question.bind("driver"),"Return to questions|वापस जाएँ")
func record(key,id):
	if file.book.has("interviews") and id not in file.s.cards:
		match id:
			"seal":exhibits.inspect(self);return
			"film":exhibits.footage(self);return
			"lab":exhibits.compare(self);return
			"amend":present("tea");return
	record_verified(key,id)
func record_verified(key,id):
	if id=="film" and not pc.ready(self):pc.route(self);return
	file.take(key,id)
	var e=file.book.evidence[id]
	message(e[2],e[0]+"    /    "+t(e[1])+"\n\n"+t(e[3]),question.bind(key),"Return to questions|वापस जाएँ")
func playback(i):
	if not pc.ready(self):return
	exhibits.footage(self)
	exhibits.scrub([0,5,10][i],self)
func notebook():
	if career.enabled:career.brief(self);return
	if night.enabled:
		night.notes(self)
		return
	if file.relief.active(file.s):file.relief.screen(self);return
	if on_story():
		file.season.open(self)
		return
	if file.s.phase<3:
		message("Duty log|ड्यूटी",t(file.book.stages[file.s.phase][1])+"\n\n"+t(file.book.brief),hud)
		return
	sheet(file.book.title,"CASE     /     17-A     •     "+t(profiles[file.s.difficulty]),hud)
	label(t(file.book.complaint)+"\n\n"+t(file.book.stages[file.s.phase][1]),128,175,973,207,23)
	btn(t("Evidence board|सबूत")+"   /   "+str(file.s.cards.size()),128,400,332,70,board.bind(""),true)
	btn("Timeline|समय क्रम",476,400,244,70,timeline)
	btn("Case diary|केस डायरी",128,588,264,58,nav.diary.bind(self))
	if file.s.phase==3:
		btn("Request order|अनुमति माँगें",737,400,370,70,theory)
		btn(t("Hint|मदद")+"    %d / 3"%file.s.hints,128,501,264,68,hint)
		label("Each new hint costs 5 XP. Unsupported requests lower integrity and accuracy.|हर नई मदद पर 5 XP कम। बिना सबूत अनुमति माँगने पर ईमानदारी और सटीकता कम होगी।",425,481,693,126,19,FAINT)
	else:label(stats(),128,488,984,119,22)
func hint():
	message("Field guidance|सुझाव",file.hint(),notebook)
func timeline():
	sheet("Timeline|समय क्रम","CASE    /    17-A",notebook)
	if file.s.reply!="":btn("Driver’s reply|चालक का जवाब",651,100,344,68,message.bind("Amended statement|संशोधित बयान",file.book.interviews.driver.responses[file.s.reply],timeline))
	var ids=file.s.cards.duplicate()
	ids.sort_custom(func(a,b):return file.book.evidence[a][0]<file.book.evidence[b][0])
	for i in ids.size():
		var id=ids[i]
		var e=file.book.evidence[id]
		btn(e[0]+"   /   "+t(e[2]),127+(i/5)*500,194+(i%5)*87,475,68,message.bind(e[2],t(e[1])+"\n"+t(e[3]),timeline))
func board(selected=""):
	sheet("Evidence board|सबूतों की कड़ियाँ","CASE    /    17-A     •     "+str(file.s.links.size())+" LINKS",notebook)
	var grid=Lines.new()
	grid.game=self
	put(grid,0,0,1280,720)
	var ids=file.s.cards
	for i in ids.size():
		var id=ids[i]
		var x=120+(i%5)*210
		var y=192+(i/5)*144
		var e=file.book.evidence[id]
		grid.points[id]=Vector2(x+91,y+87 if i<5 else y-5)
		btn(e[0]+"\n"+t(e[2]),x,y,181,82,choose.bind(selected,id),selected==id,18)
	if selected=="":
		label("Pick a card to read it. Pick a second to link or unlink the two. Tap the same card to deselect.|कार्ड चुनकर पढ़ें। दूसरा चुनकर कड़ी जोड़ें या हटाएँ। वही कार्ड फिर दबाकर चयन हटाएँ।",126,446,958,121,22,FAINT)
	else:
		var e=file.book.evidence[selected]
		label(e[1],127,433,930,41,20,GOLD)
		label(e[3],127,479,977,114,22)
	if selected=="seal" and file.s.phase==3:btn("Inspect again|फिर जाँचें",779,586,336,62,exhibits.inspect.bind(self))
	if selected=="film":
		if pc.ready(self):btn("Use computer|कंप्यूटर चलाएँ",779,586,336,62,pc.open.bind(self))
		else:btn("Locate CCTV PC|कंप्यूटर दिखाएँ",779,586,336,62,pc.route.bind(self))
func choose(a,b):
	if a=="" or file.s.phase!=3:board(b)
	else:
		file.link(a,b)
		board()
func theory():
	sheet("Whose pickup was it?|बाइक कौन ले गया?","REQUEST    /    17-A",notebook)
	label(["Link the vehicle to its record, clarify the sighting and hear the driver.|वाहन को रिकॉर्ड से जोड़ें, गवाही साफ़ करें और चालक से पूछें।","Connect the physical and vehicle records. Clarify the sighting and hear the driver.|वस्तु और वाहन की कड़ियाँ जोड़ें। गवाही साफ़ करें और चालक से पूछें।","Include links for both contradictions as well as physical and vehicle proof. Record a correction.|दोनों विरोधाभास, वस्तु और वाहन के सबूत जोड़ें। सुधरा बयान लें।"][file.s.difficulty],126,188,968,160,23)
	for i in file.book.suspects.size():btn(file.book.suspects[i],127+i*329,388,310,69,request.bind(i))
	label(t("Submit exactly %d links. Your board has %d. Remove extra links first.|ठीक %d कड़ियाँ दें। अभी %d हैं। अतिरिक्त कड़ियाँ हटाएँ।")%[[1,2,4][file.s.difficulty],file.s.links.size()],127,502,946,83,21,FAINT)
func request(i):
	if file.needs_reply():
		message("Record the driver’s reply|चालक का जवाब लें","Go back to the driver. Present a record that contradicts his statement and record his response.|चालक के पास लौटें। उसके बयान से टकराने वाला रिकॉर्ड दिखाकर जवाब दर्ज करें।",notebook)
		return
	if file.s.links.size()!=[1,2,4][file.s.difficulty]:
		message("Review the board|कड़ियाँ जाँचें","Check the number of links first. No request sent.|पहले कड़ियाँ गिनें। अभी आवेदन नहीं भेजा।",notebook)
		return
	if file.request(i):
		message("Order 17-A issued|आदेश 17-A जारी","Locate the driver at the dispatch yard and explain the order.|यार्ड में चालक को ढूँढें और आदेश समझाएँ।",hud)
	else:message("Order refused|अनुमति नहीं मिली","The file fails to support this request. Reconsider the statements and your links. Integrity −5, accuracy −10.|फ़ाइल से इसकी पुष्टि नहीं हुई। बयान और कड़ियाँ फिर देखें। ईमानदारी −5, सटीकता −10।",notebook)
func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED] and career.enabled:career.suspended=false
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and page=="play":
		player.velocity.x=0.
		player.velocity.z=0.
		if not career.enabled:pause_game()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and playing and career.enabled:
		career.suspended=true
		stick_id=-1
		look_id=-1
		joy=Vector2.ZERO
		checkpoint()
		if page=="play":pause_game()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and page=="drive":pause_game()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and page!="menu":
		if career.enabled and not playing:menu();return
		if page=="statement":career.hall.walk(self)
		elif page in ["play","drive"]:pause_game()
		elif page=="sheet" and not playing:menu()
		else:hud()
# Screen drag on a held movement pad must coexist with a second finger.
# Godot's emulated mouse can only represent the primary pointer.
func motion_key(e):
	if e.index in held_buttons:
		if not e.pressed:held_buttons.erase(e.index)
		return true
	if not e.pressed or e.canceled or stick_id<0 or e.index==stick_id:return false
	if duty or page!="play":return false
	for button in [sprint_button,crouch_button,jump_button,view_button]:
		if is_instance_valid(button) and button.is_visible_in_tree() and button.get_global_rect().has_point(e.position):
			held_buttons[e.index]=true
			button.pressed.emit()
			return true
	return false
func pad_input(pos):
	var delta=pos-origin
	var amount=delta.length()
	foot.reach=amount
	# Keep a neutral centre, a full walking band and a separate outer sprint.
	var value=clampf((amount-9.)/60.,0.,1.)
	joy=delta.normalized()*value
	boost=page=="play" and not crouch and amount>(97. if boost else 118.)
func touch(id,pos,down):
	if not down:
		if id==stick_id:
			if page=="play" and not duty:move_pad(pad_home)
			foot.course(Vector2.ZERO,yaw)
			stick_id=-1
			foot.reach=0.
			joy=Vector2.ZERO
			boost=false
		if id==look_id:look_id=-1
		return
	if duty or id==stick_id or id==look_id:return
	if side*(pos.x-640)<0 and pos.y>250:
		if stick_id!=-1:return
		stick_id=id
		origin=pos
		if page=="play":
			var center=ring.position+ring.size*.5
			if pos.distance_to(center)<=89.:
				origin=center
				pad_input(pos)
			else:
				move_pad(pos.clamp(Vector2(90,276),Vector2(1190,628)))
	elif look_id==-1:
		look_id=id
func drag(id,pos,delta):
	if id==stick_id:pad_input(pos)
	elif id==look_id:
		if page=="hall":return
		if page=="shed":
			var shed=file.season.ops.shed
			shed.heading-=delta.x*.005*sensitivity
			shed.pitch=clampf(shed.pitch-delta.y*.004*sensitivity,-.91,.46)
			return
		yaw-=delta.x*.005*sensitivity
		pitch=clampf(pitch-delta.y*.004*sensitivity,-.93,.42)
func _input(e):
	if career.enabled and (e is InputEventScreenTouch or e is InputEventKey or e is InputEventScreenDrag or e is InputEventMouseButton):career.activity()
	if page=="drive":
		if e is InputEventScreenTouch:drive.pointer(e.index,e.position-ui.global_position,e.pressed)
		if e is InputEventMouseButton and e.button_index==1 and e.device!=-1:drive.pointer(-2,e.position-ui.global_position,e.pressed)
		return
	if page=="seal" and ((e is InputEventScreenDrag) or (e is InputEventMouseMotion and e.device!=-1 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))):
		exhibits.flip_goal+=e.relative.x*.014
		exhibits.angle=exhibits.flip_goal
	if page not in ["play","shed","hall"]:return
	if e is InputEventScreenTouch:
		if motion_key(e):
			get_viewport().set_input_as_handled()
			return
		if not e.pressed or e.canceled:touch(e.index,e.position,false)
	if e is InputEventMouseButton and not e.pressed:touch(-2,e.position,false)
	if e is InputEventScreenDrag:drag(e.index,e.position-ui.global_position,e.relative)
	if e is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and e.device!=-1:
		drag(-2,e.position-ui.global_position,e.relative)
func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if page=="intro":hud()
		elif page=="hall":
			if e.keycode==KEY_E:career.hall.talk(self)
			if e.keycode==KEY_ESCAPE:hud()
		elif page=="statement" and e.keycode==KEY_ESCAPE:career.hall.walk(self)
		elif page=="lineup":
			match e.keycode:
				KEY_LEFT:career.lineup.choose(self,-1)
				KEY_RIGHT:career.lineup.choose(self,1)
				KEY_R:career.lineup.rotate()
				KEY_D:career.lineup.details(self)
				KEY_E:career.lineup.submit(self)
				KEY_ESCAPE:career.brief(self)
		elif page=="shed":
			match e.keycode:
				KEY_E:file.season.ops.shed.inspect(self)
				KEY_L:file.season.ops.shed.toggle()
				KEY_ESCAPE:hud()
		elif page=="shed_zoom" and e.keycode==KEY_ESCAPE:hud()
		elif page=="drive":
			match e.keycode:
				KEY_ESCAPE:pause_game()
				KEY_R:drive.shift()
				KEY_E:drive.dismount(self)
				KEY_L:drive.lights()
				KEY_H:drive.warning()
				KEY_M:citymap()
				KEY_B:notebook()
				KEY_V:drive.view()
		elif page=="play":
			match e.keycode:
				KEY_ESCAPE:pause_game()
				KEY_B:notebook()
				KEY_M:citymap()
				KEY_E:
					if nearest()=="" and drive.near(self):drive.board(self)
					else:interact()
				KEY_F:drive.board(self)
				KEY_V:view()
				KEY_SPACE:jump()
				KEY_C:toggle_crouch()
				KEY_1,KEY_2,KEY_0:
					if duty:order({KEY_1:0,KEY_2:1,KEY_0:-1}[e.keycode])
		return
	if page not in ["play","shed","hall"]:return
	if e is InputEventScreenTouch and e.pressed and not e.canceled:touch(e.index,e.position-ui.global_position,true)
	if e is InputEventMouseButton and e.button_index==1 and e.pressed and e.device!=-1:
		touch(-2,e.position-ui.global_position,true)
func _physics_process(dt):
	exhibits.tick(self,dt)
	if career.enabled:career.tick(self,dt)
	clock+=dt
	if page in ["menu","intro","play","drive"]:
		traffic.tick(dt,player.position,drive.car.root)
		district.signals(traffic.active,duty or (file.s.phase==1 and page=="play"))
		district.life(dt,player.position,drive.car.root,traffic)
	if page in ["hall","statement"]:
		if not career.suspended:career.hall.tick(self,dt)
		return
	if page=="lineup":career.lineup.tick(self,dt);return
	if page=="hearing":file.season.ops.hearing.tick(self,dt);return
	if page in ["shed","shed_zoom"]:file.season.ops.shed.tick(self,dt);return
	if page=="drive":
		drive.tick(self,dt)
		if drive.alert:file.season.ops.beacon(self)
		return
	if page=="menu":gait.update(avatar,0,dt)
	if page=="interview":
		for id in district.actors:district.idle[id].update(district.actors[id],0,dt)
	if page=="intro":
		cam.position=Vector3(10-9*minf(1,clock/7),9-5*minf(1,clock/7),4)
		cam.look_at(Vector3(-15,1.7,-10))
		return
	if page!="play":return
	gesture=maxf(0,gesture-dt)
	if duty:
		cam.position=Vector3(0,14,11.8)
		cam.look_at(Vector3.ZERO)
		animate(0,dt)
		refresh()
		if career.enabled:career.traffic_complete(self);return
		if traffic.done():
			duty=false
			gesture=0
			traffic.manual=false
			file.clear_road(traffic.score())
			yaw=-.95
			message(t("Junction clear|रास्ता साफ़")+"    /    %d"%file.s.traffic,"Dispatch to Rana. Courier waiting by the shops northeast of you. Missing bike. Take her statement.|राणा, उत्तर-पूर्व की दुकानों के पास कूरियर खड़ी है। बाइक गुम है। बयान लो।",hud)
		return
	var keys=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	var vec=(joy+keys).limit_length()
	var direction=foot.course(vec,yaw)
	var fast=not crouch and (boost or sprint or Input.is_key_pressed(KEY_SHIFT))
	var speed=foot.pace(vec.length(),fast,crouch,keys!=Vector2.ZERO,Input.is_key_pressed(KEY_CTRL))
	var desired=direction*speed
	var planar=Vector2(player.velocity.x,player.velocity.z)
	var airborne=player.velocity.y>0. or not player.is_on_floor()
	planar=foot.steer(dt,planar,avatar.rotation.y,direction,speed,airborne,first)
	avatar.rotation.y=foot.facing
	turn=foot.lean
	player.velocity.x=planar.x
	player.velocity.z=planar.y
	player.velocity.y=maxf(-24,player.velocity.y-12*dt)
	var next=player.position+player.velocity*dt
	for c in traffic.cars:
		var delta=next-traffic.point(c)
		var offset=Vector2(abs(delta.x),abs(delta.z))
		if c.lane>=2:offset=Vector2(offset.y,offset.x)
		if offset.x<2.34 and offset.y<1.19:
			player.velocity.x=0
			player.velocity.z=0
	if yard.active(self):
		for model in yard.bikes:
			var gap=model.to_local(player.position+player.velocity*dt)
			if abs(gap.x)<.55 and abs(gap.z)<1.22 and gap.length_squared()<model.to_local(player.position).length_squared():
				player.velocity.x=0
				player.velocity.z=0
	if night.enabled:
		for van in night.vans:
			var p=van.to_local(player.position+player.velocity*dt)
			if absf(p.x)<1.28 and absf(p.z)<2.41 and p.length_squared()<van.to_local(player.position).length_squared():
				player.velocity.x=0
				player.velocity.z=0
	player.move_and_slide()
	var actual=Vector2(player.get_real_velocity().x,player.get_real_velocity().z)
	if actual.length()>.38 and player.is_on_wall() and actual.normalized().dot(desired.normalized())<.9:
		var follow=atan2(-actual.x,-actual.y)
		avatar.rotation.y=rotate_toward(avatar.rotation.y,follow,dt*7.)
	if chase and not first and player.is_on_floor():
		yaw=foot.follow(dt,yaw,avatar.rotation.y,actual.length(),look_id!=-1)
	gait.released=vec.is_zero_approx()
	gait.anticipation=foot.anticipation
	animate(actual.length(),dt)
	var running=actual.length()>4.4
	var state=t("SPRINT|दौड़") if running else t("JOG|हल्की दौड़") if actual.length()>2.12 else t("WALK|चाल") if actual.length()>.1 else t("MOVE|चलें")
	if pad_label.text!=state:
		pad_label.text=state
		pad_label.add_theme_color_override("font_color",Color(GOLD if running else WHITE))
	var goal=58. if first else 52.+7.*smoothstep(1.6,6.05,actual.length())
	cam.fov=lerpf(cam.fov,goal,1.-exp(-dt*6.))
	knob.position=ring.position+Vector2(54,54)+joy*(56.+17.*smoothstep(65.,118.,foot.reach))
	camera_follow(dt)
	refresh()
func animate(speed,dt):
	# The contact patch belongs on the pavement. Directional shadows still cast in flight.
	avatar.get_node("ContactShadow").visible=player.is_on_floor()
	if gait.update(avatar,speed,dt,crouch,player.is_on_floor(),minf(1,gesture*4),traffic.request,turn,foot.swivel,avatar.global_transform):
		sound.play("step")
func camera_follow(dt=0.):
	var h=foot.camera_height(dt,crouch,player.velocity.y,player.is_on_floor())
	var pivot=player.position+Vector3.UP*(h if first else h-.13)
	cam.rotation=Vector3(pitch,yaw,0)
	var pace=smoothstep(1.4,6.05,Vector2(player.velocity.x,player.velocity.z).length())
	var shoulder=foot.shoulder(dt,pace,turn)
	var end=pivot+cam.basis.z*(3.05+.56*pace)+cam.basis.x*shoulder
	# Looking up should never send the lens beneath the road.
	end.y=maxf(end.y,player.position.y+.24)
	# A ray can skim over the physical body and run through the roof and light bar.
	if not drive.riding:
		var unit=drive.car.root
		var roof=AABB(Vector3(-1.105,-.1,-2.35),Vector3(2.21,2.54,4.70))
		var point=roof.intersects_segment(unit.to_local(pivot),unit.to_local(end))
		if point!=null:end=pivot.move_toward(end,maxf(0,pivot.distance_to(unit.to_global(point))-.13))
	var space=get_world_3d().direct_space_state
	var query=PhysicsRayQueryParameters3D.create(pivot,end,1|8,[player.get_rid()])
	var limit=pivot.distance_to(end)
	for offset in [Vector3.ZERO,cam.basis.x*.14,cam.basis.x*-.14]:
		query.from=pivot+offset
		query.to=end+offset
		var hit=space.intersect_ray(query)
		if hit:limit=minf(limit,maxf(.0,query.from.distance_to(hit.position)-.22))
	end=pivot.move_toward(end,limit)
	end=pivot.move_toward(end,foot.boom(dt,pivot.distance_to(end)))
	avatar.visible=not first and pivot.distance_to(end)>.81
	cam.position=end if avatar.visible else pivot

func incident():
	var r=file.s.property
	if r.is_empty():
		sheet("Lost property|खोया सामान","RADIO    /    17-B",hud)
		label(property_case.data.brief,127,201,945,254,24)
		btn("Take the call|कॉल लें",128,518,443,71,start_incident,true)
		btn("17-C   /   The flood list|17-C   /   बाढ़ राहत सूची",602,518,506,71,file.relief.screen.bind(self))
		return
	sheet(property_case.data.objects[r.item],"RADIO    /    17-B",hud)
	if r.done:
		label("Property returned. The receipt is on file.|सामान वापस कर दिया। रसीद फ़ाइल में है।",127,215,990,85,24)
		label(stats(),127,350,975,145,22,FAINT)
		btn("17-C   /   The flood list|17-C   /   बाढ़ राहत सूची",127,515,590,71,file.relief.screen.bind(self),true)
		return
	if not r.examined:
		label(t("Check the item at |यहाँ सामान जाँचें   ")+t(file.book.places[r.spot][2]),127,211,960,135,26)
		return
	label(t("Contents and mark   /   |सामान और निशान   /   ")+describe(r.proof),127,189,990,58,24,GOLD)
	for i in 3:
		var key=property_case.data.people[i]
		var text=describe(r.claims[i]) if key in r.seen else t("Visit claimant|दावेदार से मिलें")
		label(t(file.book.places[key][2])+"     •     "+text,127,263+78*i,760,67,20)
		if r.seen.size()==3:btn("Return item|सौंपें",912,263+78*i,228,58,return_item.bind(i))
	label("Check both details before returning the item.|सामान लौटाने से पहले दोनों निशान देखें।",128,525,966,87,21,FAINT)
func describe(pair):
	return t(property_case.data.contents[pair[0]])+"   +   "+t(property_case.data.marks[pair[1]])
func start_incident():
	file.s.property=property_case.create(randi())
	checkpoint()
	incident()
func return_item(index):
	var good=property_case.resolve(file.s,index)
	checkpoint()
	if good:message("Receipt signed|रसीद मिली","The owner verified both features. Property returned.|दोनों निशान मिले। सामान वापस किया।",hud)
	else:message("Handover paused|सामान रोक लिया","Details differ. Check the notes. Trust −5 on the first error.|पहचान मेल नहीं खाई। बयान देखें। पहली गलती पर भरोसा −5।",incident)
func post_case():
	var r=file.s.property
	return file.s.phase==6 and not r.is_empty() and not r.done
