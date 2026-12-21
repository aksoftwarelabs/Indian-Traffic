extends RefCounted
var shapes={}
var mats={}
var batches={}
var world
var font=preload("res://fonts/BarlowCondensed_700Bold.ttf")
var hi=preload("res://fonts/NotoSansDevanagari-Regular.ttf")
func _init(root):
	world=root
	var ball=SphereMesh.new()
	ball.radial_segments=12
	ball.rings=6
	var rod=CylinderMesh.new()
	rod.height=1
	rod.radial_segments=12
	shapes={"b":BoxMesh.new(),"o":ball,"c":rod}
func mat(tint):
	if not mats.has(tint):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(tint)
		m.roughness=0.78
		mats[tint]=m
	return mats[tint]
func group(parent,p=Vector3.ZERO):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n
func piece(parent,k,p,d,col,rot=Vector3.ZERO):
	var t=Transform3D(Basis.from_euler(rot).scaled_local(d),p)
	if parent==world:
		var key=k+col
		if not batches.has(key):batches[key]=[]
		batches[key].append(t)
		return
	var n=MeshInstance3D.new()
	n.mesh=shapes[k]
	n.material_override=mat(col)
	n.transform=t
	parent.add_child(n)
func bake():
	for key in batches:
		var unit=MultiMesh.new()
		unit.transform_format=MultiMesh.TRANSFORM_3D
		unit.mesh=shapes[key.left(1)]
		unit.instance_count=batches[key].size()
		for i in unit.instance_count:unit.set_instance_transform(i,batches[key][i])
		var batch=MultiMeshInstance3D.new()
		batch.multimesh=unit
		batch.material_override=mat(key.substr(1))
		world.add_child(batch)
	batches.clear()
func signboard(parent,words,p,px,colour="fff6df",angle=0.0,hindi=false):
	var n=Label3D.new()
	n.font=hi if hindi else font
	n.font_size=64
	n.pixel_size=px/64.0
	n.text=words
	n.position=p
	n.rotation.y=angle
	n.modulate=Color(colour)
	n.outline_size=0
	n.double_sided=false
	n.visibility_range_end=52
	parent.add_child(n)
	return n
func block(p,d,col,solid=false,rot=Vector3.ZERO):
	piece(world,"b",p,d,col,rot)
	if solid:wall(p,d)
func wall(p,d):
	var body=StaticBody3D.new()
	var collider=CollisionShape3D.new()
	var shape=BoxShape3D.new()
	shape.size=d
	collider.shape=shape
	world.add_child(body)
	body.position=p
	body.add_child(collider)
func link(a,b,r,col):
	var v=b-a
	piece(world,"c",(a+b)/2,Vector3(r,v.length(),r),col,Quaternion(Vector3.UP,v.normalized()).get_euler())

# Cross sections allow shaped uniforms and bodywork to share one mesh builder.
func loft(parent,sections,col,axis=false):
	var builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings=[]
	for row in sections:
		var ring=[]
		for i in 12:
			var a=i*TAU/12
			var v=Vector3(cos(a)*row[1],row[0],sin(a)*row[2]+row[3])
			ring.append(Vector3(v.x,v.z,v.y) if axis else v)
		rings.append(ring)
	for j in range(rings.size()-1):
		for i in 12:
			var h=(i+1)%12
			var corners=[rings[j][i],rings[j][h],rings[j+1][h],rings[j+1][i]]
			for k in ([0,1,2,0,2,3] if not axis else [0,3,2,0,2,1]):
				builder.add_vertex(corners[k])
	builder.generate_normals()
	var n=MeshInstance3D.new()
	n.mesh=builder.commit()
	n.material_override=mat(col)
	parent.add_child(n)

func person(parent,p,shirt,police=false):
	var body=group(parent,p)
	var skin={"c8a574":"ac7152","167c79":"a86445","e8c9a1":"8a5033","ac4340":"b37656","4c6380":"9f5f46"}.get(shirt,"a56243")
	var tied=shirt in ["c8a574","167c79","ac4340"]
	var pants="927348" if police else "263744"
	var dark="241f20"
	var hips=group(body,Vector3(0,0.92,0))
	hips.name="Hips"
	loft(hips,[[-.11,.14,.10,0],[.01,.173,.135,0],[.15,.15,.105,0],[.36,.21,.14,-.01],[.49,.216,.111,0],[.54,.095,.083,0],[.55,0,0,0]],shirt)
	piece(hips,"o",Vector3(0,.018,0),Vector3(.378,.071,.309),dark)
	piece(hips,"b",Vector3(0,.02,-.146),Vector3(.071,.046,.018),"d8b763")
	piece(hips,"c",Vector3(0,.566,0),Vector3(.131,.138,.131),skin)
	loft(hips,[[.56,.045,.045,-.05],[.613,.079,.096,-.022],[.70,.099,.119,-.01],[.79,.089,.106,0],[.83,.072,.075,0],[.843,0,0,0]],skin)
	piece(hips,"o",Vector3(0,.751,.033),Vector3(.218,.221,.217),dark)
	piece(hips,"o",Vector3(0,.626,-.12),Vector3(.056,.011,.011),"763e2c")
	if tied:
		piece(hips,"o",Vector3(0,.704,.127),Vector3(.147,.152,.122),dark)
		if not police:
			piece(hips,"o",Vector3(0,.578,.148),Vector3(.117,.34,.078),dark)
			piece(hips,"o",Vector3(0,.458,-.144),Vector3(.383,.109,.069),"cba367")
	elif shirt=="e8c9a1":
		piece(hips,"o",Vector3(0,.646,-.115),Vector3(.118,.033,.029),"4a3931")
		piece(hips,"o",Vector3(0,.601,-.068),Vector3(.156,.083,.113),"4a3931")
	piece(hips,"o",Vector3(0,.683,-.125),Vector3(.033,.05,.04),skin)
	for side in [-1,1]:
		var x=side*.096
		piece(hips,"o",Vector3(x,.685,0),Vector3(.037,.065,.04),skin)
		piece(hips,"o",Vector3(x*.41,.713,-.122),Vector3(.034,.014,.014),"d2bbaa")
		piece(hips,"o",Vector3(x*.41,.713,-.128),Vector3(.014,.014,.012),dark)
		piece(hips,"o",Vector3(x*.43,.738,-.118),Vector3(.06,.01,.014),dark)
		piece(hips,"b",Vector3(x,.33,-.132),Vector3(.109,.119,.019),shirt)
		var arm=group(hips,Vector3(side*.21,.439,0))
		arm.name="Arm"+str(side)
		arm.rotation.z=side*.11
		piece(arm,"o",Vector3(0,-.078,0),Vector3(.134,.29,.149),shirt)
		piece(arm,"c",Vector3(0,-.185,0),Vector3(.122,.07,.122),shirt)
		piece(arm,"o",Vector3(0,-.29,0),Vector3(.097,.265,.097),skin)
		var elbow=group(arm,Vector3(0,-.306,0))
		elbow.rotation.x=.19
		piece(elbow,"o",Vector3(0,-.113,0),Vector3(.087,.284,.084),skin)
		piece(elbow,"o",Vector3(0,-.287,-.006),Vector3(.07,.139,.094),skin)
		var leg=group(hips,Vector3(x,-.039,0))
		leg.name="Leg"+str(side)
		loft(leg,[[-.447,.066,.075,0],[-.34,.08,.084,0],[-.11,.092,.114,0],[.012,.094,.105,0],[.059,0,0,0]],pants)
		var knee=group(leg,Vector3(0,-.41,0))
		knee.name="Knee"
		loft(knee,[[-.40,.072,.078,0],[-.19,.076,.088,.014],[0,.068,.078,0],[.039,.066,.069,0]],pants)
		piece(knee,"o",Vector3(0,-.413,-.043),Vector3(.155,.127,.282),dark)
		if police:
			piece(hips,"b",Vector3(side*.174,.504,0),Vector3(.156,.028,.077),"655033",Vector3(0,0,-side*.16))
			piece(arm,"b",Vector3(side*.06,-.089,0),Vector3(.014,.076,.072),"233956")
	if police:
		piece(hips,"c",Vector3(0,.81,0),Vector3(.255,.082,.255),"ae8b56")
		piece(hips,"c",Vector3(0,.783,0),Vector3(.257,.03,.257),"482d23")
		piece(hips,"o",Vector3(0,.767,-.101),Vector3(.218,.019,.205),dark)
		piece(hips,"b",Vector3(0,.818,-.129),Vector3(.045,.047,.012),"ffdda2")
		piece(hips,"b",Vector3(.165,.027,.076),Vector3(.077,.153,.07),"222632")
		piece(hips,"c",Vector3(.165,.146,.076),Vector3(.012,.108,.012),"24252c")
		piece(hips,"b",Vector3(0,.36,.128),Vector3(.242,.086,.023),"493e30")
		signboard(hips,"POLICE",Vector3(0,.36,.142),.075)
	combine(body)
	return body

func car(parent,tint,medic=false):
	var n=group(parent)
	for side in [-1,1]:
		for end in [-1,1]:
			piece(n,"c",Vector3(side*.83,.339,end*1.19),Vector3(.666,.21,.666),"1c2126",Vector3(0,0,PI/2))
			piece(n,"c",Vector3(side*.94,.339,end*1.19),Vector3(.396,.018,.396),"a3a8a6",Vector3(0,0,PI/2))
			piece(n,"b",Vector3(side*.61,.692,end*1.981),Vector3(.399,.148,.051),"fff0b8" if end<0 else "aa342b")
		piece(n,"b",Vector3(side*.944,1.022,-.66),Vector3(.187,.125,.18),tint)
	piece(n,"b",Vector3(0,.579,0),Vector3(1.706,.492,3.947),tint)
	piece(n,"b",Vector3(0,.827,0),Vector3(1.743,.122,3.81),tint)
	piece(n,"b",Vector3(0,.531,-1.986),Vector3(.766,.188,.02),"212932")
	piece(n,"b",Vector3(0,.424,1.98),Vector3(.47,.127,.019),"ffe59a")
	if medic:
		piece(n,"b",Vector3(0,1.449,.477),Vector3(1.744,1.37,3.014),tint)
		piece(n,"b",Vector3(0,1.32,-1.168),Vector3(1.672,.922,.489),"344954",Vector3(.337,0,0))
		piece(n,"b",Vector3(0,2.201,-.54),Vector3(.912,.141,.29),"eb3d31")
		for side in [-1,1]:
			piece(n,"b",Vector3(.88*side,.901,.226),Vector3(.025,.226,3.456),"c63728")
			signboard(n,"AMBULANCE",Vector3(.895*side,1.483,.49),.416,"c92520",side*PI/2)
	else:
		piece(n,"b",Vector3(0,1.069,.122),Vector3(1.554,.53,1.94),"304752")
		for side in [-1,1]:
			piece(n,"b",Vector3(0,1.089,side*1.064+.122),Vector3(1.546,.666,.288),"344e5d",Vector3(-side*.66,0,0))
			piece(n,"b",Vector3(side*.78,1.086,.186),Vector3(.04,.47,.095),"202731")
		piece(n,"b",Vector3(0,1.372,.12),Vector3(1.561,.108,1.994),tint)
	combine(n)
	return n

# Collapse rigid parts into a vertex-coloured surface. Preserve animation pivots.
func combine(node):
	var builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count=0
	for child in node.get_children():
		if not child is MeshInstance3D:
			if child.get_child_count()>0:combine(child)
			continue
		var data=child.mesh.surface_get_arrays(0)
		var vertices=data[Mesh.ARRAY_VERTEX]
		var normals=data[Mesh.ARRAY_NORMAL]
		var indices=data[Mesh.ARRAY_INDEX]
		if not indices or indices.size()==0:indices=range(vertices.size())
		var normal_basis=child.basis.inverse().transposed()
		for i in indices:
			builder.set_color(child.material_override.albedo_color)
			builder.set_normal((normal_basis*normals[i]).normalized())
			builder.add_vertex(child.transform*vertices[i])
			count+=1
		child.free()
	if count>0:
		if not mats.has("vertex"):
			var material=StandardMaterial3D.new()
			material.vertex_color_use_as_albedo=true
			material.vertex_color_is_srgb=true
			mats["vertex"]=material
		var merged=MeshInstance3D.new()
		builder.index()
		merged.mesh=builder.commit()
		merged.material_override=mats.vertex
		node.add_child(merged)
func bike(parent):
	var n=group(parent)
	for i in [-1,1]:
		var tyre=TorusMesh.new()
		tyre.inner_radius=.218
		tyre.outer_radius=.328
		tyre.rings=24
		tyre.ring_segments=8
		shapes["wheel"]=tyre
		var hub=Vector3(0,.34,i*.695)
		piece(n,"wheel",hub,Vector3.ONE,"1b2026",Vector3(0,0,PI/2))
		piece(n,"c",hub,Vector3(.46,.081,.46),"999e9c",Vector3(0,0,PI/2))
		piece(n,"c",hub,Vector3(.154,.146,.154),"33404b",Vector3(0,0,PI/2))
		piece(n,"c",Vector3(.081*i,.651,-.579),Vector3(.057,.782,.057),"505660",Vector3(.33,0,0))
		piece(n,"c",Vector3(.146*i,.4,.474),Vector3(.088,.7,.088),"c6bdaf",Vector3(1.79,0,0))
	piece(n,"b",Vector3(0,.41,0),Vector3(.347,.386,.55),"343435")
	piece(n,"o",Vector3(0,.739,-.19),Vector3(.49,.37,.74),"105d9e")
	piece(n,"o",Vector3(.225,.739,-.211),Vector3(.062,.195,.178),"f9eee5")
	piece(n,"o",Vector3(.241,.776,-.18),Vector3(.049,.153,.148),"105d9e")
	piece(n,"o",Vector3(0,.76,.424),Vector3(.443,.184,.946),"302a25")
	piece(n,"c",Vector3(0,.93,-.62),Vector3(.223,.207,.223),"eeddaf",Vector3(PI/2,0,0))
	piece(n,"c",Vector3(0,1.056,-.42),Vector3(.05,.77,.05),"171f26",Vector3(0,0,PI/2))
	combine(n)
	return n
func recovery_truck(parent):
	var n=group(parent)
	for side in [-1,1]:
		for z in [-1.49,1.55]:
			piece(n,"c",Vector3(.936*side,.366,z),Vector3(.749,.233,.749),"202023",Vector3(0,0,PI/2))
			piece(n,"c",Vector3(1.056*side,.366,z),Vector3(.456,.025,.456),"b9aa91",Vector3(0,0,PI/2))
	piece(n,"b",Vector3(0,.648,0),Vector3(1.9,.296,4.79),"39414a")
	piece(n,"b",Vector3(0,.833,.78),Vector3(2.13,.125,3.29),"dc9a32")
	piece(n,"b",Vector3(0,1.01,-1.57),Vector3(1.844,.588,1.658),"cb882b")
	piece(n,"b",Vector3(0,1.712,-1.57),Vector3(1.805,.833,1.586),"294050")
	piece(n,"b",Vector3(0,2.153,-1.57),Vector3(1.914,.115,1.701),"dd9a31")
	piece(n,"b",Vector3(1.016,1.79,-2.084),Vector3(.363,.067,.065),"242326")
	piece(n,"b",Vector3(1.183,1.822,-2.081),Vector3(.142,.248,.171),"222328")
	piece(n,"o",Vector3(1.166,1.391,-2.079),Vector3(.203,.86,.49),"b3221d")
	for end in [-1,1]:
		piece(n,"o",Vector3(1.162,1.425,-2.079+end*.29),Vector3(.19,.65,.183),"8e1517",Vector3(-end*.31,0,0))
		piece(n,"c",Vector3(0,1.601,.62+end*.329),Vector3(.054,.41,.054),"d77020",Vector3(0,0,PI/2))
		for sign_x in [-1,1]:
			piece(n,"c",Vector3(sign_x*.64,1.295,.64+end*.312),Vector3(.045,1.235,.045),"e98729",Vector3(0,0,sign_x*1.02))
	piece(n,"b",Vector3(0,1.057,2.37),Vector3(2.06,.36,.084),"344456")
	signboard(n,"T-9",Vector3(0,1.064,2.418),.4)
	signboard(n,"T-9",Vector3(1.074,.669,.79),.449,"ffffdf",PI/2)
	combine(n)
	return n
