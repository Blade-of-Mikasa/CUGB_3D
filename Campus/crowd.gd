extends Node3D

# 每个形象含近、远两套蒙皮网格。动作片段在同一副骨架上预先烘焙。
# 头颈及手臂沿用 MPFB 的 CC0 基础模型与形态，许可见 avatar.gd。
const RIG = preload("res://life/motion.scn")
const FABRIC = preload("res://life/fabric.gdshader")
const MAN = preload("res://life/man.res")
const WOMAN = preload("res://life/woman.res")
const CYCLIST = preload("res://life/bike.res")
const CYCLIST2 = preload("res://life/bike2.res")
const CASUAL = preload("res://life/casual.res")
const SLING = preload("res://life/sling.res")
const RUNNER = preload("res://life/runner.res")
const JOGGER = preload("res://life/runner2.res")
const BALL = preload("res://life/court.res")
const READER = preload("res://life/reader.res")
const READER2 = preload("res://life/reader2.res")
const COLORS = [
	["f1ede2","40536c","414846","e0ae45"],
	["97aebe","35434a","614133","33a9b4"],
	["e0bc83","4a4a46","3c5068","e9ad36"],
	["913c37","676f7a","3a4042","47a4ce"],
	["2c465d","9d907c","7b4930","dbb64b"],
	["c9d6c6","465058","646a54","eeaa39"],
	["a2b19b","273342","614436","38a7b2"],
	["585e63","58718a","b09d7a","e3a439"],
	["eeeae6","32465d","855a43","479fbf"],
	["d6a49b","566575","544944","ecad45"],
]
var people: Array[Student] = []
var paints: Array[Material] = []
var clock := 0.


# 直道两端接半圆，切换方向时脚步和朝向都连续。半径是从中线到单侧的距离。
class Route:
	var start: Vector3
	var length: float
	var radius: float
	var forward: Vector3
	var across: Vector3
	var half: float

	func _init(a: Vector3,b: Vector3,r: float):
		start = a
		forward = a.direction_to(b)
		across = forward.cross(Vector3.UP)
		length = a.distance_to(b)
		radius = r
		half = length + PI*r

	func at(distance: float) -> Transform3D:
		var d := fposmod(distance,half*2.)
		var side := 1. if d<half else -1.
		var origin := start
		if side<0:
			origin += forward*length
			d -= half
		var angle := maxf(0.,d-length)/radius
		var direction := (forward*cos(angle)-across*sin(angle))*side
		var offset := forward*(minf(d,length)+radius*sin(angle)) + across*(radius*cos(angle))
		return Transform3D(Basis.looking_at(direction),origin+offset*side)


class Student:
	var node: Node3D
	var play: AnimationPlayer
	var model: MeshInstance3D
	var mesh: ArrayMesh
	var route: Route
	var offset := 0.
	var speed := 0.
	var size := 1.
	var period := 0.
	var phase := 0.
	var rate := 1.
	var next_pose := 0.
	var distant := false


static func spawn(parent: Node3D) -> Node3D:
	var crowd := new()
	crowd.name = "校园生活"
	parent.add_child(crowd)
	crowd.add_to_group("campus_life")
	crowd._prepare()
	crowd._populate()
	return crowd


func _prepare() -> void:
	for row in COLORS:
		var mat := ShaderMaterial.new()
		mat.shader = FABRIC
		mat.set_shader_parameter("top",Color(row[0]))
		mat.set_shader_parameter("jeans",Color(row[1]))
		mat.set_shader_parameter("canvas",Color(row[2]))
		mat.set_shader_parameter("cycle",Color(row[3]))
		paints.append(mat)


func _add(mesh: ArrayMesh, motion: String, dye: int, size: float) -> Student:
	var p := Student.new()
	p.node = RIG.instantiate()
	add_child(p.node)
	p.node.hide()
	p.size = size
	p.mesh = mesh
	var rig: Skeleton3D = p.node.get_node("Rig")
	p.model = MeshInstance3D.new()
	p.model.mesh = mesh
	p.model.skin = rig.create_skin_from_rest_transforms()
	p.model.material_override = paints[dye]
	p.model.skeleton = NodePath("..")
	rig.add_child(p.model)
	p.play = p.node.get_node("Motion")
	p.play.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	p.play.play(motion)
	p.period = p.play.get_animation(motion).length
	p.phase = fposmod(.141+people.size()*.618034,1.)*p.period
	p.rate = .93 + fposmod(people.size()*.279, .15)
	people.append(p)
	return p


func _place(mesh: ArrayMesh, motion: String, dye: int, location: Vector3, yaw: float, size:=1.) -> Student:
	var p := _add(mesh,motion,dye,size)
	p.node.transform = Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size),location)
	return p


func _move(mesh: ArrayMesh, dye: int, route: Route, fraction: float, velocity: float, size:=1.) -> void:
	var motion := "ride" if mesh in [CYCLIST,CYCLIST2] else ("jog" if mesh==RUNNER or mesh==JOGGER else "walk")
	var p := _add(mesh,motion,dye,size)
	p.route = route
	p.offset = route.half*2.*fraction
	p.speed = velocity
	var stride := 4.21 if motion=="ride" else (2.47 if motion=="jog" else 1.27)
	p.rate = p.period*velocity/(stride*size)


func _populate() -> void:
	# 冬旭广场、东门与教五之间的铺地。
	var apron := Route.new(Vector3(479,.034,4),Vector3(510,.034,4),3.28)
	_move(WOMAN,1,apron,.21,1.25,.956)
	_move(MAN,4,apron,.53,1.25,1.044)
	_move(SLING,9,apron,.78,1.25,.972)
	_place(READER,"reading",5,Vector3(490.52,0,-2.759),PI)
	_place(READER2,"reading",7,Vector3(506.65,0,10.759),0.)

	# 沿人行道树池外缘错开，车道上的自行车在路口前折返。
	var east := Route.new(Vector3(159,.026,-114.65),Vector3(390,.026,-117.46),2.36)
	_move(CYCLIST,1,east,.156,3.84)
	_move(CYCLIST2,2,east,.408,3.84,1.043)
	_move(CYCLIST,4,east,.59,3.84,.982)
	_move(CYCLIST2,0,east,.824,3.84)
	var west := Route.new(Vector3(-233,.026,-114.),Vector3(123,.026,-114.28),2.31)
	_move(CYCLIST,3,west,.103,3.52)
	_move(CYCLIST,6,west,.578,3.52,.97)
	_move(CYCLIST2,5,west,.69,3.52)
	var north := Route.new(Vector3(138.82,.026,-251),Vector3(137.85,.026,-127),2.15)
	_move(CYCLIST2,5,north,.33,3.71)
	_move(CYCLIST,1,north,.76,3.71,1.023)
	var south := Route.new(Vector3(137.71,.026,-99),Vector3(137.97,.026,101),2.12)
	_move(CYCLIST,4,south,.676,3.62,1.024)
	_move(CYCLIST2,0,south,.105,3.62)
	var trees := Route.new(Vector3(313,.106,-124.),Vector3(390,.106,-124.39),.48)
	_move(WOMAN,5,trees,.052,1.28,.939)
	_move(CASUAL,0,trees,.341,1.28,1.056)
	_move(MAN,6,trees,.765,1.28)
	var path := Route.new(Vector3(223,.106,-108.69),Vector3(296,.106,-109.81),.46)
	_move(WOMAN,0,path,.16,1.44,.977)
	_move(CASUAL,7,path,.489,1.44,1.024)
	_move(MAN,4,path,.82,1.44)
	var west_walk := Route.new(Vector3(-82,.106,-120.92),Vector3(19,.106,-121.16),.49)
	_move(MAN,2,west_walk,.35,1.52,1.028)
	_move(SLING,3,west_walk,.66,1.52,.966)
	var lane := Route.new(Vector3(145.,.106,26.),Vector3(145.09,.106,107.),.46)
	_move(MAN,6,lane,.44,1.27,1.018)
	_move(WOMAN,8,lane,.125,1.27,.95)

	# 图书馆前、夏日广场和磊园。
	var library := Route.new(Vector3(236,.006,-134.),Vector3(278,.006,-134.),1.84)
	_move(MAN,3,library,.13,1.37,1.009)
	_move(WOMAN,5,library,.645,1.37,.95)
	_place(READER2,"reading",5,Vector3(244,0,-141.35),PI)
	_place(READER,"reading",8,Vector3(279,0,-141.35),PI)
	var square := Route.new(Vector3(-16,.037,-215),Vector3(-16,.037,-175),6.83)
	_move(SLING,0,square,.195,1.4,.951)
	_move(WOMAN,2,square,.52,1.4,.932)
	_move(CASUAL,4,square,.91,1.4,1.036)
	_place(READER,"reading",1,Vector3(-2.90,.038,-197.39),PI/2)
	_place(READER2,"reading",8,Vector3(-29.82,.038,-182.95),-PI/2)
	_place(READER,"reading",3,Vector3(78.,0.,-65.7),0.)
	_place(READER2,"reading",6,Vector3(54.,0.,-54.),-PI/2)

	_place(SLING,"chat",4,Vector3(245.,.005,-131.),-PI/2,.952)
	_place(MAN,"idle",1,Vector3(246.41,.005,-131.21),PI/2,1.019)
	_place(WOMAN,"idle",1,Vector3(-18.12,.037,-195.1),1.27,.958)
	_place(CASUAL,"chat",0,Vector3(-19.48,.037,-195.74),-2.06,1.012)

	# 西操场采用与 sports.gd 同心的标准跑道，东操场两片篮球场上练习运球。
	for i in 5:
		var track := Route.new(Vector3(229.35,.026,-31.405),Vector3(229.35,.026,52.985),37.11+i*1.22)
		_move(JOGGER if i%2 else RUNNER,[4,8,3,2,1][i],track,[.015,.23,.44,.71,.104][i],3.04+i*.325,.95+i*.019)
	_place(BALL,"bounce",3,Vector3(337,.033,-89.5),-PI/2,1.04)
	_place(BALL,"bounce",4,Vector3(289,.033,-69.),PI/2,1.017)
	_place(RUNNER,"idle",0,Vector3(332,.027,-94.6),-2.30,1.008)
	_place(JOGGER,"chat",1,Vector3(331.18,.027,-95.48),.87,.962)


func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	var camera := get_viewport().get_camera_3d()
	if not camera: return
	clock += delta
	var eye := camera.global_position
	var planes := camera.get_frustum()
	for p in people:
		if p.route:
			var frame := p.route.at(p.offset+p.speed*clock)
			p.node.transform = Transform3D(frame.basis.scaled(Vector3.ONE*p.size),frame.origin)
		var center := p.node.global_position + Vector3.UP*.86
		var distance2 := eye.distance_squared_to(center)
		var active := distance2<128.*128.
		if active and distance2>12.*12.:
			for plane: Plane in planes:
				if plane.distance_to(center)>1.55:
					active=false
					break
		if not active:
			if p.node.visible: p.node.hide()
			continue
		# 两个距离阈值避免临界处反复切换。远景只更新轮廓可见的动作。
		var distant := distance2 > (27.*27. if p.distant else 32.*32.)
		if distant!=p.distant:
			p.distant=distant
			p.model.mesh=p.mesh.get_meta("distant") if distant else p.mesh
			p.model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if distant else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if not p.node.visible or not distant or clock>=p.next_pose:
			p.play.seek(fposmod(p.phase+clock*p.rate,p.period),true,true)
			p.next_pose=clock+(.075 if distant else 0.)
		if not p.node.visible: p.node.show()

