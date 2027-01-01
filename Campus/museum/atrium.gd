extends RefCounted
## East wing. Opening x=18.74..31.26, z=5.26..24.66 aligns to the gallery slab.
const Batch = preload("res://batch.gd")
const Light = preload("res://lighting.gd")
const Fossil = preload("res://fossil.gd")
const Cases = preload("res://museum/cases.gd")
const Cycads = preload("res://museum/cycads.gd")
const MURAL = preload("res://museum/mural.svg")
const LAYER = 1 << 18
const WHITE = "ece8db"
const BRONZE = "ba9062"
const WOOD = "a85c39"
const CHARCOAL = "292f32"
const CENTER = Vector3(25,0,14.96)
static var terrain:ArrayMesh
static var posters := {}
static var railing:QuadMesh

static func hall(b):
	var art := Batch.new(b.node,"恐龙厅")
	art.box(CENTER+Vector3.UP*.024,Vector3(17.296,.009,25.31),"d6cab9",false,0,Batch.PORCELAIN)
	var stage := Batch.new(art.node,"中加马门溪龙展台",CENTER,deg_to_rad(62.5))
	_island(stage)
	_mounts(stage)
	stage.flush(42.)
	_walls(art)
	art.flush(42.)
	for obj in art.node.find_children("*","GeometryInstance3D",true,false):
		obj.layers |= LAYER
	_key(art.node,CENTER+Vector3(-3.822,7.211,-1.136),0)
	for i in [-1,1]:
		_key(art.node,CENTER+Vector3(-i*3.102,7.123,i*6.289),i)
		for j in 6:
			Light.record(b,CENTER+Vector3(7.094*i,3.531,(j-2.5)*4.14),1.17)

static func _extent(t:float)->float:
	return .231+3.678*pow(maxf(0.,1.-t*t),.808)*(.979+.024*sin(t*13.)-.068*t)

static func _island(b):
	if not terrain:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 53:
			var t := i/26.-1.
			for j in 15:
				var v := j/7.-1.
				var y := .26+.012*sin(t*44.+j)+.008*cos(2.*j-i)
				y = lerpf(y,.133,smoothstep(.821,1.,maxf(absf(t),absf(v))))
				if i==0 or i==52 or j==0 or j==14:y=.029
				st.add_vertex(Vector3(t*12.59,y,v*_extent(t)))
				if i>0 and j>0:
					var a := (i-1)*15+j-1
					for offset in [0,15,1,1,15,16]:st.add_index(a+offset)
		st.generate_normals()
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = preload("res://geology/moon_rock_04_moon_rock_04_diff.jpg")
		mat.normal_enabled = true
		mat.normal_texture = preload("res://geology/moon_rock_04_moon_rock_04_nor_gl.jpg")
		mat.albedo_color = Color(1.27,1.152,1.039)
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE*.216
		mat.roughness = .946
		st.set_material(mat)
		terrain = st.commit()
	var ground := MeshInstance3D.new()
	ground.mesh = terrain
	ground.visibility_range_end = 43.
	b.node.add_child(ground)
	for i in 24:
		var u := (i+.5)/12.-1.
		b.box(Vector3(u*12.59,.492,0),Vector3(1.058,.938,2.*_extent(u)),"",true)
	for s in [-1,1]:
		var previous := Vector3.ZERO
		for j in 17:
			var u := j*.125-1.
			var foot := Vector3(u*12.59,.031,s*(_extent(u)+.022))
			var top := foot+Vector3.UP*.836
			b.tube(foot,foot+Vector3.UP*.047,.216,"57504b")
			b.tube(foot,top,.038,BRONZE)
			b.tube(top-Vector3.UP*.034,top+Vector3.UP*.018,.073,BRONZE)
			if j>0:
				var mid := (top+previous)*.5-Vector3.UP*.117
				b.tube(previous,mid,.024,"75624f",0)
				b.tube(mid,top,.024,"75624f",0)
			previous=top

static func _mounts(b):
	Fossil.mount(b.node,Vector3(0,.236,0),0.,24.5,true)
	Fossil.mount(b.node,Vector3(-3.291,.245,-2.424),PI-.103,5.91)
	Fossil.mount(b.node,Vector3(2.172,.245,2.365),-.224,4.72)
	Fossil.mount(b.node,Vector3(5.446,.241,-1.525),PI+.179,3.43)
	for top in [Vector3(11.456,1.924,0),Vector3(7.534,2.292,.313),
			Vector3(3.981,3.192,.336),Vector3(-8.497,2.614,-.051),Vector3(-11.671,1.236,-.331)]:
		var p := Vector3(top.x,.226,top.z)
		b.tube(p,top,.041,"b3a58b")
		b.tube(p,p+Vector3.UP*.057,.23,"786b5d")
	Cycads.plant(b)
	for i in 13:
		var x := (i-6)*1.739
		var z:float = (_extent(x/12.59)-.719)*(1 if i%2 else -1)
		var p := Vector3(x,.17,z)
		var size := Vector3(.641,.354,.571)*(1.+.417*sin(i*1.962))
		Cases.rock(b.node,p,size,i,1.74*i)
	for s in [-1,1]:
		var z:float = s*_extent(.36)
		var p := Vector3(4.521,1.151,z)
		var yaw := 0. if s==1 else PI
		b.box(p-Vector3.UP*.593,Vector3(.061,.64,.043),BRONZE)
		b.box(p,Vector3(1.146,.592,.051),"ede6d4",true,yaw)
		b.sign3d("中加马门溪龙",p+Vector3(0,.185,s*.035),.093,yaw,"372d25")
		b.sign3d("Mamenchisaurus sinocanadorum",p+Vector3(0,.093,s*.036),.044,yaw,"55402e")
		b.box(p+Vector3(0,.031,s*.034),Vector3(.957,.012,.007),BRONZE)
		b.sign3d("晚侏罗世  ·  新疆准噶尔盆地",p+Vector3(0,-.042,s*.036),.049,yaw,"645344")
		b.sign3d("体长约 24–25 米，颈长约 12 米",p+Vector3(0,-.119,s*.036),.045,yaw,"645344")
		b.sign3d("标本编号    G2009 1171",p+Vector3(0,-.209,s*.036),.04,yaw,"645344")

# The atlas has three 600 × 334 landscape panels and a 1800 × 171 fascia.
static func _poster(parent:Node3D,p:Vector3,yaw:float,index:int):
	if not posters.has(index):
		var board := QuadMesh.new()
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = MURAL
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat.roughness = .591
		if index==3:
			board.size = Vector2(12.449,1.173)
			mat.uv1_scale = Vector3(1.,169./510.,1.)
			mat.uv1_offset = Vector3(0,340./510.,0)
		else:
			board.size = Vector2(3.843,2.123)
			mat.uv1_scale = Vector3(.332,332./510.,1.)
			mat.uv1_offset = Vector3(index/3.+.00068,1./510.,0)
		board.material=mat
		posters[index]=board
	var artwork := MeshInstance3D.new()
	artwork.mesh = posters[index]
	artwork.position = p
	artwork.rotation.y = yaw
	artwork.visibility_range_end=34.
	artwork.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(artwork)

static func _walls(b):
	for s in [-1,1]:
		var edge := CENTER+Vector3(s*8.478,0,0)
		b.box(edge+Vector3.UP*1.544,Vector3(.277,3.031,25.146),"575c50",true,0,Batch.PANEL)
		b.box(edge+Vector3.UP*3.296,Vector3(.579,.693,25.446),WOOD,false,0,Batch.BEECH)
		b.box(edge+Vector3.UP*.19,Vector3(.514,.33,25.478),"4d4d49",false,0,Batch.GRANITE)
		for j in 6:
			var p := edge+Vector3(-.166*s,1.533,(j-2.5)*4.15)
			b.box(p,Vector3(.106,2.15,3.862),"2c4745",false,0,Batch.PANEL)
			var label:String = ["三叠纪","侏罗纪","白垩纪"][j%3]
			var english:String = ["TRIASSIC","JURASSIC","CRETACEOUS"][j%3]
			_poster(b.node,p+Vector3(-s*.064,0,0),-s*PI*.5,j%3)
			b.sign3d(label,p+Vector3(-s*.081,.798,0),.216,-s*PI*.5,"f4e6bb")
			b.sign3d(english,p+Vector3(-s*.081,.587,0),.096,-s*PI*.5,"eadcb2")
			for k in [-1,1]:
				var at := p+Vector3(-s*.091,0,k*2.028)
				b.box(at,Vector3(.188,3.02,.127),"aa7951",false,0,Batch.WOOD)
		b.box(CENTER+Vector3(0,3.63,s*11.221),Vector3(17.196,.257,3.052),WHITE)
	b.box(CENTER+Vector3(0,1.773,12.54),Vector3(17.021,3.532,.238),"68604f",true,0,Batch.PANEL)
	b.sign3d("恐  龙  厅",CENTER+Vector3(0,2.203,12.389),.569,PI,"ead4a8",true)

static func _key(parent:Node3D,p:Vector3,s:int):
	var lamp := SpotLight3D.new()
	lamp.position = p
	var aim := Vector3(3.58,-4.181,2.425) if s==0 else Vector3(.634*s,-4.845,-.984*s)
	lamp.basis = Basis.looking_at(aim)
	lamp.light_color = Color("fff1de")
	lamp.light_energy = 24. if s==0 else 57.
	lamp.spot_range = 13.4
	lamp.spot_angle = 59.
	lamp.spot_angle_attenuation = .53
	lamp.spot_attenuation = 1.707
	lamp.light_cull_mask = LAYER
	lamp.shadow_enabled = s!=0
	lamp.shadow_caster_mask = LAYER
	lamp.shadow_normal_bias = .735
	lamp.shadow_blur = 1.79
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 19.
	lamp.distance_fade_shadow = 19.
	lamp.distance_fade_length = 8.
	parent.add_child(lamp)

static func gallery(b):
	var rail := Batch.new(b.node,"恐龙厅上层回廊",CENTER)
	for s in [-1,1]:
		_shades(rail,s)
		_rail(rail,Vector3(6.26*s,0,0),19.42,PI*.5)
		_rail(rail,Vector3(0,0,9.70*s),12.55,0.)
		for i in 6:
			var p := Vector3(s*7.493,3.444,(i-2.5)*3.91)
			Light.record(b,CENTER+p,1.092)
			rail.tube(p,p+Vector3.UP*.167,.173,CHARCOAL)
			rail.tube(p-Vector3.UP*.013,p,.131,"fff1ce",Batch.LAMP)
		rail.box(Vector3(0,3.611,s*11.121),Vector3(17.61,.217,3.369),WHITE)
		rail.box(Vector3(7.404*s,3.617,0),Vector3(2.412,.257,19.448),WHITE)
		if s==1: rail.box(Vector3(0,1.674,12.473),Vector3(17.22,3.513,.212),WHITE,true)
		rail.box(Vector3(7.364*s,1.489,12.326),Vector3(1.618,2.97,.178),"824a39")
		rail.box(Vector3(7.364*s,1.489,12.192),Vector3(1.318,2.477,.089),"aa7457")
		rail.sign3d("化\n石\n与\n演\n化",Vector3(7.364*s,1.51,12.111),.234,PI,"f7d9a6")
	rail.box(Vector3(0,1.85,12.318),Vector3(11.906,2.417,.129),"ede8db")
	rail.sign3d("中 国 地 质 大 学 博 物 馆",Vector3(0,2.279,12.221),.411,PI,"755138")
	rail.sign3d("恐 龙 厅",Vector3(0,1.569,12.221),.369,PI,"a96b43")
	rail.box(Vector3(0,-.363,-9.699),Vector3(12.54,1.219,.41),WHITE)
	_poster(rail.node,Vector3(0,-.363,-9.484),0.,3)
	rail.box(Vector3(0,3.598,0),Vector3(12.492,.107,19.421),"181d21")
	for i in 11:
		rail.box(Vector3(0,3.495,(i-5)*1.86),Vector3(12.187,.157,.068),CHARCOAL)
		for j in 6:
			var p := Vector3((j-2.5)*2.094,3.411,(i-5)*1.86)
			rail.tube(p,p+Vector3.UP*.123,.166,CHARCOAL)
			if (i+j)%2==1: rail.tube(p-Vector3.UP*.021,p,.109,"ffe5b6",Batch.LAMP)
	for i in [-1,1]:
		_wing(rail,Vector3(2.22*i,2.355,4.562*i),i*.63)
	rail.flush(46.,false)

# The long outside wall has 12 window bays over 38 m and the return
# has 6 bays over 18 m. Roller screens soften direct light at the landing.
static func _shades(b,s:int):
	var pitch := 38./12. if s>0 else 3.
	var count := 8 if s>0 else 6
	for i in count:
		var z := 28.-CENTER.z-(i+.5)*pitch
		var w := pitch*.714
		var p := Vector3(8.715*s,1.891,z)
		var tone:String=["eceef2","efefea","e8ebe9"][i%3]
		b.box(p,Vector3(.039,2.922,w),tone,false,0,Batch.LINEN)
		b.box(p+Vector3(-.037*s,1.494,0),Vector3(.099,.096,w+.181),"adaeac",false,0,Batch.METAL)
		b.box(p+Vector3(-.03*s,-1.466,0),Vector3(.076,.063,w+.011),"d4d4ce",false,0,Batch.METAL)
		b.box(p+Vector3(-.04*s,0,w*.485),Vector3(.04,2.873,.026),"aab1b2")
		b.box(p+Vector3(-.074*s,-1.529,0),Vector3(.348,.085,w+.278),WHITE,false,0,Batch.POLISHED)

static func _rail(b,center:Vector3,width:float,yaw:float):
	var axis := Basis(Vector3.UP,yaw)
	var count := ceili(width/1.38)
	b.box(center+Vector3.UP*.541,Vector3(width,1.236,.147),"",true,yaw)
	b.box(center+Vector3.UP*.039,Vector3(width,.388,.273),WHITE,false,yaw)
	b.box(center-Vector3.UP*.31,Vector3(width,.315,.372),WOOD,false,yaw,Batch.BEECH)
	if not railing:
		railing=QuadMesh.new()
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(.533,.681,.706,.097)
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.roughness=.166
		railing.material=mat
	var pane := MeshInstance3D.new()
	pane.mesh=railing
	pane.basis=axis*Basis.from_scale(Vector3(width,.865,1.))
	pane.position=center+Vector3.UP*.677
	pane.visibility_range_end=26.
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.node.add_child(pane)
	for i in count+1:
		var at := center+axis.x*((i*1./count-.5)*width)
		b.tube(at+Vector3.UP*.131,at+Vector3.UP*1.171,.054,"b5ad9a")
		for y in [.311,1.069]:
			b.box(at+Vector3.UP*y,Vector3(.126,.043,.069),"928e83",false,yaw,Batch.METAL)
	for y in [.247,1.166]:
		var middle:Vector3 = center+Vector3.UP*y
		b.tube(middle-axis.x*width*.5,middle+axis.x*width*.5,.073 if y>1. else .021,"bcb9ae")

static func _wing(b,p:Vector3,yaw:float):
	var r := Basis(Vector3.UP,yaw)
	var bone := "bca487"
	var base := p-r.z*.266
	var shoulder := p+r.z*.269
	var nape := p+r*Vector3(0,.151,.54)
	var jaw := p+r*Vector3(0,.145,.729)
	var beak := p+r*Vector3(0,.057,1.176)
	b.tube(base,shoulder,.047,bone,0)
	b.tube(shoulder,nape,.035,bone,0)
	b.tube(nape,jaw,.051,bone,0)
	b.tube(jaw,beak,.031,bone,0)
	b.tube(jaw-r.y*.056,beak-r.y*.037,.019,bone,0)
	b.tube(jaw,jaw+r*Vector3(0,.108,-.264),.035,bone,0)
	b.tube(base,base+Vector3.UP*1.183,.006,CHARCOAL)
	for s in [-1,1]:
		var hip := base+r*Vector3(.097*s,-.028,.013)
		var knee := p+r*Vector3(.247*s,-.147,-.26)
		var ankle := p+r*Vector3(.357*s,-.082,-.592)
		var elbow := p+r*Vector3(.356*s,.107,.078)
		var wrist := p+r*Vector3(.773*s,.066,.397)
		var digit := p+r*Vector3(.973*s,.143,.452)
		var bent := p+r*Vector3(1.616*s,.236,.178)
		var tip := p+r*Vector3(2.297*s,.164,-.422)
		for q in [hip,elbow,wrist,knee,jaw]:b.globe(q,Vector3.ONE*.067,bone)
		b.tube(shoulder,elbow,.053,bone,0)
		b.tube(elbow,wrist,.038,bone,0)
		b.tube(elbow-r.y*.036,wrist-r.y*.027,.022,bone,0)
		b.tube(wrist,digit,.044,bone,0)
		b.tube(digit,bent,.036,bone,0)
		b.tube(bent,tip,.025,bone,0)
		b.tube(base,hip,.033,bone,0)
		b.tube(hip,knee,.036,bone,0)
		b.tube(knee,ankle,.026,bone,0)
		for i in [-1,0,1]:
			b.tube(ankle,ankle+r*Vector3(i*.039,-.021,-.113),.015,bone,0)
			b.tube(wrist,wrist+r*Vector3(i*.039,.025,.121),.017,bone,0)
		b.tube(tip,tip+Vector3.UP*1.019,.006,CHARCOAL)
		for i in 9:
			var root := p+r.z*(.186-i*.041)
			var edge := root+r*Vector3(s*(.089+.059*sin(i*.344)),-.073,-.036)
			b.tube(root,edge,.019,bone,0)
			b.tube(edge,root+r*Vector3(.031*s,-.162,-.081),.015,bone,0)

