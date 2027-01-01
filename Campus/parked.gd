extends RefCounted
## 成排停靠的通勤车、共享单车和两款不同尺寸的电动车。
const FINISH = preload("res://cycles/finish.gdshader")
const MODELS = [
	preload("res://cycles/city.res"),preload("res://cycles/rental.res"),
	preload("res://cycles/moped.res"),preload("res://cycles/compact.res")
]
const PAINTS = [
	["363c3b","333539","485167","849797","3d5158","a49c8b","761d27","49847a","989b98","382d2c","233e5c"],
	["e7b330","2ba7b9","e8ae1e","4084bc","4795ca","e4b022","2d9794"],
	["26282b","37383a","4c5055","c9c9bd","292c2e","4f5d68","963339","b4cdda","efeadf","22252b"],
	["ddd7c8","c8d3dc","e3b8b0","ebeee1","90b7af","404146","a83338","dec282","b59eac"]
]
enum { DORM, CAMPUS, VERGE, STREET }
const MIX = [
	[0,0,0,1,2,2,2,2,3,3],
	[0,0,0,0,0,1,1,2,2,3],
	[0,0,0,0,0,0,1,1,1,3],
	[1]
]
const NORTH := 0.
const EAST := -PI/2.
const SOUTH := PI
const WEST := PI/2.
const NEAR := 22.
const FAR := 126.

static func build(parent:Node3D, extra_lots:Array=[]) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "非机动车停放区"
	parent.add_child(body)
	var finish := ShaderMaterial.new()
	finish.shader = FINISH
	# 每组相邻车位合一批。每行给出排中点、数量、车头方向和车型分布。
	# 学17南墙与学2北墙之间，正对两道门厅留空。
	var lots := [
		[[Vector3(-57.87,0,-103.4),7,SOUTH,VERGE]],
		[[Vector3(67.89,.038,-261.12),12,NORTH,DORM], [Vector3(76.21,.038,-255.66),12,SOUTH,VERGE]],
		[[Vector3(79.73,.038,-261.12),11,NORTH,DORM], [Vector3(85.21,.038,-255.66),3,SOUTH,CAMPUS]],
		[[Vector3(103.82,.038,-261.12),8,NORTH,DORM], [Vector3(105.61,.038,-255.66),10,SOUTH,CAMPUS]],
		[[Vector3(114.38,.038,-261.12),12,NORTH,DORM], [Vector3(116.18,.038,-255.66),10,SOUTH,VERGE]],
		# 学19前骑楼外和求真路之间。
		[[Vector3(165.10,0,-270.29),15,SOUTH,DORM]],
		[[Vector3(179.53,0,-270.29),12,SOUTH,CAMPUS]],
		[[Vector3(215.24,0,-270.39),14,SOUTH,DORM]],
		[[Vector3(230.41,0,-270.39),14,SOUTH,CAMPUS]],
		# 餐饮中心北门和夏日广场北缘。
		[[Vector3(-83.21,0,-224.53),15,SOUTH,CAMPUS], [Vector3(-80.72,0,-230.16),12,NORTH,VERGE]],
		[[Vector3(-51.28,0,-224.53),15,SOUTH,CAMPUS], [Vector3(-51.90,0,-230.16),11,NORTH,VERGE]],
		[[Vector3(-27.48,.034,-222.21),6,NORTH,CAMPUS]],
		[[Vector3(-5.54,.034,-222.21),6,NORTH,VERGE]],
		# 图书馆两侧、教4南侧和教5东侧。
		[[Vector3(230.11,0,-171.38),16,EAST,CAMPUS]],
		[[Vector3(237.26,0,-149.07),14,NORTH,VERGE]],
		[[Vector3(297.60,0,-175.55),15,WEST,CAMPUS]],
		[[Vector3(289.87,0,-149.07),11,NORTH,CAMPUS]],
		[[Vector3(322.03,0,-136.65),16,NORTH,CAMPUS]],
		[[Vector3(361.87,0,-136.65),12,NORTH,VERGE]],
		[[Vector3(425.38,0,-19.89),17,WEST,CAMPUS]],
		[[Vector3(425.38,0,25.14),15,WEST,DORM]],
		# 学16和磊园。
		[[Vector3(123.61,0,-85.81),14,WEST,DORM]],
		[[Vector3(123.61,0,-54.84),13,WEST,CAMPUS]],
		[[Vector3(89.43,0,-64.22),6,WEST,VERGE]],
		# 摇篮路树池间的共享单车。斜停，保留内侧步道。
		[[Vector3(-54.38,.105,-108.73),4,SOUTH,STREET]],
		[[Vector3(20.56,.105,-119.42),4,NORTH,STREET]],
		[[Vector3(76.91,.105,-119.49),4,NORTH,STREET]],
		[[Vector3(195.61,.105,-109.98),4,SOUTH,STREET]],
		[[Vector3(245.62,.105,-121.23),4,NORTH,STREET]],
		[[Vector3(283.07,.105,-121.82),4,NORTH,STREET]],
		[[Vector3(326.86,.105,-122.27),4,NORTH,STREET]],
		[[Vector3(358.16,.105,-112.02),4,SOUTH,STREET]],
		[[Vector3(383.15,.105,-122.61),4,NORTH,STREET]],
		[[Vector3(426.76,.105,-123.31),4,NORTH,STREET]]
	]
	var contact := PlaneMesh.new()
	contact.size = Vector2(1.22,2.24)
	var shade := ShaderMaterial.new()
	shade.shader = preload("res://cycles/contact.gdshader")
	contact.material = shade
	var rng := RandomNumberGenerator.new()
	if not extra_lots.is_empty(): lots=extra_lots
	for lot in lots:
		var batches := {}
		for row in lot:
			_row(body,batches,rng,row[0],row[1],row[2],row[3])
		_contacts(body,batches,contact)
		for kind in batches:
			var poses:Array = batches[kind]
			_batch(body,MODELS[kind],poses,finish,false)
			_batch(body,MODELS[kind],poses,finish,true)
	return body

static func _row(body:StaticBody3D, batches:Dictionary, rng:RandomNumberGenerator, middle:Vector3, count:int, yaw:float, mix:int):
	rng.seed = hash(middle)
	var pitch := 1.025 if mix==STREET else (.941 if mix==DORM else .893)
	var options:Array = MIX[mix]
	var axis := Basis(Vector3.UP,yaw)
	for i in count:
		var kind:int = options[rng.randi()%options.size()]
		var palette:Array = PAINTS[kind]
		var enamel := Color(palette[rng.randi()%palette.size()]).srgb_to_linear()
		var x := (i-(count-1)*.5)*pitch+rng.randf_range(-.042,.042)
		var p := middle+axis*Vector3(x,0,rng.randf_range(-.114,.114))
		var turn := (.70 if mix==STREET else .036)+rng.randf_range(-.097,.097)
		var lean := rng.randf_range(.025,.063)
		var frame := axis*Basis(Vector3.UP,turn)*Basis(Vector3.BACK,lean)
		frame = frame.scaled(Vector3.ONE*rng.randf_range(.957,1.024))
		if not batches.has(kind): batches[kind]=[]
		batches[kind].append([Transform3D(frame,p),enamel])
	# 一排车只用一个略内缩的碰撞盒，避免脚踏和车把卡住角色。
	var shape := BoxShape3D.new()
	shape.size = Vector3((count-1)*pitch+.46,.90,1.31 if mix==STREET else 1.53)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.transform = Transform3D(axis,middle+Vector3.UP*.47)
	body.add_child(collider)

static func _batch(body:StaticBody3D, model:Mesh, poses:Array, finish:Material, distant:bool):
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = model.get_meta("distant") if distant else model
	mm.instance_count = poses.size()
	# 两个精度的中心完全一致，视距切换时不会有一段路两种模型都看不到。
	var bounds:AABB = poses[0][0]*model.get_aabb()
	for i in poses.size():
		mm.set_instance_transform(i,poses[i][0])
		mm.set_instance_custom_data(i,poses[i][1])
		bounds = bounds.merge(poses[i][0]*model.get_aabb())
	mm.custom_aabb = bounds
	var group := MultiMeshInstance3D.new()
	group.multimesh = mm
	group.material_override = finish
	group.visibility_range_end = FAR if distant else NEAR
	if distant:
		group.visibility_range_begin = NEAR
		group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(group)

# 小轮在背阴处仍需接触阴影。透明平面仅在近处显示，每组车位合为一次绘制。
static func _contacts(body:StaticBody3D, batches:Dictionary, plane:PlaneMesh):
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = plane
	var count := 0
	for kind in batches: count += batches[kind].size()
	mm.instance_count = count
	var i := 0
	for kind in batches:
		var shape := Color(.515,3.48,0.) if kind>=2 else Color(.525,4.91,0.)
		for pair in batches[kind]:
			var pose:Transform3D = pair[0]
			pose.basis = Basis(Vector3.UP,pose.basis.get_euler().y).scaled(pose.basis.get_scale())
			pose.origin.y += .005
			mm.set_instance_transform(i,pose)
			mm.set_instance_custom_data(i,shape)
			i += 1
	var group := MultiMeshInstance3D.new()
	group.multimesh = mm
	group.visibility_range_end = 37.
	group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(group)
