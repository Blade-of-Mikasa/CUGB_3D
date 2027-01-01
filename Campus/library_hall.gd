extends RefCounted
## The south entry occupies the first playable storey above the podium.
## The real circulation desk is on level 2. The clear axis leads to the stairs.
const Batch = preload("res://batch.gd")
const Exhibits = preload("res://geology/exhibits.gd")
const Fossil = preload("res://fossil.gd")
const WHITE = "eeeae1"
const CREAM = "dfd6c7"
const BRASS = "a68556"
const FRAME = "353835"
const DARK = "24292e"
const NAVY = "345375"
const BOOKS = ["385164","4d6471","d8c297","9d4535","354e41","e5e2d7",
	"586777","7c6c60","52697e","b29c76","783534","394153","93988c","c2c5b7"]
const ISLAND = Vector3(2.96,0,12.58)
const LOCAL_LAYER = 1 << 16
static var rounded:CylinderMesh
static var stool:ArrayMesh
static var spines:MultiMesh
static var foliage:ArrayMesh

static func furnish(b,a:Dictionary,f:int):
	if f>1: return
	var d := Batch.new(b.node,"借阅大厅" if f==0 else "中庭回廊")
	_glazing(d,a.step,f)
	if f==0:
		_interiors(d)
		_collection(d)
		_exhibit(d)
		_lighting(d.node)
	else:
		_gallery(d)
	d.flush(43.,f==0)
	for node in d.node.find_children("*","GeometryInstance3D",true,false):
		node.layers |= LOCAL_LAYER
		if node is MultiMeshInstance3D and node.multimesh.mesh is CylinderMesh:
			if not rounded:
				rounded = node.multimesh.mesh.duplicate()
				rounded.radial_segments = 48
			node.multimesh.mesh = rounded

static func _glazing(b,h:float,f:int):
	for s in [-1,1]:
		var x:float = (5.49 if f==0 else 5.78)*s
		b.box(Vector3(x,h*.5,12.5),Vector3(.12,h,13.04),"1c2227",true,0,Batch.METAL)
		for i in 3:
			var z := 6.+(i+.5)*13./3.
			for j in 3:
				b.box(Vector3(x-.081*s,h*.5,z+(j-1)*1.34),Vector3(.039,h-.23,1.288),
					"273237" if j==2 else "303740",false,0,Batch.METAL)
			for j in 6:
				b.box(Vector3(x-.116*s,.317+j*.62,z),Vector3(.038,.026,4.12),FRAME)
			for j in [-1,1]:
				b.box(Vector3(x-.132*s,h*.5,z+.666*j),Vector3(.072,h,.061),FRAME)
		for i in 4:
			var z := 6.+i*13./3.
			b.box(Vector3(x-.114*s,h*.5,z),Vector3(.36,h,.416),CREAM,false,0,Batch.PANEL)
			b.box(Vector3(x-.308*s,.143,z),Vector3(.042,.25,.434),"524a43",false,0,Batch.POLISHED)
			for j in [-1,1]:
				b.box(Vector3(x-.302*s,h*.5,z+.168*j),Vector3(.017,h,.026),BRASS,false,0,Batch.METAL)
		b.box(Vector3(x-.092*s,h-.224,12.5),Vector3(.29,.434,13.),WHITE)

static func _interiors(b):
	b.box(Vector3(0,.019,13.75),Vector3(11.37,.015,19.5),"d7b599",false,0,Batch.POLISHED)
	b.box(Vector3(0,.03,12.5),Vector3(10.51,.009,10.81),"788c9b",false,0,Batch.RUBBER)
	for s in [-1,1]:
		b.box(Vector3(0,.036,12.5+s*5.24),Vector3(10.51,.005,.036),"b0bcbd")
		var at := Vector3(s*3.34,0,4.35)
		b.box(at+Vector3.UP*1.846,Vector3(3.78,3.69,.162),"d3c3ac",true,0,Batch.PANEL)
		for k in 13:
			b.box(at+Vector3((k-6)*.284,1.856,.088),Vector3(.019,3.62,.032),"b3a489")
		_counter(b,at+Vector3.BACK*1.51,s)
		_plant(b,Vector3(s*4.824,.027,19.73),1.61)
		_plant(b,Vector3(s*4.902,.027,6.74),1.55)
	# Narrow black pendants under the two gallery edges.
	for z in [6.015,19.015]:
		b.box(Vector3(0,3.703,z),Vector3(11.04,.174,.527),WHITE)
		b.box(Vector3(0,3.607,z),Vector3(10.1,.032,.042),FRAME)
		for i in range(-4,5):
			var p := Vector3(i*1.209,3.241,z)
			b.tube(p+Vector3.UP*.048,p+Vector3.UP*.37,.014,DARK)
			b.tube(p,p+Vector3.UP*.112,.115,DARK)
			b.tube(p-Vector3.UP*.007,p,.096,"ffe3bd",Batch.LAMP)

static func _counter(b,at:Vector3,s:int):
	var name := "借  阅  服  务  台" if s>0 else "自  助  检  索"
	b.box(at+Vector3(0,2.689,-1.378),Vector3(2.212,.343,.121),NAVY)
	b.sign3d(name,at+Vector3(0,2.69,-1.306),.166)
	b.box(at+Vector3.UP*.513,Vector3(3.416,1.015,.721),"b99878",true,0,Batch.WOOD)
	b.box(at+Vector3.UP*1.052,Vector3(3.562,.089,.89),WHITE)
	b.box(at+Vector3(0,.537,.371),Vector3(3.231,.751,.026),"e2dcca")
	b.box(at+Vector3(0,.926,.391),Vector3(3.259,.024,.024),"ebc690",false,0,Batch.LAMP)
	b.box(at+Vector3(0,.095,.386),Vector3(3.44,.145,.037),FRAME,false,0,Batch.METAL)
	for i in [-1,1]:
		var pc := at+Vector3(i*.918,1.106,0.)
		b.box(pc,Vector3(.32,.022,.212),DARK)
		b.box(pc+Vector3.UP*.148,Vector3(.052,.29,.078),DARK)
		b.box(pc+Vector3.UP*.327,Vector3(.598,.364,.056),DARK)
		if s<0:
			b.box(pc+Vector3(0,.329,.031),Vector3(.551,.320,.009),"51809f",false,0,Batch.LAMP)
			b.box(pc+Vector3(0,.341,.038),Vector3(.344,.05,.006),WHITE)
			b.sign3d("地 学 文 献 检 索",pc+Vector3(0,.414,.043),.029)
			for j in 3:
				b.box(pc+Vector3(-.137+j*.133,.252,.037),Vector3(.089,.03,.007),"86afc6")
			b.box(pc+Vector3(0,.023,.276),Vector3(.412,.037,.117),DARK)
		else:
			b.box(pc+Vector3(0,.323,.042),Vector3(.106,.018,.009),"a7acac")
			b.box(pc+Vector3(.31,.085,.27),Vector3(.141,.159,.041),NAVY)
	_plant(b,at+Vector3(0,1.097,0),.69)

static func _gallery(b):
	# These boxes protect the complete opening even where the infill is open.
	b.box(Vector3(0,1.79,5.983),Vector3(8.82,3.648,.155),WHITE,true)
	b.box(Vector3(0,.244,6.044),Vector3(8.92,.912,.251),"e4dfd5")
	b.box(Vector3(0,.697,6.042),Vector3(8.95,.053,.305),FRAME,false,0,Batch.METAL)
	b.box(Vector3(0,.575,19.028),Vector3(8.864,1.177,.116),"",true)
	b.box(Vector3(0,.174,19.058),Vector3(8.91,.767,.249),WHITE)
	for i in range(-6,7):
		var at := Vector3(i*.729,.554,19.011)
		b.tube(at,at+Vector3.UP*.62,.046,FRAME)
	for y in [.759,.951,1.161]:
		b.tube(Vector3(-4.412,y,19.011),Vector3(4.412,y,19.011),.081 if y>1. else .033,FRAME)
	for s in [-1,1]:
		# The original slab extends to |x|=5.5. A gallery on each side keeps
		# the balcony accessible despite the adjacent partition at |x|=5.9.
		b.box(Vector3(s*4.943,-.101,12.5),Vector3(1.114,.24,13.),"e1dcd0",true,0,Batch.TILE)
		b.box(Vector3(s*4.943,-.226,12.5),Vector3(1.114,.044,13.),WHITE)
		b.box(Vector3(s*4.421,.539,12.5),Vector3(.115,1.221,13.16),"",true)
		b.box(Vector3(s*4.412,.047,12.5),Vector3(.204,.485,13.16),WHITE)
		for j in 16:
			var p := Vector3(s*4.413,.26,6.+j*13./15.)
			b.tube(p,p+Vector3.UP*.927,.042,FRAME)
		for y in [.457,.716,.943,1.163]:
			b.tube(Vector3(s*4.413,y,6.),Vector3(s*4.413,y,19.),.081 if y>1. else .033,FRAME)
		b.sign3d("有 馆 尤 贵 有 书" if s<0 else "有 书 尤 贵 有 用",
			Vector3(s*2.293,2.185,6.086),.477,0,"3b3734",true)
		# A pair of fanned pages at the centre of the inscription.
		for j in 3:
			var p := Vector3(s*(.173+.023*j),2.089+j*.085,6.124)
			b.block(p,Vector3(.368+.052*j,.069,.037),NAVY,false,Basis(Vector3.BACK,s*(.325+.056*j)))
	_clock(b)
	# Stepped lightwell, inset into the upper gallery ceiling.
	b.box(Vector3(0,3.545,12.5),Vector3(11.12,.23,13.24),WHITE)
	b.box(Vector3(0,3.411,12.5),Vector3(8.83,.068,10.923),"dedfdb",false,0,Batch.LAMP)
	for s in [-1,1]:
		for i in 3:
			var t := i*.14
			b.box(Vector3(s*(4.452+t),3.385-t,12.5),Vector3(.211,.173,11.24+2*t),WHITE)
			b.box(Vector3(0,3.385-t,12.5+s*(5.493+t)),Vector3(8.91+2*t,.173,.204),WHITE)
		b.box(Vector3(s*5.134,3.067,12.5),Vector3(.813,.557,13.24),WHITE)
		b.box(Vector3(0,3.067,12.5+s*6.114),Vector3(9.55,.557,1.09),WHITE)
	for i in range(-2,3):
		b.box(Vector3(i*1.455,3.351,12.5),Vector3(.063,.087,11.),CREAM)
	for i in range(-3,4):
		b.box(Vector3(0,3.35,12.5+i*1.366),Vector3(8.942,.087,.061),CREAM)

static func _clock(b):
	var p := Vector3(0,.22,6.179)
	b.tube(p,p+Vector3.BACK*.113,.804,"99602f")
	b.tube(p+Vector3.BACK*.112,p+Vector3.BACK*.124,.707,"f7efd2",0)
	p.z+=.13
	for j in 60:
		var r := Basis(Vector3.BACK,-j*TAU/60.)
		var size := Vector3(.021,.057,.012) if j%5==0 else Vector3(.008,.032,.012)
		b.block(p+r.y*.302,size,FRAME,false,r)
	for angle in [1.02,-.843]:
		var r := Basis(Vector3.BACK,angle)
		var length := .203 if angle>0 else .28
		b.block(p+r.y*length*.5,Vector3(.028,length,.021),FRAME,false,r)
	b.tube(p,p+Vector3.BACK*.021,.053,BRASS)

static func _lighting(parent:Node3D):
	# Keep the local key light, including its shadow draw, inside the atrium.
	var key := SpotLight3D.new()
	key.position = Vector3(-.245,6.774,14.68)
	key.rotation_degrees = Vector3(-72.,-27.,0.)
	key.spot_angle = 54.5
	key.spot_range = 11.24
	key.spot_attenuation = 1.94
	key.spot_angle_attenuation = .67
	key.light_energy = 46.
	key.light_color = Color("ffedd4")
	key.shadow_enabled = true
	key.shadow_bias = .014
	key.shadow_normal_bias = .638
	key.shadow_blur = 2.18
	key.shadow_caster_mask = LOCAL_LAYER
	key.light_cull_mask = LOCAL_LAYER
	key.distance_fade_enabled = true
	key.distance_fade_begin = 14.
	key.distance_fade_shadow = 15.
	key.distance_fade_length = 7.
	parent.add_child(key)
	for i in [-1,1]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(i*.837,3.29,12.5+i*5.26)
		lamp.light_color = Color("fff1df")
		lamp.light_energy = 5.75
		lamp.omni_range = 6.52
		lamp.omni_attenuation = 1.78
		lamp.light_cull_mask = LOCAL_LAYER
		lamp.distance_fade_enabled = true
		lamp.distance_fade_begin = 15.
		lamp.distance_fade_length = 8.
		parent.add_child(lamp)

static func _collection(b):
	# Thousands of small spines are immutable across floor reloads. Keep them
	# in a single short-range draw, with only the bookcases casting shadows.
	var books := Batch.new(b.node,"图书")
	# Low, inward-facing half-circle opposite the central display.
	var center := Vector3(-2.976,0,12.43)
	for i in 8:
		var angle := -(i+.5)*PI/8.
		var p := center+Vector3.BACK.rotated(Vector3.UP,angle)*1.792
		_shelf(b,books,p,angle+PI,.692,i)
		if i==1 or i==4 or i==6: _plant(b,p+Vector3.UP*1.235,.77)
	for i in [-1,0,1]:
		var p := center+Vector3(-.394+.324*i*i,0,.811*i)
		_seat(b,p,.139*i)
		if i==1: _open_book(b,p+Vector3(0,.499,0),-.41)
	# Short banks leave space to reach both sides of the display.
	for s in [-1,1]:
		for j in [-1,1]:
			var at := Vector3(s*3.136,0,12.5+3.975*j)
			for i in 3:
				_shelf(b,books,at+Vector3((i-1)*.951,0,0),0.,.948,24+3*j+5*s+i)
			_plant(b,at+Vector3(.778*s,1.235,0),.916)
			if s==j: _plant(b,at+Vector3(-.834*s,1.235,0),.751)
			else:
				for k in 3:
					b.box(at+Vector3(-.837*s,1.251+k*.032,0),Vector3(.284,.031,.199),BOOKS[7+k+s],false,k*.087*s)
			b.sign3d("矿物与岩石" if s<0 else "地球与生命",at+Vector3(0,1.195,.185),.047,0,NAVY)
			if s>0:
				_seat(b,at+Vector3(-.667,0,-.76*j),j*.14)
				_seat(b,at+Vector3(.118,0,-.768*j),-.037*j)
	_tower(b,books)
	var draw := MultiMeshInstance3D.new()
	if not spines:
		books.flush()
		for part in books.node.get_children():
			if part is MultiMeshInstance3D: spines = part.multimesh
	books.node.free()
	draw.multimesh = spines
	draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	draw.visibility_range_end = 25.
	b.node.add_child(draw)

static func _seat(b,at:Vector3,yaw:float):
	b.box(at+Vector3.UP*.251,Vector3(.66,.448,.592),"",true,yaw)
	if not stool: stool = _ottoman()
	var seat := MeshInstance3D.new()
	seat.mesh = stool
	seat.position = at
	seat.rotation.y = yaw
	seat.visibility_range_end = 29.
	b.node.add_child(seat)

static func _ottoman() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Vertical profile including the inset foot, welting and padded seat.
	var rows := [
		[.034,.298,"53332f"],[.065,.298,"593533"],[.077,.322,"9d2532"],
		[.213,.329,"b32c3c"],[.382,.326,"b42937"],[.403,.32,"861c2c"],
		[.414,.322,"9b2233"],[.429,.339,"cd3340"],[.457,.341,"d73a43"],
		[.476,.332,"d93f48"],[.492,.291,"d83645"],[.504,.151,"d13b44"]]
	for i in rows.size():
		var y:float = rows[i][0]
		var r:float = rows[i][1]
		var tone := Color(rows[i][2]).srgb_to_linear()
		for j in 24:
			var angle := PI*.5*(j/6+(j%6)*.2)
			var x := (r-.057)*(1 if j<6 or j>=18 else -1)+cos(angle)*.057
			var z := (r-.092)*(1 if j<12 else -1)+sin(angle)*.057
			st.set_color(tone)
			st.add_vertex(Vector3(x,y,z))
			if i>0:
				var a := (i-1)*24+j
				var next := (i-1)*24+(j+1)%24
				for id in [a,next,a+24,next,next+24,a+24]: st.add_index(id)
			if i==rows.size()-1 and j>1:
				for id in [i*24,i*24+j-1,i*24+j]: st.add_index(id)
	return _finish(st,.88)

static func _open_book(b,p:Vector3,yaw:float):
	var base := Basis(Vector3.UP,yaw)
	for side in [-1,1]:
		var basis := base*Basis(Vector3.BACK,side*.089)
		var leaf:Vector3 = p+basis.x*(.088*side)
		b.block(leaf,Vector3(.179,.01,.252),"1a4356",false,basis)
		b.block(leaf+basis.y*.014,Vector3(.171,.023,.244),WHITE,false,basis)
		for j in 16:
			b.block(leaf+basis*Vector3(0,.026,j*.012-.094),Vector3(.132-.018*sin(j),.001,.003),"89817c",false,basis)
	b.box(p+base.x*.089+Vector3.UP*.04,Vector3(.013,.013,.186),NAVY,false,yaw+.41)

static func _shelf(b,books,at:Vector3,yaw:float,w:float,n:int):
	var rot := Basis(Vector3.UP,yaw)
	b.box(at+Vector3.UP*.62,Vector3(w,1.176,.345),"",true,yaw)
	b.box(at+Vector3.UP*.079,Vector3(w-.036,.096,.298),"bebdb5",false,yaw)
	for s in [-1,1]:
		b.box(at+rot*Vector3((w*.5-.011)*s,.657,0),Vector3(.021,1.116,.351),WHITE,false,yaw)
	for i in 4:
		var h := .121+.356*i
		b.box(at+Vector3.UP*h,Vector3(w,.036 if i<3 else .092,.357),WHITE,false,yaw)
		if i<3 and not spines:
			_books(books,at+Vector3.UP*(h+.018),yaw,w-.07,n*3+i)

static func _tower(b,books):
	# Shelf faces follow the flat facets of the 12-sided pedestal.
	for i in 5:
		var r := 1.454 if i<4 else 1.21
		var p := ISLAND+Vector3.UP*(.121+.356*i)
		b.tube(p-Vector3.UP*.028,p+Vector3.UP*.028,r*2,WHITE,0)
		if i==4: break
		var back := 1.091 if i<3 else .861
		b.tube(p,p+Vector3.UP*.355,2*back,"dcd9ce",0)
		for j in 12:
			var angle := j*PI/6.
			var u := Vector3.BACK.rotated(Vector3.UP,angle)
			if i==0:
				b.box(ISLAND+u*1.27+Vector3.UP*.651,Vector3(.028,1.092,.354),WHITE,false,angle)
				b.box(ISLAND+u*.669+Vector3.UP*.59,Vector3(.751,1.12,1.348),"",true,angle)
			if i==3:
				b.box(ISLAND+u*1.036+Vector3.UP*1.363,Vector3(.028,.357,.33),WHITE,false,angle)
			angle+=PI/12.
			var row := p+Vector3.UP*.026+Vector3.BACK.rotated(Vector3.UP,angle)*(back+.122)
			if not spines: _books(books,row,angle,.531 if i<3 else .409,i*41+j)
	b.box(ISLAND+Vector3.UP*1.426,Vector3(1.636,.856,1.636),"",true)
	b.tube(ISLAND+Vector3.UP*.034,ISLAND+Vector3.UP*.115,2.64,"bcb2a2",0)
	b.tube(ISLAND+Vector3.UP*1.569,ISLAND+Vector3.UP*1.632,2.356,"5f5248",Batch.POLISHED)
	b.tube(ISLAND+Vector3.UP*1.623,ISLAND+Vector3.UP*1.836,2.312,"5f5750",Batch.GRANITE)
	b.tube(ISLAND+Vector3.UP*1.835,ISLAND+Vector3.UP*1.858,2.348,"393633",Batch.POLISHED)
	var plaque := ISLAND+Vector3(0,1.722,1.152)
	b.box(plaque,Vector3(.618,.149,.033),"71543b",false,0,Batch.METAL)
	b.sign3d("古  生  物  学",plaque+Vector3.BACK*.022,.056,0,"f7e5b9")

static func _books(b,p:Vector3,yaw:float,w:float,n:int):
	var frame := Basis(Vector3.UP,yaw)
	var cursor := -.5*w+.008
	var limit := .5*w-.116 if n%4==0 else .5*w
	for j in 24:
		var seed := absi(hash(Vector2i(n,j)))
		var width := .026+.005*(seed%6)
		if cursor+width>limit: break
		var ht := .187+.013*((seed/3)%9)
		var cover:String = BOOKS[(seed/5)%BOOKS.size()]
		if n%7==1 and j<6:
			cover = "384753"
			ht = .272
		var tilt := -.172 if cursor+width+.053>limit and n%4==0 else 0.
		var basis := frame*Basis(Vector3.BACK,tilt)
		var root := p+frame*Vector3(cursor+width*.5,0,.012*cos(seed))
		b.block(root+basis.y*(ht*.5),Vector3(width,ht,.195),cover,false,basis)
		b.block(root+basis*Vector3(0,ht,.001),Vector3(width-.01,.002,.167),"dfd5c0",false,basis)
		var band := .041+.004*cos(seed)
		b.block(root+basis*Vector3(0,band,.098),Vector3(width-.002,.029,.002),"ebe6d9",false,basis)
		b.block(root+basis*Vector3(0,band+.002,.099),Vector3(width*.58,.006,.002),"63686b",false,basis)
		if j%3:
			b.block(root+basis*Vector3(0,ht-.034,.098),Vector3(width*.697,.009,.002),"d7bf99",false,basis)
			b.block(root+basis*Vector3(0,ht-.05,.098),Vector3(width*.593,.005,.002),"d7bf99",false,basis)
		cursor+=width+.002
		if j==4 and n%5==0: cursor+=.037

static func _exhibit(b):
	var center := ISLAND+Vector3(-1.051,1.856,0).rotated(Vector3.UP,-.164)
	var stand := Fossil.mount(b.node,center,-.164)
	for i in [-1,1]:
		var base := stand.position+stand.basis*Vector3(.462*i+.074,.0,.0)
		b.tube(base,base+Vector3.UP*1.404,.018,FRAME)
		b.tube(base,base+Vector3.UP*.019,.111,FRAME)
	# The scanned stones dress the support mound, not the bones themselves.
	for i in 4:
		var rock:Node3D = Exhibits.MODELS[[0,2,1,3][i]].instantiate()
		var mesh:MeshInstance3D = rock.get_child(0)
		var bounds := mesh.get_aabb()
		var size := Vector3(.638+.16*sin(i),.329+.189*cos(i),.546)
		rock.basis = Basis(Vector3.UP,.397*i)*Basis.from_scale(size/bounds.size)
		rock.position = ISLAND+Vector3((i-1.5)*.353,1.839,.071*sin(i))-rock.basis*bounds.get_center()
		mesh.visibility_range_end = 28.
		mesh.lod_bias = .47
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.node.add_child(rock)

static func _plant(b,base:Vector3,r:float):
	b.tube(base,base+Vector3.UP*.038*r,.27*r,"e0dbce",0)
	b.tube(base+Vector3.UP*.031*r,base+Vector3.UP*.214*r,.259*r,"f1eee6",0)
	b.tube(base+Vector3.UP*.185*r,base+Vector3.UP*.222*r,.281*r,WHITE,0)
	b.tube(base+Vector3.UP*.22*r,base+Vector3.UP*.227*r,.239*r,"4b4235",0)
	if not foliage: foliage = _leaves()
	var pot := MeshInstance3D.new()
	pot.mesh = foliage
	pot.position = base+Vector3.UP*.226*r
	pot.rotation.y = sin(base.x+base.z)*PI
	pot.scale = Vector3.ONE*r
	pot.visibility_range_end = 24.
	b.node.add_child(pot)

static func _leaves() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 42:
		var yaw := Basis(Vector3.UP,k*2.399)
		var span := .109+.284*(k/41.)
		var tip := .318-span*.849+.067*cos(k*2.7)
		var tint := Color(["265523","628438","3d7337","305e29","839941"][k%5]).srgb_to_linear()
		for j in 10:
			var v := j/9.
			var h := lerpf(-.011,tip,v)+(.17+.042*sin(k)) *sin(PI*v)
			var mid := Vector3(.032*sin(v*PI+k),h,.053+span*v)
			var t := clampf((v-.32)/.68,0.,1.)
			var width := .004+(.079+.008*sin(k))*pow(sin(PI*t),.75)*(1.36-.68*t)
			for a in 5:
				var f := (a-2)*.5
				var pt := mid+Vector3(f*width,-absf(f)*width*.274+f*.018*sin(4*v+k),.027*sin(PI*t)*absf(f))
				var color := tint.darkened(.21*(1.-v)) if a!=2 else tint.lightened(.021)
				st.set_color(color)
				st.add_vertex(yaw*pt)
				if j>0 and a>0:
					var i := k*50+(j-1)*5+a-1
					for off in [0,1,5,1,6,5]: st.add_index(i+off)
	return _finish(st,.612)

static func _finish(st:SurfaceTool,roughness:float) -> ArrayMesh:
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = roughness
	mat.vertex_color_use_as_albedo = true
	st.set_material(mat)
	return st.commit()

