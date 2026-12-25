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
		var tint=key.substr(1)
		if tint in ["454a50","9c8c79","cfb999","e0c497","a55339","cea477","b88066","d3ac83","ad9478","956e54","ccba98","b87855","a19783","dfb475","a17c69","d2b99c","ad835f"]:
			var finish=ShaderMaterial.new()
			finish.shader=preload("res://src/surface.gdshader")
			finish.set_shader_parameter("base",Color(tint))
			finish.set_shader_parameter("kind",0.0 if tint=="454a50" else 1.0 if tint=="9c8c79" else 2.0)
			batch.material_override=finish
		else:batch.material_override=mat(tint)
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
	return body
func link(a,b,r,col):
	var v=b-a
	piece(world,"c",(a+b)/2,Vector3(r,v.length(),r),col,Quaternion(Vector3.UP,v.normalized()).get_euler())

# Cross sections allow shaped uniforms and bodywork to share one mesh builder.
func loft(parent,sections,col,axis=false):
	var builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings=[]
	var segments=20 if parent!=world and not axis else 12
	for row in sections:
		var ring=[]
		for i in segments:
			var a=i*TAU/segments
			var v=Vector3(cos(a)*row[1],row[0],sin(a)*row[2]+row[3])
			ring.append(Vector3(v.x,v.z,v.y) if axis else v)
		rings.append(ring)
	for j in range(rings.size()-1):
		for i in segments:
			var h=(i+1)%segments
			var corners=[rings[j][i],rings[j][h],rings[j+1][h],rings[j+1][i]]
			for k in ([0,1,2,0,2,3] if not axis else [0,3,2,0,2,1]):
				builder.add_vertex(corners[k])
	builder.generate_normals()
	var n=MeshInstance3D.new()
	n.mesh=builder.commit()
	n.material_override=mat(col)
	parent.add_child(n)

var anatomy=JSON.parse_string(FileAccess.get_file_as_string("res://data/anatomy.json"))
var anatomies={}
func skin_part(node,kind,skin,side,variant):
	var code=kind+skin+str(side)+str(variant)
	if not anatomies.has(code):
		var source=anatomy[kind]
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(0,source[0].size(),3):
			var x=source[0][i]
			var y=source[0][i+1]
			var z=source[0][i+2]
			var col=Color(skin)
			var pos:Vector3
			if kind=="head":
				var ax=abs(x)
				pos=Vector3(x*(.11+.005*variant),.53+(y-5.8)*.107,(.45-z)*.104)
				if z>1.22:
					if abs(y-6.585)<.073 and ax<.231:col=col.lerp(Color("843e38"),.64)
					if abs(y-7.25)<.152 and ax>.132 and ax<.515:col=col.darkened(.14)
					if ax>.135 and ax<.545 and abs(y-(7.49-.65*abs(ax-.34)))<.048:col=Color("362321")
					if variant==1 and y<6.48:col=col.darkened(.26)
				if y>7.85-.68*maxf(0,1.37-z) or (z<.57 and y>6.88):col=Color("241b19")
			else:
				var curl=clampf((y-.68)/1.1,0,1)
				pos=Vector3(-(x*.079+.054*curl*curl)*side,-.249-y*.098+.023*curl*curl,-z*(.096-.023*curl))
			st.set_color(col)
			st.add_vertex(pos)
		for i in range(0,source[1].size(),3):
			var rev=kind=="hand" and side<0
			for k in ([0,2,1] if rev else [0,1,2]):st.add_index(int(source[1][i+k]))
		st.generate_normals()
		if kind=="head":
			var arrays=st.commit_to_arrays()
			var verts=arrays[Mesh.ARRAY_VERTEX].duplicate()
			var blend=[]
			blend.resize(Mesh.ARRAY_MAX)
			for i in verts.size():
				var v=verts[i]
				var jaw=(1.-smoothstep(.604,.616,v.y))*smoothstep(.54,.583,v.y)*smoothstep(.038,.101,-v.z)
				verts[i]+=Vector3(0,-.009,.002)*jaw
			blend[Mesh.ARRAY_VERTEX]=verts
			blend[Mesh.ARRAY_NORMAL]=arrays[Mesh.ARRAY_NORMAL]
			var face=ArrayMesh.new()
			face.add_blend_shape("Answer")
			face.blend_shape_mode=Mesh.BLEND_SHAPE_MODE_NORMALIZED
			face.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[blend])
			anatomies[code]=face
		else:
			var arrays=st.commit_to_arrays()
			var verts=arrays[Mesh.ARRAY_VERTEX].duplicate()
			for i in verts.size():
				var v=verts[i]
				var curl=smoothstep(.3,.41,-v.y)
				verts[i]=v+Vector3(-side*.035*curl,.079*curl*curl,-.012*curl)
			var blend=[]
			blend.resize(Mesh.ARRAY_MAX)
			blend[Mesh.ARRAY_VERTEX]=verts
			blend[Mesh.ARRAY_NORMAL]=arrays[Mesh.ARRAY_NORMAL]
			var hand=ArrayMesh.new()
			hand.add_blend_shape("Grip")
			hand.blend_shape_mode=Mesh.BLEND_SHAPE_MODE_NORMALIZED
			hand.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[blend])
			anatomies[code]=hand
	var mesh=MeshInstance3D.new()
	mesh.mesh=anatomies[code]
	if kind=="hand":mesh.name="Hand"
	mesh.material_override=mats.vertex
	if kind=="head":
		mesh.name="Face"
		var person_id=1 if variant==-1 else 0 if skin=="a66b49" else 2 if skin in ["905837","995e3d"] else 3
		var key="portrait"+str(person_id)
		if not mats.has(key):
			var shader=ShaderMaterial.new()
			shader.shader=preload("res://src/faces.gdshader")
			shader.set_shader_parameter("portraits",preload("res://art/faces.jpg"))
			shader.set_shader_parameter("person",float(person_id))
			mats[key]=shader
		mesh.material_override=mats[key]
	node.add_child(mesh)

func patrol_vest(chest):
	# Soft armour panels follow the torso. The webbing is fitted to the
	# curved surface before combining, so there is no extra draw per strap.
	var navy="253341"
	var edge="18222e"
	loft(chest,[[.086,.175,.141,0],[.099,.188,.15,0],[.18,.188,.149,0],[.227,.199,.159,0],[.35,.226,.173,-.003],[.402,.216,.166,-.003],[.449,.181,.141,0],[.467,.122,.126,0],[.472,.087,.097,0]],navy)
	loft(chest,[[.085,.175,.144,0],[.1,.19,.155,0],[.109,.19,.155,0]],edge)
	for side in [-1,1]:
		var v=side*.126
		piece(chest,"b",Vector3(v,.46,0),Vector3(.068,.099,.216),edge,Vector3(0,0,-side*.12))
		for face in [-1,1]:
			piece(chest,"b",Vector3(v,.43,face*.124),Vector3(.064,.146,.022),"354451",Vector3(-face*.42,face*side*.26,side*.04))
			piece(chest,"b",Vector3(v,.448,face*.13),Vector3(.073,.029,.022),edge,Vector3(-face*.42,face*side*.26,0))
			for j in 3:
				piece(chest,"b",Vector3(.067*side,.15+.042*j,face*(.15+.005*j)),Vector3(.136,.023,.013),"394856",Vector3(.106*face,.266*face*side,0))
		piece(chest,"b",Vector3(side*.081,.233,-.162),Vector3(.124,.158,.041),edge,Vector3(-.115,-side*.25,0))
		piece(chest,"b",Vector3(side*.081,.286,-.186),Vector3(.126,.049,.019),"394856",Vector3(-.115,-side*.25,0))
	piece(chest,"b",Vector3(0,.348,.17),Vector3(.268,.103,.014),edge)
	signboard(chest,"POLICE",Vector3(0,.349,.18),.083,"f3e7c1")
	piece(chest,"b",Vector3(0,.407,.164),Vector3(.165,.014,.017),"8a989a")
	piece(chest,"b",Vector3(0,.364,-.176),Vector3(.179,.048,.014),edge)
	signboard(chest,"RANA",Vector3(0,.365,-.185),.038,"ffedc1",PI)
	for i in 3:
		piece(chest,"b",Vector3(.13,.395-i*.012,-.15),Vector3(.063,.012,.012),["dd802f","f9eee5","307957"][i],Vector3(0,-.54,0))

func person(parent,p,shirt,police=false):
	var body=group(parent,p)
	var skin={"c4a26e":"a66b49","c8a574":"bd805a","167c79":"b97852","e8c9a1":"905837","ac4340":"b37656","4c6380":"995838","b3986d":"995e3d","496853":"b7784e","476275":"834d33","8b5141":"a47155","315452":"815632"}.get(shirt,"ad6c48")
	var tied=shirt in ["c8a574","167c79","ac4340"]
	var pants="917449" if police else "273849"
	var dark="291d1b"
	var hips=group(body,Vector3(0,.91,0))
	hips.name="Hips"
	var chest=group(hips)
	chest.name="Chest"
	var head=group(chest)
	head.name="Head"
	loft(chest,[[-.045,.162,.121,0],[.023,.168,.122,0],[.048,.18,.135,.001],[.065,.17,.126,.002],[.16,.158,.125,.003],[.23,.179,.13,-.003],[.34,.212,.147,-.007],[.398,.209,.138,-.006],[.454,.224,.113,.002],[.489,.174,.096,.002],[.518,.081,.078,0],[.51,0,0,0]],shirt)
	loft(hips,[[-.144,.11,.09,.016],[-.097,.172,.135,.013],[.018,.171,.126,0]],pants)
	loft(hips,[[-.024,.18,.139,0],[.036,.18,.14,0]],dark)
	piece(hips,"b",Vector3(0,.005,-.14),Vector3(.073,.045,.014),"c29950")
	piece(chest,"c",Vector3(0,.527,0),Vector3(.13,.13,.13),skin)
	piece(chest,"c",Vector3(0,.518,0),Vector3(.17,.054,.17),pants if police else shirt)
	piece(chest,"b",Vector3(0,.273,-.146),Vector3(.019,.242,.009),shirt,Vector3(-.136,0,0))
	for k in 5:
		piece(chest,"o",Vector3(0,.405-k*.058,-.153+abs(k-1)*.007),Vector3(.014,.014,.012),"594326")
	var hair="524c48" if shirt=="b3986d" else "241b19"
	if shirt=="b3986d":
		piece(head,"o",Vector3(0,.739,.041),Vector3(.183,.144,.179),hair)
		for s in [-1,1]:
			piece(head,"o",Vector3(s*.081,.714,.0),Vector3(.028,.084,.106),hair)

	elif shirt=="496853":
		for i in 8:
			piece(head,"o",Vector3((i-3.5)*.018,.757+.014*sin(i*.51),-.013),Vector3(.057,.13,.19),hair,Vector3(-.24,0,-.29))
	else:piece(head,"o",Vector3(0,.751,.004),Vector3(.184,.157,.216),hair)
	piece(head,"o",Vector3(0,.723,.052),Vector3(.164,.161,.12),hair)
	if tied:
		piece(head,"o",Vector3(0,.685,.118),Vector3(.13,.125,.107),hair)
		if not police:
			piece(head,"o",Vector3(0,.555,.144),Vector3(.11,.263,.085),hair)
			var fabric="c09450" if shirt=="167c79" else "73323d"
			loft(chest,[[.439,.115,.108,-.031],[.46,.139,.114,-.026],[.483,.145,.123,-.012],[.511,.112,.097,-.007],[.521,.083,.084,0]],fabric)
			for f in 3:
				var y=.339-.028*f
				piece(chest,"b",Vector3(.143-.018*f,y,-.147-.003*f),Vector3(.032,.32+.048*f,.014),[fabric,"d6a568",fabric][f],Vector3(.04,0,.20))
			for side in [-1,1]:
				piece(head,"o",Vector3(side*.084,.641,.014),Vector3(.01,.019,.012),"d8b15d")
	for side in [-1,1]:
		var x=side*.092
		if not police:
			piece(chest,"b",Vector3(x,.317,-.144),Vector3(.112,.105,.014),shirt,Vector3(0,-side*.21,0))
			piece(chest,"b",Vector3(x,.368,-.152),Vector3(.118,.033,.013),pants if police else shirt,Vector3(0,-side*.21,0))
			piece(chest,"o",Vector3(x,.363,-.162),Vector3(.014,.014,.012),"af813e")
		piece(chest,"b",Vector3(side*.054,.464,-.117),Vector3(.061,.095,.018),shirt,Vector3(.24,0,side*.45))
		var arm=group(chest,Vector3(side*.202,.429,0))
		arm.name="Arm"+str(side)
		arm.rotation.z=side*.13
		loft(arm,[[-.226,.055,.059,0],[-.209,.066,.07,0],[-.185,.064,.067,0],[-.12,.061,.065,0],[-.05,.069,.079,0],[.014,.068,.065,0],[.044,.046,.046,0],[.055,0,0,0]],shirt)
		piece(arm,"c",Vector3(0,-.203,0),Vector3(.135,.028,.143),pants if police else shirt)
		piece(arm,"o",Vector3(0,-.259,0),Vector3(.099,.181,.101),skin)
		var elbow=group(arm,Vector3(0,-.297,0))
		elbow.name="Elbow"
		elbow.rotation.x=.19
		loft(elbow,[[-.258,.031,.029,0],[-.19,.034,.034,0],[-.086,.047,.05,0],[-.03,.049,.048,0],[.01,.039,.037,0]],skin)
		if side<0:
			piece(elbow,"c",Vector3(0,-.216,0),Vector3(.077,.029,.076),dark)
			piece(elbow,"o",Vector3(-.038,-.217,0),Vector3(.013,.044,.044),"28323b")
		var leg=group(hips,Vector3(x,-.034,0))
		leg.name="Leg"+str(side)
		var knee=group(leg,Vector3(0,-.43,0))
		knee.name="Knee"
		if parent is CharacterBody3D:
			loft(leg,[[-.84,.053,.061,0],[-.79,.065,.074,0],[-.77,.061,.071,.002],[-.75,.065,.076,.005],[-.62,.077,.085,.013],[-.56,.077,.082,.011],[-.52,.07,.079,.004],[-.49,.069,.075,0],[-.46,.07,.074,-.003],[-.43,.071,.078,-.006],[-.4,.072,.079,-.005],[-.37,.074,.08,-.004],[-.34,.078,.088,-.002],[-.245,.086,.105,0],[-.13,.095,.116,.003],[-.05,.095,.117,.004],[.014,.088,.105,0],[.046,0,0,0]],pants)
			piece(leg,"b",Vector3(side*.083,-.205,.011),Vector3(.018,.135,.111),"896d48")
			piece(leg,"b",Vector3(side*.093,-.162,.01),Vector3(.009,.041,.113),"a38459")
		else:
			loft(leg,[[-.46,.052,.056,0],[-.417,.068,.076,-.006],[-.389,.073,.08,-.004],[-.371,.066,.073,0],[-.24,.083,.102,0],[-.121,.094,.12,0],[.012,.091,.11,0],[.051,0,0,0]],pants)
			loft(knee,[[-.401,.057,.066,0],[-.364,.066,.071,0],[-.345,.06,.063,0],[-.31,.061,.064,0],[-.159,.075,.088,.013],[-.081,.068,.072,.004],[-.049,.069,.078,.001],[0,.068,.075,0],[.035,.06,.068,0]],pants)
		var foot=group(knee,Vector3(0,-.43,0))
		foot.name="Boot"
		loft(foot,[[-.087,.065,.143,-.06],[-.065,.067,.146,-.06],[-.03,.065,.139,-.056],[.008,.06,.106,-.025],[.045,.054,.067,0],[.107,.053,.059,0]],"241d1b")
		piece(foot,"b",Vector3(0,-.081,-.06),Vector3(.106,.017,.245),"100f10")
		for k in 4:piece(foot,"b",Vector3(0,.019+k*.011,-.115+k*.013),Vector3(.067,.006,.009),"524036")
		if shirt=="b3986d":
			piece(chest,"b",Vector3(.157*side,.489,0),Vector3(.14,.026,.081),"46261c")
			for j in 3:piece(chest,"o",Vector3(side*(.118+j*.035),.503,-.005),Vector3(.02,.013,.022),"dbac58")
			piece(chest,"b",Vector3(.091,.409,-.139),Vector3(.096,.028,.013),"333335")
			piece(chest,"b",Vector3(-.091,.409,-.139),Vector3(.086,.027,.014),"833037")
		if police:
			piece(chest,"b",Vector3(side*.164,.487,0),Vector3(.152,.024,.069),"705333",Vector3(0,0,-side*.17))
			piece(chest,"o",Vector3(side*.123,.508,0),Vector3(.023,.009,.023),"e3b86f")
			piece(arm,"b",Vector3(side*.063,-.086,0),Vector3(.017,.081,.064),"1d354e")
			piece(arm,"b",Vector3(side*.074,-.08,0),Vector3(.005,.014,.059),"b84930")
			piece(hips,"b",Vector3(side*.111,.002,.121),Vector3(.074,.109,.051),"38241b")
			piece(hips,"b",Vector3(side*.111,.023,.149),Vector3(.077,.038,.015),"493024")
	if police:
		loft(head,[[.746,.098,.119,-.011],[.764,.11,.129,-.012],[.783,.115,.132,-.011],[.809,.119,.132,-.015],[.825,.086,.094,-.014],[.833,0,0,0]],"9d7943")
		piece(head,"c",Vector3(0,.761,-.012),Vector3(.218,.029,.256),"4c3427")
		piece(head,"o",Vector3(0,.743,-.11),Vector3(.215,.017,.185),"30271c")
		piece(head,"o",Vector3(0,.786,-.145),Vector3(.032,.046,.011),"edc274")
		piece(hips,"b",Vector3(.164,.031,.07),Vector3(.066,.148,.06),"242830")
		piece(hips,"c",Vector3(.164,.153,.07),Vector3(.01,.113,.01),"24252c")
	if parent is CharacterBody3D:
		patrol_vest(chest)
	elif police:
		piece(chest,"b",Vector3(0,.361,.139),Vector3(.227,.072,.019),"433528")
		signboard(chest,"POLICE",Vector3(0,.361,.151),.071)
		piece(chest,"b",Vector3(-.103,.411,-.134),Vector3(.109,.027,.016),"2a211e")
		signboard(chest,"MALIK" if tied else "RANA",Vector3(-.103,.411,-.144),.025,"ffeec3",PI)
		for side in [-1,1]:
			var x=side*.104
			piece(chest,"b",Vector3(x,.314,-.147),Vector3(.119,.116,.014),"ad885c",Vector3(0,-.19*side,0))
			piece(chest,"b",Vector3(x,.348,-.157),Vector3(.122,.033,.012),"cda875",Vector3(.04,-.19*side,0))
			piece(chest,"b",Vector3(x,.296,-.157),Vector3(.021,.069,.007),"b99563",Vector3(0,-.19*side,0))
			piece(chest,"o",Vector3(x,.348,-.17),Vector3(.014,.014,.006),"aa793a")
			piece(hips,"b",Vector3(.117*side,.009,.094),Vector3(.094,.132,.073),"302423",Vector3(0,.40*side,0))
			piece(hips,"b",Vector3(.12*side,.029,.129),Vector3(.095,.039,.019),"49332a",Vector3(0,.4*side,0))
			piece(hips,"b",Vector3(side*.078,.005,-.131),Vector3(.018,.081,.019),"8b6a44",Vector3(0,-side*.32,0))
			piece(chest,"b",Vector3(.176*side,.247,.077),Vector3(.005,.196,.016),"a78157",Vector3(.32,.3*side,0))
		piece(chest,"b",Vector3(.089,.395,-.149),Vector3(.073,.014,.012),"873333")
		piece(chest,"b",Vector3(.089,.395,-.157),Vector3(.019,.014,.006),"e5cb92")
		piece(chest,"b",Vector3(-.163,.326,.116),Vector3(.044,.265,.018),"49312a",Vector3(.18,-.67,-.093))
		piece(chest,"b",Vector3(-.169,.391,.128),Vector3(.056,.103,.024),"202830")
		piece(chest,"c",Vector3(-.174,.48,.134),Vector3(.008,.115,.008),"13191c")
		for k in 4:piece(chest,"b",Vector3(-.169,.372+.011*k,.142),Vector3(.04,.004,.004),"647681")
	if parent is CharacterBody3D:
		for side in [-1,1]:
			var arm=chest.get_node("Arm"+str(side))
			arm.position.x=side*.216
			arm.scale=Vector3(1.11,1.,1.11)
			var boot=hips.get_node("Leg"+str(side)+"/Knee/Boot")
			loft(boot,[[.023,.061,.084,-.013],[.08,.066,.073,0],[.128,.068,.073,0],[.14,.072,.077,0],[.16,.072,.077,0]],"312724")
			piece(hips,"b",Vector3(side*.098,0,.125),Vector3(.081,.109,.058),"2d231e",Vector3(0,side*.34,0))
			piece(hips,"o",Vector3(side*.098,.021,.156),Vector3(.014,.013,.006),"bc9e6f")
		piece(chest,"b",Vector3(-.145,.36,.152),Vector3(.051,.102,.04),"13181e",Vector3(0,-.24,.07))
		piece(chest,"c",Vector3(-.156,.455,.157),Vector3(.009,.13,.009),"12181d")
		for i in 5:piece(chest,"b",Vector3(-.145,.352+.009*i,.174),Vector3(.037,.004,.004),"53606e")
	combine(body)
	if not mats.has("fabric"):
		var cloth=ShaderMaterial.new()
		cloth.shader=preload("res://src/fabric.gdshader")
		mats.fabric=cloth
	for segment in [chest,hips,hips.get_node("Leg1"),hips.get_node("Leg-1")]:
		for child in segment.get_children():
			if child is MeshInstance3D:child.material_override=mats.fabric
	if parent is CharacterBody3D:
		for side in [-1,1]:
			var leg=hips.get_node("Leg"+str(side))
			for section in leg.get_children():
				if section is MeshInstance3D:
					section.name="Trousers"
					var fabric=ShaderMaterial.new()
					fabric.shader=preload("res://src/trousers.gdshader")
					section.material_override=fabric
					section.custom_aabb=AABB(Vector3(-.18,-.91,-.61),Vector3(.36,1.16,1.22))
	var blink=group(head)
	blink.name="Blink"
	blink.position.y=.686
	for side in [-1,1]:piece(blink,"o",Vector3(side*.034,0,-.099),Vector3(.035,.019,.018),skin)
	combine(blink)
	blink.visible=false
	skin_part(head,"head",skin,1,-1 if tied else 1)
	for side in [-1,1]:skin_part(chest.get_node("Arm"+str(side)+"/Elbow"),"hand",skin,side,0)
	if parent==world or parent is CharacterBody3D:contact_shadow(body,Vector2(.96,.84)).name="ContactShadow"
	if tied:body.scale=Vector3(.91,.945,.93)
	return body

func contact_shadow(parent,size):
	if not mats.has("contact"):
		var radial=GradientTexture2D.new()
		radial.gradient=Gradient.new()
		radial.gradient.colors=PackedColorArray([Color(.028,.02,.015,.72),Color(.028,.02,.015,0.)])
		radial.fill=GradientTexture2D.FILL_RADIAL
		radial.fill_from=Vector2(.5,.5)
		radial.fill_to=Vector2(1,.5)
		var shade=StandardMaterial3D.new()
		shade.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		shade.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		shade.albedo_texture=radial
		mats.contact=shade
	var n=MeshInstance3D.new()
	n.mesh=PlaneMesh.new()
	n.mesh.size=size
	n.position.y=.038
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.material_override=mats.contact
	n.visibility_range_end=32
	parent.add_child(n)
	return n

func car(parent,tint,medic=false):
	var n=group(parent)
	for side in [-1,1]:
		for end in [-1,1]:
			piece(n,"c",Vector3(side*.83,.339,end*1.19),Vector3(.666,.21,.666),"1c2126",Vector3(0,0,PI/2))
			piece(n,"c",Vector3(side*.94,.339,end*1.19),Vector3(.396,.018,.396),"a3a8a6",Vector3(0,0,PI/2))
			piece(n,"c",Vector3(side*.953,.339,end*1.19),Vector3(.31,.022,.31),"303639",Vector3(0,0,PI/2))
			for k in 3:
				piece(n,"b",Vector3(side*.972,.339,end*1.19),Vector3(.016,.352,.039),"b9c1c2",Vector3(k*PI/3,0,0))
			piece(n,"b",Vector3(side*.61,.692,end*1.97),Vector3(.457,.211,.064),"202733")
			piece(n,"b",Vector3(side*.61,.692,end*1.99),Vector3(.399,.148,.051),"fff0b8" if end<0 else "aa342b")
		piece(n,"b",Vector3(side*.944,1.022,-.66),Vector3(.187,.125,.18),tint)
		piece(n,"b",Vector3(side*.855,.378,0),Vector3(.027,.075,3.75),"1d2529")
		for z in [-.07,.898]:
			piece(n,"b",Vector3(side*.865,.767,z),Vector3(.035,.045,.196),"3a3d3d")
		piece(n,"b",Vector3(0,.35,side*1.963),Vector3(1.675,.091,.114),"252a30")
	for i in 3:
		piece(n,"b",Vector3(0,.48+i*.061,-2.002),Vector3(.714,.014,.019),"aab3ad")
	piece(n,"b",Vector3(0,.708,-1.991),Vector3(.414,.117,.024),"e9dfbf")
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
			piece(n,"b",Vector3(side*.776,1.106,.122+side*1.054),Vector3(.062,.679,.085),tint,Vector3(-side*.66,0,0))
			piece(n,"b",Vector3(-side*.776,1.106,.122+side*1.054),Vector3(.062,.679,.085),tint,Vector3(-side*.66,0,0))
			piece(n,"b",Vector3(side*.78,1.086,.186),Vector3(.04,.47,.095),"202731")
		piece(n,"b",Vector3(0,1.372,.12),Vector3(1.561,.108,1.994),tint)
	combine(n)
	if parent==world:contact_shadow(n,Vector2(2.72,5.63))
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
func bike(parent,paint="105d9e",moon=true):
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
	piece(n,"o",Vector3(0,.739,-.19),Vector3(.49,.37,.74),paint)
	if moon:piece(n,"o",Vector3(.225,.739,-.211),Vector3(.062,.195,.178),"f9eee5")
	if moon:piece(n,"o",Vector3(.241,.776,-.18),Vector3(.049,.153,.148),paint)
	var seat=group(n,Vector3(0,.76,.04))
	seat.name="Seat"
	piece(seat,"o",Vector3(0,0,.384),Vector3(.443,.184,.946),"302a25")
	for j in 7:
		piece(n,"b",Vector3(0,.281+j*.039,0),Vector3(.392,.014,.436),"6c6b63")
	for side in [-1,1]:
		piece(n,"c",Vector3(.295*side,1.155,-.493),Vector3(.019,.234,.019),"27292b",Vector3(.42,0,side*-.27))
		piece(n,"o",Vector3(.327*side,1.258,-.439),Vector3(.157,.10,.062),"292e31")
		piece(n,"o",Vector3(.327*side,1.258,-.412),Vector3(.132,.081,.024),"9fafa9")
		piece(n,"b",Vector3(.236*side,.26,.13),Vector3(.154,.036,.061),"27292b")
		piece(n,"o",Vector3(.167*side,.86,-.638),Vector3(.084,.066,.099),"f09f28")
		piece(n,"c",Vector3(.103*side,.525,.48),Vector3(.055,.45,.055),"9fafa9",Vector3(-.92,0,0))
	piece(n,"b",Vector3(0,.654,.471),Vector3(.316,.086,.719),"343435")
	piece(n,"b",Vector3(0,.696,.873),Vector3(.26,.09,.04),"b22d1f")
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
