extends RefCounted
# One seeded, alpha-cutout sprig texture and one shared crown per district.
var rng=RandomNumberGenerator.new()
var leaves=Image.create(256,256,false,Image.FORMAT_RGBA8)
var mesh
var material

func leaf(p,angle,length,tint):
	var axis=Vector2.from_angle(angle)
	var across=axis.orthogonal()
	for i in int(length):
		var t=i/length
		var half=sin(t*PI)*length*.24
		for j in range(-int(half),int(half)+1):
			var v=Vector2i(p+axis*i+across*j)
			if v.x>=0 and v.y>=0 and v.x<256 and v.y<256:
				leaves.set_pixelv(v,tint.lightened(.095) if j==0 else tint if j>0 else tint.darkened(.21))

func _init():
	rng.seed=174
	for k in 32:
		var base=Vector2(126,131)+Vector2.from_angle(k*2.4)*sqrt(k/32.)*88.
		for i in 14:
			var p=base+Vector2.from_angle(rng.randf()*TAU)*rng.randf()*23.
			var tint=Color("254924").lerp(Color("a3b944"),rng.randf_range(.06,.92))
			leaf(p,rng.randf()*TAU,rng.randf_range(9.,23.),tint)
	leaves.fix_alpha_edges()
	leaves.generate_mipmaps()
	material=ShaderMaterial.new()
	material.shader=preload("res://src/leaves.gdshader")
	material.set_shader_parameter("spray",ImageTexture.create_from_image(leaves))
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 11:
		var tip=branch(j)
		for k in 9:
			var u=Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
			var v=Vector3.UP.rotated(u,rng.randf_range(-1.47,1.47))
			var radius=rng.randf_range(1.37,2.02)
			var mid=tip+Vector3(rng.randfn(0,.46),rng.randfn(0,.37),rng.randfn(0,.46))
			var normal=(mid-Vector3.UP*4.22).normalized()
			var level=clampf(.78+(mid.y-4.5)*.22,.47,1.19)
			for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				st.set_normal(normal)
				st.set_uv(uv)
				st.set_color(Color(level,level,level))
				st.add_vertex(mid+radius*(u*(uv.x-.5)+v*(uv.y-.5)))
	st.index()
	mesh=st.commit()

func branch(i):
	var r=1.46 if i<8 else .68
	return Vector3(sin(i*2.4)*r,4.34+cos(i*3.11)*.47+(1.32 if i>=8 else 0.),cos(i*2.4)*r)

func plant(district,x,z):
	var size=.91+.15*abs(sin(x*2.12+z))
	var root=Vector3(x,0,z)
	var turn=(x+z)*3.17
	var heel=root+Vector3(.08,2.34,-.07)*size
	district.link(root,heel,.329,"534334")
	for i in 11:
		var top=root+branch(i).rotated(Vector3.UP,turn)*size
		var fork=heel.lerp(top,.54)+Vector3(.17*sin(i),.12*cos(i),.15*cos(i))
		district.link(heel,fork,.117,"534334")
		district.link(fork,top,.062,"534334")
		district.link(fork,top+Vector3(.54*cos(i),.16,.53*sin(i)),.041,"534334")
	var crown=MeshInstance3D.new()
	crown.mesh=mesh
	crown.material_override=material
	crown.position=root
	crown.rotation.y=turn
	crown.scale=Vector3.ONE*size
	district.world.add_child(crown)
	district.contact_shadow(district.world,Vector2(2.68,2.68)).position+=root
