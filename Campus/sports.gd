extends RefCounted

# OSM 的球场中心、校园轴网与实景场地共同定位，北为 -Z。
const B = preload("res://batch.gd")
const TURF = preload("res://sports_surface.gdshader")
const WIRE = preload("res://sports_wire.gdshader")
const WEST = Vector2(229.35,10.79)
const EAST = Vector2(343.29,18.96)
const WHITE = "f3eee0"
const BLUE = "1765a0"
const GREEN = "24544a"
const BEIGE = "dad2bd"
const FRAME = "ada595"
const WIDTH = 151.
const STAND = 5.8
const DECK = 3.37

var seat_shell: ArrayMesh
var b
var detail
var mesh_material := ShaderMaterial.new()
var surfaces := {}
var wire := SurfaceTool.new()
var rng := RandomNumberGenerator.new()

static func build(field) -> void:
	var sports = new()
	sports.b = field
	sports.rng.seed = 19522026
	sports.mesh_material.shader = WIRE
	sports.wire.begin(Mesh.PRIMITIVE_TRIANGLES)
	sports.detail = B.new(field.node,"运动场近景")
	sports._pitches()
	sports._courts()
	sports._perimeter()
	sports._stands()
	sports._cliff()
	sports._training()
	sports._trees()
	sports.detail.flush_tiles(35.,91.,false)
	field.flush_tiles(61.,455.)

# 一块场地共用一个带纹理的平面，标线与塑胶、草丝由相同的着色器绘制。
func _floor(title: String, kind: int, center: Vector2, size: Vector2):
	if not surfaces.has(kind):
		var mat := ShaderMaterial.new()
		mat.shader = TURF
		mat.set_shader_parameter("court",kind)
		mat.set_shader_parameter("finish",preload("res://surfaces/finish_2k.jpg"))
		mat.set_shader_parameter("relief",preload("res://surfaces/surface_2k.png"))
		surfaces[kind] = mat
	var mesh := PlaneMesh.new()
	mesh.size = size
	mesh.material = surfaces[kind]
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.mesh = mesh
	floor_mesh.name = title
	floor_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	floor_mesh.position = Vector3(center.x,.034,center.y)
	floor_mesh.visibility_range_end = 455.
	b.node.add_child(floor_mesh)

func _sheet(a: Vector3, c: Vector3, d: Vector3, e: Vector3, step: float, mat: int) -> void:
	var w := a.distance_to(c)/step
	var h := a.distance_to(e)/step
	var uvs := [Vector2.ZERO,Vector2(w,0),Vector2(w,h),Vector2(0,h)]
	var pts := [a,c,d,e]
	for index in [0,1,2,0,2,3]:
		wire.set_uv(uvs[index])
		wire.set_uv2(Vector2(mat,0))
		wire.set_normal((c-a).cross(e-a).normalized())
		wire.add_vertex(pts[index])

func _nets(title: String, far := 128.) -> void:
	var group := MeshInstance3D.new()
	group.name=title
	group.mesh=wire.commit()
	group.material_override=mesh_material
	group.visibility_range_end=far
	group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.node.add_child(group)
	wire=SurfaceTool.new()
	wire.begin(Mesh.PRIMITIVE_TRIANGLES)

func _pitches():
	_floor("西操场",0,WEST,Vector2(103.,193.))
	_floor("东操场",1,EAST,Vector2(66.86,111.64))
	_floor("小足球场",2,Vector2(295.56,-14.08),Vector2(28.44,44.86))
	_floor("东侧短跑直道",7,Vector2(379.16,18.96),Vector2(4.88,111.64))
	for side in [-1.,1.]:
		_goal(WEST,side)
		_goal(EAST,side)
		_goal(Vector2(295.56,-14.08),side,true)
		# 西操场内圈金属收边，曲线沿短弦平顺接合。
		var prev := Vector3(WEST.x+36.5,.065,WEST.y+side*42.195)
		b.tube(Vector3(WEST.x+36.5*side,.065,WEST.y-42.195),Vector3(WEST.x+36.5*side,.065,WEST.y+42.195),.072,"cfd3ce")
		for i in range(1,53):
			var a: float=i*PI/52.
			var next := Vector3(WEST.x+36.5*cos(a),.065,WEST.y+side*(42.195+36.5*sin(a)))
			b.tube(prev,next,.072,"cfd3ce")
			prev=next
	_nets("足球门网")
	for i in 8:
		var decal:Label3D=b.sign3d(str(i+1),Vector3(WEST.x-37.11-i*1.22,.049,WEST.y-40.7),1.03)
		decal.rotation.x=-PI/2
		decal.visibility_range_end=84.
	# 北端通行面连接金石坪的入口。
	b.box(Vector3(218.45,.003,-93.4),Vector3(124.9,.054,15.36),"aa5945",false,0,B.RUBBER)
	b.box(Vector3(166.9,.0,5.8),Vector3(22.,.049,181.6),"aa5945",false,0,B.RUBBER)

func _goal(center: Vector2, side: float, small := false):
	var c := Vector3(center.x,.036,center.y+side*(20. if small else 52.5))
	var w := 1.5 if small else 3.66
	var top := Vector3.UP*(2. if small else 2.44)
	var rear := Vector3.BACK*side*(1.35 if small else 1.94)
	var tip := top+rear*.48
	var dx := Vector3.RIGHT*w
	for s in [-1.,1.]:
		var foot:Vector3=c+s*dx
		b.tube(foot,foot+top,.115,WHITE)
		b.box(foot+top*.5,Vector3(.11,top.y,.11),"",true)
		b.tube(foot,foot+rear,.066,WHITE)
		b.tube(foot+top,foot+tip,.061,WHITE)
		b.tube(foot+tip,foot+rear,.064,WHITE)
		_sheet(foot,foot+rear,foot+tip,foot+top,.121,1)
		detail.tube(foot+top*.72,foot+tip-rear*.16,.042,"bcc8cd")
	for shift in [top,rear,tip]:
		b.tube(c-dx+shift,c+dx+shift,.118 if shift==top else .065,WHITE)
	_sheet(c-dx+rear,c+dx+rear,c+dx+tip,c-dx+tip,.117,1)
	_sheet(c-dx+top,c+dx+top,c+dx+tip,c-dx+tip,.117,1)
	b.box(c+rear*.83+top*.5,Vector3(2*w,top.y,.07),"",true)


func _courts() -> void:
	# 主楼高处的实景可见篮架朝南北，中央两根钢管背靠背。
	for column in 5:
		var x := 290.95+column*19.02
		for row in 2:
			var z := -84.85+row*31.86
			if column==4 and row==0: continue
			_floor("篮球场",3,Vector2(x,z),Vector2(19.02,31.86))
			_hoop(x,z,1.)
			_hoop(x,z,-1.)
	_nets("钢化玻璃篮板")
	for col in 2:
		for row in 3:
			_net_court(Vector2(288.65+col*14.22,20.62+row*24.48),4)
	_net_court(Vector2(293.,101.33),5)
	for x in [310.,322.]:
		_net_court(Vector2(x,101.33),6)
	_nets("球网")
	b.box(Vector3(305.6,.00,101.51),Vector3(47.2,.044,38.7),"34866f",false,0,B.RUBBER)
	# 东北侧管理亭与集散空地。
	b.box(Vector3(366.92,.001,-84.85),Vector3(18.96,.052,31.85),"6a9580",false,0,B.RUBBER)
	var at := Vector3(367.1,0,-87.8)
	b.box(at+Vector3.UP*1.49,Vector3(6.5,2.98,4.25),"e8e8de",true,0,B.PLASTER)
	b.box(at+Vector3.UP*3.04,Vector3(6.98,.24,4.73),WHITE,false,0,B.METAL)
	b.box(at+Vector3.UP*.23,Vector3(6.6,.41,4.34),"afb2a9",false,0,B.GRANITE)
	for s in [-1.,1.]:
		for i in [-1.,1.]:
			var pane := at+Vector3(i*1.59,1.7,2.15*s)
			b.box(pane,Vector3(1.7,1.24,.1),"a5bbc0",false,0 if s>0 else PI,B.WINDOW)
			b.box(pane+Vector3(.0,0,.065*s),Vector3(.07,1.24,.054),WHITE)
	b.box(at+Vector3(-3.3,1.245,0),Vector3(.1,2.43,1.6),"37515d",false,0,B.METAL)

func _hoop(x: float, z: float, side: float):
	var pole := Vector3(x,0,z+side*15.73)
	var forward := Vector3.FORWARD*side
	var bend := pole+Vector3.UP*3.075
	var tail := bend+Vector3.UP*.31+forward*.31
	var pane := pole+forward*2.93+Vector3.UP*3.455
	var ring := pane+forward*.376-Vector3.UP*.375
	b.tube(pole,bend,.225,BLUE)
	b.box(pole+Vector3.UP*1.55,Vector3(.23,3.1,.23),"",true)
	b.tube(pole,pole+Vector3.UP*.14,.31,"344956")
	var last := bend
	for k in range(1,7):
		var a := PI*.5*k/6.
		var next := bend+Vector3.UP*(.31*sin(a))+forward*(.31-.31*cos(a))
		b.tube(last,next,.22,BLUE)
		last=next
	b.tube(tail,pane-Vector3.UP*.07,.201,BLUE)
	b.tube(bend-Vector3.UP*.86,tail+forward*.88,.083,BLUE)
	for s in [-1.,1.]:
		var dx:Vector3=Vector3.RIGHT*s
		detail.tube(tail+forward*.52,pane+dx*.795+Vector3.UP*.4,.056,BLUE)
		b.box(pane+dx*.89,Vector3(.059,1.11,.103),"278669")
		b.box(pane+Vector3.UP*s*.52,Vector3(1.82,.067,.11),"278669")
		detail.box(pane+Vector3.UP*(s*.218-.119)+forward*.06,Vector3(.60,.043,.022),WHITE)
		detail.box(pane+dx*.282+forward*.06-Vector3.UP*.119,Vector3(.045,.466,.022),WHITE)
	var off := Vector3(.89,.52,0)
	_sheet(pane-off,pane+Vector3(.89,-.52,0),pane+off,pane+Vector3(-.89,.52,0),1.,3)
	b.tube(pane-Vector3.UP*.375,ring-forward*.205,.076,"b63021")
	for k in 18:
		var a := k*TAU/18.
		var v := Vector3(cos(a),0,sin(a))
		var w := Vector3(cos(a+TAU/18.),0,sin(a+TAU/18.))
		b.tube(ring+v*.228,ring+w*.228,.031,"ee441c")
		if k%2: continue
		var mid := ring-Vector3.UP*.185+w*.178
		var toe := ring-Vector3.UP*.394+v*.137
		for angle in [0.,TAU/9.]:
			var u:Vector3=v.rotated(Vector3.UP,-angle)
			detail.beam(ring+u*.226,mid,.012,"e96543")
			detail.beam(mid,ring-Vector3.UP*.394+u*.137,.012,WHITE)
		detail.beam(toe,ring-Vector3.UP*.394+v.rotated(Vector3.UP,-TAU/9.)*.137,.011,WHITE)

func _net_court(c: Vector2, mode: int):
	var name_of: String = ["排球场","网球场","羽毛球场"][mode-4]
	var width: float = [10.,12.7,6.9][mode-4]
	var height: float = [2.46,1.09,1.58][mode-4]
	var drop: float = [1.,1.02,.76][mode-4]
	var area:Vector2 = [Vector2(14.22,24.48),Vector2(20.98,36.),Vector2(11.67,29.78)][mode-4]
	_floor(name_of,mode,c,area)
	var center := Vector3(c.x,height,c.y)
	var line := Vector3.RIGHT*width*.5
	var top := center-Vector3.UP*.035
	var down := Vector3.DOWN*(drop-.035)
	for s in [-1.,1.]:
		var post:Vector3 = center+line*s
		var ground := post-Vector3.UP*height
		b.tube(ground,post+Vector3.UP*.11,.094,BLUE)
		b.tube(ground,ground+Vector3.UP*height*.63,.147,BLUE if mode==4 else GREEN)
		b.box(ground+Vector3.UP*height*.5,Vector3(.13,height,.13),"",true)
		if mode==4:
			var tip:Vector3 = post-line.normalized()*s*.43
			for i in 8:
				detail.tube(tip+Vector3.UP*.1*i,tip+Vector3.UP*.1*(i+1),.024,WHITE if i%2 else "d43728")
	var sag := .142 if mode==5 else .035
	var from := top-line
	var low := top-line+down
	for i in range(1,13):
		var a := (i-6.)/6.
		var to := top+line*a-Vector3.UP*sag*(1.-a*a)
		var bottom := top+line*a+down
		b.beam(from,to,.079,WHITE)
		_sheet(from,to,bottom,low,.098 if mode==4 else .042,2)
		from=to
		low=bottom
	b.tube(top+down-line,top+down+line,.026,WHITE)
	b.box(top+down*.5,Vector3(width-.16,drop,.036),"",true)


func _perimeter():
	# 运动场北边已经由金石坪模块绘制。以下只接续侧边，其间预留相互通行的门。
	for span in [[-101.1,-81.6],[-75.,-36.9],[-32.,-18.2],[-14.,4.8],[9.2,45.],[49.,78.6],[83.6,100.]]:
		_fence(Vector2(280.95,span[0]),Vector2(280.95,span[1]),3.53)
	for span in [[-101.1,-82.],[-77.8,-40.1],[-36.2,-18.],[-13.,32.],[37.,73.]]:
		_fence(Vector2(382.57,span[0]),Vector2(382.57,span[1]),4.72)
	for span in [[-101.1,-79.],[-73.,-69.8],[81.4,89.7],[95.,118.]]:
		_fence(Vector2(156.9,span[0]),Vector2(156.9,span[1]),3.24)
	_nets("运动场边网",174.)
	for span in [[281.1,307.8],[312.1,334.4],[338.5,372.1]]:
		_fence(Vector2(span[0],-36.73),Vector2(span[1],-36.73),3.5)
	for span in [[-36.48,-18.2],[-14.,4.9],[10.,41.],[46.,73.]]:
		_fence(Vector2(309.79,span[0]),Vector2(309.79,span[1]),3.5)
	_fence(Vector2(281.2,8.42),Vector2(302.48,8.42),3.5)
	_fence(Vector2(329.42,86.3),Vector2(329.42,119.9),4.19)
	_fence(Vector2(280.95,105.9),Vector2(280.95,119.9),4.19)
	_fence(Vector2(280.95,119.9),Vector2(329.45,119.9),4.19)
	_fence(Vector2(280.95,81.8),Vector2(303.8,81.8),4.19)
	# 棒球训练笼。按 OSM 1146167398 留出东西两端及南缘通道。
	for z in [75.32,81.36]:
		_fence(Vector2(310.6,z),Vector2(361.,z),4.18)
	_sheet(Vector3(310.6,4.16,75.32),Vector3(361.,4.16,75.32),Vector3(361.,4.16,81.36),Vector3(310.6,4.16,81.36),.145,2)
	b.box(Vector3(335.8,.0,78.34),Vector3(50.4,.043,6.),"627e4a",false,0,B.GRASS)
	_nets("球场分隔网")
	# 常设标语牌采用校方运动场照片中的红白与蓝白配色。
	for group in [["艰苦朴素",-68.],["求真务实",-8.7],["团结奋进",13.],["勇攀高峰",55.]]:
		for i in 4:
			var z:float=group[1]+4.73*i
			b.box(Vector3(280.85,1.43,z),Vector3(.052,2.38,2.18),"b93443")
			b.sign3d(group[0][i],Vector3(280.79,1.43,z),1.54,-PI/2,WHITE)
	for x in [279.45,382.06]:
		for z in [-74.7,68.8]:
			_tower(Vector3(x,0,z))
	_tower(Vector3(181.4,0,83.37))
	_tower(Vector3(182.4,0,-73.8))
	_tower(Vector3(352.,0,-99.6))
	_tower(Vector3(285.,0,-99.7))

func _fence(a:Vector2, c:Vector2, height:float):
	var base := Vector3(a.x,0,a.y)
	var end := Vector3(c.x,0,c.y)
	var span := base.distance_to(end)
	var n:=ceili(span/3.13)
	var dir:=end-base
	var yaw:=-atan2(dir.z,dir.x)
	var center:=base.lerp(end,.5)
	b.box(center+Vector3.UP*height*.5,Vector3(span,height,.083),"",true,yaw)
	b.box(center+Vector3.UP*.116,Vector3(span,.195,.167),"9d7662",false,yaw,B.BRICK)
	for i in n+1:
		var p := base+dir*i/float(n)
		b.tube(p,p+Vector3.UP*(height+.094),.091,GREEN)
		detail.tube(p+Vector3.UP*.21,p+Vector3.UP*.42,.119,"30534f")
	for y in [.25,height]:
		b.tube(base+Vector3.UP*y,end+Vector3.UP*y,.058,GREEN)
	_sheet(base+Vector3.UP*.22,end+Vector3.UP*.22,end+Vector3.UP*height,base+Vector3.UP*height,.062,0)

func _tower(at:Vector3):
	var dir := Vector3(260.,0,0)-at
	var t := Transform3D(Basis(Vector3.UP,atan2(dir.x,dir.z)),at)
	var h := 17.85
	preload("res://atmosphere.gd").lamp(b.node,at+Vector3.UP*h,85.,54.,"d6edff",dir.normalized()+Vector3.DOWN*.69)
	b.box(at+Vector3.UP*.33,Vector3(.82,.61,.82),"aaa69b",true,0,B.CEMENT)
	for i in 3:
		b.tube(at+Vector3.UP*i*5.77,at+Vector3.UP*(i+1)*5.77,.32-.052*i,"747e7f")
	for j in 3:
		var y := h-.83+j*.68
		b.box(t*Vector3(0,y,0),Vector3(3.83,.092,.087),GREEN,false,t.basis.get_euler().y,B.METAL)
		for i in 5:
			var c := Vector3((i-2)*.734,y,.22)
			var rot := t.basis*Basis(Vector3.RIGHT,.4+.13*(2-j))
			b.block(t*c,Vector3(.64,.536,.195),"424e54",false,rot,B.METAL)
			b.block(t*c+rot.z*.111,Vector3(.545,.441,.054),"dedbc7",false,rot,B.LANTERN)
			detail.block(t*c+rot.z*.15,Vector3(.026,.438,.015),"545c5d",false,rot,B.METAL)
	for i in 22:
		var y := .83+i*.721
		detail.tube(t*Vector3(0,y,0),t*Vector3(.368 if i%2 else -.368,y,0),.032,"637579")







# 看台的两座入口梯与座位间踏步共用平顺的碰撞面，角色可由跑道直接登顶。
func _flight(start: Vector3, end: Vector3, width: float, count: int, rails: bool):
	var run := end-start
	var flat := Vector3(run.x,0,run.z)
	var yaw := -atan2(run.z,run.x)
	var rise := run.y/count
	var tread := flat.length()/count
	var frame := Basis(Vector3.UP,yaw)
	var incline := frame*Basis(Vector3.BACK,atan2(run.y,flat.length()))
	b.block((start+end)*.5-incline.y*.038,Vector3(run.length()+.165,.087,width),"",true,incline)
	for k in count:
		var p := start+run*(k+.5)/count
		detail.box(p+Vector3.UP*(rise*.5-.038),Vector3(tread+.005,.078,width),"aca69b",false,yaw,B.GRANITE)
		b.box(p-Vector3.UP*.137,Vector3(tread+.006,rise+.1,width),BEIGE,false,yaw,B.CEMENT)
		if k%3==1 and rails:
			for s in [-1.,1.]:
				var pole:Vector3=p+frame.z*s*(width*.5-.052)
				detail.tube(pole,pole+Vector3.UP*.941,.042,WHITE)
	if rails:
		for s in [-1.,1.]:
			var offset:Vector3=frame.z*s*(width*.5-.052)+Vector3.UP*.94
			b.tube(start+offset,end+offset,.062,WHITE)
			detail.tube(start+offset-Vector3.UP*.4,end+offset-Vector3.UP*.4,.038,WHITE)
			b.beam(start+offset-Vector3.UP*.36,end+offset-Vector3.UP*.36,.081,"",true)

func _balustrade(a: Vector3, c: Vector3):
	var n := ceili(a.distance_to(c)/1.38)
	for j in n+1:
		var p := a.lerp(c,j/float(n))
		detail.tube(p,p+Vector3.UP*1.08,.058,WHITE)
	for h in [.14,.52,.93,1.08]:
		b.tube(a+Vector3.UP*h,c+Vector3.UP*h,.053,WHITE)
	b.beam(a+Vector3.UP*.56,c+Vector3.UP*.56,.094,"",true)

func _stands():
	var base := Vector3(168.25,0,STAND)
	b.box(base+Vector3.UP*DECK*.5,Vector3(17.66,DECK,WIDTH),"edddb8",true,0,B.PLASTER)
	b.box(base+Vector3.UP*.268,Vector3(17.74,.532,WIDTH+.05),"998b80",false,0,B.GRANITE)
	b.box(base+Vector3.UP*(DECK-.114),Vector3(18.65,.233,WIDTH+.37),"f5efdb",true,0,B.CEMENT)
	# 背街体量在中部向西突出约四米。
	for side in [-1.,1.]:
		b.box(Vector3(161.5,4.1,STAND+side*50.6),Vector3(4.3,8.2,49.8),"e0cfa6",true,0,B.PLASTER)
	b.box(Vector3(159.8,4.1,STAND),Vector3(7.6,8.2,51.4),"e6d4ac",true,0,B.PLASTER)
	for i in range(-24,25):
		var z := STAND+3.*i
		var door := absi(i) in [10,21]
		var rear := 155.95 if abs(i)<9 else 159.28
		for j in [1.56,5.48]:
			var p := Vector3(rear,j,z)
			if j<2. and i in [0,-13,13]:
				b.box(p+Vector3.UP*.015,Vector3(.168,3.16,2.65),"3c4945",false,0,B.METAL)
				b.box(p+Vector3(-.73,1.68,0),Vector3(1.8,.154,4.8),WHITE,false,0,B.METAL)
				continue
			b.box(p,Vector3(1.95,1.57,.06),"627f86",false,-PI/2,B.WINDOW)
			b.box(p-Vector3.UP*.823,Vector3(.24,.096,2.02),WHITE)
		if abs(i)<=3: continue
		var point := Vector3(177.12,1.73,z)
		if door:
			b.box(point-Vector3.UP*.4,Vector3(.147,2.65,2.2),"4d5552",false,0,B.METAL)
			for side in [-1.,1.]:
				b.box(point+Vector3(.088,-.1,.528*side),Vector3(.044,1.92,.92),"25373d")
				detail.box(point+Vector3(.137,-.441,.113*side),Vector3(.04,.39,.028),WHITE)
			b.box(point+Vector3(.115,1.,0),Vector3(.022,.42,2.15),"27558e")
			if i==10: b.sign3d("体育部",point+Vector3(.147,1.,0),.26,PI/2)
			continue
		b.box(point,Vector3(1.79,1.82,.063),"536877",false,PI/2,B.WINDOW)
		b.box(point-Vector3.UP*.94,Vector3(.26,.091,1.94),WHITE)
		for k in 10:
			var r := point+Vector3(.13,0,(k-4.5)*.182)
			detail.beam(r-Vector3.UP*.92,r+Vector3.UP*.92,.029,"8f8e81")
		for h in [.8,.11,-.11,-.8]:
			detail.box(point+Vector3(.14,h,0),Vector3(.039,.033,1.84),"918e87")
		if i%4==2 or i%4==-2:
			detail.box(point+Vector3(.19,.76,1.415),Vector3(.425,.65,.85),WHITE)
			detail.box(point+Vector3(.42,.76,1.415),Vector3(.56,.56,.02),"c5c3b5",false,PI/2,B.FAN)

	for span in [[-75.3,-18.8],[-16.1,16.1],[18.8,75.3]]:
		_balustrade(Vector3(177.49,DECK,STAND+span[0]),Vector3(177.49,DECK,STAND+span[1]))
	for side in [-1.,1.]:
		var upper:Vector3 = Vector3(178.72,DECK,STAND+side*16.65)
		_flight(Vector3(178.72,0.,STAND+side*9.53),upper,2.14,21,true)
		b.box(upper+Vector3(-.34,-.139,side*1.3),Vector3(2.83,.28,2.64),BEIGE,true,0,B.CEMENT)
		b.box(upper+Vector3(-.22,-DECK*.5,side*2.23),Vector3(2.36,DECK,.38),"e5d7bf",true,0,B.PLASTER)
		_balustrade(upper+Vector3(1.04,0,side*2.54),upper+Vector3(-1.21,0,side*2.54))
		_balustrade(upper+Vector3(1.04,0,side*2.54),upper+Vector3(1.04,0,0))
		var edge:float=STAND+side*75.48
		_flight(Vector3(176.13,.0,edge+side*7.15),Vector3(176.13,DECK,edge+side*.286),2.26,21,true)
		b.box(Vector3(176.13,DECK-.092,edge+side*.188),Vector3(2.24,.184,.268),BEIGE,false,0,B.CEMENT)
		b.box(Vector3(163.58,6.61,edge),Vector3(2.39,6.23,.225),BEIGE,true,0,B.PLASTER)

	seat_shell=_seat_shell()
	var rows=13
	var section_widths := [[-74.3,-48.2,"397bb8"],[-46.2,-20.9,"f0c34c"],[-18.3,-10.2,"d03138"],
		[-8.44,8.44,"d03138"],[10.2,18.3,"d03138"],[20.9,46.2,"f0c34c"],[48.2,74.3,"397bb8"]]
	for section in section_widths:
		_seats(section,rows)
	for offset in [-47.2,-19.6,-9.32,9.32,19.6,47.2]:
		var z: float = STAND+offset
		_flight(Vector3(175.,DECK,z),Vector3(164.6,DECK+4.68,z),1.68,26,absf(offset)==19.6)
	b.box(Vector3(164.08,DECK+2.34,STAND),Vector3(1.14,4.68,150.8),BEIGE,true,0,B.CEMENT)
	b.box(Vector3(163.69,8.78,STAND),Vector3(.254,1.56,151.06),"eddcbb",true,0,B.PLASTER)
	# 主席台的混凝土基座与中央玻璃广播间。
	b.box(Vector3(172.8,4.56,STAND),Vector3(4.4,2.37,16.89),"788084",true,0,B.GRANITE)
	b.box(Vector3(173.78,5.792,STAND),Vector3(2.64,.162,16.96),"424e5c",true,0,B.GRANITE)
	b.box(Vector3(173.43,6.23,STAND),Vector3(.69,.84,14.56),"853c3c",true,0,B.WOOD)
	# 主席台下的校训展示板。
	b.box(Vector3(177.21,1.47,STAND),Vector3(.153,2.33,17.83),"245f94")
	b.sign3d("艰 苦 朴 素　  求 真 务 实",Vector3(177.31,1.57,STAND),1.16,PI/2,WHITE,true)
	var booth := Vector3(166.8,8.42,STAND)
	b.box(booth,Vector3(2.1,2.35,3.5),"adb2ad",true,0,B.METAL)
	b.box(booth+Vector3.RIGHT*1.09,Vector3(3.4,1.94,.067),"849396",false,PI/2,B.GLASS)
	b.box(booth+Vector3.UP*1.23,Vector3(2.53,.145,3.91),WHITE)
	_canopy()

func _seats(section: Array, rows: int):
	var length:float=section[1]-section[0]
	var z:float=STAND+(section[0]+section[1])*.5
	var count:=floori(length/.521)
	var points := PackedVector3Array()
	for row in rows:
		var x := 174.6-.8*row
		var level := DECK+.36*(row+1)
		b.box(Vector3(x,(DECK+level)*.5,z),Vector3(.802,level-DECK,length),"e3dacc",true,0,B.CEMENT)
		if absf(z-STAND)<1. and row<7: continue
		b.box(Vector3(x+.106,level+.02,z),Vector3(.295,.038,length-.135),section[2])
		for i in count:
			points.append(Vector3(x+.08,level+.028,z+((i+.5)/count-.5)*length))
	_chairs(points,section[2])

func _canopy():
	# 对照 2024 秋季、2025 春季运动会照片，中央三小跨，两翼连续拱单元。
	var widths := []
	for i in 13: widths.append(5.58 if i!=9 else 3.89)
	widths.append_array([3.01,3.01,3.01])
	widths.append_array(widths.slice(0,13))
	var z := STAND-75.365
	for i in widths.size()+1:
		var foot := Vector3(162.38,9.96,z)
		b.tube(foot-Vector3.UP*1.84,foot,.279,FRAME)
		var tip := Vector3(178.32,12.57,z)
		var shoulder := Vector3(162.38,11.42,z)
		b.tube(foot,shoulder,.233,FRAME)
		b.tube(foot,tip-Vector3.UP*.39,.195,FRAME)
		b.tube(shoulder,tip,.174,FRAME)
		b.tube(shoulder,Vector3(158.92,11.17,z),.168,FRAME)
		for j in 6:
			var lower := foot.lerp(tip-Vector3.UP*.39,(j+.45)/6.)
			for k in 2:
				var upper := shoulder.lerp(tip,(j+k)/6.)
				detail.tube(lower,upper,.076,FRAME)
		if i==widths.size(): break
		var w:float = widths[i]
		var r:float = w*.14
		var y:=11.97
		for j in 8:
			var y0:float = y+r*(1.-pow((j-4.)*.25,2.))
			var y1:float = y+r*(1.-pow((j-3.)*.25,2.))
			var d := Vector2(w*.125,y1-y0)
			var rot := Basis(Vector3.BACK,.0718)*Basis(Vector3.RIGHT,-d.angle())
			var center := Vector3(168.64,(y0+y1)*.5+.078,z+w*(j+.5)/8.)
			b.block(center,Vector3(19.87,.108,d.length()+.009),"f5eedc",false,rot)
			var a := center+rot.x*9.96-rot.z*d.length()*.5
			var c := a+rot.z*d.length()
			b.tube(a,c,.137,"d8c6aa")
			var p:=center-rot.y*.093
			detail.beam(p-rot.x*9.92,p+rot.x*9.92,.046,FRAME)
			for k in 6:
				var rib := p+rot.x*(k*3.68-9.27)-rot.y*.035
				detail.beam(rib-rot.z*d.length()*.5,rib+rot.z*d.length()*.5,.078,FRAME)
		for k in [0.,.36,.71,.96]:
			var left := foot.lerp(tip-Vector3.UP*.39,k)
			var right := left+Vector3.BACK*w
			var high := shoulder.lerp(tip,k)+Vector3(0,r-.067,w*.5)
			b.beam(left,high,.084,FRAME)
			b.beam(right,high,.084,FRAME)
			if k>.55: b.beam(left,right,.09,FRAME)
		if i%2==1:
			b.box(tip-Vector3(.65,.746,0),Vector3(.32,.75,.321),"393d3e")
		z += w


# 2026 年十月学校供图。颜色分界沿实体折面，训练岩点贴合各自三角面。
const CRAG = Vector3(218.,.05,112.4)
var boards := SurfaceTool.new()

func _panel(nodes: Array, color: String, holds := false):
	var first:Vector3=nodes[0]+CRAG
	for i in range(2,nodes.size()):
		var c:Vector3=nodes[i-1]+CRAG
		var d:Vector3=nodes[i]+CRAG
		var cross := (c-first).cross(d-first)
		if cross.z>0.:
			var temp:=c
			c=d
			d=temp
			cross = -cross
		var normal := cross.normalized()
		for p in [first,d,c]:
			boards.set_normal(normal)
			boards.set_color(Color(color).srgb_to_linear())
			boards.set_uv(Vector2(p.x if absf(normal.z)>.4 else p.z,p.y))
			boards.add_vertex(p)
		if not holds: continue
		for n in ceili(cross.length()*.28):
			var t := rng.randf()
			var q := first.lerp(c.lerp(d,rng.randf()),sqrt(t))
			var shade:String = ["a73b34","da7345","29405d","2a3553","afc84d","e8c04e","543d37"][rng.randi_range(0,6)]
			var dim:=rng.randf_range(.084,.192)
			if n==1 and i%2:
				_volume(q,normal,dim*2.3,shade)
			else:
				_hold(q+normal*.046,normal,dim,shade)
				detail.box(q+normal*(.053+dim*.53),Vector3.ONE*.016,"514f49")

func _hold(at:Vector3,normal:Vector3,size:float,color:String):
	# 把手由带倾角的多边形凸台表示，轴向沿所在岩面法向。
	var twist := Basis(Vector3.UP,at.y*.69+at.x)
	var basis := Basis(Quaternion(Vector3.UP,normal))*twist
	detail.block(at,Vector3(1.52,1.07,.86)*size,color,false,basis,0,B.Shape.TUBE)

func _volume(p:Vector3,n:Vector3,size:float,shade:String):
	var right:=n.cross(Vector3.UP).normalized()
	var up:=right.cross(n).normalized()
	var tip:=p-CRAG+n*size*.84
	var corners:=[p-CRAG+up*size*.69,p-CRAG+right*size*.98,p-CRAG-up*size*.71,p-CRAG-right*size*.89]
	for k in 4: _panel([corners[k-1],corners[k],tip],shade)

func _cliff():
	boards.begin(Mesh.PRIMITIVE_TRIANGLES)
	var white := "e7edf2"
	var blue := "182e59"
	var mint := "7abeb3"
	var slate := "47747c"
	var v_a := Vector3(11.3,15.9,-4.77)
	var v_z := Vector3(-8.12,15.9,-6.26)
	var v_e := Vector3(-11.3,15.9,-4.43)
	var v_f := Vector3(-7.07,13.73,-5.42)
	var v_g := Vector3(-0.37,10.43,-4.46)
	var v_h := Vector3(2.76,10.67,-4.22)
	var v_i := Vector3(6.48,8.19,-2.88)
	var v_j := Vector3(11.3,5.41,-1.15)
	var v_k := Vector3(11.3,2.44,-.64)
	var v_l := Vector3(7.48,2.49,-.71)
	var v_m := Vector3(4.22,5.47,-3.68)
	var v_n := Vector3(-0.72,5.94,-3.04)
	var v_o := Vector3(-1.89,10.04,-4.19)
	var v_p := Vector3(6.38,0,-.64)
	var v_q := Vector3(-2.64,3.08,-.71)
	var v_r := Vector3(-4.13,6.3,-1.71)
	var v_s := Vector3(-11.3,10.44,-4.22)
	var v_t := Vector3(-11.3,3.74,-.7)
	var v_u := Vector3(-11.3,0,-.62)
	var v_v := Vector3(-2.64,0,-.65)
	_panel([v_a,v_z,v_f,v_g,v_h],white,true)
	_badge(v_a,v_f,v_g)
	_panel([v_a,v_h,v_i,v_j],white,true)
	_panel([v_j,v_i,v_h,v_m,v_l,v_k],blue,true)
	_panel([v_h,v_g,v_o,v_n,v_m],blue,true)
	_panel([v_g,v_f,v_o],blue)
	_panel([v_f,v_z,v_e],blue)
	_panel([v_k,v_l,v_m,v_p,Vector3(11.3,0,-.64)],mint,true)
	_panel([v_p,v_m,v_n,v_q],mint,true)
	_panel([v_p,v_q,v_v],"346773",true)
	_panel([v_n,v_o,v_r,v_q],mint,true)
	_panel([v_o,v_f,v_e,v_s,v_r],slate,true)
	_panel([v_q,v_r,v_s,v_t],white,true)
	_panel([v_q,v_t,v_u,v_v],"95c6b7",true)
	_panel([v_a,v_j,v_k,Vector3(11.3,0,-.64),Vector3(11.3,0,3.1),Vector3(11.3,15.9,3.1)],slate)
	_panel([v_e,v_s,v_t,v_u,Vector3(-11.3,0,3.1),Vector3(-11.3,15.9,3.1)],blue)
	b.box(CRAG+Vector3(0,7.97,1.3),Vector3(22.56,15.94,3.66),"678083",true,0,B.PANEL)
	b.box(CRAG+Vector3(0,2.62,-.54),Vector3(22.6,5.26,.57),"",true)
	# 面积较小的岩点仅在近处显示。
	var panel_mesh := MeshInstance3D.new()
	panel_mesh.mesh=boards.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://sports_cliff.gdshader")
	panel_mesh.material_override=mat
	panel_mesh.name="难度训练壁"
	panel_mesh.visibility_range_end=438.
	b.node.add_child(panel_mesh)
	b.box(CRAG+Vector3(0,.019,-4.42),Vector3(24.,.102,7.8),"4a766f",false,0,B.RUBBER)
	b.box(CRAG+Vector3(0,16.78,-1.91),Vector3(25.15,.22,11.07),"d6e5db",false,0,B.METAL)
	for x in range(-12,13,2):
		var pole := CRAG+Vector3(x*.943,15.9,-5.56)
		b.tube(pole,pole+Vector3.UP*.82,.073,"516462")
		b.tube(pole,pole+Vector3(0,.79,-1.76),.063,"81918d")
		detail.beam(pole+Vector3.UP*.67,pole+Vector3.UP*.67+Vector3.BACK*8.61,.067,WHITE)
	for lane in 4:
		var anchor:=CRAG+Vector3(-8.1+lane*5.21,16.55,-6.94)
		b.globe(anchor,Vector3(.196,.31,.196),"354f61")
		detail.beam(anchor,anchor+Vector3(.756,-16.33,.62),.022,"71755b")
		detail.beam(anchor,anchor+Vector3(-.271,-16.33,.48),.022,"b9a466")
	# 东侧速度道、后侧攀石垫与采光训练间的尺寸和相对朝向按可用空地估计。
	for i in 4:
		var lane:=CRAG+Vector3(12.26,7.88,-5.3+3.12*i)
		var rot := Basis(Vector3.BACK,-.087)
		b.block(lane,Vector3(.37,15.8,3.089),"d4e2da" if i%2 else "d2dadb",true,rot,B.PANEL)
		b.box(lane+Vector3(-.48,.0,.0),Vector3(1.26,15.77,3.11),"507371",true,0,B.METAL)
		b.box(lane+Vector3(1.,8.29,.0),Vector3(3.21,.176,3.123),WHITE,false,0,B.METAL)
		for j in 28:
			var point:Vector3=lane+rot*Vector3(.235,-7.3+j*.531,.42*sin(.41*j)+.403*cos(2.76*j))
			_hold(point,Vector3.RIGHT,.194,"be3423" if i%2 else "d34631")
		detail.beam(lane+Vector3(2.,8.12,0),lane+Vector3(.74,-7.81,.0),.028,"394842")
	b.box(CRAG+Vector3(15.24,.1,0),Vector3(4.9,.238,12.8),"597da0",false,0,B.RUBBER)
	b.box(CRAG+Vector3(-2.,.23,6.33),Vector3(8.,.5,6.),"4389a4",true,0,B.RUBBER)
	for k in 36:
		var at := CRAG+Vector3(rng.randf_range(-5.8,1.92),rng.randf_range(.81,4.23),3.16)
		_hold(at,Vector3.BACK,.165,"d2953a" if k%3 else "924733")
	var room:=Vector3(251.7,.0,113.8)
	b.box(room+Vector3.UP*1.84,Vector3(12.69,3.68,8.83),"345267",true,0,B.METAL)
	b.box(room+Vector3.UP*3.77,Vector3(13.11,.125,9.31),"aabcb6",false,0,B.METAL)
	for side in [-1.,1.]:
		var yaw := PI if side<0 else 0.
		for k in 8:
			var at := room+Vector3((k-3.5)*1.573,1.91,side*4.48)
			b.box(at,Vector3(1.51,3.13,.08),"7ba5bc",false,yaw,B.GLASS)
		for k in 6:
			var at:=room+Vector3(6.38*side,1.91,(k-2.5)*1.446)
			b.box(at,Vector3(1.38,3.13,.08),"7ba5bc",false,side*PI/2,B.GLASS)
	_fence(Vector2(156.94,101.34),Vector2(197.83,101.34),3.1)
	_fence(Vector2(203.46,101.34),Vector2(236.35,101.34),3.1)
	_fence(Vector2(242.01,101.34),Vector2(279.78,101.34),3.1)
	_nets("攀岩训练区",163.)
	for i in 4:
		for j in 2:
			var at:=Vector3(275-86*j-4.54*i,1.58,101.24)
			b.box(at,Vector3(2.18,2.65,.05),"2b729f")
			b.sign3d(["无畏攀登","不忘初心"][j][i],at-Vector3.BACK*.051,1.52,PI,WHITE)


func _training():
	# 从摇篮路可见的蓝黄引体架、平梯和双杠。
	for row in [-90.,-94.7]:
		for i in 3:
			var x:=183.66+i*10.93
			for j in 5:
				var p:=Vector3(x+1.946*j,0,row)
				var h:=2.26 if j%2 else 2.61
				b.tube(p,p+Vector3.UP*2.81,.124,BLUE)
				b.tube(p,p+Vector3.UP*.147,.198,"284c62")
				b.box(p+Vector3.UP*1.27,Vector3(.13,2.54,.13),"",true)
				if j==4: continue
				b.tube(p+Vector3.UP*h,p+Vector3(1.946,h,0),.05,"e6b638")
				for side in [0.,1.]:
					var at:=p+Vector3(1.946*side,h,0)
					detail.tube(at-Vector3.UP*.057,at+Vector3.UP*.057,.164,"e8bb25")
	for i in 6:
		var p := Vector3(238.7+5.55*i,0,-93.2)
		for side in [-1.,1.]:
			var base:=p+Vector3(side*.41,0,-2.1)
			var h:=2.73 if i%2 else 1.46
			for d in [0.,4.2]:
				var column:Vector3=base+Vector3.BACK*d
				b.tube(column,column+Vector3.UP*h,.113,BLUE)
				b.box(column+Vector3.UP*h*.5,Vector3(.12,h,.12),"",true)
			b.tube(base+Vector3.UP*h,base+Vector3(0,h,4.2),.074,"e8b435")
		if i%2:
			for k in 13:
				var rung:=p+Vector3(0,2.71,-1.926+k*.321)
				b.tube(rung-Vector3.RIGHT*.41,rung+Vector3.RIGHT*.41,.048,"e6b738")
	# 蓝色拓展器械与中部软索。
	for i in 4:
		var x:=266.72+2.25*i
		for z in [106.6,112.8]:
			var p:=Vector3(x,0,z)
			b.tube(p,p+Vector3.UP*9.74,.18,BLUE)
			b.box(p+Vector3.UP*4.83,Vector3(.18,9.66,.18),"",true)
			b.tube(p+Vector3.UP*9.51,p+Vector3.RIGHT*2.45+Vector3.UP*9.51,.133,BLUE)
		b.tube(Vector3(x,9.68,106.51),Vector3(x,9.68,112.91),.145,BLUE)
		b.tube(Vector3(x,9.68,106.51),Vector3(x,7.45,112.91),.085,BLUE)
		var rope:=Vector3(x,9.65,109.52)
		b.tube(rope,rope+Vector3.DOWN*9.08,.052,"b09361",B.WOOD)


# 模压座椅的前唇、中心凹座、低靠背与两侧翘边。
func _seat_shell() -> ArrayMesh:
	var geometry:=SurfaceTool.new()
	geometry.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile := [Vector2(.212,.016),Vector2(.226,.074),Vector2(.182,.115),Vector2(-.056,.068),
		Vector2(-.14,.09),Vector2(-.189,.216),Vector2(-.218,.212),Vector2(-.168,.026)]
	var prev := PackedVector3Array()
	for cross in [-1.,-.83,0.,.83,1.]:
		var ring := PackedVector3Array()
		for k in profile.size():
			var xy:Vector2=profile[k]
			var edge:=pow(absf(cross),4.)
			var y:float=xy.y+(.034*edge if k in [2,3,4] else -.015*edge)
			ring.append(Vector3(xy.x*(1.-edge*.084),y,.237*cross))
		if not prev.is_empty():
			for k in range(1,ring.size()):
				for pt in [prev[k-1],ring[k-1],prev[k],prev[k],ring[k-1],ring[k]]:
					geometry.add_vertex(pt)
		prev=ring
	geometry.generate_normals()
	geometry.index()
	var mesh:=geometry.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.49
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0,mat)
	return mesh

func _chairs(points: PackedVector3Array, color: String):
	var group:=MultiMesh.new()
	group.transform_format=MultiMesh.TRANSFORM_3D
	group.use_colors=true
	group.mesh=seat_shell
	group.instance_count=points.size()
	var paint:=Color(color).srgb_to_linear()
	for i in points.size():
		group.set_instance_transform(i,Transform3D(Basis.IDENTITY,points[i]))
		var c:=paint*(.954+.091*absf(sin(i*14.1)))
		c.a=1.
		group.set_instance_color(i,c)
	var item:=MultiMeshInstance3D.new()
	item.multimesh=group
	item.name="分区座椅"
	item.visibility_range_end=115.
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.node.add_child(item)


# 体育场南面的林带在跑道和看台视角中构成近景，并遮住紧邻校界的城市体块。
func _trees():
	var trees := {0:[],3:[],4:[]}
	for i in 18:
		var p:=Vector3(161.8+7.*i,0,119.49)
		if p.x>203. and p.x<236.: continue
		_add_tree(trees,p,0 if i%3 else 3,1.23)
	for i in 6:
		_add_tree(trees,Vector3(160.+i*6.99,0,106.73),0,1.12)
	for x in [204.,242.,261.]:
		_add_tree(trees,Vector3(x,0,111.83),0,1.24)
	# 排球场和操场东沿与教五楼步道之间为窄绿带，入口处留空。
	for span in [[-99.5,-83.1],[-75.4,-41.67],[-33.2,-20.17],[-11.56,30.42],[39.75,68.8]]:
		var n:=floori((span[1]-span[0])/6.)
		var z:float=(span[0]+span[1])*.5
		b.box(Vector3(385.,.005,z),Vector3(3.65,.064,span[1]-span[0]),"879553",false,0,B.GRASS)
		for i in n:
			_add_tree(trees,Vector3(385.3,0,span[0]+3.+6.*i),0,.916)
		for i in floori((span[1]-span[0])/.94):
			_add_tree(trees,Vector3(383.89,0,span[0]+.47+.94*i),4,.69)
	preload("res://trees.gd").plant(b.node,trees)

func _add_tree(trees:Dictionary, p: Vector3, kind:int, scale_factor:float):
	var basis := Basis(Vector3.UP,rng.randf_range(-PI,PI))
	basis=basis.scaled(Vector3.ONE*scale_factor*rng.randf_range(.95,1.08))
	trees[kind].append(Transform3D(basis,p))
	if kind!=4:
		b.box(p+Vector3.UP*1.4,Vector3(.426,2.8,.426),"",true)



# 以校名缩写和山形线条简化岩壁顶部的标记。
func _badge(a:Vector3,c:Vector3,d:Vector3):
	var normal := (d-a).cross(c-a).normalized()
	var plane := Plane(normal,a)
	var hit = plane.intersects_ray(Vector3(-3.23,13.81,-16.),Vector3.BACK)
	if hit==null: return
	var base := Transform3D(Basis.looking_at(-normal,Vector3.UP),CRAG+hit+normal*.075)
	var ink := "1e3b66"
	b.tube(base.origin,base.origin+normal*.043,2.34,ink,0)
	b.tube(base.origin+normal*.043,base.origin+normal*.068,1.91,"e5edee",0)
	var stamp:Label3D=b.sign3d("CUGB",base*Vector3(0,.445,.083),.389,0,ink)
	stamp.basis=base.basis
	var peaks := [Vector3(-.636,-.336,.086),Vector3(-.22,.189,.086),Vector3(.131,-.225,.086),
		Vector3(.405,.018,.086),Vector3(.684,-.366,.086),Vector3(-.636,-.336,.086)]
	for i in 5:
		b.tube(base*peaks[i],base*peaks[i+1],.074,ink,0)
