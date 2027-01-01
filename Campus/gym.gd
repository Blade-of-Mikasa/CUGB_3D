extends RefCounted
## 学院路体育馆。以现有建筑中心作为局部原点，东西长约 126.5 m，北为 -Z。
const B = preload("res://batch.gd")
const FLOOR := .52
const LOBBY := 5.02
const UPPER := 9.55
const BALL := 27.9
const POOL := Vector3(-34.58,.627,1.06)
const STEEL := "889297"
const WHITE := "f1f0e5"
const SILVER := "d5d7d3"
const TRIM := "404b51"
const STONE := "414449"
const IVORY := "e5e2d8"
const NAVY := "153a69"
const BLUE := "32628d"
const AZURE := "3288a8"
const INK := "193447"

# 用相机所在区域开关室内的渲染和局部灯光。碰撞几何始终保留。
class Venue extends Node3D:
	var indoors := []
	var last := Vector3.INF
	var window:ShaderMaterial
	var dusk:=-1.

	func _process(_delta):
		var camera:=get_viewport().get_camera_3d()
		if not camera: return
		var p=to_local(camera.global_position)
		if p.length_squared()<6100. and not B.meshes.is_empty():
			var param=B.meshes[0].material.get_shader_parameter("twilight")
			var t:=float(param) if param!=null else 0.
			if absf(dusk-t)>.002:
				dusk=t
				window.set_shader_parameter("twilight",t)
		if last.distance_squared_to(p)<.36:return
		last=p
		for item in indoors:
			item[0].visible=item[1].has_point(p)

var venue := Venue.new()
var shell
var trim
var common
var arena
var pool
var upper
var alpha := StandardMaterial3D.new()
var clear_panels := SurfaceTool.new()
var lights := {}
var seat_mesh: ArrayMesh
var penumbra:={}
var windows:={}

static func build(parent:Node, a:Dictionary):
	var g:=new()
	g.venue.name=a.name
	g.venue.position=a.pos
	g.venue.rotation.y=a.turn
	parent.add_child(g.venue)
	g.shell=B.new(g.venue,"金属围护")
	g.trim=B.new(g.venue,"外立面饰件")
	g.common=g._zone("门厅与环廊",AABB(Vector3(-90,-5,-68),Vector3(180,36,124)),2)
	g.arena=g._zone("篮球馆与看台",AABB(Vector3(-13,-4,-37),Vector3(79,29,69)),4)
	g.pool=g._zone("游泳馆",AABB(Vector3(-69,-3,-30),Vector3(76,10,60)),8)
	g.upper=g._zone("羽毛球馆",AABB(Vector3(-69,7.8,-30),Vector3(75,16,60)),16)
	g.alpha.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	g.alpha.cull_mode=BaseMaterial3D.CULL_DISABLED
	g.alpha.albedo_color=Color(.27,.51,.58,.26)
	g.alpha.metallic=.27
	g.alpha.roughness=.16
	g.clear_panels.begin(Mesh.PRIMITIVE_TRIANGLES)
	g._envelope()
	g._plant_room()
	g._doors()
	g._halls()
	g._arrival()
	g._basketball()
	g._tunnel()
	g._swimming()
	g._badminton()
	g._store_glass(g.common)
	g._finish_detail()
	g.shell.flush_tiles(60.,490.)
	g.trim.flush_tiles(40.,131.)
	for part in [g.common,g.arena,g.pool,g.upper]:
		part.flush_tiles(32.,127.)
		for child in part.node.get_children():
			if child is GeometryInstance3D:
				child.layers=g.lights[part]

func _zone(title:String, limits:AABB, mask:int):
	var group:=B.new(venue,title)
	venue.indoors.append([group.node,limits])
	lights[group]=mask
	return group

func _light(group,at:Vector3,energy:float,radius:float,tint:="fff6dc"):
	var lamp:=OmniLight3D.new()
	lamp.light_color=Color(tint)
	lamp.light_energy=energy*(.65 if group==arena else .76)
	lamp.light_cull_mask=lights[group]
	lamp.omni_range=radius
	lamp.omni_attenuation=.78
	lamp.light_specular=.19
	lamp.position=at
	group.node.add_child(lamp)

func _glass(at:Vector3,w:float,h:float,yaw:=0.):
	var dx=Vector3.RIGHT.rotated(Vector3.UP,yaw)*w*.5
	var dy:=Vector3.UP*h*.5
	var n:=Vector3.BACK.rotated(Vector3.UP,yaw)
	for p in [at-dx-dy,at-dx+dy,at+dx+dy,at-dx-dy,at+dx+dy,at+dx-dy]:
		clear_panels.set_normal(n)
		clear_panels.add_vertex(p)

func _store_glass(group):
	var panels:=MeshInstance3D.new()
	panels.name="门厅玻璃"
	panels.mesh=clear_panels.commit()
	panels.material_override=alpha
	panels.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group.node.add_child(panels)
	clear_panels=SurfaceTool.new()
	clear_panels.begin(Mesh.PRIMITIVE_TRIANGLES)

func _flight(group, a:Vector3, c:Vector3, width:float, n:int, railing:=true):
	var run:=c-a
	var horizontal:=Vector3(run.x,0,run.z)
	var yaw:=-atan2(run.z,run.x)
	var step:=horizontal.length()/n
	var rise:=run.y/n
	var frame:=Basis(Vector3.UP,yaw)
	var pitch:=frame*Basis(Vector3.BACK,atan2(run.y,horizontal.length()))
	group.block((a+c)*.5-pitch.y*.041,Vector3(run.length()+.188,.104,width),"",true,pitch)
	for i in n:
		var mid=a+run*((i+.5)/n)
		group.box(mid-Vector3.UP*.08,Vector3(step+.001,rise+.16,width),"b0b2ac",false,yaw,B.CEMENT)
		group.box(mid+Vector3.UP*(rise*.5-.018),Vector3(step+.023,.046,width),"c9c9bd",false,yaw,B.GRANITE)
		group.box(mid+Vector3.UP*(rise*.5+.008)-frame.x*(step*.5-.037),Vector3(.03,.009,width-.083),"6d726a",false,yaw)
		if railing and i%4==0:
			for s in [-1.,1.]:
				var p:Vector3=mid+frame.z*s*(width*.5-.086)
				group.tube(p,p+Vector3.UP*.991,.047,STEEL)
	if railing:
		for s in [-1.,1.]:
			var side:Vector3=frame.z*s*(width*.5-.086)
			for y in [.47,.984]:
				var offset:Vector3=side+Vector3.UP*y
				group.tube(a+offset,c+offset,.059,SILVER)
			group.beam(a+side+Vector3.UP*.47,c+side+Vector3.UP*.47,.1,"",true)

func _rail(group,a:Vector3,c:Vector3):
	var count:=ceili(a.distance_to(c)/1.42)
	for k in count+1:
		var p=a.lerp(c,k/float(count))
		group.tube(p,p+Vector3.UP*1.12,.057,STEEL)
	for y in [.17,.51,.83,1.12]:
		group.tube(a+Vector3.UP*y,c+Vector3.UP*y,.055,SILVER)
	group.beam(a+Vector3.UP*.61,c+Vector3.UP*.61,.131,"",true)

# 区间板。横向开口拆为相邻实体墙，楼梯洞与站台边缘同理。
func _slab(group,x0:float,x1:float,z0:float,z1:float,top:float,style:=B.PORCELAIN,tint:="d3cfc6",thickness:=.203):
	group.box(Vector3((x0+x1)*.5,top-thickness*.5,(z0+z1)*.5),Vector3(x1-x0,thickness,z1-z0),tint,true,0,style)

func _wall(group,z:float,x0:float,x1:float,low:float,high:float,tint:=IVORY,style:=B.PLASTER,side:=false,thickness:=.234):
	var at=Vector3((x0+x1)*.5,(low+high)*.5,z)
	if side:at=Vector3(z,at.y,at.x)
	group.box(at,Vector3(x1-x0,high-low,thickness),tint,true,PI*.5 if side else 0.,style)


# 从磊园看向东立面，玻璃幕墙向上外倾，铝板经圆角连续包到屋面。
func _envelope():
	_wall(shell,-62.97,-28.61,28.61,0,19.6,SILVER,B.PANEL,true,.38)
	_wall(shell,28.61,-63.,-.57,0,19.66,"bec6c3",B.PANEL)
	_wall(shell,-28.61,-63.,-11.48,0,4.93,STONE,B.SLATE)
	_wall(shell,-28.61,1.48,37.32,0,4.96,STONE,B.SLATE)
	_wall(shell,-28.61,-63.,1.46,4.93,19.67,"c4c8c9",B.PANEL)
	_wall(shell,1.247,-28.49,28.49,16.52,19.727,SILVER,B.PANEL,true,.432)
	shell.box(Vector3(-31.01,19.81,0),Vector3(64.12,.28,58.01),SILVER,true,0,B.METAL)
	for side in [-1.,1.]:
		var yaw:=PI if side<0 else 0.
		for col in 8:
			var x := -58.84+7.53*col
			var point:=Vector3(x,5.99,side*28.795)
			for offset in [.0,6.54]:
				shell.box(point+Vector3.UP*offset,Vector3(6.8,1.62,.07),"577078",false,yaw,B.GLASS)
				for k in range(-3,4):
					trim.box(point+Vector3(k*.956,offset,.064*side),Vector3(.056,1.68,.077),SILVER)
			shell.box(Vector3(x-3.76,11.68,side*28.83),Vector3(.43,14.52,.33),"dadbd6",false,0,B.METAL)
			if col<4:
				for k in 23:
					trim.block(Vector3(x,3.16+k*.293,side*29.1),Vector3(7.3,.093,.25),"c2c5c1",false,Basis(Vector3.RIGHT,.243*side),B.METAL)
			if col<6:
				shell.box(Vector3(x,16.77,side*28.8),Vector3(5.6,1.41,.13),"566872",false,yaw,B.WINDOW)
		shell.box(Vector3(-31.36,19.72,side*28.79),Vector3(63.31,.34,.44),WHITE,false,0,B.METAL)
	# 西侧临路的游泳馆窗与三楼高窗。
	for k in 7:
		var z := -23.46+k*7.77
		for y in [4.14,15.98]:
			shell.box(Vector3(-63.2,y,z),Vector3(6.46,3.38 if y<8 else 1.83,.051),"69838c",false,-PI/2,B.WINDOW)
		shell.box(Vector3(-63.18,10.1,z-3.66),Vector3(.28,18.86,.51),SILVER,false,0,B.METAL)
	# 端墙板逐条沿着圆顶截面封闭，避免矩形屋顶穿过弧线。
	var section: Array[Vector2] = []
	for j in 21:
		var t:=j/20.
		section.append(Vector2(-1.+57.*t,16.35+5.25*sin(t*PI*.5)+1.04*sin(t*PI)))
	for j in range(1,13):
		var a:=j*PI/24.
		section.append(Vector2(56.+6.8*sin(a),14.8+6.8*cos(a)))
	for j in range(1,9):
		var t:=j*.125
		section.append(Vector2(62.8-4.1*pow(t,1.41),14.8-14.8*t))
	var skin:=SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(1,section.size()):
		var p:=section[j-1]
		var q:=section[j]
		var d:=q-p
		var c:=(q+p)*.5
		var center:=Vector3(c.x,c.y,0)
		var rot:=Basis(Vector3.BACK,d.angle())
		if j<=32:
			shell.block(center,Vector3(d.length()+.033,.21,57.3),"d1d6d5",true,rot,B.METAL)
			var n:=ceili(d.length()/.32)
			for k in n:
				var mid=center+rot.y*.147+rot.x*d.length()*((k+.5)/n-.5)
				trim.block(mid,Vector3(.062,.09,57.34),"9da8ad",false,rot,B.METAL)
		else:
			var lean:=Basis(Vector3.UP,PI*.5)*Basis(Vector3.RIGHT,atan2(-d.x,-d.y))
			shell.block(center-rot.y*.143,Vector3(d.length()+.041,.23,57.16),"25404a",true,rot)
			for bay in 7:
				var at=center+Vector3.BACK*(bay-3)*8.16
				shell.block(at,Vector3(8.16,d.length()+.014,.044),"3b5b68",false,lean,B.GLASS)
				trim.block(at+rot.y*.065+rot.x*d.length()*.5,Vector3(.058,.068,8.16),TRIM,false,rot,B.METAL)
				for k in range(-2,3):
					trim.block(at+rot.y*.067+Vector3.BACK*k*1.361,Vector3(d.length()+.045,.072,.063),TRIM,false,rot,B.METAL)
		if j>15:
			for rib in 8:
				var at=center+rot.y*.197+Vector3.BACK*(rib-3.5)*8.16
				shell.block(at,Vector3(d.length()+.116,.36,.649),"dadcd7",false,rot,B.METAL)
		# 两片山墙的下部为门厅，北面楼梯处留出豁口。
		for s in [-1.,1.]:
			if j>32 and p.y<.01:continue
			var anchor:=Vector2(50.43,13.37)
			_panel(skin,anchor,p,q,28.54*s)
	for s in [-1.,1.]:
		_panel(skin,Vector2(50.43,13.37),Vector2(58.7,0),Vector2(50.43,0),28.54*s)
		_panel(skin,Vector2(50.43,13.37),Vector2(-1.,13.37),section[0],28.54*s)
		for x in [52.6,55.61]:
			shell.box(Vector3(x,11.13,28.75*s),Vector3(.83,3.56,.043),"354c56",false,0. if s>0. else PI,B.GLASS)
	_store_skin(skin)
	_wall(shell,28.5,-1.,50.5,0,13.38,"adbac0",B.PANEL)
	_wall(shell,28.5,50.5,58.7,0,13.38,"adbac0",B.PANEL)
	_wall(shell,-28.5,50.5,58.7,0,13.38,"adbac0",B.PANEL)
	_wall(shell,-28.5,-1.,1.49,4.93,13.38,"adbac0",B.PANEL)
	_wall(shell,-28.54,37.32,38.95,0,13.38,"a8aeb0",B.PANEL)
	# 二层北大厅一排浅弧的深色玻璃与竖向遮阳翼。
	for bay in 6:
		var x := 4.53+bay*5.93
		var z := -28.49-.421*sin((bay+.5)*PI/6.)
		var mid=Vector3(x,8.995,z)
		shell.box(mid,Vector3(6.06,8.011,.135),"364948",true)
		shell.box(mid-Vector3.BACK*.108,Vector3(5.955,7.91,.054),"4e7177",false,PI,B.GLASS)
		shell.box(mid+Vector3(-2.92,0,-.19),Vector3(.172,8.2,.47),SILVER,false,0,B.METAL)
		for k in [-2.,-1.,0.,1.,2.]:
			trim.box(mid+Vector3(0,k*1.37,-.15),Vector3(5.91,.055,.075),TRIM)
		for k in [-1,0,1]:
			trim.box(mid+Vector3(k*1.47,0,-.155),Vector3(.053,7.86,.073),TRIM)
		shell.box(mid+Vector3(0,4.224,-.19),Vector3(6.023,.481,.88),SILVER,false,0,B.METAL)
	for k in 8:
		shell.box(Vector3(4.38+4.19*k,2.35,-28.77),Vector3(3.6,3.22,.046),"485b5f",false,PI,B.GLASS)

func _panel(st:SurfaceTool,a:Vector2,c:Vector2,d:Vector2,z:float):
	if absf((c-a).cross(d-a))<.0001: return
	var sign_z:=signf(z)
	var order:=[a,c,d] if (c-a).cross(d-a)*sign_z<0 else [a,d,c]
	for p in order:
		st.set_normal(Vector3.BACK*sign_z)
		st.set_uv(p)
		st.add_vertex(Vector3(p.x,p.y,z))

func _store_skin(st:SurfaceTool):
	var front:=MeshInstance3D.new()
	front.name="银色山墙"
	front.mesh=st.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://gym_skin.gdshader")
	front.material_override=mat
	front.visibility_range_end=475.
	shell.node.add_child(front)






# 一层石材门廊、二层观众入场梯。主门中部敞开，两侧保留框扇与门把手。
func _doors():
	var z := -25.31
	_wall(shell,-11.52,-28.65,z,0,4.92,STONE,B.SLATE,true)
	_wall(shell,1.53,-28.65,z,0,4.92,STONE,B.SLATE,true)
	_wall(shell,-28.65,-11.54,1.53,4.09,5.49,STONE,B.SLATE)
	_wall(shell,z,-11.54,-8.1,FLOOR,4.53,INK)
	_wall(shell,z,-1.9,1.53,FLOOR,4.53,INK)
	_wall(shell,z,-8.1,-1.9,3.6,4.56,TRIM)
	_slab(shell,-11.6,1.55,-29.62,z,FLOOR,B.GRANITE,"bfbbb0",.51)
	_flight(shell,Vector3(-5.,0,-31.29),Vector3(-5.,FLOOR,-29.736),12.85,3,false)
	for s in [-1.,1.]:
		var frame:=Vector3(-5.+s*3.07,2.07,z)
		trim.box(frame,Vector3(.133,3.15,.18),SILVER,false,0,B.METAL)
		var leaf=frame-Vector3.RIGHT*s*.54
		_glass(leaf,1.04,3.01)
		trim.box(leaf-Vector3.RIGHT*s*.55,Vector3(.094,3.15,.084),SILVER,false,0,B.METAL)
		shell.box(leaf,Vector3(1.06,3.11,.074),"",true)
		for h in [.65,1.58,3.526]:
			trim.box(Vector3(leaf.x,h,z),Vector3(1.11,.095,.093),SILVER,false,0,B.METAL)
		_handle(leaf+Vector3(-s*.295,-.28,-.146))
		for k in 3:
			_poster(Vector3(-5+s*(3.66+1.03*k),.541,z-.615),1.03,k)
		var window:=Vector3(-5.+s*8.27,2.41,-28.78)
		shell.box(window,Vector3(1.42,2.1,.057),"93acb9",false,PI,B.WINDOW)
		for k in 3:
			var lamp:=Vector3(-5.+s*(1.+1.97*k),4.51,-27.27)
			shell.tube(lamp,lamp+Vector3.UP*.065,.162,"fff4dc",B.LAMP)
	trim.box(Vector3(-5.,3.545,z-.172),Vector3(6.56,.173,.412),SILVER,false,0,B.METAL)
	shell.box(Vector3(-5.,4.715,-27.),Vector3(12.96,.41,3.61),TRIM)
	shell.sign3d("体 育 馆",Vector3(-5,4.638,-28.87),.49,PI,WHITE)
	for x in range(-15,0):
		var at=Vector3(-15.+x*.5,.0,-31.14)
		trim.tube(at+Vector3.FORWARD*.87,at+Vector3(0,.64,-.5),.037,STEEL)
		trim.tube(at+Vector3(0,.64,-.5),at+Vector3(0,.64,.23),.037,STEEL)
		trim.tube(at+Vector3(0,.64,.23),at+Vector3.BACK*.61,.037,STEEL)
	for side in [-1.,1.]:
		var x:float=side*1.57-12.44
		shell.box(Vector3(x,.47,-31.9),Vector3(.64,.92,.62),"364142",true)
		trim.box(Vector3(x,.99,-31.9),Vector3(.71,.091,.69),STEEL)
		trim.box(Vector3(x,.673,-32.22),Vector3(.414,.132,.024),"29778f")
	_stair_lobby()

func _poster(p:Vector3,width:float,index:int):
	trim.box(p+Vector3.UP*1.13,Vector3(width-.03,2.22,.092),"404343")
	trim.box(p+Vector3(0,1.13,-.055),Vector3(width-.088,2.16,.02),"ebe8da")
	var title:String=["开放时间","入馆须知","场馆导览"][index]
	trim.box(p+Vector3(0,1.99,-.071),Vector3(width-.115,.273,.016),BLUE)
	trim.sign3d(title,p+Vector3(0,1.99,-.088),.15,PI,WHITE)
	for j in 3:
		trim.box(p+Vector3(.18,1.708-.47*j,-.076),Vector3(.405,.07,.019),BLUE)
		for i in 4:
			trim.box(p+Vector3(0,1.617-.47*j-.07*i,-.076),Vector3(.692-i*.03,.023,.019),"777871")
	for s in [-1.,1.]:
		trim.box(p+Vector3(s*.398,.055,0),Vector3(.084,.084,.59),STEEL)

func _handle(p:Vector3):
	trim.tube(p-Vector3.UP*.404,p+Vector3.UP*.404,.036,SILVER)
	for s in [-1.,1.]:
		var peg=p+Vector3.UP*s*.336
		trim.tube(peg,peg+Vector3.BACK*.148,.034,SILVER)

func _stair_lobby():
	# 玻璃窗带东端的外梯退入屋檐，下部落在建筑红线北侧约 3 m。
	var top := Vector3(44.62,LOBBY,-23.32)
	var low := Vector3(44.62,.0,-33.43)
	for s in [-1.,1.]:
		var offset=Vector3.RIGHT*1.337*s
		_flight(shell,low+offset,top+offset,2.62,30)
		var dx=3.047*s
		var at=low+Vector3.RIGHT*dx
		var end=top+Vector3.RIGHT*dx
		for j in 15:
			var mid=at.lerp(end,(j+.5)/15.)
			shell.box(Vector3(mid.x,(mid.y+1.03)*.5,mid.z),Vector3(.61,mid.y+1.03,.704),"999c96",true,0,B.GRANITE)
		shell.beam(at+Vector3.UP*1.132,end+Vector3.UP*1.132,.123,SILVER)
		for k in 3:
			var frame:=Vector3(44.62+s*(1.51+k*.771),LOBBY+1.47,-21.82)
			shell.box(frame,Vector3(.094,2.92,.17),SILVER,true,0,B.METAL)
	_wall(shell,39.89,-28.61,-21.01,0,13.39,"98a19e",B.PANEL,true,2.01)
	_wall(shell,49.09,-28.61,-21.01,0,13.39,"a6aaaa",B.PANEL,true,2.71)
	_wall(shell,-21.47,40.6,47.96,0,LOBBY,"b1b5b1",B.PANEL)
	shell.box(Vector3(44.28,10.718,-21.674),Vector3(7.36,5.46,.123),"759098",false,PI,B.GLASS)
	_wall(shell,-21.47,40.6,47.96,LOBBY+3.03,13.44,"527083",B.PANEL)
	_wall(shell,-28.58,38.23,50.44,12.28,13.38,"bbbcb4",B.PANEL)
	shell.box(Vector3(44.72,12.11,-25.35),Vector3(11.09,.265,7.38),"c4c4c0",false,0,B.METAL)
	_slab(shell,40.69,47.78,-23.218,-21.22,LOBBY,B.GRANITE)
	for s in [-1.,1.]:
		var x:float=44.62+s*2.36
		_glass(Vector3(x,6.54,-21.77),1.7,2.86)
		shell.box(Vector3(x,6.54,-21.77),Vector3(1.7,2.86,.069),"",true)
	trim.box(Vector3(44.62,8.03,-21.83),Vector3(6.31,.142,.16),SILVER,false,0,B.METAL)
	trim.sign3d("观 众 入 口",Vector3(44.62,8.56,-21.89),.374,PI)


func _halls():
	_slab(common,-62.79,58.34,-25.31,28.42,FLOOR)
	_slab(common,-62.79,-11.4,-28.51,-25.31,FLOOR)
	_slab(common,1.43,38.37,-28.51,-25.31,FLOOR)
	# 楼梯两侧保留贯通的北厅走道。二层与观众入口等高，三层通往羽毛球馆。
	for story in 2:
		var second:=story==1
		var low:=LOBBY if second else FLOOR
		var high:=UPPER if second else LOBBY
		var start:=-26.63 if second else -12.59
		var finish:=start-9.2
		var right:=1.28 if second else 38.91
		var back:=-17.98 if second else -18.07
		_slab(common,-62.79,right,-28.53,-24.12,high)
		_slab(common,-62.79,finish-.12,-24.12,back,high)
		_slab(common,start+.1,right,-24.12,back,high)
		_slab(common,finish-.12,start+.1,-20.01,back,high)
		_flight(common,Vector3(start,low,-22.06),Vector3(finish,high,-22.06),3.94,28)
		for z in [-24.07,-20.08]:
			_rail(common,Vector3(start+.118,high,z),Vector3(finish-.122,high,z))
		_rail(common,Vector3(start+.118,high,-24.07),Vector3(start+.118,high,-20.08))
		for x in [-60.,-48.,-37.6,-24.,-10.2,-.8]:
			var p=Vector3(x,(low+high)*.5,-24.629)
			common.box(p,Vector3(.564,high-low,.565),"a1a6a4",true,0,B.GRANITE)
			common.box(Vector3(x,low+.31,p.z),Vector3(.597,.62,.594),TRIM,false,0,B.METAL)
		for j in 15:
			var p=Vector3(-58.+j*4.,high-.265,-26.29)
			common.box(p,Vector3(1.62,.053,.288),"fff8df",false,0,B.LAMP)
			if j%3==1:_light(common,p-Vector3.UP*1.04,2.87,9.4)
		
	_slab(common,38.91,57.8,-21.22,-18.07,LOBBY)
	_slab(common,-62.79,1.28,-17.98,28.44,UPPER,B.ACOUSTIC)
	_slab(common,1.28,38.91,-28.52,-20.17,12.775,B.ACOUSTIC)
	_wall(common,-17.91,-62.79,-7.42,FLOOR,UPPER,IVORY)
	_wall(common,19.19,-62.79,-7.42,FLOOR,UPPER,IVORY)
	_wall(common,22.,-7.42,1.36,FLOOR,UPPER,IVORY)
	# 池区两侧开敞出入口。
	for span in [[-18.,-15.85],[-12.,12.75],[16.45,22.11]]:
		_wall(common,-7.47,span[0],span[1],FLOOR,UPPER,IVORY,B.PANEL,true)
	_wall(common,-7.47,-15.85,16.45,3.79,UPPER,IVORY,B.PANEL,true)
	for span in [[-18.1,-2.55],[2.55,22.]]:
		_wall(common,1.31,span[0],span[1],FLOOR,UPPER,IVORY,B.PANEL,true)
	_wall(common,1.31,-2.55,2.55,3.81,UPPER,IVORY,B.PANEL,true)
	for door in [[-7.47,-13.92,"游泳馆"],[-7.47,14.6,"游泳馆"],[1.31,0,"篮球馆"]]:
		var dir:=1. if door[0]<0 else -1.
		var p=Vector3(door[0],4.25,door[1])
		common.box(p+Vector3.RIGHT*dir*.156,Vector3(.124,.806,3.78),NAVY)
		common.sign3d(door[2],p+Vector3.RIGHT*dir*.24,.426,dir*PI/2)
		for side in [-1.,1.]:
			var pt:=Vector3(p.x,2.14,p.z+side*(1.886 if dir>0 else 2.49))
			common.box(pt,Vector3(.353,3.38,.142),TRIM,true,0,B.METAL)
	for i in 6:
		common.box(Vector3(-3.13,4.35,i*7.-16.39),Vector3(6.91,.057,.158),"f2eee4",false,0,B.LAMP)
		if i%2==0:_light(common,Vector3(-3.48,3.74,i*7.-15.02),3.39,11.8)
	_slab(common,-7.3,1.17,-18.19,22.36,4.63,B.ACOUSTIC)
	# 北厅内侧服务台。悬牌给出步行及楼梯方向，不占主入口中轴。
	var table:=Vector3(-.38,FLOOR,-17.9)
	_contact(common,table+Vector3.UP*.009,Vector2(1.52,5.76))
	common.box(table+Vector3.UP*.56,Vector3(1.43,1.12,5.65),"a87f57",true,0,B.BEECH)
	common.box(table+Vector3.UP*1.162,Vector3(1.63,.094,5.79),"cbc4b7",false,0,B.POLISHED)
	for s in [-1.,1.]:
		common.box(table+Vector3(.31,1.47,s*1.51),Vector3(.066,.411,.659),INK)
		common.box(table+Vector3(.28,1.3,s*1.51),Vector3(.22,.27,.06),TRIM)
	common.sign3d("服务台",table+Vector3(-.736,.627,0),.28,-PI/2)
	_sign(common,Vector3(-4.23,3.43,-18.69),"游泳馆    →     ·     篮球馆    ↑",5.3)
	_sign(common,Vector3(-8.617,3.727,-23.438),"看台   2F     ·    羽毛球馆   3F",4.22)
	for x in [6.,18.,30.]:
		_light(common,Vector3(x,3.8,-23.16),3.2,10.5)
		_light(common,Vector3(x,8.7,-23.54),3.6,10.5)
		for level in [4.71,11.47]:
			common.box(Vector3(x,level,-23.67),Vector3(6.33,.079,.228),"f7fbff",false,0,B.LAMP)
	# 二楼观众通道、主席台方向的照明与引导牌。
	_light(common,Vector3(43.42,8.11,-21.36),2.68,10.)
	common.sign3d("篮球馆  ·  观众席",Vector3(27.89,7.13,-20.49),.56,PI,NAVY)
	for x in [5.1,20.,35.4,51.67]:
		for s in [-1.]:
			var p=Vector3(x,FLOOR+1.37,s*20.296)
			common.box(p,Vector3(2.52,2.69,.093),"8a694a",false,0,B.BEECH)
			for i in [-1.,1.]:
				common.box(p+Vector3(i*.588,.29,-.085),Vector3(.598,.987,.065),"345464")
	# 前厅北墙挂板与座椅。
	for i in 4:
		var p=Vector3(-17.78-10.44*i,2.54,-18.125)
		common.box(p,Vector3(6.03,1.77,.117),NAVY)
		common.sign3d(["体 育 馆","攀 登 精 神","校 园 体 育","运 动 健 康"][i],p+Vector3(0,.18,-.082),.41,PI)
		common.box(p+Vector3(0,-.427,-.079),Vector3(4.36,.037,.023),"e1bc6b")
		_bench(common,p+Vector3(0,FLOOR-p.y,-.88),3.87)

func _sign(group,at:Vector3,text:String,length:float):
	group.box(at,Vector3(length,.586,.106),NAVY)
	group.sign3d(text,at+Vector3.FORWARD*.067,.269,PI)
	for s in [-1.,1.]:
		var p=at+Vector3.RIGHT*length*.39*s
		group.tube(p,p+Vector3.UP*1.05,.024,STEEL)

func _bench(group,p:Vector3,width:float):
	var offset:=.031 if group==pool or group==upper else .009
	_contact(group,p+Vector3.UP*offset,Vector2(width,.62))
	group.box(p+Vector3.UP*.281,Vector3(width,.504,.593),"",true)
	for i in 4:
		group.box(p+Vector3(0,.46,(i-1.5)*.133),Vector3(width,.055,.12),"b28964",false,0,B.BEECH)
	for s in [-1.,1.]:
		group.box(p+Vector3(width*.38*s,.213,0),Vector3(.109,.427,.461),TRIM,false,0,B.METAL)



func _seat_shell() -> ArrayMesh:
	var geometry:=SurfaceTool.new()
	geometry.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile := [Vector2(.212,.016),Vector2(.226,.074),Vector2(.182,.115),Vector2(-.056,.068),
		Vector2(-.14,.09),Vector2(-.189,.421),Vector2(-.228,.412),Vector2(-.168,.026)]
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
					var fade:float=.464+.5*smoothstep(.01,.19,pt.y)+.076*absf(pt.z)
					geometry.set_color(Color(fade,fade,fade,1.))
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

func _chairs(points: PackedVector3Array, color: String, yaw: float):
	var group:=MultiMesh.new()
	group.transform_format=MultiMesh.TRANSFORM_3D
	group.use_colors=true
	group.mesh=seat_mesh
	group.instance_count=points.size()
	var paint:=Color(color).srgb_to_linear()
	for i in points.size():
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,yaw),points[i]))
		var c:=paint*(.954+.091*absf(sin(i*14.1)))
		c.a=1.
		group.set_instance_color(i,c)
	var item:=MultiMeshInstance3D.new()
	item.multimesh=group
	item.name="分区座椅"
	item.visibility_range_end=115.
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arena.node.add_child(item)

# 球场漆线同木地板同一材质，避免远距离横向闪烁。
func _surface(group, caption:String, size:Vector2, center:Vector3, shader:Shader):
	var item:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=size
	var material:=ShaderMaterial.new()
	material.shader=shader
	if group==upper:material.set_shader_parameter("badminton",true)
	plane.material=material
	item.name=caption
	item.mesh=plane
	item.position=center
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group.node.add_child(item)

func _basketball():
	seat_mesh=_seat_shell()
	# 由中轴两侧固定看台围合，中央门洞保留球员通道。北端二层直达两侧前排。
	_wall(arena,20.11,1.51,54.54,FLOOR,16.42,"e3d1b2",B.PANEL)
	_wall(arena,-20.11,1.51,54.54,FLOOR,LOBBY,"e3d1b2",B.PANEL)
	for span in [[1.51,10.1],[15.94,39.86],[46.46,54.54]]:
		_wall(arena,-20.11,span[0],span[1],LOBBY,8.77,"e3d1b2",B.PANEL)
	_wall(arena,-20.11,1.51,54.54,8.77,16.42,"e3d1b2",B.PANEL)
	_wall(arena,1.431,-20.,20.,UPPER,16.52,"ccba9d",B.PANEL,true)
	_wall(arena,54.53,-20.,20.,FLOOR,16.52,"ccba9d",B.PANEL,true)
	_surface(arena,"篮球馆 · 枫木地板",Vector2(26.,40.),Vector3(BALL,.548,0),preload("res://gym_court.gdshader"))
	for s in [-1.,1.]:
		_hoop(s)
		_stands(s)
		_arena_end(s)
		var text=arena.sign3d("G E O S C I E N C E S",Vector3(BALL+5.175*s,.554,2.86*s),.563,0,"983b3c")
		text.rotation=Vector3(-PI/2,PI/2*s,0.)
	_arena_roof()

func _stands(s:float):
	var yaw:=PI if s>0 else 0.
	var front:=BALL+s*11.98
	var back:=BALL+s*26.39
	var high:=LOBBY+16*.391
	var begin:=BALL+s*14.24
	var finish:=begin+s*16*.665
	_slab(arena,minf(front,back),maxf(front,back),-18.07,19.98,LOBBY,B.CEMENT,"d6d3c8",.49)
	_rail(arena,Vector3(front,LOBBY,-19.96),Vector3(front,LOBBY,19.95))
	# 分区座椅按行实例化，仅为基座和踏步创建连续碰撞。
	for block in [[-18.04,-7.5,"8282ac"],[-5.87,5.87,"9e252c"],[7.5,18.04,"8282ac"]]:
		var seats:=PackedVector3Array()
		var width:float=block[1]-block[0]
		var z:float=(block[0]+block[1])*.5
		var count:=floori(width/.507)
		for row in 16:
			var x:=begin+s*(row+.5)*.665
			var y:=LOBBY+(row+1)*.391
			arena.box(Vector3(x,(LOBBY+y)*.5,z),Vector3(.665,y-LOBBY,width),"a2998d",true,0,B.CEMENT)
			arena.box(Vector3(x,y+.093,z),Vector3(.272,.186,width-.091),"4a4850")
			for i in count:
				seats.append(Vector3(x-.06*s,y+.19,z+((i+.5)/count-.5)*width))
		_chairs(seats,block[2],yaw)
	_contact(arena,Vector3(begin,LOBBY+.006,0.),Vector2(.143,35.8),.44,.38)
	var rear:=finish+s*.11
	_slab(arena,minf(rear,back),maxf(rear,back),-18.05,18.05,high,B.CEMENT,"aea99a",high-LOBBY)
	for h in [-1.,1.]:
		var z:float=h*6.686
		_flight(arena,Vector3(begin,LOBBY,z),Vector3(finish,high,z),1.583,32)
		_rail(arena,Vector3(rear,high,18.*h),Vector3(back,high,18.*h))
		var lower:=PackedVector3Array()
		_contact(arena,Vector3(BALL+s*11.482,.556,h*10.64),Vector2(2.71,14.61),.449,.6)
		for row in 5:
			var x:=BALL+s*(10.43+row*.593)
			var y:=FLOOR+.316*(row+1)
			for k in 2:
				var nz:float=h*(6.88+7.47*k)
				arena.box(Vector3(x,(FLOOR+y)*.5,nz),Vector3(.592,y-FLOOR,7.13),"c1c4bd",true,0,B.METAL)
				arena.box(Vector3(x,y+.036,nz),Vector3(.31,.072,7.04),"425363")
				for i in 14:
					lower.append(Vector3(x,y+.073,nz+(i-6.5)*.505))
		_chairs(lower,"2279aa",yaw)
		# 通往中央比赛场地的两侧玻璃隔断。
		var at:=Vector3(front+s*2.07,2.53,10.95*h)
		arena.box(at,Vector3(.19,3.96,17.87),"c8cfd2",true,0,B.PANEL)
		for i in 6:
			arena.box(at+Vector3(-.126*s,.51,(i-2.5)*2.872),Vector3(.034,1.31,2.73),"597485")
		arena.box(Vector3(front+.76*s,2.76,h*18.73),Vector3(.591,4.46,.612),"78818b",true,0,B.PANEL)
		arena.box(Vector3(back-s*.45,12.66,10.36*h),Vector3(.214,6.3,.531),"a0443e")
	if s>0:
		_wall(arena,front+s*2.07,-2.08,2.08,FLOOR,4.56,IVORY,B.PANEL,true)
	if s<0:
		arena.box(Vector3(front,4.218,0),Vector3(.118,.86,8.64),"151c28")
		arena.sign3d("中国地质大学（北京）",Vector3(front+.08,4.218,0),.327,PI/2)
	for i in 4:
		var letter:String=["A","B","C","D"][i] if s>0 else ["E","F","G","H"][i]
		var p=Vector3(back-s*.46,13.49,(i-1.5)*8.31)
		arena.box(p,Vector3(.268,4.96,.908),"9d4736")
		arena.sign3d(letter,p-Vector3.RIGHT*s*.164,.547,-s*PI/2)
	for h in [-1.,1.]:
		_light(arena,Vector3(front+4.*s,2.88,8.5*h),2.9,12.)
		_light(arena,Vector3(front+8.*s,13.4,8.6*h),6.7,21.,"fff5ea")
	_light(arena,Vector3(BALL+20.*s,3.72,0),3.1,12.)

func _arena_end(s:float):
	var yaw:=PI if s>0 else 0.
	var p=Vector3(BALL,8.38,19.852*s)
	arena.box(p+Vector3.UP*2.13,Vector3(25.94,10.491,.16),"e9e6da",false,0,B.PANEL)
	arena.box(p-Vector3.UP*5.51,Vector3(25.98,4.67,.172),"cda271",false,0,B.BEECH)
	for side in [-1.,1.]:
		var col=Vector3(BALL+side*13.22,10.23,s*19.71)
		arena.box(col,Vector3(.59,11.12,.53),"7798af")
	for i in 7:
		arena.box(p+Vector3(0.,7.053-i*1.409,-.104*s),Vector3(25.88,.013,.038),"978e82")
	for i in 14:
		var port=Vector3(BALL+(i-6.5)*1.84,8.79,s*19.74)
		arena.tube(port,port-Vector3.BACK*.396*s,.34,WHITE)
		arena.tube(port,port-Vector3.BACK*.405*s,.226,TRIM)
	if s<0:
		var led:=Vector3(BALL,12.52,s*19.54)
		arena.box(led,Vector3(10.46,5.01,.259),"191d21")
		arena.box(led+Vector3.BACK*.14,Vector3(10.22,4.77,.046),"0c111a")
		arena.sign3d("C U G B",led+Vector3(0,1.67,.18),.524,0,"9dc8ed")
		arena.sign3d("00    10:00    00",led+Vector3(0,.25,.181),1.32,0,"f7b045")
		arena.sign3d("主队             第一节              客队",led+Vector3(0,-1.28,.181),.522,0,"faf5ed")
		var ribbon:=Vector3(BALL,6.56,19.52*s)
		arena.box(ribbon,Vector3(25.72,1.855,.218),"96151a")
		arena.box(ribbon-Vector3.UP*.958,Vector3(25.72,.082,.219),"dcac49")
		arena.sign3d("艰 苦 朴 素       求 真 务 实",ribbon+Vector3.BACK*.13,.972,0,WHITE,true)
	else:
		_rail(arena,Vector3(BALL-12.76,LOBBY,18.96),Vector3(BALL+12.76,LOBBY,18.96))
		arena.box(Vector3(BALL,LOBBY-.19,19.448),Vector3(25.92,.39,1.134),IVORY)
		for i in [-1.,1.]:
			arena.box(Vector3(BALL+9.91*i,2.15,19.73*s),Vector3(2.83,3.17,.098),"775233",false,0,B.BEECH)
			arena.box(Vector3(BALL+9.91*i,2.56,19.62*s),Vector3(1.87,.83,.039),"336780")
		arena.sign3d("中国地质大学（北京）",Vector3(BALL,12.05,19.6*s),.948,yaw,NAVY,true)


# 液压底座、斜撑、穿孔篮板框与悬网。
func _hoop(s:float):
	var base:=Vector3(BALL,.549,16.94*s)
	_contact(arena,base+Vector3.UP*.006,Vector2(1.36,3.34),.39,.61)
	var fwd:=Vector3.FORWARD*s
	arena.box(base+Vector3.UP*.253,Vector3(1.29,.493,3.26),"102858",true,0,B.RUBBER)
	arena.box(base+Vector3.UP*.826+fwd*1.15,Vector3(1.083,1.51,.833),NAVY,true,0,B.RUBBER)
	var shoulder:=base+Vector3.UP*2.79+fwd*1.52
	var glass:=Vector3(BALL,FLOOR+3.475,s*12.8)
	for k in [-1.,1.]:
		var ix=Vector3.RIGHT*.38*k
		arena.beam(base+ix+Vector3.UP*.35-fwd*.6,shoulder+ix,.185,WHITE)
		arena.beam(shoulder+ix,glass+ix,.157,WHITE)
		arena.beam(shoulder+ix,glass+ix-Vector3.UP*.41,.063,WHITE)
		arena.beam(shoulder+ix,base+ix+Vector3.UP*1.05+fwd*.41,.12,WHITE)
		arena.box(glass+Vector3.RIGHT*.896*k,Vector3(.046,1.066,.066),WHITE)
		arena.box(glass+Vector3.UP*.523*k,Vector3(1.82,.046,.079),WHITE)
		arena.box(glass+Vector3.UP*.232*k+fwd*.039-Vector3.UP*.149,Vector3(.607,.039,.034),WHITE)
		arena.box(glass+Vector3.RIGHT*.287*k+fwd*.039-Vector3.UP*.149,Vector3(.039,.47,.034),WHITE)
		arena.sign3d("地大体育",base+Vector3(0,.251,-.28*s)+Vector3.RIGHT*.66*k,.224,PI*k/2)
	arena.beam(shoulder,base+fwd*1.253,.75,"17396e",true)
	_glass(glass,1.78,1.031)
	var rim:=Vector3(BALL,FLOOR+3.05,12.425*s)
	arena.box(rim-fwd*.303,Vector3(.187,.081,.181),"e45024")
	for i in 20:
		var r:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/20.)
		var h:=r.rotated(Vector3.UP,TAU/20.)
		arena.tube(rim+r*.225,rim+h*.225,.022,"df4817")
		arena.tube(rim+r*.167-Vector3.UP*.43,rim+h*.167-Vector3.UP*.43,.009,WHITE)
		if i%2:continue
		for k in [-1,1]:
			var q:=r.rotated(Vector3.UP,k*TAU/10.)
			arena.tube(rim+r*.225,rim+q*.167-Vector3.UP*.43,.009,WHITE)

func _arena_roof():
	arena.box(Vector3(BALL,16.32,0),Vector3(52.94,.27,40.05),"a9a59d",false,0,B.ACOUSTIC)
	# 纵向檩条配横向格构梁，桁架下弦布置成排场地灯。
	for i in 31:
		arena.box(Vector3(BALL+(i-15)*1.72,16.03,0),Vector3(.108,.34,40.18),"969795",false,0,B.METAL)
	for k in 8:
		var z := (k-3.5)*5.38
		for y in [15.78,14.65]:
			arena.box(Vector3(BALL,y,z),Vector3(52.62,.141,.512),"d5d4cc",false,0,B.METAL)
		for i in 23:
			var p=Vector3(BALL+(i-11.)*2.29,14.66,z)
			for j in [-1.,1.]:
				arena.beam(p,p+Vector3(1.145*j,1.103,0),.165,"a3a3a2")
		for i in 14:
			var p=Vector3(BALL+(i-6.5)*2.279,14.433,z)
			arena.box(p,Vector3(.74,.206,.41),"596062")
			arena.box(p-Vector3.UP*.112,Vector3(.65,.043,.336),"f5f5ff",false,0,B.LAMP)
		if k%2:_light(arena,Vector3(BALL,11.37,z-2.69),8.54,24.3,"fff6e9")
	for s in [-1.,1.]:
		var p=Vector3(BALL+s*17.82,14.92,0)
		arena.tube(p-Vector3.BACK*19.52,p+Vector3.BACK*19.52,.742,"a5a7a2")
		for i in 10:
			var at=p+Vector3.BACK*(i-4.5)*3.87
			arena.tube(at,at-Vector3.RIGHT*s*.51,.426,"e6e7df")
			arena.tube(at,at-Vector3.RIGHT*s*.53,.318,"3c403e")


# 池面 50 × 25 米。九道分隔线、两端十列出发台、仰泳标志绳。
func _swimming():
	_surface(pool,"游泳馆 · 泳池",Vector2(50.,25.),POOL,preload("res://gym_water.gdshader"))
	for k in [-1.,1.]:
		_contact(pool,POOL+Vector3(0.,-.076,k*13.15),Vector2(49.866,.701),.64,.42)
		_contact(pool,POOL+Vector3(k*25.317,-.076,0.),Vector2(.691,25.61),.48,.42)
	pool.box(POOL+Vector3.UP*.483,Vector3(50.64,1.266,25.41),"",true)
	pool.box(Vector3(-35.17,.531,.639),Vector3(55.069,.021,36.803),"227eb6",false,0,B.RUBBER)
	# 起跳端的高坎与两侧湿区地砖。
	for h in [-1.,1.]:
		var p=POOL+Vector3.RIGHT*h*25.327
		pool.box(p+Vector3.UP*.035,Vector3(.654,.259,25.63),"3194c5",false,0,B.TILE)
		pool.box(p+Vector3.UP*.17,Vector3(.653,.025,25.66),"73b0c9",false,0,B.PORCELAIN)
		var edge=POOL+Vector3.BACK*h*12.723
		pool.box(edge-Vector3.UP*.024,Vector3(49.998,.149,.446),"75b5cb",false,0,B.PORCELAIN)
		pool.box(edge+Vector3.BACK*h*.442-Vector3.UP*.059,Vector3(49.998,.088,.437),"b2cacd",false,0,B.PORCELAIN)
		pool.box(edge+Vector3.BACK*h*.825-Vector3.UP*.067,Vector3(49.998,.058,.332),"d6e3dc",false,0,B.METAL)
		for j in 4:
			pool.box(edge+Vector3.BACK*h*(.712+.073*j)-Vector3.UP*.037,Vector3(49.97,.009,.034),"729898")
		for j in 10:_starting_block(p+Vector3.BACK*(j-4.5)*2.5,h,j+1)
	for i in 9:
		var color:String=["359b65","2467bd","eac02f","eac02f","eac02f","eac02f","eac02f","2467bd","359b65"][i]
		var axis:=POOL+Vector3(0,.027,(i-4.)*2.5)
		_contact(pool,axis-Vector3.UP*.024,Vector2(49.83,.115),.062,.37)
		pool.tube(axis-Vector3.RIGHT*25.,axis+Vector3.RIGHT*25.,.095,color,B.RUBBER)
		for k in [-1.,1.]:
			pool.tube(axis+Vector3.RIGHT*(20*k),axis+Vector3.RIGHT*(25*k),.106,"bc3e36",B.RUBBER)
		for j in 100:
			var p:=axis+Vector3.RIGHT*(j-49.5)*.5
			pool.tube(p-Vector3.RIGHT*.062,p+Vector3.RIGHT*.062,.119,"faf9eb" if j%2 else color,B.RUBBER)
	_pool_flags()
	_pool_sides()
	_pool_ceiling()
	for z in [-15.57,17.21]:
		for x in [-51.53,-27.32,-16.73]:
			_lifeguard(Vector3(x,FLOOR,z),signf(z))
		for x in [-55.221,-13.82]:
			_ladder(Vector3(x,.668,POOL.z+signf(z)*12.67),signf(z))

func _starting_block(p:Vector3,s:float,n:int):
	pool.box(p+Vector3.UP*.429,Vector3(.418,.495,.408),"e6efec",true,0,B.POLISHED)
	pool.box(p+Vector3.UP*.689,Vector3(.568,.116,.581),WHITE)
	pool.box(p+Vector3.UP*.755,Vector3(.571,.034,.592),"5f99bd",false,0,B.RUBBER)
	for j in [-1.,1.]:
		var axis=Vector3.BACK*j
		pool.sign3d(str(n),p+axis*.211+Vector3.UP*.419,.311,0. if j>0 else PI,"193746")
		pool.box(p+axis*.295+Vector3.UP*.698,Vector3(.56,.062,.024),"d63b3c")
		pool.box(p+axis*.295+Vector3.UP*.635,Vector3(.56,.053,.024),"1d5194")
		var peg=p+axis*.186+Vector3.UP*.529-Vector3.RIGHT*s*.183
		pool.tube(peg,peg-Vector3.RIGHT*s*.294,.033,SILVER)
		pool.tube(peg-Vector3.RIGHT*s*.294,peg-Vector3.RIGHT*s*.294-Vector3.UP*.326,.032,SILVER)
	var center=p-Vector3.RIGHT*s*.478+Vector3.UP*.213
	pool.tube(center-Vector3.BACK*.198,center+Vector3.BACK*.198,.032,SILVER)

func _pool_flags():
	var colors=["be4544","51a3d0","efb736","70ad53","c87aa4"]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for h in [-1.,1.]:
		var mid=Vector3(POOL.x+h*20.,3.226,POOL.z)
		for k in [-1.,1.]:
			var post=mid+Vector3(.0,.51,k*13.42)
			pool.tube(post,post-Vector3.UP*3.154,.053,STEEL)
		var previous=mid+Vector3(0,.51,-13.42)
		for i in 47:
			var t:float=(i+1.)/47.
			var point=mid+Vector3(0,.51*pow((t-.5)*2.,2.),(t-.5)*26.84)
			pool.tube(previous,point,.011,"e4e5db")
			var c:=Color(colors[i%5]).srgb_to_linear()
			for v in [previous.lerp(point,.129),point.lerp(previous,.129),(point+previous)*.5-Vector3.UP*.581]:
				st.set_color(c)
				st.set_normal(Vector3.RIGHT)
				st.add_vertex(v)
			previous=point
	var pennants:=MeshInstance3D.new()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	pennants.mesh=st.commit()
	pennants.material_override=mat
	pool.node.add_child(pennants)

func _lifeguard(p:Vector3,s:float):
	_contact(pool,p+Vector3.UP*.028,Vector2(.81,.87),.34,.4)
	pool.box(p+Vector3.UP*.791,Vector3(.8,1.54,.872),"",true)
	pool.box(p+Vector3.UP*1.593,Vector3(.74,.086,.782),"f3eee1")
	pool.box(p+Vector3.UP*1.713,Vector3(.538,.143,.483),"db7541",false,0,B.RUBBER)
	pool.box(p+Vector3(0,1.967,.248*s),Vector3(.539,.41,.094),"d95d35",false,0,B.RUBBER)
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			pool.tube(p+Vector3(x*.369,0,z*.432),p+Vector3(x*.301,1.911,z*.304),.041,STEEL)
	for i in 5:
		var rung=p+Vector3(.0,.286*(i+1),-s*(.407-i*.022))
		pool.tube(rung-Vector3.RIGHT*.344,rung+Vector3.RIGHT*.344,.037,STEEL)
	for i in 20:
		var mid=p+Vector3(.0,1.135,-s*.412)
		var n=Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/20.)
		pool.tube(mid+n*.284,mid+n.rotated(Vector3.BACK,TAU/20.)*.284,.096,WHITE if i%5==0 else "e9642c",B.RUBBER)

func _ladder(p:Vector3,s:float):
	for k in [-1.,1.]:
		var base=p+Vector3.RIGHT*k*.302
		var previous=base-Vector3.BACK*s*.425-Vector3.UP*.11
		for i in 11:
			var a:float=i*PI*.1
			var q=base+Vector3(0.,sin(a)*.437+.07,s*(.242-.667*cos(a)))
			pool.tube(previous,q,.045,SILVER)
			previous=q
		pool.tube(previous,previous-Vector3.UP*.195,.047,STEEL)
	pool.box(p+Vector3.BACK*s*.516,Vector3(.614,.616,.547),"",true)

func _pool_sides():
	var cyan:="3e91b9"
	for h in [-1.,1.]:
		var z:=18.994 if h>0 else -17.731
		pool.box(Vector3(-35.13,2.685,z),Vector3(54.94,4.31,.084),cyan,false,0,B.PANEL)
		pool.box(Vector3(-35.13,6.907,z),Vector3(54.94,3.97,.084),"b4ced5",false,0,B.PANEL)
		for i in 8:
			var x := -58.71+i*6.727
			var center:=Vector3(x,3.897,z-.135*h)
			pool.box(center-Vector3.RIGHT*3.31,Vector3(.46,7.93,.314),"4c9bbd")
			var south:bool=h>0
			if not south and i%2:
				pool.box(center,Vector3(4.876,1.289,.131),"22658b")
				pool.sign3d(["浅水区","1.2 m","深水区","2.0 m"][i/2],center+Vector3.BACK*.079,.473,0)
				continue
			_daylight(pool,center,5.914,4.05,PI if south else 0.)
			pool.box(center-Vector3.UP*2.244,Vector3(5.916,.33,.409),"d4dbd9")
			pool.box(center-Vector3.UP*2.867,Vector3(5.916,.803,.369),"abc2c7")
			for j in 7:
				pool.box(center+Vector3(0,-2.586-.095*j,-h*.189),Vector3(5.841,.037,.028),"547684")
		for i in 4:
			var p:=Vector3(-57.71+i*12.62,6.887,z-.151*h)
			pool.box(p,Vector3(10.431,.99,.134),"cfd7da")
			for k in 5:pool.box(p+Vector3(0,.13*k-.26,-h*.071),Vector3(9.881,.063,.031),"4e727c")
	pool.box(Vector3(-62.609,4.76,1.039),Vector3(.147,8.49,35.45),cyan,false,0,B.PANEL)
	for i in 5:
		_daylight(pool,Vector3(-62.43,4.479,.868+(i-2)*6.583),5.68,4.64,PI/2)
	pool.box(Vector3(-7.717,4.755,.29),Vector3(.125,8.369,24.71),cyan,false,0,B.PANEL)
	pool.box(Vector3(-7.847,4.486,.21),Vector3(.207,2.432,8.73),"16374c")
	pool.sign3d("中国地质大学（北京）",Vector3(-7.973,4.514,.21),.632,-PI/2,"e5f0eb")
	for i in 4:
		_bench(pool,Vector3(-55.12+i*11.26,FLOOR,-16.761),4.54)

func _daylight(group,p:Vector3,w:float,h:float,yaw:float):
	var frame:=Basis(Vector3.UP,yaw)
	_glass_inside(group,p,w,h,yaw)
	for k in 6:
		group.box(p+frame.x*(k-2.5)*w*.2+frame.z*.054,Vector3(.074,h+.093,.083),WHITE,false,yaw,B.METAL)
	for k in 4:
		group.box(p+frame.z*.054+Vector3.UP*(k-1.5)*h/3.,Vector3(w+.077,.071,.089),WHITE,false,yaw,B.METAL)

func _pool_ceiling():
	var sheet:="6698ae"
	pool.box(Vector3(-35.133,8.769,.816),Vector3(55.17,.179,36.68),sheet,false,0,B.METAL)
	for h in [-1.,1.]:
		var p=Vector3(-35.145,8.29,POOL.z+h*15.13)
		pool.box(p,Vector3(55.242,.772,5.42),AZURE,false,0,B.METAL)
		pool.tube(p-Vector3.RIGHT*27.4-Vector3.UP*.65,p+Vector3.RIGHT*27.4-Vector3.UP*.65,.417,SILVER)
		for i in 24:
			var at=p+Vector3(2.3*(i-11.5),-.886,-1.29*h)
			pool.box(at,Vector3(.54,.154,.311),"f8f5e8",false,0,B.LAMP)
	for i in 15:
		var x:=POOL.x+3.6*(i-7.)
		var at:=Vector3(x,8.368,POOL.z)
		pool.box(at,Vector3(.336,.683,25.467),"99c3cf",false,0,B.METAL)
		pool.box(at-Vector3.UP*.351,Vector3(.428,.072,25.49),"bbd5dc",false,0,B.METAL)
		for j in 5:
			var pos:=at+Vector3(0,-.42,(j-2)*5.42)
			pool.box(pos,Vector3(.926,.06,.157),"edf8ff",false,0,B.LAMP)
		if i%3==1:
			for k in [-1.,1.]:
				_light(pool,Vector3(x,6.963,POOL.z+k*8.93),4.09,13.44,"d5ebff")


# 球馆北侧两个标高的走廊连至中央门洞，十片羽毛球场分两列。
func _badminton():
	var y:=UPPER
	var ceiling:=19.57
	_wall(upper,-18.106,-62.76,-40.23,y,ceiling,"d2ccbb",B.PANEL)
	_wall(upper,-18.106,-35.38,1.31,y,ceiling,"d2ccbb",B.PANEL)
	_wall(upper,-18.106,-40.23,-35.38,y+3.03,ceiling,"d2ccbb",B.PANEL)
	_wall(upper,18.957,-62.72,-7.316,y,ceiling,"dad2b9",B.PANEL)
	_wall(upper,-7.43,-18.04,19.,y,ceiling,"d2ccbb",B.PANEL,true)
	_wall(upper,1.32,-28.52,-17.73,y,16.55,"cdc7af",B.PANEL,true)
	_sign(upper,Vector3(-37.844,y+3.42,-18.287),"羽 毛 球 馆   3F",4.47)
	upper.box(Vector3(-37.83,y+3.39,-17.87),Vector3(4.416,.614,.107),NAVY)
	upper.sign3d("北厅   ·   看台    ↓",Vector3(-37.83,y+3.39,-17.781),.301,0,WHITE)
	_surface(upper,"Badminton",Vector2(55.126,36.76),Vector3(-35.196,y+.038,.403),preload("res://gym_court.gdshader"))
	for i in 5:
		for j in [-1.,1.]:
			var p:=Vector3(-56.27+10.45*i,y+.039,8.896*j)
			_badminton_pitch(p)
			_light(upper,p+Vector3.UP*6.78,4.04,15.1,"fff2de")
			var mark=p+Vector3(-2.21,.009,7.231*j)
			upper.box(mark,Vector3(2.486,.014,.395),"ecece3")
			var label=upper.sign3d("地大体育    ·    "+("%02d"%(i+1 if j<0 else i+6)),mark+Vector3.UP*.016,.196,0,"47638a")
			label.rotation=Vector3(-PI/2,PI if j<0 else 0.,0.)
	# 三层高窗下的休息区与沿墙风管。
	for h in [-1.,1.]:
		var z:float=18.72 if h>0 else -17.886
		var direction:=PI if h>0 else 0.
		for i in 8:
			var x:= -58.38+i*6.744
			if h>0:
				_daylight(upper,Vector3(x,17.049,z),5.91,1.982,PI)
			else:
				var slot:=Vector3(x,16.865,z)
				upper.box(slot,Vector3(6.18,1.056,.081),"9b8263")
				for k in 26:
					upper.box(slot+Vector3((k-12.5)*.23,0,.07),Vector3(.061,1.117,.095),"6d5d4a")
			if absf(x+38.)>4.03 or h>0:
				_bench(upper,Vector3(x,y+.021,z-.573*h),4.95)
			var pier:=Vector3(x-3.36,13.51,z)
			upper.box(pier,Vector3(.55,7.89,.41),"c3bca3")
		var duct:=Vector3(-35.14,18.261,z-.84*h)
		upper.tube(duct-Vector3.RIGHT*27.25,duct+Vector3.RIGHT*27.25,.691,"adb6b0")
		for i in 15:
			var port:=duct+Vector3.RIGHT*(i-7)*3.752
			upper.tube(port,port-Vector3.BACK*h*.49,.458,WHITE)
			upper.tube(port,port-Vector3.BACK*h*.516,.375,TRIM)
		if h<0:
			for k in 2:
				var p=Vector3(-50.54+k*27.81,14.52,z+.249)
				upper.box(p,Vector3(12.421,.935,.131),"8e231f")
				upper.sign3d("艰苦朴素    求真务实" if k==0 else "锻炼身体    增强体质",p+Vector3.BACK*.091,.473,direction)
	upper.box(Vector3(-62.664,14.52,.516),Vector3(.118,10.21,36.98),"d9d0be",false,0,B.PANEL)
	for i in 5:
		_daylight(upper,Vector3(-62.511,16.99,.583+(i-2)*6.665),5.61,1.921,PI/2)
	upper.box(Vector3(-35.17,19.365,.49),Vector3(55.195,.353,36.88),"797971",false,0,B.METAL)
	for i in 16:
		var x:= -60.743+i*3.43
		upper.box(Vector3(x,18.907,.45),Vector3(.191,.612,36.86),"a7a89f",false,0,B.METAL)
		upper.box(Vector3(x,18.609,.45),Vector3(.338,.104,36.86),"bfc0b7",false,0,B.METAL)
	for row in 5:
		var z:float=(row-2.)*7.147
		upper.box(Vector3(-35.176,18.539,z),Vector3(55.197,.172,.172),"acafa6")
		for col in 8:
			var p=Vector3(-58.046+col*6.51,17.575,z)
			upper.tube(p,p+Vector3.UP*.912,.046,TRIM)
			upper.tube(p,p+Vector3.UP*.259,.673,"727970")
			upper.tube(p,p-Vector3.UP*.045,.637,"fff3d9",B.LAMP)
	for k in 5:
		_light(upper,Vector3(-57.8+11.09*k,15.23,-23.52),4.02,15.)
		upper.box(Vector3(-57.8+11.09*k,18.30,-23.52),Vector3(4.564,.115,.264),"fff4eb",false,0,B.LAMP)

func _badminton_pitch(p:Vector3):
	for h in [-1.,1.]:
		var foot=p+Vector3.RIGHT*3.076*h
		_contact(upper,foot+Vector3(.38*h,.01,0),Vector2(.89,.31),.147)
		upper.tube(foot,foot+Vector3.UP*1.551,.047,"efba35")
		upper.box(foot+Vector3(.388*h,.058,0),Vector3(.87,.111,.281),"ddb033",true,0,B.METAL)
		upper.box(foot+Vector3(.581*h,.168,0),Vector3(.317,.119,.254),"eeb832")
		upper.beam(foot+Vector3.UP*1.541,p+Vector3.UP*1.515,.039,WHITE)
		upper.beam(foot+Vector3.UP*.791,p+Vector3.UP*.765,.015,"372d24")
	upper.box(p+Vector3.UP*.771,Vector3(6.15,1.534,.043),"",true)
	var net:=MeshInstance3D.new()
	var screen:=QuadMesh.new()
	screen.size=Vector2(6.154,.751)
	screen.subdivide_width=3
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://gym_net.gdshader")
	screen.material=mat
	net.mesh=screen
	net.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	net.position=p+Vector3.UP*1.166
	upper.node.add_child(net)


# 楼板下不额外开启实时投影。集中生成一批近地、柔边的接触阴影。
func _contact(group,center:Vector3,size:Vector2,fuzz:=.26,weight:=.54):
	if not penumbra.has(group):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		penumbra[group]=st
	var st:SurfaceTool=penumbra[group]
	var last:=PackedVector3Array()
	var previous:=weight
	for r in [-.2,.23,1.]:
		var amount:float=weight*(1.-r) if r>0. else weight
		var rx:float=maxf(.028,size.x*.5+fuzz*r)
		var rz:float=maxf(.028,size.y*.5+fuzz*r)
		var points:=PackedVector3Array()
		for k in 4:
			points.append(center+Vector3(rx if k in [0,1] else -rx,0.,rz if k in [0,3] else -rz))
		if last.is_empty():
			for idx in [0,1,2,0,2,3]:
				st.set_color(Color(.013,.014,.019,weight))
				st.add_vertex(points[idx])
		else:
			for i in 4:
				for index in [0,1,4,4,1,5]:
					var n:int=(index+i)%4
					st.set_color(Color(.013,.014,.019,previous if index<4 else amount))
					st.add_vertex(last[n] if index<4 else points[n])
		last=points
		previous=amount

func _glass_inside(group,center:Vector3,w:float,h:float,yaw:float):
	if not windows.has(group):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		windows[group]=st
	var st:SurfaceTool=windows[group]
	var frame:=Basis(Vector3.UP,yaw)
	for uv in [Vector2.ZERO,Vector2.UP,Vector2(1.,-1.),Vector2.ZERO,Vector2(1.,-1.),Vector2.RIGHT]:
		st.set_normal(frame.z)
		st.set_uv(Vector2(uv.x,-uv.y))
		st.add_vertex(center+frame*Vector3((uv.x-.5)*w,(-.5-uv.y)*h,0))

func _finish_detail():
	var shade:=StandardMaterial3D.new()
	shade.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.vertex_color_use_as_albedo=true
	shade.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.cull_mode=BaseMaterial3D.CULL_DISABLED
	var window:=ShaderMaterial.new()
	window.shader=preload("res://gym_window.gdshader")
	window.set_shader_parameter("courtyard",preload("res://surfaces/courtyard.jpg"))
	venue.window=window
	for sources in [penumbra,windows]:
		var shaded:bool=sources==penumbra
		for group in sources:
			var item:=MeshInstance3D.new()
			item.name="接触阴影" if shaded else "高侧窗"
			item.mesh=sources[group].commit()
			item.material_override=shade if shaded else window
			item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			group.node.add_child(item)


func _arrival():
	# 入口深灰石材横缝及门前限行带。
	for k in 7:
		for span in [[-62.5,-11.51],[1.55,37.25]]:
			var length:float=span[1]-span[0]
			var mid:float=(span[0]+span[1])*.5
			trim.box(Vector3(mid,.423+k*.679,-28.736),Vector3(length,.023,.015),"6d7171")
	for j in 3:
		var p:=Vector3(-12.014,0.,-30.72-j*1.251)
		trim.tube(p,p+Vector3.UP*.907,.063,SILVER)
		trim.tube(p,p+Vector3.UP*.06,.429,STEEL)
		trim.globe(p+Vector3.UP*.908,Vector3.ONE*.126,SILVER)
		if j<2:trim.box(p+Vector3(0,.832,-.626),Vector3(.018,.094,1.252),"1266a1")
	# 二层北侧门厅内的大窗与座位。
	for i in 6:
		var x:=4.53+5.93*i
		var p:=Vector3(x,8.647,-28.344)
		_daylight(common,p,5.681,6.336,0.)
		common.box(p+Vector3.RIGHT*2.93,Vector3(.227,7.76,.471),TRIM,false,0,B.METAL)
		common.box(p-Vector3.UP*3.419,Vector3(5.954,.416,.427),"afaea9",false,0,B.PANEL)
		if i%2==1:_bench(common,Vector3(x,LOBBY,-27.148),3.711)
		_daylight(common,Vector3(x,2.879,-28.321),4.811,2.725,0.)
	for j in 8:
		var x:= -58.84+7.53*j
		for y in [FLOOR+2.21,LOBBY+1.981,UPPER+2.32]:
			if j>5 and y<LOBBY: continue
			_daylight(common,Vector3(x,y,-28.302),5.521,2.184,0.)
	_wall(common,37.842,-28.484,-20.1,FLOOR,LOBBY,IVORY,B.PANEL,true)
	_wall(common,1.31,-20.16,-18.11,FLOOR,LOBBY,IVORY,B.PANEL,true)
	common.box(Vector3(-3.11,FLOOR+.13,21.836),Vector3(8.479,.26,.142),TRIM)
	for side in [-1.,1.]:
		var wall:=1.134 if side>0 else -7.305
		var yaw:float=-side*PI/2
		var z:=9.58 if side>0 else -5.91
		_locker_bank(Vector3(wall,FLOOR,z),yaw,16)
		var p=Vector3(wall-.064*side,2.43,-6.946 if side>0 else 7.524)
		common.box(p,Vector3(.128,1.616,5.827),"594b41",false,0,B.BEECH)
		for j in 3:
			var plate=p+Vector3(-.075*side,0.,(j-1.)*1.882)
			common.box(plate,Vector3(.044,1.419,1.721),"ece5d7")
			common.box(plate+Vector3(-.026*side,.467,0),Vector3(.016,.312,1.704),BLUE)
			common.sign3d(["球馆须知","作息安排","物品存放"][j],plate+Vector3(-.042*side,.461,0),.189,yaw)
			for k in 8:
				common.box(plate+Vector3(-.024*side,.142-.087*k,0.),Vector3(.012,.032,1.286-k%3*.083),"9e978b")
	_trophies(Vector3(-3.142,FLOOR,21.80))
	for k in 3:
		_bench(common,Vector3(-55.94+11.82*k,LOBBY,-19.42),4.413)
	for k in 2:
		var x:=19.93+16.19*k
		var p:=Vector3(x,LOBBY+1.69,-20.313)
		common.box(p,Vector3(4.112,1.036,.107),NAVY)
		common.sign3d("看台 A–D   ←" if k==1 else "→   看台 E–H",p+Vector3.FORWARD*.072,.394,PI)
	# 内外入口补齐长边缘线和梯侧楼层牌。
	for j in 2:
		var x:= -12.26-j*13.93
		var y:= FLOOR if j==0 else LOBBY
		var p:=Vector3(x,y+2.88,-22.038)
		common.box(p,Vector3(.106,.53,3.419),NAVY)
		common.sign3d("↑   2F   观众席" if j==0 else "↑   3F   羽毛球馆",p+Vector3.RIGHT*.067,.247,PI/2)
		for k in [-1.,1.]:
			var top=p+Vector3.BACK*k*1.47
			common.tube(top,top+Vector3.UP*1.488,.027,SILVER)
		var corner=Vector3(-24.005 if j==0 else -37.62,y+1.723,-24.34)
		common.box(corner,Vector3(.524,.736,.044),NAVY)
		common.sign3d(str(j+1)+"F",corner+Vector3.BACK*.037,.271)
	for i in 7:
		var x:= -58.28+i*6.838
		for y in [FLOOR,LOBBY,UPPER]:
			var base:=Vector3(x,y,-27.374)
			_planter(base)
	for x in [-9.58,4.2,24.74,36.418]:
		for y in [FLOOR,LOBBY]:
			_planter(Vector3(x,y,-27.411))

func _locker_bank(at:Vector3,yaw:float,count:int):
	var frame:=Basis(Vector3.UP,yaw)
	var stride:=.443
	var w:=stride*count+.127
	common.box(at+frame*Vector3(0,1.121,.267),Vector3(w,2.24,.523),"496475",true,yaw,B.METAL)
	_contact(common,at+frame*Vector3(0,.009,.273),Vector2(.57,w))
	for i in count:
		for j in 4:
			var p:=at+frame*Vector3((i+.5-count*.5)*stride,.366+j*.516,.557)
			common.box(p,Vector3(.424,.492,.047),"b7cbd1" if (i/4)%2 else "5794b0",false,yaw,B.METAL)
			common.box(p+frame*Vector3(.129,.036,.033),Vector3(.059,.073,.031),"41565d",false,yaw)
			for k in 2:
				common.box(p+frame*Vector3(.0,-.107-.041*k,.027),Vector3(.169,.018,.013),"475962",false,yaw)

func _trophies(p:Vector3):
	common.box(p+Vector3(0,1.416,-.064),Vector3(6.114,2.817,.141),"855b34",true,0,B.BEECH)
	common.box(p+Vector3(0,.32,-.341),Vector3(6.112,.631,.605),"986b46",true,0,B.BEECH)
	common.box(p+Vector3(0,2.54,-.325),Vector3(6.12,.564,.581),"470e12")
	common.sign3d("地 大 体 育",p+Vector3(0,2.54,-.627),.363,PI,"efcc84",true)
	_glass(p+Vector3(0,1.437,-.651),6.06,1.64)
	for i in 4:
		var side:=p+Vector3((i-1.5)*2.02,1.45,-.358)
		common.box(side,Vector3(.066,1.71,.609),"9f7245",false,0,B.BEECH)
		common.box(side-Vector3.BACK*.324,Vector3(.039,1.71,.026),STEEL)
	for j in 2:
		var plate:=p+Vector3(0,.641+.795*j,-.343)
		common.box(plate,Vector3(6.11,.033,.624),SILVER,false,0,B.METAL)
		common.box(plate+Vector3.UP*.745,Vector3(5.907,.047,.075),"fff1c8",false,0,B.LAMP)
		for i in 12:
			var at:=plate+Vector3.RIGHT*(i-5.5)*.482
			var gold:="deb46d" if i%3>0 else "c7ccc4"
			common.box(at+Vector3.UP*.057,Vector3(.208,.114,.181),"4c2719")
			common.box(at+Vector3(0,.064,-.093),Vector3(.148,.062,.024),gold,false,0,B.METAL)
			var y:=.376+.054*cos(i*5.+j)
			common.tube(at+Vector3.UP*.111,at+Vector3.UP*y,.073,gold)
			common.globe(at+Vector3.UP*y,Vector3(.269,.271,.269),gold,B.METAL)
			common.tube(at+Vector3.UP*y,at+Vector3.UP*(y+.124),.281,gold)
			common.tube(at+Vector3.UP*(y+.117),at+Vector3.UP*(y+.145),.302,gold)

func _planter(p:Vector3):
	_contact(common,p+Vector3.UP*.009,Vector2(.462,.462),.178,.412)
	common.box(p+Vector3.UP*.23,Vector3(.429,.463,.429),"",true)
	common.tube(p,p+Vector3.UP*.497,.476,"784429",B.POLISHED)
	common.tube(p+Vector3.UP*.416,p+Vector3.UP*.55,.552,"995f38",B.POLISHED)
	common.tube(p+Vector3.UP*.52,p+Vector3.UP*.566,.461,"40372b",B.EARTH)
	var root:=p+Vector3.UP*.54
	for i in 9:
		var leaf:=Vector3.RIGHT.rotated(Vector3.UP,i*2.39)
		var tip:=root+leaf*(.258+.154*sin(i+2.))+Vector3.UP*(.526+.321*cos(i*4.))
		common.beam(root,tip,.021,"446435")
		var axis:=(tip-root).normalized()
		var pitch:=Basis(Quaternion(Vector3.UP,axis))
		common.block(tip,Vector3(.138,.387,.065),"578443" if i%3 else "43713b",false,pitch,0,B.Shape.BALL)


# 球员出入口及观众席后墙。国旗按实景照片的位置悬挂，星位按 30 × 20 网格计算。
func _tunnel():
	for side in [-1.,1.]:
		var z:float=side*2.582
		var yaw:=PI if side>0 else 0.
		_wall(arena,z,1.44,13.88,FLOOR,4.59,"bcb8a8",B.PANEL)
		arena.box(Vector3(7.69,1.028,z-.147*side),Vector3(12.346,1.019,.084),NAVY,false,0,B.RUBBER)
		arena.box(Vector3(7.69,1.679,z-.133*side),Vector3(12.346,.077,.049),"3e78ae")
		for k in 3:
			var p:=Vector3(3.81+3.78*k,2.733,z-.161*side)
			arena.box(p,Vector3(2.851,1.205,.094),NAVY)
			arena.box(p+Vector3(0,-.459,-.05*side),Vector3(2.298,.04,.019),"c6a264")
			arena.sign3d(["自 强","攀 登","超 越"][k],p+Vector3(0,.023,-.066*side),.419,yaw)
		for i in 2:
			var x:float=3.987+6.243*i
			arena.box(Vector3(x,4.441,z*.55),Vector3(4.79,.092,.192),"f7f5e7",false,0,B.LAMP)
	_light(arena,Vector3(8.194,3.67,0),2.94,9.2)
	var flag:=Vector3(52.86,13.514,0)
	var scarlet:=Color("de2910").srgb_to_linear()
	var gold:=Color("ffde00").srgb_to_linear()
	var cloth:=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var origin:=flag+Vector3(0,1.2,-1.8)
	for uv in [Vector2.ZERO,Vector2(30,0),Vector2(30,20),Vector2.ZERO,Vector2(30,20),Vector2(0,20)]:
		cloth.set_color(scarlet)
		cloth.set_normal(Vector3.LEFT)
		cloth.add_vertex(origin+Vector3(0,-uv.y,uv.x)*.12)
	for xy in [Vector2(5,5),Vector2(10,2),Vector2(12,4),Vector2(12,7),Vector2(10,9)]:
		var central:bool=xy.x==5
		var angle:float=-PI*.5 if central else (Vector2(5,5)-xy).angle()
		var radius:=3. if central else 1.
		for i in 10:
			var a:Vector2=xy+Vector2.from_angle(angle+i*PI*.2)*radius*(.381966 if i%2 else 1.)
			var c:Vector2=xy+Vector2.from_angle(angle+(i+1)*PI*.2)*radius*(1. if i%2 else .381966)
			for uv in [xy,a,c]:
				cloth.set_color(gold)
				cloth.set_normal(Vector3.LEFT)
				cloth.add_vertex(origin+Vector3(-.084,-uv.y,uv.x)*.12)
	var item:=MeshInstance3D.new()
	item.mesh=cloth.commit()
	var fabric:=StandardMaterial3D.new()
	fabric.cull_mode=BaseMaterial3D.CULL_DISABLED
	fabric.vertex_color_use_as_albedo=true
	fabric.roughness=.91
	item.material_override=fabric
	arena.node.add_child(item)
	var head:=flag+Vector3.UP*1.214
	arena.tube(head-Vector3.BACK*2.01,head+Vector3.BACK*2.01,.052,SILVER)
	for s in [-1.,1.]:
		var hook=head+Vector3.BACK*1.94*s
		arena.tube(hook,hook+Vector3.UP*1.465,.012,STEEL)

func _plant_room():
	# 西翼平屋面补女儿墙、机房通风箱及风管。几何不超出建筑轮廓。
	for z in [-28.674,28.674]:
		shell.box(Vector3(-31.07,20.16,z),Vector3(64.04,.422,.216),"b4b5ae",false,0,B.PANEL)
		shell.box(Vector3(-31.07,20.392,z),Vector3(64.14,.068,.293),STEEL,false,0,B.METAL)
	for x in [-62.871,.717]:
		shell.box(Vector3(x,20.16,0),Vector3(.216,.422,57.38),"b4b5ae",false,0,B.PANEL)
		shell.box(Vector3(x,20.392,0),Vector3(.293,.068,57.376),STEEL,false,0,B.METAL)
	for k in 5:
		var p:=Vector3(-54.47+10.42*k,20.44,22.518)
		shell.box(p,Vector3(6.475,.933,2.835),"a3aaa9",false,0,B.PANEL)
		for j in 3:
			var fan:=p+Vector3((j-1)*1.996,.469,.0)
			shell.tube(fan,fan+Vector3.UP*.108,1.515,STEEL)
			shell.tube(fan,fan+Vector3.UP*.119,1.309,TRIM)
			for i in 8:
				var a:=i*TAU/8.
				trim.beam(fan+Vector3.UP*.123,fan+Vector3(cos(a)*.63,.123,sin(a)*.63),.031,SILVER)
		shell.box(p-Vector3.BACK*3.117,Vector3(1.517,.607,3.562),SILVER,false,0,B.METAL)
		shell.box(p-Vector3.BACK*5.11,Vector3(1.816,1.042,1.135),"879092",false,0,B.PANEL)
	for i in 26:
		trim.box(Vector3(-31.,19.962,2.134*(i-12.5)),Vector3(63.222,.026,.045),"adb1ac",false,0,B.METAL)

