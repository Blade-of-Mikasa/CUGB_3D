extends Node3D

const CELL := 64.
# 槐、银杏、松、杨、灌木、草丛。每行依次为近景、中景、远景的绘制半径（米）。
const LOD_METRES := [
	[46., 112., 340.], [46., 112., 340.], [45., 115., 340.],
	[52., 124., 365.], [18., 50., 158.], [11., 25., 46.]
]
const LEAVES := preload("res://botany/leaves.gdshader")
const BARK := preload("res://botany/wood.gdshader")
var sectors := {}
var batches := {}
var last_eye := Vector3.INF


static func plant(parent: Node3D, transforms_by_kind: Dictionary) -> void:
	var stand := new()
	stand.name = "校园植被"
	parent.add_child(stand)
	var leaves := ShaderMaterial.new()
	leaves.shader = LEAVES
	leaves.set_shader_parameter("sprigs", preload("res://botany/sprigs.png"))
	var wood := ShaderMaterial.new()
	wood.shader = BARK
	wood.set_shader_parameter("bark", preload("res://botany/bark_willow_02_diff_1k.jpg"))
	wood.set_shader_parameter("grain", preload("res://botany/bark_willow_02_nor_gl_1k.jpg"))
	for kind in transforms_by_kind:
		# 空间分块仅用于 CPU 粗筛，每个物种按三个距离档全校合批。
		var cells := {}
		for t: Transform3D in transforms_by_kind[kind]:
			var center := Vector2(floorf(t.origin.x/CELL)+.5,floorf(t.origin.z/CELL)+.5)*CELL
			if not cells.has(center): cells[center] = []
			cells[center].append(t)
		stand.sectors[kind] = cells
		var group: Array[MultiMesh] = []
		for level in 3:
			var shape := Canopy.new()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = shape.generate(kind, level, wood, leaves)
			mm.instance_count = transforms_by_kind[kind].size()
			mm.visible_instance_count = 0
			var render := MultiMeshInstance3D.new()
			render.multimesh = mm
			if level == 2 or kind == 5:
				render.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			stand.add_child(render)
			group.append(mm)
		stand.batches[kind] = group


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if not cam: return
	var eye := to_local(cam.global_position)
	if eye.distance_squared_to(last_eye) < 9.: return
	last_eye = eye
	var ground := Vector2(eye.x,eye.z)
	for kind in sectors:
		var count := [0,0,0]
		var threshold: Array = LOD_METRES[kind]
		var near2: float = threshold[0]*threshold[0]
		var mid2: float = threshold[1]*threshold[1]
		var end2: float = threshold[2]*threshold[2]
		var group: Array[MultiMesh] = batches[kind]
		var radius: float = threshold[2]+CELL*sqrt(.5)
		var cells: Dictionary = sectors[kind]
		for center: Vector2 in cells:
			if ground.distance_squared_to(center)>radius*radius: continue
			for t: Transform3D in cells[center]:
				var dist := t.origin.distance_squared_to(eye)
				if dist > end2: continue
				var lod := 0 if dist < near2 else (1 if dist < mid2 else 2)
				group[lod].set_instance_transform(count[lod], t)
				count[lod] += 1
		for i in 3:
			group[i].visible_instance_count = count[i]


class Surface:
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var uv := PackedVector2Array()
	var color := PackedColorArray()
	var tangent := PackedFloat32Array()
	var idx := PackedInt32Array()

	func vert(point: Vector3, normal: Vector3, tex: Vector2, tint: Color):
		pos.append(point)
		nrm.append(normal)
		uv.append(tex)
		color.append(tint)

	func finish(mesh: ArrayMesh, mat: Material):
		if idx.is_empty(): return
		var data := []
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX] = pos
		data[Mesh.ARRAY_NORMAL] = nrm
		data[Mesh.ARRAY_TEX_UV] = uv
		data[Mesh.ARRAY_COLOR] = color
		data[Mesh.ARRAY_INDEX] = idx
		if not tangent.is_empty(): data[Mesh.ARRAY_TANGENT] = tangent
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		mesh.surface_set_material(mesh.get_surface_count()-1,mat)


class Canopy:
	var rng := RandomNumberGenerator.new()
	var stems := Surface.new()
	var leaves := Surface.new()
	var kind: int
	var lod: int
	var height: float

	func generate(species: int, level: int, bark: Material, foliage: Material) -> Mesh:
		kind = species
		lod = level
		height = [9.45,9.65,9.75,14.35,1.16,.32][kind]
		rng.seed = 5162+kind*907
		if kind <= 3:
			_trunk()
			if kind == 2: _pine()
			else: _hardwood()
		elif kind == 4: _hedge()
		else: _grass()
		var mesh := ArrayMesh.new()
		stems.finish(mesh,bark)
		leaves.finish(mesh,foliage)
		return mesh

	func _stem(y: float) -> Vector3:
		return Vector3(sin(y*.71)*.26, y, cos(y*.47)*.25) * Vector3(y/height,1.,y/height)

	func _trunk():
		var radius: float = [.235,.18,.195,.275][kind]
		var rings: int = [15,8,5][lod]
		var joints := PackedVector3Array()
		var widths := PackedFloat32Array()
		for k in ([0.,.017,.06,.17,.29,.42,.56,.68,.78,.91] if lod==0 else [0.,.06,.33,.61,.93]):
			joints.append(_stem(k*height))
			widths.append(radius*(1.27 if k==0. else (1.07-k)))
		_wood(joints,widths,rings,kind==3)
		if lod!=0: return
		for i in 6:
			var d := Vector3.RIGHT.rotated(Vector3.UP, TAU*i/6)
			_wood([d*radius*1.68-Vector3.UP*.033,d*radius*1.03+Vector3.UP*.075,Vector3.UP*.36],
					[.021,radius*.40,radius*.52],5,kind==3)

	func _wood(path: PackedVector3Array, radii: PackedFloat32Array, sides: int, paint:=false):
		var v := .0
		var across := Vector3.RIGHT
		var span := maxf(.21,radii[0]*4.8)
		for i in path.size():
			var axis := path[maxi(0,i-1)].direction_to(path[mini(i+1,path.size()-1)])
			if absf(across.dot(axis))>.975: across = Vector3.BACK
			across = axis.cross(across).cross(axis).normalized()
			if i>0: v += path[i].distance_to(path[i-1])/span
			for j in range(sides+1):
				var u := float(j)/sides
				var n := across.rotated(axis,TAU*u)
				var tangent := axis.cross(n)
				var r := radii[i]*(1.+.053*sin(5.*TAU*u+.7*i))
				var c := Color(clampf(.59+path[i].y*.31,.62,1.),1.,1. if paint else 0.)
				stems.vert(path[i]+n*r,n,Vector2(u,v),c)
				stems.tangent.append_array([tangent.x,tangent.y,tangent.z,1.])
				if i>0 and j>0:
					var b := stems.pos.size()-1
					var a := b-sides-1
					stems.idx.append_array([a-1,b-1,a,a,b-1,b])

	# 叶簇的顶点色依次编码亮度、图集开关/草色、风力权重、透明裁剪权重。
	func _card(cell: int, root: Vector3, reach: Vector3, width: float, roll: float, tint: float):
		var dir := reach.normalized()
		var side := dir.cross(Vector3.UP)
		if side.length_squared()<.0001: side=Vector3.RIGHT
		side = side.normalized().rotated(dir,roll)
		var offset := Vector2(cell%4,floori(cell/4.))
		var count := 2 if lod==0 and kind<5 else 1
		var normal := (root+reach*.6-Vector3.UP*height*.53).normalized()
		normal = (Vector3.UP*.74+normal*.61+side.cross(dir)*.23).normalized()
		var weight := .20 if kind==5 else (.37 if kind==4 else .76)
		for i in range(count+1):
			var t := float(i)/count
			var center := root+reach*(t-.053)
			var axis := side
			if count==2:
				center.y += sin(t*PI)*width*.086
				axis = side.rotated(dir,t*.17)
			if kind==5:
				axis.y = 0.0
				center.y = root.y-.011+reach.y*t
			var c := Color(tint*(.58+.42*t),1.,t*weight,.71 if kind==2 else 1.)
			for s in [-1.,1.]:
				leaves.vert(center+axis*width*s*.5, (normal+side*s*.16).normalized(),
					(offset+Vector2(.50+s*.495,.995-t*.99))*.25,c)
			if i>0:
				var k := leaves.pos.size()-4
				leaves.idx.append_array([k,k+1,k+2,k+2,k+1,k+3])

	func _hardwood():
		var poplar := kind==3
		var radius: float = [3.34,2.75,0.,6.34][kind]
		var n: int = [22,23,0,29][kind]
		for i in n:
			rng.seed = 8055+i*193+kind*175
			var t := i/float(n)
			var radial := Vector3.RIGHT.rotated(Vector3.UP,i*2.39996+rng.randf_range(-.24,.24))
			var outward := radial.rotated(Vector3.UP,rng.randf_range(-.34,.34))
			var y := height*(.254+.583*t)
			var spread := (.86+.22*sin(t*4.2)) if kind!=1 else (1.-.77*t)
			if poplar: spread = sin(.785+t*2.15)
			var rise := (height-y)*(.281 if poplar else .23)
			var length := radius*rng.randf_range(.67,.87)*spread
			var origin := _stem(y)
			var tip := origin+outward*length+Vector3.UP*(rise+rng.randf_range(-.32,.25))
			var elbow := origin+radial*length*.37+Vector3.UP*rise*.59
			var joint := origin+radial*length*.18+Vector3.UP*rise*.38
			if lod==2:
				# 同一棵树的各个距离档共用分枝种子，尽量保持树冠外轮廓。
				var sprig := (tip-elbow)*1.41 + Vector3.UP*.67
				var width := 3.8 if poplar else 2.47
				_card(kind*3+rng.randi()%3,elbow,sprig,width,.99,.69)
				_card(kind*3+rng.randi()%3,origin,sprig+elbow-origin,width,-.37,.68)
				continue
			var girth := rng.randf_range(.052,.084)*(1.-t*.58)*(1.29 if poplar else 1.)
			if lod==0:
				var fork := elbow.lerp(tip,.5)+Vector3.UP*.08
				_wood([origin,joint,elbow,fork,tip],[girth,girth*.84,girth*.63,girth*.41,.011],6)
			else:
				_wood([origin,elbow,tip],[girth,girth*.72,.012],3)
			var sprays := (7 if poplar else 5) if lod==0 else (4 if poplar else 3)
			for j in sprays:
				var f := (j+1.)/sprays
				var attach := elbow.lerp(tip,f)
				if lod==0: attach.y += .08*(1.-absf(1.-2.*f))
				var s := 1 if j%2 == 0 else -1
				var dir := outward.rotated(Vector3.UP,s*rng.randf_range(.45,1.57))
				dir.y = rng.randf_range(-.59,1.15)+t*.18
				var target := attach+dir*rng.randf_range(.36,.73)*(1.38 if poplar else 1.)
				if lod==0: _wood([attach,target],[girth*.34,.006],4)
				var sprays_per := 4 if poplar and lod==0 else 3
				for k in sprays_per:
					var d := dir.rotated(Vector3.UP,rng.randf_range(-1.54,1.54))
					d.y += rng.randf_range(-.69,.92)
					var reach := rng.randf_range(.68,1.15)*(1. if lod==0 else 1.43)
					if poplar: reach *= 1.10 if lod==0 else 1.29
					var start := attach.lerp(target,.32+k*.224) if lod==0 else attach
					var tone := rng.randf_range(.69,1.0)*(.85+t*.15)
					_card(kind*3+rng.randi()%3,start,d.normalized()*reach,reach*.94,rng.randf_range(-1.51,1.51),tone)

		# 树梢由短枝封顶。
		for i in 4:
			var direction := Vector3(.63,1.02,0).rotated(Vector3.UP,i*PI*.5)
			var dist := 1.25 if kind!=3 else 1.87
			_card(kind*3+i%3,_stem(.84*height),direction*dist,dist*1.27,i*1.38,.92)

	func _pine():
		for ring in range(0,12,2 if lod==2 else 1):
			var t := ring/12.
			var center := _stem(1.72+height*.72*t)
			var span := 2.90*(1.-.78*t)
			for k in 6:
				rng.seed = 471+ring*903+k*36
				var out := Vector3.RIGHT.rotated(Vector3.UP,k*TAU/6.+ring*1.47)
				var end := center+out*span*rng.randf_range(.53,.84)
				end.y += rng.randf_range(.21,.68)
				if lod==2:
					var sprig := (end-center)*1.32+Vector3.UP*.64
					_card(6+k%3,center,sprig,span*1.34,k*.47,.77)
					continue
				_wood([center,end],[.041,.009],4 if lod==0 else 3)
				var n := 9 if lod==0 else 3
				for j in n:
					var start := center.lerp(end,.31+.68*j/n)
					var dir := out.rotated(Vector3.UP,rng.randf_range(-1.5,1.5))
					dir.y = rng.randf_range(-.58,.76)+t
					var reach := rng.randf_range(.70,1.17)*(1. if lod==0 else 1.54)
					_card(6+rng.randi()%3,start,dir.normalized()*reach,reach*1.07,rng.randf_range(-1.11,1.11),.98)

		for i in 3:
			_card(6+i,_stem(height*.77),Vector3.UP*2.31,1.32,i*PI/3.,.93)

	func _hedge():
		# 贴地生长的侧枝遮住根部。
		var n: int = [71,25,10][lod]
		for i in n:
			var t := float(i)/n
			var out := Vector3.RIGHT.rotated(Vector3.UP,i*2.39996)
			var reach: float = [.59,.76,.99][lod]
			var v := out*sqrt(t)
			v.y = 1.06-.75*t
			var point := v*(1.0-reach*.93)
			if i%3==0:
				point=out*rng.randf_range(.18,.54)-Vector3.UP*.052
				v=out*.48+Vector3.UP*.69
				reach = rng.randf_range(.59,.83)
			_card(12+rng.randi()%2,point,v.normalized()*reach,reach,rng.randf_range(-1.45,1.45),rng.randf_range(.69,.95))
		if lod==0:
			for i in 63:
				var out := Vector3.RIGHT.rotated(Vector3.UP,i*2.39996)
				var t := float(i)/63.
				var point := out*(sqrt(t)*.72)+Vector3.UP*(.79-.61*t)
				var aim := out*(.23+t*.09)+Vector3.UP*(.27-.21*t)
				_card(12+i%2,point,aim,.294,rng.randf_range(-1.52,1.52),rng.randf_range(.74,.99))
			for s in 3:
				var p := Vector3(.23,.49,0.).rotated(Vector3.UP,TAU*s/3.)
				_wood([Vector3.ZERO,p],[.038,.011],4)

	func _grass():
		var n: int = [37,86,19][lod]
		for i in n:
			var root := Vector3(rng.randf_range(-1.,1.),0,rng.randf_range(-1.,1.))
			var aim := Vector3(.178,1.,.10).rotated(Vector3.UP,rng.randf_range(0.,TAU))
			var h := rng.randf_range(.093,.175)
			_card(14+i%2,root,aim*h,(.16+lod*.146)*rng.randf_range(.75,1.24),rng.randf_range(-.2,.2),rng.randf_range(.63,.94))
		if lod!=0: return
		# 近景草簇自根部向四面舒展，草尖随风摇动。
		for i in 660:
			var clump := Vector3(rng.randf_range(-1.,1.),-.011,rng.randf_range(-1.,1.))
			var h := rng.randf_range(.072,.172)
			var hue := rng.randf_range(.0,.4)
			for j in 6:
				var p := clump+Vector3(rng.randf_range(-.029,.029),0,rng.randf_range(-.029,.029))
				var out := Vector3.RIGHT.rotated(Vector3.UP,rng.randf_range(0.,TAU))
				var span := out.cross(Vector3.UP)*rng.randf_range(.003,.0065)
				var tip := p+out*rng.randf_range(.018,.079)+Vector3.UP*h*rng.randf_range(.62,1.)
				var k := leaves.pos.size()
				for side in [-1.,1.]:
					leaves.vert(p+span*side,Vector3.UP,Vector2.ZERO,Color(.32,hue,.0,.0))
				var tint := Color(rng.randf_range(.79,.98),hue,.14,.0)
				leaves.vert(tip,(Vector3.UP+out*.51).normalized(),Vector2.ZERO,tint)
				leaves.idx.append_array([k,k+1,k+2])
