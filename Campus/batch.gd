extends RefCounted
## Local coordinates. Draw calls are shared by primitives of the same shape and cell.
const SURFACE = preload("res://surface.gdshader")
const TILE = 1
const PAVEMENT = 2
const GRASS = 3
const BRICK = 4
const WINDOW = 5
const LAMP = 6
const SKYLINE = 7
const GRANITE = 8
const PLASTER = 9
const CEMENT = 10
const TERRAZZO = 11
const WOOD = 12
const FACE_BRICK = 13
const PAVERS = 14
const METAL = 15
const PANEL = 16
const GLASS = 17
const FAN = 18
const RUBBER = 19
const EARTH = 20
const POLISHED = 21
const LANTERN = 22
const PORCELAIN = 23
const ACOUSTIC = 24
const CARPET = 25
const BEECH = 26
const NOTICE = 27
const SLATE = 28
const LINEN = 29
const MOSAIC = 30
const ARCHIVE = 31

enum Shape { BOX, PANE, TUBE, BALL }
static var meshes: Array[Mesh] = []
static var fonts := {}
static var paints := {}
var node := Node3D.new()
var body := StaticBody3D.new()
var hits := 0
var transforms: Array[Transform3D] = []
var colors: Array[Color] = []
var shapes := PackedByteArray()

func _init(parent: Node, title: String, origin := Vector3.ZERO, yaw := 0.0):
	node.name = title
	node.position = origin
	node.rotation.y = yaw
	parent.add_child(node)
	node.add_child(body)
	if meshes.is_empty():
		var mat := ShaderMaterial.new()
		mat.shader = SURFACE
		mat.set_shader_parameter("shade_map",preload("res://light/shade.png"))
		mat.set_shader_parameter("courtyard",preload("res://surfaces/courtyard.jpg"))
		mat.set_shader_parameter("interiors",preload("res://surfaces/indoor.jpg"))
		mat.set_shader_parameter("finish_large",preload("res://surfaces/finish_2k.jpg"))
		mat.set_shader_parameter("relief_large",preload("res://surfaces/surface_2k.png"))
		mat.set_shader_parameter("finish_small",preload("res://surfaces/finish_1k.jpg"))
		mat.set_shader_parameter("relief_small",preload("res://surfaces/surface_1k.png"))
		var tube_mesh := CylinderMesh.new()
		tube_mesh.top_radius = .5
		tube_mesh.bottom_radius = .5
		tube_mesh.height = 1.
		tube_mesh.radial_segments = 12
		tube_mesh.rings = 0
		var ball_mesh := SphereMesh.new()
		ball_mesh.radial_segments = 20
		ball_mesh.rings = 9
		meshes.assign([BoxMesh.new(),QuadMesh.new(),tube_mesh,ball_mesh])
		for primitive in meshes: primitive.material = mat

func box(pos: Vector3, size: Vector3, color: String, solid := false, yaw := 0.0, style := 0):
	block(pos,size,color,solid,Basis(Vector3.UP,yaw),style)

func block(pos: Vector3, size: Vector3, color: String, solid: bool, basis: Basis, style := 0, shape_id := Shape.BOX):
	if size.x <= 0 or size.y <= 0 or size.z <= 0: return
	if color:
		var center := pos
		if style == WINDOW or style == GLASS:
			# A real outward-facing plane instead of a fragment discard on every object.
			shape_id = Shape.PANE
			center += basis.z * size.z * .5
		shapes.append(shape_id)
		transforms.push_back(Transform3D(basis * Basis.from_scale(size),center))
		if not paints.has(color): paints[color] = Color(color).srgb_to_linear()
		var c: Color = paints[color]
		c.a = float(style)
		colors.push_back(c)
	if solid:
		# Bound the cost of updating Jolt compound shapes when streaming large floors.
		if hits==96:
			body = StaticBody3D.new()
			node.add_child(body)
			hits = 0
		hits += 1
		var shape := BoxShape3D.new()
		shape.size = size
		var id := body.create_shape_owner(body)
		body.shape_owner_set_transform(id, Transform3D(basis,pos))
		body.shape_owner_add_shape(id, shape)

func beam(start: Vector3, end: Vector3, thickness: float, color: String, solid := false):
	var diff := end - start
	if diff.is_zero_approx(): return
	block((start+end)/2,Vector3(thickness,diff.length(),thickness),color,solid,
		Basis(Quaternion(Vector3.UP,diff.normalized())))

func tube(start: Vector3, end: Vector3, diameter: float, color: String, style := METAL):
	var diff := end - start
	if diff.is_zero_approx(): return
	block((start+end)*.5, Vector3(diameter,diff.length(),diameter), color, false,
		Basis(Quaternion(Vector3.UP,diff.normalized())),style,Shape.TUBE)

func globe(center: Vector3, dimensions: Vector3, color: String, style := 0):
	block(center,dimensions,color,false,Basis.IDENTITY,style,Shape.BALL)

static func font(brush := false) -> SystemFont:
	if not fonts.has(brush):
		var f := SystemFont.new()
		f.font_names = ["STXingkai","KaiTi","KaiTi SC","Microsoft YaHei"] if brush else ["Microsoft YaHei","PingFang SC","Noto Sans CJK SC"]
		f.font_weight = 650
		fonts[brush] = f
	return fonts[brush]

func sign3d(text: String, at: Vector3, h: float, yaw := 0.0, hex := "fff9de", brush := false) -> Label3D:
	var label := Label3D.new()
	label.position = at
	label.rotation.y = yaw
	label.font = font(brush)
	label.font_size = 92
	label.pixel_size = h / 92.0
	label.outline_size = 3 if brush else 0
	label.outline_modulate = Color("402718")
	label.modulate = Color(hex)
	label.text = text
	label.double_sided = false
	label.shaded = false
	label.visibility_range_end = clampf(220*h,24,320)
	node.add_child(label)
	return label

func flush(distance := 0.0, shadows := true, start_distance := 0.):
	flush_tiles(0.,distance,shadows,start_distance)

func flush_tiles(cell:float, distance:float, shadows := true, start_distance := 0.):
	if transforms.is_empty(): return
	var groups := {}
	for i in transforms.size():
		var p := transforms[i].origin
		var key := Vector3i(0,shapes[i],0)
		if cell>0.:
			key.x = floori(p.x/cell)
			key.z = floori(p.z/cell)
		if not groups.has(key): groups[key]=[]
		groups[key].append(i)
	for key in groups:
		var ids:Array = groups[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = meshes[key.y]
		mm.instance_count = ids.size()
		for i in ids.size():
			mm.set_instance_transform(i,transforms[ids[i]])
			mm.set_instance_custom_data(i,colors[ids[i]])
		var render := MultiMeshInstance3D.new()
		render.multimesh = mm
		render.visibility_range_end = distance
		render.visibility_range_begin = start_distance
		if not shadows: render.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(render)
	transforms.clear()
	colors.clear()
	shapes.clear()

