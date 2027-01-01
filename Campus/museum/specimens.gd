extends RefCounted
## Shared specimen meshes at cabinet scale. Use one cached shape per habit,
## with orientation and tint varied per instance. Front is +Z.
enum Kind { PRISM, CUBE, BLADE, BOTRYOIDAL, ROUGH, AMMONITE, SHELL, TRILOBITE }
static var cache := {}

static func sample(kind:int)->Mesh:
	if not cache.has(kind):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		match kind:
			Kind.AMMONITE: _ammonite(st)
			Kind.SHELL: _shell(st)
			Kind.TRILOBITE: _trilobite(st)
			Kind.BOTRYOIDAL: _aggregate(st)
			Kind.ROUGH:
				st.set_smooth_group(-1)
				_ovoid(st,Vector3(0,.29,0),Vector3(.498,.35,.421),.982,.18,7)
			_:
				st.set_smooth_group(-1)
				_cluster(st,kind)
		st.generate_normals()
		st.set_material(_material(kind))
		cache[kind]=st.commit()
	return cache[kind]

static func _material(kind:int)->StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var polished := kind<Kind.ROUGH
	m.roughness = .218 if polished else .772
	m.metallic = .424 if kind==Kind.CUBE else .063
	m.normal_enabled = true
	m.normal_texture = preload("res://geology/rock_07_rock_07_nor_gl.jpg")
	m.normal_scale = .151 if polished else .499
	m.albedo_texture = preload("res://geology/rock_07_rock_07_diff.jpg")
	m.albedo_color = Color(2.052,2.195,2.454)
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE*(.83 if polished else 1.48)
	return m

static func _ovoid(st:SurfaceTool,at:Vector3,size:Vector3,tint:float,rough:float,segments:int,start:=0)->int:
	for i in segments+1:
		var angle := PI*i/segments-PI*.5
		for j in segments:
			var t := TAU*j/segments
			var offset := Vector3(cos(angle)*cos(t),sin(angle),cos(angle)*sin(t))
			var variation := sin(i*2.271+j*3.499)+.34*sin(i*7.731+j*.924)
			var value := tint*(1.+variation*rough)
			st.set_color(Color(value,value,value))
			st.add_vertex(at+size*offset*(1.+rough*variation))
			if i>0:
				var a := start+(i-1)*segments+j
				var n := start+(i-1)*segments+(j+1)%segments
				for id in [a,n,a+segments,n,n+segments,a+segments]:st.add_index(id)

	return start+segments*(segments+1)

static func _aggregate(st:SurfaceTool):
	var count := 0
	count = _ovoid(st,Vector3(0,.203,0),Vector3(.439,.237,.39),.485,.124,9,count)
	for i in 27:
		var t := i*2.411
		var s := i/26.
		var p := Vector3(sin(t)*s*.379,.437*(1.-s*s)+.198,cos(t)*s*.327)
		var size := Vector3.ONE*(.183-.101*s+.043*sin(i*.83))
		count = _ovoid(st,p,size,.875+.155*cos(i*3.334),.032,8,count)

static func _cluster(st:SurfaceTool,kind:int):
	# All faces here are unindexed. Each crystal keeps its own sharp edges.
	var count:int = [23,14,27][kind]
	var sides := 6 if kind==Kind.PRISM else 4
	for i in count:
		var f := float(i)/count
		var yaw := Basis(Vector3.UP,i*2.41)
		var axis := yaw*Basis(Vector3.RIGHT,.092+f*.886+.183*cos(i*3.2))
		var p := yaw*Vector3(.027,.012,f*.242)
		var radius := .14-.079*f
		var length := (.749-.572*f)*(.99+.117*cos(i*3.3))
		if kind==Kind.CUBE:
			radius*=1.473
			length*=.567
			axis*=Basis(Vector3.BACK,sin(i*1.412)*.291)
			p.y+=.147*(1.-f)
		if kind==Kind.BLADE:
			radius*=1.251
			axis*=Basis.from_scale(Vector3(1.,1.,.316))
		for j in sides:
			var left := axis*Vector3.RIGHT.rotated(Vector3.UP,TAU*j/sides)*radius
			var right := axis*Vector3.RIGHT.rotated(Vector3.UP,TAU*(j+1)/sides)*radius
			var top := axis.y*length
			var ridge := top
			if kind==Kind.PRISM: ridge+=axis.y*radius*.992
			if kind==Kind.BLADE: ridge+=axis.y*radius*.32
			var hue := .81+.182*sin(j+3.17*i)
			st.set_color(Color(.237,.221,.192))
			st.add_vertex(p+left)
			st.set_color(Color(hue,hue,hue))
			st.add_vertex(p+left+top)
			st.set_color(Color(.407,.399,.361))
			st.add_vertex(p+right)
			st.add_vertex(p+right)
			st.set_color(Color(hue,hue,hue))
			st.add_vertex(p+left+top)
			st.add_vertex(p+right+top)
			st.set_color(Color(.979,.969,.964))
			for v in [top+left,ridge,top+right]: st.add_vertex(p+v)
	# A rough, dark host beneath the crystal cluster.
	for j in 17:
		var a := TAU*j/17.
		var e := TAU*(j+1)/17.
		var u := Vector3(.465*cos(a),0,.38*sin(a))
		var v := Vector3(.465*cos(e),0,.38*sin(e))
		var p := .75*u+Vector3.UP*(.082+.032*cos(7.*a))
		var q := .75*v+Vector3.UP*(.082+.032*cos(7.*e))
		var c := .247+.084*sin(a*7.)
		st.set_color(Color(c,c*.874,c*.844))
		for point in [p,q,u,q,v,u,p,Vector3.UP*.131,q]:st.add_vertex(point)

static func _ammonite(st:SurfaceTool):
	for i in 118:
		var f := i/117.
		var angle := f*TAU*2.292
		var r := .019+.327*f*f
		var width := (.025+.142*f*f)*(1.+.082*sin(2.21*i))
		var normal := Vector3(cos(angle),sin(angle),0)
		var tint := .794+.196*cos(2.21*i)
		for j in 9:
			var arc := TAU*j/9.
			st.set_color(Color(tint,tint,tint))
			st.add_vertex(normal*(r+width*cos(arc))+Vector3.BACK*width*.926*sin(arc))
			if i>0:
				var a := (i-1)*9+j
				var n := (i-1)*9+(j+1)%9
				for id in [a,n,a+9,n,n+9,a+9]:st.add_index(id)

static func _shell(st:SurfaceTool):
	for i in 13:
		var t := i/12.
		for j in 51:
			var a := (j/25.-1.)*1.137
			var rib := .5+.5*cos(j*PI)
			var radial := t*(.949-.221*a*a-.018*rib)
			var z := .061+.16*sin(t*PI)-.039*rib-.044*a*a
			var tint := 1.-.297*rib+.121*cos(2.*PI*t)
			st.set_color(Color(tint,tint*.922,tint*.82))
			st.add_vertex(Vector3(sin(a)*radial*.895,.459-cos(a)*radial,z))
			if i>0 and j>0:
				var a0 := (i-1)*51+j-1
				for k in [0,51,1,1,51,52]:st.add_index(a0+k)

static func _trilobite(st:SurfaceTool):
	var count := 0
	count = _ovoid(st,Vector3(0,.272,0),Vector3(.367,.241,.131),.821,.017,17,count)
	count = _ovoid(st,Vector3(0,.284,.075),Vector3(.126,.213,.112),.967,.012,13,count)
	count = _ovoid(st,Vector3(0,-.343,0),Vector3(.212,.15,.068),.704,.02,11,count)
	for s in [-1,1]:
		count = _ovoid(st,Vector3(.146*s,.335,.11),Vector3(.041,.06,.042),.283,.024,10,count)
	for i in 11:
		var t := i/10.
		var w := .316-.137*t*t
		var y := .138-.471*t
		count = _ovoid(st,Vector3(0,y,0),Vector3(w,.037,.091),.745,.018,10,count)
		count = _ovoid(st,Vector3(0,y,.077),Vector3(.099-.035*t,.042,.066),.959,.017,10,count)

