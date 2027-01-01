extends RefCounted

# Independent campus landscape module. East is +X and south is +Z, in metres.
const B = preload("res://batch.gd")
const Props = preload("res://props.gd")
const STONE = "b5b2a7"
const IRON = "293c40"
const ENAMEL = "ede8d9"
const PATH = "cebfa7"
const WOOD = "a5693c"
const STREAM = preload("res://garden_water.gdshader")

var prop
var paving
var detail
var tree: Callable
var rng := RandomNumberGenerator.new()
var water := ShaderMaterial.new()
var plant_meshes := {}
var plant_groups := {}
var no_lawn := {}
# Crossing centre and heading in the campus grid, total width, length over water.
const BRIDGES = [
	[409.,-242.7,0.,2.7,3.72], [374.,-236.24,1.39,2.84,2.38],
	[428.9,-235.6,1.96,2.74,2.8],
]


static func build(furniture, ground, plant: Callable) -> void:
	var park = new()
	park.prop = furniture
	park.paving = ground
	park.tree = plant
	park.detail = B.new(furniture.node, "溪岸与花园细部")
	park.rng.seed = 231102
	park.water.shader = STREAM
	park.detail.node.set_meta("stream",park.water)
	park.detail.node.add_to_group("ponds")
	park._miao()
	park._lei()
	park._square()
	park._planting()
	park._lawn(366,-263,456,-212)
	park._lawn(45,-105,87,-37)
	park.detail.flush_tiles(36., 85.)

# Keep grass patches out of the built-up surfaces and flower beds.
func _mask(center: Vector3, width: float, depth: float) -> void:
	for x in range(floori(center.x-.5*width-1.35),ceili(center.x+.5*width+1.35)):
		for z in range(floori(center.z-.5*depth-1.35),ceili(center.z+.5*depth+1.35)):
			no_lawn[Vector2i(x,z)] = true

func _lawn(x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0,x1,2):
		for z in range(z0,z1,2):
			if not no_lawn.has(Vector2i(x,z)):
				tree.call(Vector3(x,.019,z),5,1.)

func _under_bridge(p: Vector3) -> bool:
	for b in BRIDGES:
		var v := (p-Vector3(b[0],0,b[1])).rotated(Vector3.UP,-b[2])
		if absf(v.x)<b[3]*.5+.61 and absf(v.z)<b[4]*.5+.3: return true
	return false

func _bridge(row: Array) -> void:
	var center := Vector3(row[0],0,row[1])
	var yaw: float = row[2]
	var width: float = row[3]
	var length: float = row[4]
	var t := Transform3D(Basis(Vector3.UP,yaw),center)
	prop.box(t*Vector3(0,.116,0),Vector3(width,.177,length),STONE,true,yaw,B.GRANITE)
	for sign_z in [-1.,1.]:
		var c: Vector3 = t*Vector3(0,.095,sign_z*(length*.5+1.02))
		prop.block(c,Vector3(width,.047,2.14),PATH,true,t.basis*Basis(Vector3.RIGHT,.091*sign_z),B.PAVERS)
		prop.box(t*Vector3(sign_z*(width*.5-.1),.215,0),Vector3(.18,.096,length+.05),STONE,false,yaw,B.GRANITE)

# The same surface shader is used for curved paths and the rectilinear campus
# pavers. A single coloured MultiMesh instance supplies its material id.
func _surface(st: SurfaceTool, color: String, style: int, title: String, far := 220.) -> void:
	var mesh := st.commit()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mesh.surface_set_material(0, water if style < 0 else B.meshes[0].material)
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	var tint := Color(color).srgb_to_linear()
	tint.a = style
	mm.set_instance_custom_data(0,tint)
	var item := MultiMeshInstance3D.new()
	item.multimesh = mm
	item.name = title
	item.visibility_range_end = far
	if style < 0: item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	prop.node.add_child(item)

func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outside: Vector3) -> void:
	var n := (c-a).cross(b-a).normalized()
	var reverse := n.dot(outside) < 0
	st.set_normal(-n if reverse else n)
	st.add_vertex(a)
	st.add_vertex(c if reverse else b)
	st.add_vertex(b if reverse else c)

func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outside := Vector3.UP) -> void:
	_tri(st,a,b,c,outside)
	_tri(st,c,d,a,outside)

func _strip(start: Vector3, end: Vector3, width: float, height: float, color: String, style: int, solid := false) -> void:
	var v := end-start
	prop.box((start+end)/2.,Vector3(v.length()+.015,height,width),color,solid,atan2(-v.z,v.x),style)

# Spline controls give X, Z and optionally channel diameter at that station.
func _walk(nodes: Array, width: float, y := .038, color := PATH, style := B.PAVERS) -> void:
	var ctl := PackedVector3Array()
	for a in nodes: ctl.append(Vector3(a[0], a[2] if a.size()>2 else width, a[1]))
	var sample := PackedVector3Array()
	for i in range(1,ctl.size()):
		var count := maxi(6,ceili(ctl[i].distance_to(ctl[i-1])*(1.42 if style<0 else .91)))
		for j in count:
			sample.append(ctl[i-1].cubic_interpolate(ctl[i],ctl[maxi(i-2,0)],ctl[mini(i+1,ctl.size()-1)],float(j)/count))
	sample.append(ctl[-1])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left: Vector3
	var right: Vector3
	var prev_side: Vector3
	var curb := SurfaceTool.new()
	var band := SurfaceTool.new()
	if style<0:
		curb.begin(Mesh.PRIMITIVE_TRIANGLES)
		band.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in sample.size():
		var tangent := sample[mini(i+1,sample.size()-1)]-sample[maxi(i-1,0)]
		var half := Vector3(-tangent.z,0,tangent.x).normalized()*sample[i].y*.5
		var loc := Vector3(sample[i].x,y,sample[i].z)
		_mask(loc,sample[i].y,sample[i].y)
		var a := loc-half
		var b := loc+half
		if i:
			_quad(st,left,a,b,right)
			if style < 0:
				_coping(curb,band,left,a,-prev_side,-half.normalized())
				_coping(curb,band,right,b,prev_side,half.normalized())
				# Disallow walking on the open pond, leave a bridge by the rockery.
				var mid := (loc+(left+right)*.5)*.5
				if not _under_bridge(mid):
					_strip((left+right)*.5,loc,maxf(.25,sample[i].y-.34),.82,"",0,true)
		left=a
		right=b
		prev_side=half.normalized()
	if style < 0:
		_surface(curb,"868373",B.GRANITE,"溪岸石")
		_surface(band,"e4ad4a",B.METAL,"沿岸灯条",96.)
		_strip(left,right,.31,.25,"88897c",B.GRANITE)
		var first := (sample[1]-sample[0]).cross(Vector3.UP).normalized()*sample[0].y*.5
		var corner := Vector3(sample[0].x,y,sample[0].z)
		_strip(corner-first,corner+first,.31,.25,"88897c",B.GRANITE)
	_surface(st,color,style,"淼园水系" if style < 0 else "园路")

func _coping(st: SurfaceTool, accent: SurfaceTool, p: Vector3, q: Vector3, left: Vector3, right: Vector3) -> void:
	var outer := (left+right).normalized()
	var a := p-left*.142
	var b := q-right*.142
	var c := q+right*.151
	var d := p+left*.151
	var up := Vector3.UP*.115
	var low := Vector3.DOWN*.052
	_quad(st,a+up,b+up,c+up,d+up)
	_quad(st,a+low,b+low,b+up,a+up,-outer)
	_quad(st,c+low,d+low,d+up,c+up,outer)
	var s := a-left*.004+Vector3.UP*.058
	var t := b-right*.004+Vector3.UP*.058
	_quad(accent,s,t,t+Vector3.UP*.014,s+Vector3.UP*.014,-outer)

func _round_base(c: Vector3, radius: float, bottom: float, height: float, tint: String, style: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim := c+Vector3.UP*(bottom+height)
	for i in 72:
		var p := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/72.)*radius
		var q := Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/72.)*radius
		_tri(st,rim,rim+p,rim+q,Vector3.UP)
		_quad(st,rim+p,rim+q,rim+q-Vector3.UP*height,rim+p-Vector3.UP*height,p+q)
	_surface(st,tint,style,"景石花台")

func _seat(pos: Vector3, length: float, yaw := 0., rails := false) -> void:
	var t := Transform3D(Basis(Vector3.UP,yaw),pos)
	prop.box(t*Vector3(0,.23,0),Vector3(length,.44,.51),"",true,yaw)
	if not rails:
		prop.box(t*Vector3(0,.23,0),Vector3(length-.08,.39,.49),"ada99f",false,yaw,B.CEMENT)
	for i in 5:
		prop.box(t*Vector3(0,.452,(i-2)*.103),Vector3(length,.054,.096),WOOD,false,yaw,B.WOOD)
	if rails:
		for sign_x in [-1.,1.]:
			for sign_z in [-1.,1.]:
				var start: Vector3 = t*Vector3(sign_x*(length/2.-.24),.015,.18*sign_z)
				prop.tube(start,start+Vector3.UP*.42,.058,ENAMEL)

func _lamp(x: float, z: float, mode := 0) -> void:
	var c := Vector3(x,0,z)
	preload("res://atmosphere.gd").lamp(prop.node,c+Vector3.UP*(.55 if mode==0 else 2.72),.186 if mode==0 else 4.5,2.1 if mode==0 else 8.5,"ffce85")
	if mode == 2:
		prop.tube(c,c+Vector3.UP*3.22,.083,IRON)
		prop.box(c+Vector3.UP*1.45,Vector3(.10,2.9,.10),"",true)
		for s in [-1.,1.]:
			var tip := c+Vector3(s*.37,3.15+s*.23,0)
			prop.tube(c+Vector3.UP*2.6,tip,.045,IRON)
			prop.globe(tip+Vector3.UP*.12,Vector3.ONE*.29,"ffe8b3",B.LANTERN)
	else:
		var h := 3.1 if mode == 1 else .64
		var window := 1.62 if mode == 1 else .18
		prop.box(c+Vector3.UP*h*.5,Vector3(.174,h,.174),IRON,mode==1,0,B.METAL)
		prop.box(c+Vector3.UP*(h-.1-window*.5),Vector3(.182,window,.182),"f6e7c2",false,0,B.LANTERN)
		for k in 4:
			var a := k*PI*.5+PI*.25
			detail.box(c+Vector3(.116*cos(a),h-.1-window*.5,.116*sin(a)),Vector3(.024,window,.024),IRON)
		if mode == 0:
			for i in 4: detail.box(c+Vector3.UP*(h-.123-i*.04),Vector3(.212,.014,.212),IRON)

func _stone(c: Vector3, size: Vector3, shade := "b5ae9e", solid := true) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev := PackedVector3Array()
	var yaw := rng.randf()*TAU
	var tilt := Vector3(sin(yaw),0,cos(yaw))*.21
	for i in 9:
		var current := PackedVector3Array()
		for j in 11:
			var a := yaw+j*TAU/11.
			var r: float = [.36,.49,.46,.43,.35,.42,.295,.196,.0][i]
			var y := i*.125+rng.randf_range(-.079,.084) if i<8 else 1.
			r *= .91+.241*sin(a*3.+yaw*.5)+.106*sin(a*4.6-y*5.)
			var n := Vector3(cos(a)*r,y,sin(a)*r)+tilt*y
			current.append(c+n*size)
		if i:
			for j in 11:
				var n := (current[j]+prev[j-1])*.5-c-Vector3.UP*size.y*.4
				_tri(st,prev[j-1],prev[j],current[j],n)
				if i<8: _tri(st,current[j],current[j-1],prev[j-1],n)
		prev=current
	_surface(st,shade,B.GRANITE,"园石",130.)
	if solid: prop.box(c+Vector3.UP*size.y*.42,size*Vector3(.71,.84,.70),"",true)

func _miao() -> void:
	# 教一、教二之间，原有的柳树、银杏和七处林下平台。
	paving.box(Vector3(411.5,.0,-237.8),Vector3(93.,.036,53.6),"94ae56",false,0,B.GRASS)
	_walk([[357,-239],[370,-237],[383,-234],[396,-234],[410,-230],[423,-233],[435,-238],[457,-236],[462,-236]],2.55,.039)
	_walk([[411,-266],[409,-257],[408,-251],[409,-243],[409,-237],[410,-230],[411,-210],[411,-202]],2.45,.046)
	_walk([[369,-237],[370,-248],[381,-254],[397,-254],[408,-250],[413,-252],[418,-257],[430,-258],[437,-249],[454,-249],[459,-251]],2.15,.041)
	_walk([[367,-228],[378,-219],[395,-217],[411,-218],[430,-219],[445,-216],[458,-218]],2.45,.043)
	_walk([[405,-230],[399,-228],[390,-228],[381,-231],[378.6,-237],[381,-243],[394,-244],[403,-241],[407,-239.4],[409,-239.4]],1.9,.045)
	_walk([[416,-231],[421,-235],[425,-242],[430,-248],[444,-250],[449,-243],[452,-230],[456,-225]],2.15,.044)
	_walk([[399,-239],[403,-233],[404,-225],[396,-217]],1.85,.047)
	_walk([[439,-249],[439,-255],[438,-263]],1.88,.048)
	# Seven platforms at slightly different levels, each a few cm above the path.
	for d in [[447,-236,16,13],[439,-251,11,6.8],[431,-218,14,6.5],[387,-237,13.2,9.4],[370,-241,7,10],[389,-217,14,7],[408,-249,10,8]]:
		var p := Vector3(d[0],0,d[1])
		var h := .060+.009*float(int(d[0])%4)
		_mask(p,d[2],d[3])
		paving.box(p+Vector3.UP*.021,Vector3(d[2]+.31,.052,d[3]+.31),"",true)
		paving.box(p+Vector3.UP*h*.5,Vector3(d[2],h,d[3]),"d4caba",true,0,B.TILE)
		for s in [-1,1]:
			paving.box(p+Vector3(0,h+.002,s*(d[3]*.5-.15)),Vector3(d[2]-.18,.009,.061),"847e73",false,0,B.GRANITE)
	# Two stylised river courses, rounded edges, narrow channels and broad pools.
	_walk([[399,-223.,1.2],[390,-225,1.55],[378,-228,1.42],[373.8,-237,1.2],[378,-246,1.45],[389,-249,1.5],[400,-247,1.5],[405,-243,2.1],[409,-242.7,2.05],[414,-243,3.7],[418,-245,4.2],[420,-251,1.8],[427,-255,1.22],[434,-254,1.15]],1.3,.056,"637545",-1)
	_walk([[445,-244,1.2],[439,-245,1.6],[433,-245,1.25],[429,-241,1.6],[429,-235,1.3],[436,-229,1.4],[444,-226,1.27],[448,-227,1.12]],1.4,.056,"667346",-1)
	for row in BRIDGES: _bridge(row)
	for i in 4:
		var c := Vector3(457.2+i*.64,.036-i*.006,-236)
		paving.box(c,Vector3(.46,.08-i*.015,7.7),STONE,false,0,B.GRANITE)
	# Circular island and perforated limestone.
	var island := Vector3(408.,0,-249.7)
	_round_base(island,3.63,.0,.53,"777975",B.GRANITE)
	_round_base(island,3.74,.53,.065,"e2ddcc",B.GRANITE)
	_round_base(island,3.33,.595,.037,"796854",B.EARTH)
	for i in 30:
		var angle := i*TAU/30.
		var radial := Vector3(cos(angle),0,sin(angle))
		prop.box(island+radial*3.22+Vector3.UP*.28,Vector3(.91,.55,.85),"",true,-angle)
		tree.call(island+radial*2.74+Vector3.UP*.61,4,.49)
		_flowers(0,island+radial*2.03+Vector3.UP*.62,.55)
	for i in 13:
		var a := i*2.4
		var r := 1.24*sqrt(i/13.)
		var c := island+Vector3(cos(a)*r,.58,sin(a)*r)
		var h := 3.29-r*1.51+rng.randf_range(-.26,.49)
		_stone(c,Vector3(.94,h,1.14),["bbb29b","b0a58b","d7cbb2","a69c89"][i%4],false)
	# The plants sit inside a small floating green frame.
	var raft := Vector3(413.5,.093,-243.1)
	for s in [-1.,1.]:
		detail.box(raft+Vector3(.89*s,0,0),Vector3(.035,.064,1.3),"47b388")
		detail.box(raft+Vector3(0,0,.63*s),Vector3(1.78,.064,.035),"47b388")
	for i in 58:
		var p := raft+Vector3(rng.randf_range(-.79,.79),rng.randf_range(-.01,.034),rng.randf_range(-.55,.55))
		detail.globe(p,Vector3(.19,.033,.159),["7f992d","9aaf3d","628642"][i%3])
	for d in [[417,-244.7,.58,1],[418.4,-245.6,-1.24,0],[416,-244.5,2.58,0],[418.8,-247.28,1.2,1],[419.15,-245.6,-2.4,0]]:
		_mallard(Vector3(d[0],.06,d[1]),d[2],bool(d[3]))
	# Timber pergolas. Keep the aisle and the two main entry ramps open.
	_arbor(Vector3(386,0,-237),9.2,4.3,false)
	_arbor(Vector3(446,0,-235.9),9.7,6.9,false)
	for p in [[438,-251,0],[371,-241,90],[431,-216,0],[388,-218,0],[445,-240,0],[442,-240,0],[430,-246,0],[436,-252,0]]:
		_seat(Vector3(p[0],.07,p[1]),2.34,deg_to_rad(p[2]))
	for p in [[444,-231],[448,-231],[454,-238],[451,-241],[391,-241],[386,-241],[382,-241],[373,-245],[379,-219],[434,-216]]:
		var c := Vector3(p[0],.1,p[1])
		paving.box(c,Vector3(1.21,.01,1.21),"837552",false,0,B.EARTH)
		tree.call(c,0,.86)
	for p in [[367,-221],[372,-225],[369,-257],[369,-251],[379,-260],[384,-257],[389,-259],[399,-260],[403,-258],[414,-260],[424,-260],[433,-258],[440,-259],[447,-260],[453,-257],[456,-254],[454,-245],[456,-232],[454,-222],[450,-219],[448,-214],[442,-220],[436,-221],[425,-215],[421,-215],[417,-222],[416,-234],[403,-216],[401,-222],[395,-223],[388,-221],[381,-222],[380,-232],[388,-245],[395,-241.8],[395,-236],[399,-240],[422,-247],[430,-225],[436,-233],[400,-251],[401,-248.5],[403,-252.1],[422.1,-244.8],[418.7,-239.4],[401,-236],[434,-232.1],[442,-223.8],[370,-248.8]]:
		tree.call(Vector3(p[0],0,p[1]),1 if int(p[0]+p[1])%7==0 else 0,rng.randf_range(.85,1.37))
	for p in [[411.8,-237.4],[406.1,-237.6],[411.9,-233.2],[406.5,-233.1],[424.6,-232],[425,-245.1],[378.3,-240.4],[381,-228.8],[454,-232.8],[450,-246.3]]:
		_willow(Vector3(p[0],0,p[1]))
	for p in [[371,-235],[370,-251],[382,-252],[398,-251],[401.3,-229.4],[412.5,-239.5],[414,-227],[422,-239],[433,-247],[450,-230],[457,-241],[410,-216]]:
		_lamp(p[0],p[1],1)
	for p in [[398,-225],[381,-237],[418,-231],[415,-235],[417,-250],[422,-241],[429,-222],[437,-256],[376,-252],[387,-252],[392,-245],[382,-224],[405,-222]]:
		_lamp(p[0],p[1])
	_stone(Vector3(374,-.03,-232),Vector3(3.,1.12,1.6))
	_stone(Vector3(367,-.04,-241),Vector3(2.52,.91,1.45),"c0b996")
	prop.sign3d("淼 园",Vector3(365.98,.51,-241),.35,-PI/2,"9d361f",true)

func _arbor(c: Vector3, length: float, depth: float, vines: bool) -> void:
	_mask(c,length,depth)
	var n := maxi(2,roundi(length/3.4))
	for s in [-1.,1.]:
		var beam := c+Vector3(0,2.85,s*depth*.5)
		prop.box(beam,Vector3(length+.59,.21,.16),"754528",false,0,B.WOOD)
		for j in n+1:
			var leg := c+Vector3((j/float(n)-.5)*length,1.41,s*depth*.5)
			prop.box(leg,Vector3(.165,2.82,.165),"543e33" if vines else IRON,true,0,B.METAL)
			prop.box(leg-Vector3.UP*1.25,Vector3(.265,.30,.26),STONE,false,0,B.GRANITE)
			if j<n and (vines or s>0):
				_seat(leg+Vector3(.5*length/n,-1.36,-s*.43),length/n-.33)
	var count := ceili(length/.34)
	for i in count:
		var p := c+Vector3((float(i)/count-.5)*length,3.,0)
		prop.box(p,Vector3(.115,.19,depth+.81),"915c36",false,0,B.WOOD)
		if vines and i%2==0:
			for s in [-1.,1.]:
				var t := p+Vector3(0,.06,s*rng.randf_range(.11,1.9))
				tree.call(t,4,1.25)
				if i%4==0: _flowers(2,t-Vector3.UP*.5,.75)

func _mallard(pos: Vector3, angle: float, male: bool) -> void:
	var b := B.new(prop.node,"野鸭",pos,angle)
	var shade := "a59888" if male else "967354"
	var head := "204c3d" if male else "916741"
	b.globe(Vector3(0,.07,.0),Vector3(.225,.22,.434),shade)
	b.globe(Vector3(0,.109,-.145),Vector3(.174,.172,.18),"75462e" if male else "957755")
	b.globe(Vector3(0,.167,-.158),Vector3(.094,.15,.099),head)
	if male: b.globe(Vector3(0,.161,-.162),Vector3(.107,.019,.111),"f4edcf")
	b.globe(Vector3(0,.227,-.175),Vector3(.123,.124,.146),head)
	b.globe(Vector3(0,.213,-.268),Vector3(.064,.029,.111),"d9a747")
	b.globe(Vector3(0,.12,.183),Vector3(.122,.059,.17),"4a3930")
	for side in [-1.,1.]:
		b.globe(Vector3(side*.056,.244,-.199),Vector3.ONE*.017,"171a19")
		b.globe(Vector3(side*.086,.101,.039),Vector3(.073,.125,.294),"665448")
		b.globe(Vector3(side*.112,.13,.104),Vector3(.028,.031,.15),"e3e0cd")
		b.globe(Vector3(side*.113,.12,.094),Vector3(.028,.037,.113),"283f70")
	b.flush(57.)
	b.node.scale = Vector3.ONE*1.23
	var anim := b.node.create_tween().set_loops()
	var t := rng.randf_range(2.3,3.6)
	anim.tween_property(b.node,"position",pos+Vector3(.025,.013,-.31).rotated(Vector3.UP,angle),t).set_trans(Tween.TRANS_SINE)
	anim.tween_property(b.node,"position",pos,t*1.4).set_trans(Tween.TRANS_SINE)

func _lei() -> void:
	# 磊园, the former 冬日广场 polygon between the gym and 学16.
	paving.box(Vector3(66.1,0,-71.1),Vector3(44.2,.036,71.3),"99b658",false,0,B.GRASS)
	_walk([[57,-110],[57,-98],[57.1,-89],[60,-83],[61,-76],[66,-71],[66,-63],[60,-52],[60,-35]],2.95,.037)
	_walk([[43,-82],[55,-80],[61,-76],[65,-71],[74,-69.9],[90,-70.1],[101,-70.1]],3.25,.047)
	_walk([[56,-100],[75,-100],[83,-104],[84,-109]],1.92,.039)
	_walk([[60,-81],[66,-80],[77,-78],[82,-75],[83,-67]],2.28,.040)
	_walk([[65,-71],[74,-76],[78,-80],[81,-91],[82,-104]],2.75,.042)
	_walk([[70,-69],[71,-59],[76,-49],[83,-37]],2.59,.043)
	_walk([[54,-93],[48,-85],[48,-61],[51,-46],[56,-35]],1.68,.048)
	_walk([[60,-52],[65,-48],[83,-49],[86,-57],[90,-60]],1.87,.046)
	for s in [-1.,1.]:
		_fence(Vector3(57+1.72*s,0,-103.5),6.25,PI/2)
	_fence(Vector3(49.8,0,-106.6),10.6)
	_fence(Vector3(69.7,0,-106.6),21.)
	_fence(Vector3(86.8,0,-106.6),3.2)
	_fence(Vector3(67.2,0,-79),6.4)
	_fence(Vector3(76.8,0,-73.8),3.4,-.42)
	# The white hut and neighbouring seats are south of the 学16 western entrance.
	_hut(Vector3(81.3,0,-60.3))
	_parasol(Vector3(82.,0,-88.))
	for p in [[52,-94,2.6,1.36,1.5],[62,-99,2.9,1.18,1.5],[54,-75,4.2,2.1,2.5],[56,-74,2.2,1.3,1.7],[56.3,-76.2,1.68,.82,.94],[53,-81.7,1.6,.54,.87],[50,-49,2.,.95,1.22],[65,-47,1.9,.66,1.4],[74,-101,1.6,.88,1.45]]:
		_stone(Vector3(p[0],-.075,p[1]),Vector3(p[2],p[3],p[4]),["cfc8b8","bcb49e","9a937e"][int(p[0])%3])
	for p in [[46,-101],[50,-98],[63,-96],[66,-102],[74,-104],[79,-101],[86,-103],[50,-93],[51,-84],[54.3,-91],[59.8,-96],[69,-95],[73,-100],[68.2,-86],[49,-74],[53.2,-64],[61,-87],[60,-92],[66,-95],[46,-70],[53,-69],[57,-67],[61,-62],[49,-57],[56,-54],[76,-65],[87,-66],[75,-57],[72,-54],[86,-49],[82,-44],[68,-40],[54,-41],[64,-42],[79,-40],[55,-61],[87,-94]]:
		tree.call(Vector3(p[0],0,p[1]),0,rng.randf_range(.95,1.43))
	for p in [[63,-90],[65,-89],[64.5,-85],[66,-84],[51,-92],[51,-89],[73,-66],[75,-65],[74,-59],[82,-52],[85,-53],[65,-53],[50,-59],[73,-102],[79,-104],[78,-102],[62,-100],[54,-102]]:
		tree.call(Vector3(p[0],.03,p[1]),4,rng.randf_range(.86,1.31))
	for p in [[54.5,-101],[66,-72.9],[75,-86],[86,-73.7],[56,-55],[65,-49],[85,-47],[61,-85],[65,-95]]:
		_lamp(p[0],p[1],2)
	for p in [[63,-76],[70,-72.6],[73,-71.9],[71,-77.2],[69,-82],[75,-94],[61,-79.5],[54.4,-97],[72,-64],[75,-74]]:
		_lamp(p[0],p[1])
	for p in [[63,-73.7,0],[78,-65.7,180],[69,-61,90],[54,-54,90],[52,-84,0],[73,-52,180],[61,-94,90]]:
		Props.bench(prop,Vector3(p[0],0,p[1]),deg_to_rad(p[2]))
	# White and rose cosmos below the yellow fan shade. Hydrangeas hug the two curving paths.
	for p in [[64.8,-75.8,2.0,1.1],[69,-74.7,1.6,1.2],[72,-72.9,1.2,.72],[77,-72.8,1.3,.84],[81,-72.7,1.6,.64],[69,-66,1.0,1.5],[64,-65.7,.94,1.32],[69,-83,1.2,1.5],[64,-81.8,2.1,.9],[58.3,-73.6,1,.75]]:
		_patch(0,p[0],p[1],p[2],p[3],.88)
	_patch(1,72,-88.,5.35,8.13,1.)
	for j in 11:
		tree.call(Vector3(66.41,0,-92.+j*.89),4,.83)
		tree.call(Vector3(76.94,0,-94.+j*.93),4,.89)
	for j in 7:
		tree.call(Vector3(82.+j*.87,0,-76.53),4,.86)
		tree.call(Vector3(75.5+j*.88,0,-98.97),4,.78)

func _fence(pos: Vector3, length: float, yaw := 0.) -> void:
	var t := Transform3D(Basis(Vector3.UP,yaw),pos)
	for y in [.114,.24]:
		detail.box(t*Vector3(0,y,0),Vector3(length,.041,.045),"6a5137",false,yaw,B.WOOD)
	var n := ceili(length/.152)
	for i in n:
		var p: Vector3 = t*Vector3(length*((i+.5)/n-.5),.177,0)
		detail.box(p,Vector3(.087,.321,.048),"896543",false,yaw,B.WOOD)
		detail.tube(p+Vector3.UP*.161,p+Vector3.UP*.181,.044,"a37a55",B.WOOD)

func _parasol(c: Vector3) -> void:
	# A blue conical canopy supported by a curved, flared steel basket.
	paving.box(c+Vector3.UP*.034,Vector3(10.5,.055,20.2),"d4cebb",true,0,B.TILE)
	_mask(c,10.5,20.2)
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 4.19
	var tip := c+Vector3.UP*4.12
	for i in 24:
		var a := TAU*i/24.
		var v := Vector3(cos(a),0,sin(a))
		var w := Vector3(cos(a+TAU/24.),0,sin(a+TAU/24.))
		var p: Vector3 = c+Vector3.UP*3.16+v*r
		var q: Vector3 = c+Vector3.UP*3.16+w*r
		_tri(skin,p,q,tip,Vector3.UP)
		_tri(skin,p-Vector3.UP*.026,q-Vector3.UP*.026,tip-Vector3.UP*.026,Vector3.DOWN)
		prop.tube(p,q,.049,"2f819b")
		if i%2: continue
		prop.tube(tip,p,.043,ENAMEL)
		var prev := c+v*.37
		for j in range(1,9):
			var t := j/8.
			var nxt := c+v*(.37+3.25*pow(t,2.74))+Vector3.UP*(3.17*t)
			prop.tube(prev,nxt,.062,ENAMEL)
			prev=nxt
	_surface(skin,"2b9fbf",0,"蓝色伞篷")
	for y in [1.22,2.42,3.04]:
		var rr := .37+3.25*pow(y/3.17,2.74)
		for j in 22:
			var p := c+Vector3(rr,y,0).rotated(Vector3.UP,j*TAU/22.)
			var q := c+Vector3(rr,y,0).rotated(Vector3.UP,(j+1)*TAU/22.)
			prop.tube(p,q,.045,ENAMEL)
	for i in 10:
		var p := tip+Vector3(.39,0,0).rotated(Vector3.UP,TAU*i/10.)
		prop.tube(p,p+Vector3.UP*.235,.041,ENAMEL)
	prop.tube(tip+Vector3.UP*.23,tip+Vector3.UP*.29,1.14,"3797ae")
	prop.box(c+Vector3.UP*.34,Vector3(1.15,.65,1.15),"",true)
	for s in [-1.,1.]:
		_seat(c+Vector3(0,.058,1.3*s),3.15,0.,true)
		_seat(c+Vector3(1.3*s,.058,0),2.06,PI/2,true)
		for side in [-1.,1.]:
			var corner := c+Vector3(side*3.64,.0,s*5.08)
			_fan(corner,side,s)
			_seat(corner-Vector3(side*.37,-.056,s*1.81),3.24,PI/2,true)
			_seat(corner-Vector3(side*1.6,-.056,s*.41),1.77,0.,true)
		# A second, paired span on the north and south.
		var base := c+Vector3(-3.64,0,8.72*s)
		_fan(base,-1.,s)
		_seat(base+Vector3(1.12,.053,-s*.38),1.81,0.,true)

func _fan(base: Vector3, sx: float, sz: float) -> void:
	var hub := base+Vector3.UP*2.72
	prop.tube(base,hub,.118,ENAMEL)
	prop.box(base+Vector3.UP*1.38,Vector3(.137,2.76,.137),"",true)
	var prev := Vector3.ZERO
	for j in 15:
		var angle := j*PI/28.
		var v := Vector3(-sx*cos(angle),0,-sz*sin(angle))
		var target := hub+v*3.64+Vector3.UP*.53
		if j>0: prop.tube(prev,target,.059,ENAMEL)
		if j%2==0:
			var diff := target-hub
			var basis := Basis.looking_at(diff.normalized(),Vector3.UP)
			prop.block((target+hub)*.5,Vector3(.224,.077,diff.length()),"eeb738",false,basis,B.METAL)
			if j==14 and absf(base.z+88.)<7.:
				prop.tube(target,target-Vector3.UP*3.25,.092,ENAMEL)
				prop.box(target-Vector3.UP*1.59,Vector3(.11,3.25,.11),"",true)
		prev=target

func _hut(pos: Vector3) -> void:
	_mask(pos,6.5,9.2)
	var w := 5.85
	var d := 8.65
	var h := 3.14
	var peak := 5.78
	prop.box(pos+Vector3.UP*h*.5,Vector3(w,h,d),"e5e1d2",true,0,B.PLASTER)
	prop.box(pos+Vector3.UP*.22,Vector3(w+.24,.44,d+.22),"a39884",false,0,B.GRANITE)
	var attic := SurfaceTool.new()
	attic.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.,1.]:
		var a := pos+Vector3(-w*.5,h,d*.5*s)
		var b := pos+Vector3(w*.5,h,d*.5*s)
		_tri(attic,a,b,pos+Vector3(0,peak,d*.5*s),Vector3.BACK*s)
		var edge := pos+Vector3((w*.5+.41)*s,h-.22,0)
		var ridge := pos+Vector3(0,peak+.12,0)
		var basis := Basis(Vector3.BACK,atan2((edge-ridge).y,edge.x-ridge.x))
		var t := Transform3D(basis,(edge+ridge)*.5)
		var span := edge.distance_to(ridge)
		prop.block(t.origin,Vector3(span,.154,d+.81),"973f39",false,basis,B.BRICK)
		for j in 32:
			var p: Vector3 = t*Vector3(0,s*.085,(j-15.5)*.296)
			detail.block(p,Vector3(span,.038,.039),"b4574d",false,basis,B.METAL)
		for zside in [-1.,1.]:
			var p: Vector3 = t*Vector3(0,0,zside*(d*.5+.424))
			prop.block(p,Vector3(span,.18,.074),"722f29",false,basis,B.METAL)
			var corner := pos+Vector3(s*w*.5,0,zside*d*.5)
			for j in 12:
				prop.box(corner+Vector3.UP*(j+.5)*h/12.,Vector3(.42+j%2*.124,h/12.-.012,.45-j%2*.088),"c6b59c",false,0,B.GRANITE)
		for j in [-2.78,0.,2.78]: _arch(pos+Vector3(s*w*.5,0,j),s*PI/2)
		_arch(pos+Vector3(0,0,s*d*.5),0. if s>0 else PI)
	_surface(attic,"e5e1d2",B.PLASTER,"白屋山墙")
	prop.tube(pos+Vector3(0,peak+.18,-d*.55),pos+Vector3(0,peak+.18,d*.55),.182,"9f4437")

func _arch(at: Vector3, yaw: float) -> void:
	var t := Transform3D(Basis(Vector3.UP,yaw),at)
	prop.box(t*Vector3(0,1.28,.04),Vector3(1.32,1.43,.048),"62756b",false,yaw,B.GLASS)
	for j in range(-5,6):
		var x := j*.124
		var h := sqrt(maxf(.0,.678*.678-x*x))
		detail.box(t*Vector3(x,1.96+.5*h,.041),Vector3(.126,h+.08,.051),"60736a",false,yaw,B.GLASS)
		detail.box(t*Vector3(x,1.25+.5*h,.093),Vector3(.024,1.42+h,.022),"55645d",false,yaw,B.METAL)
	for j in 12:
		var a := PI*(j+.5)/12.
		var p: Vector3 = t*Vector3(.764*cos(a),1.97+.764*sin(a),.109)
		detail.block(p,Vector3(.18,.19,.156),"c9b99e",false,t.basis*Basis(Vector3.BACK,a),B.GRANITE)
	for s in [-.755,.755]: prop.box(t*Vector3(s,1.26,.098),Vector3(.168,1.42,.144),"d2c5ab",false,yaw,B.GRANITE)
	prop.box(t*Vector3(0,.54,.139),Vector3(1.78,.113,.31),STONE,false,yaw,B.GRANITE)

func _square() -> void:
	# 餐饮中心东侧，银杏列植、花岗石铺地与南侧的紫藤廊。
	var c := Vector3(-16.36,.006,-193.05)
	paving.box(c,Vector3(37.78,.055,61.82),"d6cabb",false,0,B.POLISHED)
	for j in range(-4,5):
		paving.box(c+Vector3(j*4.26,.032,0),Vector3(.181,.014,61.82),"72625e",false,0,B.GRANITE)
	for j in range(-7,8):
		paving.box(c+Vector3(0,.034,j*4.26),Vector3(37.78,.014,.18),"766660",false,0,B.GRANITE)
	for s in [-1.,1.]:
		for j in 8:
			var at := c+Vector3(s*14.92,.032,-26.+j*7.22)
			tree.call(at,1,rng.randf_range(.92,1.31))
			paving.box(at+Vector3.UP*.013,Vector3(1.72,.023,1.65),"8d8a78",false,0,B.CEMENT)
			paving.box(at+Vector3.UP*.029,Vector3(1.48,.017,1.41),"81644b",false,0,B.EARTH)
			if j!=4: _seat(at+Vector3(-s*1.46,0,0),3.29,PI/2)
			if j%3==0: _lamp(at.x+s*1.6,at.z+1.8,2)
	_arbor(Vector3(-24.7,.029,-165.1),13.5,3.36,true)
	_arbor(Vector3(-8.1,.029,-165.1),13.5,3.36,true)

func _willow(p: Vector3) -> void:
	prop.tube(p,p+Vector3.UP*2.04,.17,"725435",B.WOOD)
	for j in 9:
		var outward := Vector3.RIGHT.rotated(Vector3.UP,j*2.4)
		var root := p+Vector3.UP*1.73
		var fork := p+Vector3.UP*2.17+outward*.42
		detail.tube(root,fork,.077,"534936",B.WOOD)
		detail.tube(fork,fork+outward*.67+Vector3.UP*.058,.048,"625748",B.WOOD)
	prop.box(p+Vector3.UP,Vector3(.154,2.,.154),"",true)
	prop.tube(p,p+Vector3.UP*.87,.178,"eee9d6",B.PLASTER)
	_flowers(3,p,.98)

func _patch(kind: int, x: float, z: float, rx: float, rz: float, scale: float) -> void:
	_mask(Vector3(x,0,z),rx*1.92,rz*1.92)
	var count := ceili(rx*rz*(4.55 if kind==1 else 12.))
	for i in count:
		var a := 2.39996*i
		var r := sqrt(rng.randf_range(.02,.94) if kind==1 else i/float(count))
		var pos := Vector3(x+cos(a)*rx*r,.022,z+sin(a)*rz*r)
		_flowers(kind,pos,scale*rng.randf_range(.79,1.27))

func _flowers(kind: int, pos: Vector3, scale: float) -> void:
	var key := Vector3i(kind,rng.randi()%3,floori(pos.x/128))
	if not plant_groups.has(key): plant_groups[key]=[]
	plant_groups[key].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scale),pos))

func _planting() -> void:
	var willow_material := ShaderMaterial.new()
	willow_material.shader = preload("res://botany/leaves.gdshader")
	willow_material.set_shader_parameter("sprigs",preload("res://botany/sprigs.png"))
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = .89
	material.metallic_specular = .18
	for key in plant_groups:
		var k := Vector2i(key.x,key.y)
		if not plant_meshes.has(k):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			match k.x:
				0: _hydrangea(st,k.y)
				1: _cosmos(st)
				2: _vine(st)
				3: _drooping(st)
			var mesh := st.commit()
			mesh.surface_set_material(0,willow_material if k.x==3 else material)
			plant_meshes[k]=mesh
		var mm := MultiMesh.new()
		mm.mesh = plant_meshes[k]
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.instance_count = plant_groups[key].size()
		for j in mm.instance_count: mm.set_instance_transform(j,plant_groups[key][j])
		var item := MultiMeshInstance3D.new()
		item.multimesh = mm
		item.visibility_range_end = 92. if k.x==3 else 56.
		if k.x==1: item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prop.node.add_child(item)

# Folded leaves and petals use real normals on each half. Keep each reusable
# plant in its own local space so hundreds of flower heads cost a few calls.
func _leaf(st: SurfaceTool, p: Vector3, axis: Vector3, tangent: Vector3, color: Color) -> void:
	var mid := p+axis*.47+Vector3.UP*tangent.length()*.27
	var tip := p+axis
	for s in [-1.,1.]:
		var side: Vector3 = mid+tangent*s-Vector3.UP*tangent.length()*.27
		var n := axis.cross(tangent*s).normalized()
		if n.y<0: n = -n
		st.set_color(color.darkened(.23))
		_tri(st,p,mid,side,n)
		st.set_color(color)
		_tri(st,side,mid,tip,n)

func _hydrangea(st: SurfaceTool, variant: int) -> void:
	var hue := Color(["d93683","bc69b0","8569d1"][variant])
	var top := Vector3(0,.53,0)
	st.set_color(Color("38713d"))
	_tri(st,Vector3(-.018,0,0),Vector3(.023,0,0),top,Vector3.FORWARD)
	_tri(st,Vector3(0,0,-.018),Vector3(0,0,.022),top,Vector3.RIGHT)
	for i in 24:
		var a := 2.39996*i
		var v := Vector3(cos(a),0,sin(a))
		var p := Vector3.UP*(.027+.017*i)
		_leaf(st,p,v*rng.randf_range(.24,.42)+Vector3.UP*rng.randf_range(-.01,.15),v.cross(Vector3.UP)*.089,Color("153c1d").lerp(Color("548737"),rng.randf()))
	# A compact umbel of four-petalled florets, open to the light.
	for j in 84:
		var a := j*2.39996
		var b := (j/83.-.27)*1.34
		var radial := sqrt(1.-b*b)
		var v := Vector3(cos(a)*radial,b,sin(a)*radial)
		var u := Vector3(-sin(a),0,cos(a))
		var w := v.cross(u)
		var p := top+v*rng.randf_range(.133,.164)
		var tint := hue.lerp(Color("f6d5e8"),rng.randf_range(.0,.46)).darkened(.35*(1.-b))
		for dot_i in 4:
			var ang := dot_i*PI*.5+a*.4
			var dir := (cos(ang)*u+sin(ang)*w)*.036
			var cross_axis := v.cross(dir)*.53
			st.set_color(tint)
			_quad(st,p,p+dir*.61+cross_axis,p+dir+v*.006,p+dir*.61-cross_axis,v)

func _cosmos(st: SurfaceTool) -> void:
	for i in 65:
		var a := 2.4*i
		var v := Vector3(cos(a),0,sin(a))
		var p := v*rng.randf_range(.025,.46)
		var tip := p+Vector3.UP*rng.randf_range(.23,.48)+v*.1
		var tangent := v.cross(Vector3.UP)
		var green := Color("2a5b19").lerp(Color("7ea338"),rng.randf())
		st.set_color(green)
		_tri(st,p-tangent*.016,p+tangent*.016,tip,Vector3.UP)
		if i%5: continue
		var color := Color("fff7ed").lerp(Color("e789bd"),rng.randf_range(0.,.89))
		for j in 7:
			var dir := v.rotated(Vector3.UP,j*TAU/7.)*.042+Vector3.UP*rng.randf_range(.0,.016)
			var right := dir.cross(Vector3.UP)*.31
			st.set_color(color)
			_quad(st,tip,tip+dir*.88-right,tip+dir,tip+dir*.88+right)
		st.set_color(Color("e2a423"))
		_tri(st,tip+Vector3(.011,.012,0),tip+Vector3(-.01,.012,.01),tip+Vector3(-.01,.012,-.01),Vector3.UP)

func _vine(st: SurfaceTool) -> void:
	for j in 9:
		var a := j*2.4
		var center := Vector3(cos(a)*.37,.59,sin(a)*.31)
		for i in 42:
			var t := i/42.
			var v := Vector3(cos(i*2.4),0,sin(i*2.4))
			var shade := Color("8c679e").lerp(Color("dbbade"),rng.randf())
			_leaf(st,center-Vector3.UP*t*.73,v*(.18-.09*t)-Vector3.UP*.11,v.cross(Vector3.UP)*.06,shade)

# Bent cards trail from a pollarded crown. A single atlas and wind response
# keep these weeping branches consistent with the mature campus trees.
func _drooping(st: SurfaceTool) -> void:
	for i in 92:
		var a := i*2.39996
		var v := Vector3(cos(a),0,sin(a))
		var t := v.cross(Vector3.UP)
		var reach := rng.randf_range(.90,1.84)
		var drop := rng.randf_range(.86,1.81)
		var shade := rng.randf_range(.61,.97)
		for k in 3:
			var cell := rng.randi()%3
			var base := Vector3.UP*2.03+v*.28
			var root := base+v*(reach-.28)+Vector3.UP*.49
			var tip := root+Vector3.UP*(-drop)+v*.24
			var prev: Vector3
			for j in 4:
				var p := (j+k*2)/7.
				var b := base.lerp(root,minf(p*1.96,1.))
				var w := b.lerp(tip,maxf(0.,p-.38)*1.51)
				w.y += sin(PI*p)*.20
				var edge := t.rotated(v,k*.42-.24)*(.26+.093*p)
				if j>0:
					for idx in [0,1,2,2,1,3]:
						var side: float = 2.*(idx%2)-1.
						var face := w if idx>1 else prev
						var station := (j if idx>1 else j-1)/3.
						st.set_normal((Vector3.UP*.94+v*.62+t*side*.22).normalized())
						st.set_color(Color(shade,1.,.29+.58*p,.93))
						st.set_uv(Vector2((cell+.50+side*.486)*.25,(.987-.965*station)*.25))
						st.add_vertex(face+edge*side)
				prev=w
