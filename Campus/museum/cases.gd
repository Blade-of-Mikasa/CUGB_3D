extends RefCounted
## Display rows have one glass draw and one per mineral shape. The larger
## scanned rocks are stand-ins, independent of the pictured collection.
const Light = preload("res://lighting.gd")
const Batch = preload("res://batch.gd")
const Specimens = preload("res://museum/specimens.gd")
const Kind = Specimens.Kind
const Models = preload("res://geology/exhibits.gd").MODELS
const PITCH = 2.36
const ALLOY = "818889"
const LABELS = [
	["岩石组成","岩浆作用","沉积作用","变质作用","地球物质"],
	["古生代海洋","软体动物","头足动物","菊石化石","海洋沉积"],
	["古生物化石","海相地层","化石的保存","古环境","生命的演化"],
	["矿物世界","岩石天地","硅酸盐","氧化物","碳酸盐"],
	["金属矿产","非金属矿产","矿石标本","矿床类型","矿物共生"],
	["石英族","长石族","自然元素","碳酸盐","硅酸盐","硫化物","卤化物","硫酸盐","氧化物","硼酸盐"]]
const GUIDES = [
	["岩石中的矿物\n比较颗粒的大小与颜色", "结晶与冷却\n寻找较大的斑晶", "沉积与成岩\n留意层面的变化", "温度和压力\n留意矿物的定向排列", "岩石的纹理\n比较颗粒的粗细"],
	["海洋中的生命\n观察身体两侧的对称性", "贝壳的轮廓\n寻找壳面上的生长线", "壳体与生长\n找一找壳体的开口", "旋卷的壳体\n从中心追踪螺旋线", "埋藏与保存\n想象标本原来的环境"],
	["古生物的形态\n观察外骨骼的轮廓", "海底的沉积\n寻找海洋生命的痕迹", "化石的细节\n留意表面的纹饰", "海洋环境\n比较不同的生活方式", "生命的多样性\n比较不同的身体结构"],
	["晶体的外形\n从侧面观察晶面", "岩石的结构\n关注颗粒间的边界", "物质的组成\n观察矿物的集合形态", "矿物的光泽\n比较亮面和暗面", "晶体的形态\n比较相邻晶面的夹角"],
	["金属光泽\n比较新鲜断口和表面", "材料与用途\n观察矿物的透明程度", "矿石与脉石\n寻找颜色分界", "成矿环境\n留意矿物的分布", "矿物的组合\n识别共生的不同颜色"],
	["晶体与晶簇\n数一数柱面的棱", "解理与断口\n观察平整的解理面", "矿物的光泽\n试着改变观察角度", "矿物的颜色\n比较同类标本的色差", "集合形态\n留意簇生的晶体",
	"晶面与条纹\n比较不同方向的反光", "晶体的形态\n观察相邻面的关系", "晶体与集合体\n寻找片状或柱状轮廓", "颜色与光泽\n观察矿物的表面", "晶体的习性\n观察晶体的伸展方向"]]
const COLORS = ["ecede2","65bb93","ac78cc","96b9d9","d9933f","904326","197d81","f0bd4d","64758d","dcc59e"]
const FOSSILS = ["e3c9a2","b48b5b","c59b79","837566","b89d79"]
static var glass:QuadMesh
var batches := {}

static func rock(parent:Node3D,at:Vector3,size:Vector3,index:int,yaw:=0.):
	var sample:Node3D = Models[posmod(index,Models.size())].instantiate()
	var mesh:MeshInstance3D = sample.get_child(0)
	var box := mesh.get_aabb()
	var stretch := Basis.from_scale(size/box.size)
	sample.basis = Basis(Vector3.UP,yaw)*stretch
	sample.position = at+Vector3.UP*(size.y*.5)-sample.basis*box.get_center()
	mesh.visibility_range_end = 27. if size.y>1. else 16.
	mesh.lod_bias = .34
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sample)

static func row(parent,at:Vector3,yaw:float,count:int,theme:int):
	var b := Batch.new(parent.node,"标本陈列",at,yaw)
	var cases = new()
	var dark := theme in [1,2,4] or (theme==5 and yaw>0.)
	var back := "3a4344" if dark else "8b9aa3"
	var border := "474844" if dark else "808484"
	var length := count*PITCH
	b.box(Vector3(0,.758,.059),Vector3(length,1.481,1.293),"",true)
	b.box(Vector3(0,.403,.015),Vector3(length,.741,1.098),border)
	b.box(Vector3(0,.092,.032),Vector3(length+.03,.156,1.139),"343a3e")
	b.box(Vector3(0,1.672,-.529),Vector3(length,2.858,.104),back,false,0,Batch.PANEL)
	b.box(Vector3(0,2.997,.023),Vector3(length+.013,.191,1.303),border,false,0,Batch.METAL)
	b.box(Vector3(0,2.889,-.031),Vector3(length-.16,.047,.534),"f5ecd9" if dark else "e2eef6",false,0,Batch.LAMP)
	for i in count:
		var p := Vector3((i+.5-.5*count)*PITCH,0,0)
		var n := posmod(i*7+roundi(at.x*6)+roundi(at.z*4),23)
		cases._cabinet(b,p,n,i%LABELS[theme].size(),dark,theme)
		Light.record(parent,at+(p+Vector3(-.213,2.98,.357)).rotated(Vector3.UP,yaw),.83)
		if i>0: b.box(p+Vector3(-PITCH*.5,1.548,.592),Vector3(.026,2.767,.027),ALLOY,false,0,Batch.METAL)
	for k in [-1,1]:
		var p := Vector3(k*length*.5,1.512,.034)
		b.box(p,Vector3(.066,2.973,1.223),border,true,0,Batch.METAL)
	cases._flush(b.node)
	b.flush(30.,false)

func _cabinet(b,p:Vector3,n:int,section:int,dark:bool,theme:int):
	var title:String = LABELS[theme][section]
	var paleontology := theme in [1,2]
	b.box(p+Vector3(0,.449,.575),Vector3(PITCH-.031,.607,.047),"434b4e" if dark else "a3a7a4")
	b.box(p+Vector3(0,.794,.062),Vector3(PITCH,.065,1.154),"cecac2")
	b.box(p+Vector3(0,1.412,.037),Vector3(PITCH,.053,1.079),ALLOY,false,0,Batch.METAL)
	b.box(p+Vector3(0,1.377,.042),Vector3(PITCH-.064,.034,.879),"e7f7fa",false,0,Batch.LAMP)
	# Inclined sample tray, with 3 individual stepped rows and accession cards.
	var tilt := Basis(Vector3.RIGHT,.208)
	var origin := p+Vector3(0,.953,.108)
	b.block(origin,Vector3(PITCH-.048,.063,.936),"394046" if dark else "cecebf",false,tilt)
	b.block(origin+tilt*Vector3(0,.355,-.471),Vector3(PITCH,.021,.031),ALLOY,false,tilt)
	_pane(origin+tilt.y*.303,Vector2(PITCH-.04,1.035),tilt*Basis(Vector3.RIGHT,-PI*.5))
	_pane(p+Vector3(0,1.084,.607),Vector2(PITCH-.035,.542))
	_pane(p+Vector3(0,2.147,.568),Vector2(PITCH-.035,1.428))
	for j in 3:
		for k in 6:
			var index := n*27+j*11+5*k
			var at := origin+tilt*Vector3((k-2.5)*.362,.054,(j-1)*.302-.033)
			b.block(at,Vector3(.273,.047,.182),"414749" if not dark else "908c83",false,tilt)
			var label := at+tilt*Vector3(.0,.016,.124)
			b.block(label,Vector3(.151,.008,.058),"f5f0db",false,tilt)
			for m in 2:
				b.block(label+tilt*Vector3(0,.005,m*.018-.007),Vector3(.102-m*.026,.002,.006),"6e685d",false,tilt)
			var s := .113+.041*sin(index)
			var style := Kind.ROUGH if index%5<3 else (index/7)%4
			var spin := tilt*Basis(Vector3.UP,.279*index)
			var size := Vector3(s*1.18,s,.97*s)
			if paleontology:
				style = Kind.AMMONITE if index%3==0 else Kind.SHELL
				spin*=Basis(Vector3.RIGHT,-PI*.5)
			if style==Kind.ROUGH:
				size*=1.19
			_item(at+tilt.y*(.049 if paleontology else .032),spin,size,style,index)
	var info := p+Vector3(.618,2.184,-.445)
	var ink := "f1eedf" if dark else "254153"
	b.box(info,Vector3(.951,1.196,.059),"1c282d" if dark else "767b72",false,0,Batch.LAMP)
	b.box(info+Vector3(0,.211,.039),Vector3(.773,.015,.008),"d9b376" if dark else "8f6a42")
	var text:Label3D = b.sign3d(title,info+Vector3(0,.387,.04),.125,0,ink)
	text.visibility_range_end=15.
	var guidance:Label3D=b.sign3d(GUIDES[theme][section],info+Vector3(0,-.018,.039),.071,0,ink)
	guidance.visibility_range_end=8.9
	var accession:Label3D=b.sign3d("CUGB    /    %02d  ·  %02d" % [theme+1,section+1],info+Vector3(0,-.406,.04),.055,0,ink)
	accession.visibility_range_end=5.4
	var foot := p+Vector3(-.414,1.469,-.032)
	b.box(foot,Vector3(1.112,.062,.722),"555658")
	if paleontology:
		var type:int = [Kind.TRILOBITE,Kind.SHELL,Kind.AMMONITE,Kind.AMMONITE,Kind.SHELL][section]
		var spin := Basis(Vector3.BACK,.213*sin(n))
		var size := Vector3(.744,.75,.684)
		if section==3: size*=1.273
		_item(foot+Vector3.UP*(.097+size.y*.5),spin,size,type,n)
		b.box(foot+Vector3.UP*.084,Vector3(.336,.163,.132),ALLOY)
		b.tube(foot,foot+Vector3.UP*.381,.042,"857455")
	elif (theme==0 or theme==4 or n%4==0) and theme!=5:
		rock(b.node,foot+Vector3.UP*.023,Vector3(1.044,.641+.187*cos(n),.633),n,.068*n)
	else:
		var form:int = [Kind.PRISM,Kind.BLADE,Kind.BOTRYOIDAL,Kind.BLADE,Kind.PRISM,
			Kind.CUBE,Kind.CUBE,Kind.BLADE,Kind.BOTRYOIDAL,Kind.PRISM][section]
		var color:int = [2,9,7,1,6,7,8,0,5,3][section] if theme==5 else n
		var size := Vector3(.949,.826+.116*cos(n),.814)
		_item(foot+Vector3.UP*.024,Basis(Vector3.UP,n*.743),size,form,color)
	var note := foot+Vector3(.296,.066,.303)
	b.block(note,Vector3(.323,.112,.024),"f5ebce",false,Basis(Vector3.RIGHT,-.55))
	var id:Label3D=b.sign3d(title,note+Vector3(0,.009,.015),.042,0,"452f1a")
	id.rotation.x=-.55
	id.visibility_range_end=4.8

func _pane(p:Vector3,size:Vector2,rot:=Basis.IDENTITY):
	if not glass:
		glass = QuadMesh.new()
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(.538,.645,.698,.086)
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.roughness = .099
		mat.metallic = .242
		glass.material = mat
	_queue(glass,Transform3D(rot*Basis.from_scale(Vector3(size.x,size.y,1)),p),Color.WHITE)

func _item(p:Vector3,rot:Basis,size:Vector3,kind:int,index:int):
	var palette := FOSSILS if kind>=Kind.AMMONITE else COLORS
	var tint := Color(palette[index%palette.size()])
	_queue(Specimens.sample(kind),Transform3D(rot*Basis.from_scale(size),p),tint.srgb_to_linear())

func _queue(mesh:Mesh,t:Transform3D,c:Color):
	if not batches.has(mesh):batches[mesh]=[]
	batches[mesh].append([t,c])

func _flush(parent:Node3D):
	for mesh in batches:
		var rows:Array = batches[mesh]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = rows.size()
		for i in rows.size():
			mm.set_instance_transform(i,rows[i][0])
			mm.set_instance_color(i,rows[i][1])
		var obj := MultiMeshInstance3D.new()
		obj.multimesh = mm
		obj.visibility_range_end = 21.
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(obj)

static func cover(parent:Node3D,base:Vector3,size:Vector3):
	var stack = new()
	stack._pane(base+Vector3.UP*size.y,Vector2(size.x,size.z),Basis(Vector3.RIGHT,-PI*.5))
	var mid := base+Vector3.UP*size.y*.5
	for s in [-1,1]:
		stack._pane(mid+Vector3.RIGHT*(s*.5*size.x),Vector2(size.z,size.y),Basis(Vector3.UP,PI*.5))
		stack._pane(mid+Vector3.BACK*(s*.5*size.z),Vector2(size.x,size.y))
	stack._flush(parent)

