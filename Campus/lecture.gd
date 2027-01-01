extends RefCounted
## 阶一、阶二. A flat cross aisle connects the street entrance to both
## stair landings. Twenty rows share a longitudinal aisle facing local -X.
const Batch = preload("res://batch.gd")
const Light = preload("res://lighting.gd")
const Seats = preload("res://lecture_seats.gd")
const WHITE = "e8e6dc"
const GRAPHITE = "343739"
const ALLOY = "bdbfb9"
const OAK = "bd8950"
const TEAL = "244c4f"
const SLAB = "c5c0af"
const START = .823
const PITCH = .924
const RISE = .134
const END = START+11.*PITCH
const HEIGHT = 11.*RISE
const AISLE = 4.433
const LIP = .019
static var drape:ArrayMesh

static func furnish(b,a:Dictionary,f:int):
	var title:String = ["阶梯教室一","阶梯教室二"][f]
	_floor(b,a,f)
	_foyer(b,a.step,title,f)
	_room(b,a.step,f)
	_linings(b,a.step,f)
	_tiers(b)
	Seats.build(b,START,PITCH,RISE,f)
	_stage(b,a.step,f)
	_lights(b,a.step)

static func _floor(b,a:Dictionary,f:int):
	if f==0:
		b.box(Vector3(0,-.101,0),Vector3(a.w,.24,a.d),SLAB,true,0,Batch.TERRAZZO)
	else:
		# Same 7 × 2.34 m opening used by the shared stair flight.
		for s in [-1,1]:
			var width:float=a.w*.5-3.5
			b.box(Vector3((3.5+width*.5)*s,-.101,0),Vector3(width,.24,a.d),SLAB,true,0,Batch.TERRAZZO)
		for span in [[a.back,-4.39],[-2.05,a.front]]:
			b.box(Vector3(0,-.101,(span[0]+span[1])*.5),Vector3(7,.24,span[1]-span[0]),SLAB,true,0,Batch.TERRAZZO)

static func _foyer(b,h:float,title:String,f:int):
	var z := -1.72
	for ab in [[-12.51,-5.992],[-3.908,3.908],[5.992,12.51]]:
		var w:float=ab[1]-ab[0]
		var at := Vector3((ab[0]+ab[1])*.5,0,z)
		b.box(at+Vector3.UP*(h*.476),Vector3(w,h*.953,.169),WHITE,true,0,Batch.PLASTER)
		b.box(at+Vector3.UP*.093,Vector3(w,.151,.223),"736d60",false,0,Batch.POLISHED)
	for s in [-1,1]:
		var p := Vector3(4.95*s,0,z)
		b.box(p+Vector3.UP*((h+2.366)*.5),Vector3(2.092,h-2.368,.17),WHITE,true)
		for k in [-1,1]:
			var jamb := p+Vector3(1.035*k,1.194,0)
			b.box(jamb,Vector3(.114,2.368,.256),"826249",true,0,Batch.WOOD)
			b.box(jamb+Vector3(-.058*k,0,0),Vector3(.035,2.365,.183),"bea17b")
		b.box(p+Vector3.UP*2.36,Vector3(2.19,.112,.261),"836751",false,0,Batch.WOOD)
		b.box(p+Vector3.UP*2.573,Vector3(2.181,.403,.263),TEAL)
		b.sign3d(title,p+Vector3(0,2.54,.143),.177)
		b.sign3d(title,p+Vector3(0,2.57,-.143),.177,PI)
		b.box(p+Vector3.UP*.024,Vector3(1.994,.008,.31),"635c52",false,0,Batch.POLISHED)
	b.box(Vector3(0,1.627,-1.609),Vector3(2.82,.824,.092),"78553b",false,0,Batch.WOOD)
	b.sign3d(title,Vector3(0,1.748,-1.541),.221)
	b.sign3d("260 座",Vector3(0,1.452,-1.541),.132,0,"eadbbd")
	var rail := Vector3(0,0,-4.738)
	b.box(rail+Vector3.UP*(h*.47),Vector3(7.408,h*.94,.184),WHITE,true,0,Batch.PLASTER)
	b.box(rail+Vector3(0,1.686,-.106),Vector3(4.336,1.067,.16),TEAL)
	b.sign3d(title,rail+Vector3(0,1.824,-.204),.276,PI)
	b.sign3d("←   两侧通行   →",rail+Vector3(0,1.443,-.207),.147,PI)
	for s in [-1,1]:
		for i in 2:
			var bench := Vector3((7.421+3.331*i)*s,0,-2.477)
			for k in 4:
				b.box(bench+Vector3(0,.465,k*.131-.196),Vector3(2.542,.061,.119),OAK,false,0,Batch.WOOD)
			b.box(bench+Vector3(0,.761,.259),Vector3(2.543,.364,.053),OAK,false,0,Batch.WOOD)
			b.box(bench+Vector3.UP*.394,Vector3(2.541,.738,.565),"",true)
			for k in [-1,1]:
				b.box(bench+Vector3(.923*k,.221,0),Vector3(.124,.459,.458),GRAPHITE)
		var at := Vector3(s*9.411,1.903,-1.859)
		b.box(at,Vector3(4.051,1.179,.127),"bdad8e",false,0,Batch.WOOD)
		b.box(at+Vector3.FORWARD*.067,Vector3(3.922,1.064,.054),TEAL)
		b.sign3d(["阶梯教室一    260 座","阶梯教室二    260 座"][f],at+Vector3.FORWARD*.112,.204,PI)
		_cabinet(b,Vector3(7.27*s,1.116,-1.581))
		var end := Vector3(11.976*s,0,-6.161)
		b.box(end+Vector3.UP*.843,Vector3(.523,1.665,3.084),"9e9381",true,0,Batch.PANEL)
		for i in 5:
			var q := end+Vector3(-.283*s,.917,(i-2)*.607)
			b.box(q,Vector3(.048,1.452,.585),WHITE)
			b.box(q+Vector3(-.041*s,-.101,.188),Vector3(.058,.206,.027),GRAPHITE,false,0,Batch.METAL)
	for i in 5:
		Light.fixture(b,Vector3((i-2)*4.619,h-.396,-6.57),Vector2(1.46,.46),1.23)
	for x in [-8.152,8.152]:
		Light.fixture(b,Vector3(x,h-.396,-3.447),Vector2(1.277,.443),1.191)

static func _cabinet(b,at:Vector3):
	b.box(at,Vector3(.742,1.08,.178),"9d2f25",false,0,Batch.METAL)
	b.box(at+Vector3.BACK*.089,Vector3(.656,.876,.018),"663531")
	for j in 4:
		var p:=at+Vector3(0,.188-.101*j,.093)
		b.box(p,Vector3(.503,.083,.013),"c4bba0")
	b.box(at+Vector3.BACK*.106,Vector3(.585,.288,.013),"984036")
	b.sign3d("消 火 栓",at+Vector3.BACK*.118,.112)
	b.box(at+Vector3(.33,-.062,.106),Vector3(.023,.117,.032),ALLOY,false,0,Batch.METAL)

static func _room(b,h:float,f:int):
	# Solid end walls take the screen and projector service panel.
	for s in [-1,1]:
		b.box(Vector3(s*12.268,h*.47,3.69),Vector3(.171,h*.943,10.686),WHITE,true,0,Batch.PLASTER)
		b.box(Vector3(s*12.184,.098,3.69),Vector3(.118,.172,10.68),"847d70")
	b.box(Vector3(0,h-.296,3.686),Vector3(24.673,.156,10.687),WHITE,false,0,Batch.ACOUSTIC)
	b.box(Vector3(0,h-.308,-6.81),Vector3(24.672,.112,4.251),WHITE,false,0,Batch.ACOUSTIC)
	b.box(Vector3(-9.718,h-.54,3.682),Vector3(.371,.605,10.76),WHITE,false,0,Batch.PLASTER)
	for i in 6:
		var at:=Vector3(-8.356+i*3.621,h-.477,-1.546)
		b.box(at,Vector3(1.441,.16,.111),ALLOY)
		for j in 3:b.box(at+Vector3(0,.049-j*.046,.058),Vector3(1.373,.024,.016),GRAPHITE)
	for i in 2:
		var p := Vector3(11.998,3.118,1.857+i*4.364)
		b.box(p,Vector3(.113,.438,1.427),"d3d7d1")
		for j in 6:
			b.box(p+Vector3(-.067,.151-j*.061,0),Vector3(.032,.032,1.323),GRAPHITE)
	for s in [-1,1]:
		for i in 3:
			var x:float=(4.1+i*3.4)*s
			var bottom:=.518
			if s>0:bottom+=minf(HEIGHT,(x-START)/PITCH*RISE+.29)
			_curtain(b,Vector3(x,0,8.949),bottom,h-.412,3.269)
	if f==1:_curtain(b,Vector3(0,0,8.949),.681,h-.412,4.728)

# The ordinary teaching shell uses 3.4 m front and 3.7 m side bays.
# Line the brick jambs on the room side without closing the glass openings.
static func _linings(b,h:float,f:int):
	for s in [-1,1]:
		for i in 3:
			var x:float=(4.1+i*3.4)*s
			for side in [-1,1]:
				_reveal(b,Vector3(x,0,9.011*side),PI if side>0 else 0.,3.4,h)
		for z in [-7.4,-3.7]:
			_reveal(b,Vector3(s*12.353,0,z),-s*PI*.5,3.7,h)
		if f==1:
			_reveal(b,Vector3(0,0,9.011*s),PI if s>0 else 0.,4.8,h)
		else:
			b.box(Vector3(0,(h+2.862)*.5,9.011*s),Vector3(4.8,h-2.862,.118),WHITE,false,0,Batch.PLASTER)
			b.box(Vector3(0,2.827,8.967*s),Vector3(4.8,.101,.155),ALLOY,false,0,Batch.METAL)
			b.box(Vector3(0,3.187,8.921*s),Vector3(.901,.345,.119),"37674d")
			b.sign3d("安全出口",Vector3(0,3.2,8.849*s),.139,PI if s>0 else 0.,"e4ffba")

static func _reveal(b,p:Vector3,yaw:float,w:float,h:float):
	var r:=Basis(Vector3.UP,yaw)
	var pane:=w-.954
	var span:=h-1.381
	for s in [-1,1]:
		var v:=p+r*Vector3(s*(w-.479)*.5,h*.478,0)
		b.box(v,Vector3(.48,h*.956,.123),WHITE,false,yaw,Batch.PLASTER)
		var q:=p+r*Vector3(s*pane*.5,.91+span*.5,-.049)
		b.box(q,Vector3(.109,span+.132,.303),"d4d4cb",false,yaw)
	b.box(p+Vector3.UP*.458,Vector3(w,.917,.123),WHITE,false,yaw,Batch.PLASTER)
	b.box(p+Vector3.UP*(h-.328),Vector3(w,.294,.123),WHITE,false,yaw,Batch.PLASTER)
	b.box(p+Vector3.UP*.091,Vector3(w,.14,.157),"817e70",false,yaw,Batch.POLISHED)
	b.box(p+Vector3.UP*.91,Vector3(pane+.167,.069,.373),"d8d8cf",false,yaw,Batch.POLISHED)
	b.box(p+Vector3.UP*(h-.498),Vector3(pane+.156,.087,.277),ALLOY,false,yaw)

static func _curtain(b,p:Vector3,low:float,top:float,w:float):
	b.box(p+Vector3(0,top,-.066),Vector3(w+.133,.102,.137),ALLOY,false,0,Batch.METAL)
	if not drape: drape=_pleats()
	for side in [-1,1]:
		var width:float=.89+.156*sin(1.61*p.x+side)
		var at:=p+Vector3(side*(w*.5-.014),low,-.157)
		var curtain:=MeshInstance3D.new()
		curtain.mesh=drape
		curtain.position=at
		curtain.basis=Basis.from_scale(Vector3(-width*side,top-low,1.))
		curtain.visibility_range_end=28.
		curtain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.node.add_child(curtain)
		for i in 7:
			b.box(at+Vector3(-i*width*side/7.,top-low-.018,.074),Vector3(.039,.059,.096),ALLOY)

static func _pleats()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var v:=float(i)/11.
		for j in 57:
			var u:=float(j)/56.
			var t:=u*TAU*7.+.451*sin(v*3.88+u*5.)+.542*sin(u*12.21)
			var z:=.069*sin(t)+.022*sin(2.*t)+.016*v
			var tone:=Color("97a7ba").srgb_to_linear().darkened(.154+.223*cos(t))
			if i==0 or j==56:tone=tone.darkened(.092)
			st.set_color(tone)
			st.add_vertex(Vector3(u*(1.+.036*(1.-v)),v-.005*cos(t)*(1.-v),z))
			if i>0 and j>0:
				var a:=(i-1)*57+j-1
				for k in [0,1,57,1,58,57]:st.add_index(a+k)
	st.generate_normals()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.914
	st.set_material(mat)
	return st.commit()

static func _tiers(b):
	# Flat under the seats, with a walkable ramp beneath the visible aisle
	# stairs. Its gradient exactly matches the eleven 134 mm risers.
	var z0:=.637
	var z1:=8.996
	for i in 11:
		var x:=START+(i+.5)*PITCH
		var y:=(i+1)*RISE
		b.box(Vector3(x,LIP+y*.5,(z0+z1)*.5),Vector3(PITCH,y,z1-z0),"afa999",false,0,Batch.TERRAZZO)
		var edge := Vector3(x-PITCH*.5,LIP+y,AISLE)
		for dx in [.028,.071]:
			b.box(edge+Vector3(dx,.004,0),Vector3(.019,.009,1.318),"76694c",false,0,Batch.METAL)
		for pair in [[z0,AISLE-.703],[AISLE+.703,z1]]:
			b.box(Vector3(x,LIP+y*.5,(pair[0]+pair[1])*.5),Vector3(PITCH,y,pair[1]-pair[0]),"",true)
		var post := Vector3(x,LIP+y,z0)
		b.box(post+Vector3.UP*.443,Vector3(.042,.918,.046),"55544c",false,0,Batch.METAL)
		b.box(post+Vector3.UP*.021,Vector3(.114,.065,.095),ALLOY)
	var end := Vector3((END+12.141)*.5,LIP+HEIGHT*.5,(z0+z1)*.5)
	b.box(end,Vector3(12.141-END,HEIGHT,z1-z0),SLAB,true,0,Batch.TERRAZZO)
	var rail0 := Vector3(START,LIP+RISE*.5,z0)
	var rail1 := Vector3(END,LIP+HEIGHT+RISE*.5,z0)
	var axis := Basis(Vector3.BACK,atan2(HEIGHT,END-START))
	for y in [.372,.625,.909]:
		b.tube(rail0+Vector3.UP*y,rail1+Vector3.UP*y,.062 if y>.8 else .025,"836143" if y>.8 else ALLOY)
	b.block((rail0+rail1)*.5+Vector3.UP*.454,Vector3(rail0.distance_to(rail1),1.047,.068),"",true,axis)
	b.box(Vector3(11.523,LIP+HEIGHT+.494,z0),Vector3(1.257,.981,.089),"",true)
	b.tube(rail1+Vector3.UP*.909,Vector3(12.181,rail1.y+.909,z0),.062,"836143")
	for x in [11.196,11.983]:
		b.tube(Vector3(x,LIP+HEIGHT,z0),Vector3(x,rail1.y+.91,z0),.041,ALLOY)
	# Centre the ramp on the steps to cap the visual foot offset at half a riser.
	var lead:=PITCH*.5
	_ramp(b,Vector3(START-lead,LIP,AISLE),Vector3(END-lead,LIP+HEIGHT,AISLE),1.471)
	b.box(Vector3(END-lead*.5,LIP+HEIGHT*.5,AISLE),Vector3(lead,HEIGHT,1.471),"",true)

static func _ramp(b,at:Vector3,to:Vector3,w:float):
	var axis := Basis(Vector3.BACK,atan2(to.y-at.y,to.x-at.x))
	b.block((at+to)*.5-axis.y*.058,Vector3(at.distance_to(to),.116,w),"",true,axis)

static func _lights(b,h:float):
	for i in 6:
		for j in 4:
			var p := Vector3(-8.071+i*3.697,h-.456,-.217+j*2.568)
			Light.fixture(b,p,Vector2(1.169,.565),.704 if j in [1,2] else .514)
			for k in 8:
				b.box(p+Vector3((k-3.5)*.137,-.029,0),Vector3(.013,.026,.556),ALLOY,false,0,Batch.METAL)
	for i in 4:
		var p := Vector3(-10.681,h-.721,.322+i*2.25)
		Light.fixture(b,p,Vector2(.246,1.692),.747)
		for k in [-1,1]:
			b.tube(p+Vector3(0,.031,k*.612),p+Vector3(0,.476,k*.612),.016,ALLOY)

static func _stage(parent,h:float,f:int):
	# Stage coordinates face the class. Local horizontal runs towards -Z,
	# so the screen hangs to the viewer's left as in the school photographs.
	var b:=Batch.new(parent.node,"讲台",Vector3(-12.154,0,3.693),PI*.5)
	b.box(Vector3(0,.105,.932),Vector3(9.838,.172,1.802),"b89562",true,0,Batch.WOOD)
	b.box(Vector3(0,.196,.929),Vector3(9.893,.022,1.827),"d3b37d",false,0,Batch.WOOD)
	b.box(Vector3(0,.134,1.858),Vector3(9.888,.033,.04),"a1814a",false,0,Batch.METAL)
	for k in [-1,1]:
		var p:=Vector3(-.738,0,2.074)
		b.box(p+Vector3(.563*k,.106,0),Vector3(.096,.188,.446),"b6966c",false,0,Batch.WOOD)
	_ramp(parent,Vector3(-10.331,.207,AISLE),Vector3(-9.776,.019,AISLE),1.243)
	b.block(Vector3(-.74,.096,2.095),Vector3(1.148,.037,.577),"cfac7c",false,Basis(Vector3.RIGHT,.331),Batch.WOOD)
	_board(b,f)
	_screen(b,f)
	_clock(b,Vector3(.444,3.132,.071))
	_console(b,Vector3(2.684,.207,1.146))
	_projector(b,h)
	_equipment(b)
	b.flush(35.)

static func _board(b,f:int):
	var at:=Vector3(.49,1.836,.05)
	b.box(at,Vector3(5.927,1.63,.082),ALLOY,false,0,Batch.METAL)
	b.box(at+Vector3(0,0,.051),Vector3(5.854,1.566,.041),"17342e",false,0,Batch.SLATE)
	b.box(at+Vector3(0,-.828,.108),Vector3(5.922,.039,.154),ALLOY,false,0,Batch.METAL)
	b.box(at+Vector3(0,-.812,.179),Vector3(5.922,.041,.017),"777c73")
	for i in 7:
		var p:=at+Vector3(1.352+.127*i,-.795,.122)
		b.tube(p,p+Vector3.RIGHT*.069,.014,"f8eedc" if i%3 else "cdc160",0)
	b.box(at+Vector3(.941,-.761,.12),Vector3(.141,.091,.067),"65694d")
	b.box(at+Vector3(.941,-.733,.133),Vector3(.152,.047,.077),"d7a96d")
	var lesson:String=["地层与时间","矿物的物理性质"][f]
	var phrases:Array=[["地层层序","生物演化","地质年代表"],["颜色与条痕","光泽与透明度","硬度与解理"]][f]
	b.sign3d(lesson,at+Vector3(.503,.531,.078),.144,0,"d2d7bd",true)
	for i in 3:
		b.sign3d("%d.   %s"%[i+1,phrases[i]],at+Vector3(.45,.186-i*.302,.079),.111,0,"b7c4b8",true)
	var c:=at+Vector3(1.981,-.209,.08)
	if f==0:
		for i in 4:
			for j in 13:
				var p:=c+Vector3((j-6.5)*.097,.169*i+.083*sin(j*.554),0)
				var q:=c+Vector3((j-5.5)*.097,.169*i+.083*sin((j+1)*.554),0)
				b.beam(p,q,.008,"bcc2a2")
	else:
		for i in 6:
			var p:=c+Vector3(.367*cos(i*PI/3.),.152*sin(i*PI/3.),0)
			var q:=c+Vector3(.367*cos((i+1)*PI/3.),.152*sin((i+1)*PI/3.),0)
			b.beam(p,q,.009,"c4cdc2")
			b.beam(p,p+Vector3.UP*.556,.009,"c4cdc2")
			b.beam(p+Vector3.UP*.556,q+Vector3.UP*.556,.009,"c4cdc2")
	for i in 2:
		b.box(Vector3(.091,3.599+i*.086,.035),Vector3(10.518,.047,.055),"c3c0b4")

static func _screen(b,f:int):
	var yaw := -.133
	var pivot:=Basis(Vector3.UP,yaw)
	var c := Vector3(-2.493,2.318,.642)
	b.box(c,Vector3(3.592,2.651,.052),"373737",false,yaw)
	b.box(c+pivot.z*.032,Vector3(3.5,2.566,.016),"d4d2c6",false,yaw)
	b.box(c+pivot.z*.048,Vector3(3.486,2.027,.018),"999f99",false,yaw,Batch.LAMP)
	b.box(c+Vector3.UP*1.387,Vector3(3.924,.16,.147),"eeeadb",false,yaw)
	for s in [-1,1]:
		var hook:=c+pivot*Vector3(s*1.779,1.405,0)
		b.beam(hook,Vector3(hook.x,3.713,.061),.039,ALLOY)
		b.beam(hook,Vector3(hook.x,3.404,.061),.029,ALLOY)
	var foot:=c-Vector3.UP*1.339
	b.tube(foot-pivot.x*1.86,foot+pivot.x*1.86,.056,GRAPHITE)
	for v in [[.696,.025,"54787c"],[-.762,.008,"7e9790"]]:
		b.box(c+pivot*Vector3(0,v[0],.063),Vector3(3.223,v[1],.01),v[2],false,yaw)
	b.sign3d("中国地质大学（北京）",c+pivot*Vector3(-.961,.852,.081),.088,yaw,"3c6569")
	b.sign3d(["普通地质学","矿物学基础"][f],c+pivot*Vector3(0,.213,.081),.255,yaw,"314965")
	b.sign3d(["地层与时间","矿物的物理性质"][f],c+pivot*Vector3(0,-.21,.081),.146,yaw,"4c605d")
	b.sign3d("地 球 科 学 与 资 源 学 院",c+pivot*Vector3(0,-.56,.081),.081,yaw,"616a63")

static func _clock(b,c:Vector3):
	b.tube(c,c+Vector3.BACK*.043,.493,ALLOY)
	b.tube(c+Vector3.BACK*.033,c+Vector3.BACK*.058,.452,"f6f3e5",0)
	for i in 12:
		var a:=i*TAU/12.
		var dir:=Vector3(sin(a),cos(a),0)
		b.beam(c+dir*.177+Vector3.BACK*.061,c+dir*.207+Vector3.BACK*.061,.012,GRAPHITE)
		if i%3==0:b.sign3d(str(i if i else 12),c+dir*.146+Vector3.BACK*.066,.047,0,GRAPHITE)
	var p:=c+Vector3.BACK*.073
	b.beam(p,p+Vector3(-.107,.052,0),.014,GRAPHITE)
	b.beam(p,p+Vector3(.083,.15,0),.012,GRAPHITE)
	b.beam(p,p+Vector3(.122,-.132,0),.006,"ad4b38")

static func _console(b,p:Vector3):
	b.box(p+Vector3.UP*.497,Vector3(1.28,.963,.782),"896039",true,0,Batch.WOOD)
	b.box(p+Vector3.UP*.076,Vector3(1.331,.124,.838),GRAPHITE)
	b.box(p+Vector3.UP*.989,Vector3(1.417,.091,.841),"c99a5d",false,0,Batch.WOOD)
	b.box(p+Vector3(0,.579,.402),Vector3(1.168,.678,.033),"ca974b",false,0,Batch.WOOD)
	b.box(p+Vector3(-.327,1.094,-.029),Vector3(.498,.154,.263),GRAPHITE)
	var base:=p+Vector3(-.316,1.184,-.033)
	b.block(base,Vector3(.465,.035,.243),"555557",false,Basis(Vector3.RIGHT,-.174))
	b.block(base+Vector3(0,.021,0),Vector3(.412,.008,.212),"3a4c53",false,Basis(Vector3.RIGHT,-.174))
	b.box(p+Vector3(-.345,1.041,-.271),Vector3(.436,.041,.155),GRAPHITE)
	b.box(p+Vector3(.341,1.056,-.121),Vector3(.364,.05,.244),"e5ded0")
	b.box(p+Vector3(.341,1.083,-.121),Vector3(.371,.011,.248),"3d7172")
	var mic:=p+Vector3(.358,1.036,.144)
	b.tube(mic,mic+Vector3.UP*.041,.105,GRAPHITE)
	b.tube(mic,mic+Vector3.UP*.304,.015,GRAPHITE)
	b.tube(mic+Vector3.UP*.304,mic+Vector3(0,.398,-.244),.017,GRAPHITE)
	b.globe(mic+Vector3(0,.398,-.244),Vector3(.054,.051,.097),"202321")

static func _projector(b,h:float):
	var c:=Vector3(-2.308,h-.942,5.989)
	b.box(c,Vector3(.507,.182,.419),"dbdad2")
	b.box(c+Vector3(0,.111,0),Vector3(.311,.071,.288),ALLOY,false,0,Batch.METAL)
	b.tube(c,c+Vector3.UP*.693,.064,ALLOY)
	for k in 12:
		b.box(c+Vector3(-.258,0,.121-k*.022),Vector3(.012,.079,.014),GRAPHITE)
	var lens:=c+Vector3(.112,0,-.212)
	b.tube(lens,lens-Vector3.BACK*.053,.123,GRAPHITE)
	b.tube(lens-Vector3.BACK*.054,lens-Vector3.BACK*.062,.093,"e2f5ff",Batch.LAMP)
	b.tube(c+Vector3(-.137,.03,.133),c+Vector3(-.027,.299,.031),.013,GRAPHITE)

static func _equipment(b):
	var ac:=Vector3(-4.699,.973,.733)
	b.box(ac,Vector3(.588,1.906,.447),WHITE,true)
	b.box(ac+Vector3(0,.516,.229),Vector3(.487,.473,.037),GRAPHITE)
	for j in 11:
		b.box(ac+Vector3(0,.714-.041*j,.248),Vector3(.463,.021,.024),"d0d2c8")
	b.box(ac+Vector3(0,.117,.231),Vector3(.169,.076,.025),GRAPHITE)
	for j in 17:
		b.box(ac+Vector3(0,-.227-.033*j,.228),Vector3(.453,.013,.016),"92958b")
	for s in [-1,1]:
		var p:=Vector3(s*4.863,3.117,.151)
		b.box(p,Vector3(.49,.312,.297),GRAPHITE)
		for k in [-1,1]:
			var c:=p+Vector3(.11*k,0,.136)
			b.tube(c,c+Vector3.BACK*.026,.179,"272927",0)
			b.tube(c+Vector3.BACK*.026,c+Vector3.BACK*.031,.073,"36383b",0)
		var mount:=Vector3(.58+s*2.49,3.333,.075)
		b.box(mount,Vector3(.092,.113,.102),ALLOY)
		b.globe(mount-Vector3.UP*.068,Vector3(.099,.09,.104),GRAPHITE)

