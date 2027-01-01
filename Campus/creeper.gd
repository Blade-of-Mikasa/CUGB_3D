extends RefCounted
## Clustered lobed leaves, built once on the piers of the south wing.
static var material:StandardMaterial3D
static func place(parent:Node3D,base:Vector3,h:float,seed_value:int):
	if material==null:
		material=StandardMaterial3D.new()
		material.vertex_color_use_as_albedo=true
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		material.roughness=.843
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	for trail in 13:
		var u:=rng.randf_range(.431,.939)
		var lateral:=rng.randf_range(-.179,.586)
		var spread:=rng.randf_range(-1.87,1.87)
		var radius:=rng.randf_range(.114,.257)
		for j in 87:
			var a:=j/86.
			var y:=h*(u-(1.-a)*rng.randf_range(.34,.41))
			var x:=lateral+.117*sin(a*12.+trail)+spread*pow(a,3.27)
			var at:=Vector3(x+rng.randf_range(-radius,radius),y,.082+rng.randf_range(-.114,.158))
			var size:=rng.randf_range(.074,.152)
			var rot:=Basis.from_euler(Vector3(rng.randf_range(-.376,.54),rng.randf_range(-.61,.61),rng.randf_range(-1.63,1.631)))
			var color:=Color.from_hsv(rng.randf_range(.203,.309),rng.randf_range(.612,.83),rng.randf_range(.239,.53)).srgb_to_linear()
			var poly:=[Vector3(-.139,.44,0),Vector3(.673,.67,0),Vector3(.622,.069,0),Vector3(.946,-.326,0),Vector3(.318,-.417,0),Vector3(.022,-1.14,0),Vector3(-.412,-.531,0),Vector3(-.889,-.337,0),Vector3(-.648,.139,0),Vector3(-.739,.557,0)]
			var mid:=Vector3(0,0,-.176)
			for i in poly.size():
				for p in [poly[i-1],poly[i],mid]:
					surface.set_color(color if p!=mid else color.lightened(.031))
					surface.add_vertex(at+rot*(p*size))
	surface.generate_normals()
	surface.index()
	var leaves:=MeshInstance3D.new()
	leaves.position=base
	leaves.mesh=surface.commit()
	leaves.visibility_range_end=57.
	leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(leaves)
