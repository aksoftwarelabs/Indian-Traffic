extends RefCounted
# One atlas, one indexed surface. Sculpt the ledges into each elevation so
# windows recede and the projected railings cast real directional shadows.
var builder=SurfaceTool.new()
const BANDS=[[.005,.053,.158,.213,.322,.467,.534,.589,.711,.80,.846,.99],
	[.005,.066,.153,.22,.336,.471,.542,.604,.729,.798,.852,.99],
	[.005,.043,.139,.21,.324,.463,.528,.574,.697,.79,.834,.99],
	[.005,.046,.134,.203,.309,.449,.516,.568,.704,.79,.836,.99]]
const DEPTH=[.3,.3,0.,.57,.57,0.,.58,.58,0.,.54,.54,0.]

func _init():
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)

func face(base,outward,width,height,tile,upper_only=false):
	var across=Vector3.UP.cross(outward)
	var split=.511
	var start=Vector2(.502 if tile%2 else .003,split+.002 if tile>=2 else .001)
	var extent=Vector2(.494,.483 if tile>=2 else split-.004)
	var bands=BANDS[tile]
	var bottom=10 if upper_only else 11
	var first=7 if upper_only and height<4 else 4 if upper_only else 0
	for i in range(first,bottom):
		var points=[]
		var uvs=[]
		for row in [i,i+1]:
			var v=bands[row]
			var mid=base+Vector3.UP*height*(bands[bottom]-v)/(bands[bottom]-bands[first])+outward*(.021+DEPTH[row])
			for side in [0,1]:
				points.append(mid+across*width*(side-.5))
				uvs.append(start+extent*Vector2(side,v))
		var normal=(points[2]-points[0]).cross(across).normalized()
		for k in [0,1,2,2,1,3]:
			builder.set_normal(normal)
			builder.set_uv(uvs[k])
			builder.add_vertex(points[k])

func bake(world):
	builder.index()
	var node=MeshInstance3D.new()
	node.name="SectorBalconies"
	node.mesh=builder.commit()
	var m=StandardMaterial3D.new()
	m.albedo_texture=preload("res://art/sector.jpg")
	m.roughness=.97
	m.metallic_specular=.13
	node.material_override=m
	world.add_child(node)
	builder.clear()
