extends RefCounted
## Scale is the height of a cycad including its crown. The trunk and
## radiating compound leaves use separate meshes to retain a slimmer trunk.
static var crowns := {}

static func plant(b):
	var tall := [
		Vector4(-6.492,.216,-1.861,3.686),Vector4(-8.682,.219,1.167,2.471),
		Vector4(-1.291,.212,2.306,2.843),Vector4(.884,.236,-2.387,2.488),
		Vector4(3.151,.216,1.019,1.723),Vector4(8.513,.219,-.827,1.198),
		Vector4(9.87,.213,.882,1.391),Vector4(-10.81,.212,.294,1.327)]
	var short := []
	for i in 21:
		var x := (i-10)*1.014
		var z:float = (1 if i%2==0 else -1)*(3.7*pow(1.-pow(x/12.59,2),.808)-.496)
		var h := .573+.169*sin(i*2.171)
		short.append(Vector4(x,.206,z,h))
		short.append(Vector4(x+.404,.216,z*.84,h*.674))
	for p in [Vector2(-5.608,1.262),Vector2(-8.354,-.644),Vector2(-9.666,.967),
			Vector2(2.984,-1.275),Vector2(7.935,.636),Vector2(8.492,-.888),Vector2(10.113,.435)]:
		short.append(Vector4(p.x,.226,p.y,.929+.36*sin(p.x*3.332)))
	_group(b,tall,true)
	_group(b,short,false)

static func _group(b,plants:Array,tree:bool):
	if not crowns.has(tree): crowns[tree]=_fronds(tree)
	var mesh := MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = crowns[tree]
	mesh.instance_count = plants.size()
	for i in plants.size():
		var q:Vector4=plants[i]
		var p := Vector3(q.x,q.y,q.z)
		var h := q.w
		var top := p+Vector3.UP*(h*(.71 if tree else .274))
		var rotation := Basis(Vector3.UP,p.x*2.19)
		var basis := rotation*Basis.from_scale(Vector3.ONE*h)
		mesh.set_instance_transform(i,Transform3D(basis,top))
		b.tube(p,top,h*(.082 if tree else .139),"534134",0)
		if tree:
			for k in 15:
				var v := p.lerp(top,(k+1.)/16.)
				var w := h*(.085+.003*sin(k*3.05)+.032*smoothstep(10.,15.,k))
				b.tube(v,v+Vector3.UP*(h*.027),w,"6d5542",0)
	var obj := MultiMeshInstance3D.new()
	obj.multimesh = mesh
	obj.visibility_range_end = 32. if tree else 23.
	if not tree:obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.node.add_child(obj)

static func _fronds(tree:bool)->ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var count := 26 if tree else 14
	var slices := 23 if tree else 11
	for i in count:
		var rot := Basis(Vector3.UP,i*2.401)
		var tint := Color(["264b30","415e31","3d6334","526b32"][i%4] if tree else
			["2b622f","517637","305c2f","486e35"][i%4]).srgb_to_linear()
		var f := float(i)/count
		var spread := (.459+.091*cos(i)+.117*f)*(1. if tree else .84)
		var arch := (.352-.121*f)*(1. if tree else 1.92)
		var arc := .932+f*(3.06 if tree else 2.34)
		for j in slices:
			var t := float(j)/slices
			var u := float(j+1)/slices
			var a := Vector3(0,arch*sin(t*arc),spread*t)
			var b := Vector3(0,arch*sin(u*arc),spread*u)
			var w := (.041+.059*sin(t*PI))*(1.-.654*t)
			if not tree:w*=1.72
			var vein := Vector3(.003*(1.-t),0,0)
			surface.set_color(tint.darkened(.126))
			for point in [a-vein,b-vein,a+vein,b-vein,b+vein,a+vein]:
				surface.add_vertex(rot*point)
			for side in [-1,1]:
				var extension := (b-a).normalized()*(.052+.026*t)
				var tip := a+Vector3(w*side,-.036+.013*cos(i),0)+extension
				var root := a.lerp(b,.945)
				var mid := a.lerp(tip,.567)+Vector3.UP*.016
				var edge := mid+(root-a)*.526
				surface.set_color(tint.darkened(.118))
				for point in [a,mid,root]:
					surface.add_vertex(rot*point)
				surface.set_color(tint.lightened(.011*t))
				for point in [mid,edge,root,mid,tip,edge]:
					surface.add_vertex(rot*point)
	surface.generate_normals()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = .671
	surface.set_material(material)
	return surface.commit()

