extends RefCounted
const FINISH = preload("res://motors/automotive.gdshader")
const GROUND = preload("res://motors/ground.gdshader")
const MODELS = [
	preload("res://motors/saloon.res"),preload("res://motors/crossover.res"),
	preload("res://motors/courier.res"),preload("res://motors/shuttle.res"),
	preload("res://motors/hatch.res")
]
const DIM = [Vector2(1.81,4.68),Vector2(1.866,4.65),Vector2(1.748,4.65),Vector2(2.31,7.94),Vector2(1.746,3.91)]
const NEAR := 33.
const FAR := 194.

const PALETTE = [
	"e9e9e3","e4e3db","c6caca","b8b7b3","a7afb4","41474a","252931",
	"23303d","28292a","59707c","565354","822829","8ebdb4","c6b9af"
]
enum { SALOON, SUV, VAN, COACH, EV }
const NORTH := 0.
const SOUTH := PI
const HEIGHT := [1.43,1.64,1.93,2.89,1.55]

static func build(parent:Node3D, extra_lots:Array=[]) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "校车与停靠车辆"
	parent.add_child(body)
	var finish := ShaderMaterial.new()
	finish.shader = FINISH
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	var shade := ShaderMaterial.new()
	shade.shader = GROUND
	plane.material = shade
	# 每组按路段合批。首项是路面高度，其余车位依次写车型、x、z、朝向、涂装编号。
	var lots := [
		# 学院路两侧路肩。东门前整段留空。
		[0.022, [SALOON,552.54,-149.5,SOUTH,9],[EV,552.54,-142.71,SOUTH,12],[SUV,552.54,-136.41,SOUTH,0]],
		[0.022, [VAN,552.54,-87.12,SOUTH,1],[SALOON,552.54,-79.21,SOUTH,8]],
		[0.022, [SUV,552.54,-51.28,SOUTH,5],[EV,552.54,-44.26,SOUTH,1],[SALOON,552.54,-37.32,SOUTH,7]],
		[0.022, [COACH,552.54,48.54,SOUTH,0],[SUV,552.54,62.71,SOUTH,6]],
		[0.022, [SALOON,552.54,93.35,SOUTH,4],[SUV,552.54,100.06,SOUTH,0],[SALOON,552.54,109.25,SOUTH,8]],
		[0.022, [SUV,578.54,-125.64,NORTH,1],[SALOON,578.54,-117.31,NORTH,10]],
		[0.022, [SALOON,578.54,-63.25,NORTH,3],[EV,578.54,-57.01,NORTH,13],[VAN,578.54,-49.93,NORTH,0]],
		[0.022, [SUV,578.54,43.67,NORTH,9],[EV,578.54,50.24,NORTH,12],[SALOON,578.54,57.43,NORTH,11]],
		[0.022, [VAN,578.54,77.02,NORTH,2],[SALOON,578.54,86.11,NORTH,5]],
		# 体育馆东侧树池之间。两侧门廊和南北向车道保持畅通。
		[0.008, [SALOON,28.43,-88.12,SOUTH,0],[SUV,37.29,-79.63,NORTH,6]],
		[0.008, [SALOON,29.08,-70.58,SOUTH,7],[EV,38.05,-62.03,NORTH,12]],
		[0.008, [VAN,29.51,-52.71,SOUTH,2]],
		# 食堂北侧、自行车排间及配送点。
		[0.0, [SALOON,-74.34,-225.17,NORTH,5],[SUV,-60.41,-226.59,NORTH,0]],
		[0.0, [SALOON,-42.86,-225.04,NORTH,2]],
		[0.0, [VAN,-93.46,-218.14,SOUTH,0]],
		# 学14北、学1和学2西侧、学15南侧。
		[0.0, [SALOON,17.8,-227.57,NORTH,2],[SUV,20.91,-227.59,NORTH,6],[VAN,26.86,-227.65,NORTH,3],[SALOON,30.13,-227.69,SOUTH,1]],
		[0.0, [SALOON,64.58,-239.45,SOUTH,6],[EV,64.58,-232.93,SOUTH,1]],
		[0.0, [VAN,66.24,-218.82,NORTH,1],[SUV,66.25,-209.58,NORTH,9]],
		[0.0, [SALOON,64.12,-152.69,NORTH,10],[SUV,67.33,-152.72,NORTH,1]]
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 195203
	if not extra_lots.is_empty(): lots=extra_lots
	for lot in lots:
		var batches := {}
		var y:float = lot[0]
		for row in lot.slice(1):
			var kind:int = row[0]
			var yaw:float = row[3]+rng.randf_range(-.017,.017)
			var p := Vector3(row[1],y,row[2])
			var frame := Transform3D(Basis(Vector3.UP,yaw),p)
			var dye := Color(PALETTE[row[4]]).srgb_to_linear()
			dye.a = 0. if kind==EV else 1.
			if not batches.has(kind): batches[kind] = []
			batches[kind].append([frame,dye])
			_collider(body,frame,kind)
			if kind==COACH: _coach(body,frame)
		_contacts(body,batches,plane)
		for kind in batches:
			_batch(body,MODELS[kind],batches[kind],finish,false)
			_batch(body,MODELS[kind],batches[kind],finish,true)
	return body

static func _collider(body:StaticBody3D, frame:Transform3D, kind:int):
	var collider := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	var dim:Vector2 = DIM[kind]
	bounds.size = Vector3(dim.x-.09,HEIGHT[kind]-.17,dim.y-.21)
	collider.shape = bounds
	collider.transform = frame.translated(Vector3.UP*HEIGHT[kind]*.5)
	body.add_child(collider)

static func _coach(body:Node3D, frame:Transform3D):
	var sign := Label3D.new()
	sign.font = preload("res://batch.gd").font()
	sign.text = "校 园 班 车"
	sign.modulate = Color("f7af47")
	sign.pixel_size = .002
	sign.font_size = 87
	sign.outline_size = 0
	sign.double_sided = false
	sign.visibility_range_end = 58.
	sign.transform = frame*Transform3D(Basis(Vector3.RIGHT,.125)*Basis(Vector3.UP,PI),Vector3(0,2.324,-3.924))
	body.add_child(sign)
	for side in [-1.,1.]:
		var nameplate := Label3D.new()
		nameplate.font = sign.font
		nameplate.text = "地 大 校 园 班 车"
		nameplate.modulate = Color("21516c")
		nameplate.pixel_size = .002
		nameplate.font_size = 92
		nameplate.shaded = true
		nameplate.outline_size = 0
		nameplate.double_sided = false
		nameplate.visibility_range_end = 37.
		nameplate.transform = frame*Transform3D(Basis(Vector3.UP,PI*.5*side),Vector3(1.163*side,1.173,.04))
		body.add_child(nameplate)

static func _batch(body:Node3D, model:Mesh, poses:Array, finish:Material, distant:bool):
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = model.get_meta("distant") if distant else model
	mm.instance_count = poses.size()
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

static func _contacts(body:Node3D, batches:Dictionary, plane:PlaneMesh):
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = plane
	var count := 0
	for kind in batches: count += batches[kind].size()
	mm.instance_count = count
	var i := 0
	for kind in batches:
		var dim:Vector2 = DIM[kind]
		for pair in batches[kind]:
			var pose:Transform3D = pair[0]
			pose.basis = pose.basis.scaled_local(Vector3(dim.x*1.59,1,dim.y*1.26))
			pose.origin.y += .006
			mm.set_instance_transform(i,pose)
			mm.set_instance_custom_data(i,Color(.535,.449 if kind==COACH else (.514 if kind==EV else .478),0))
			i += 1
	var group := MultiMeshInstance3D.new()
	group.multimesh = mm
	group.visibility_range_end = 90.
	group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(group)

