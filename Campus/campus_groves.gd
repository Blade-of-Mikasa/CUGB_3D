extends RefCounted
## 学院路鑫园、森园。两个公园均沿用全校的植被、石材、铺地和路灯材质。
const B=preload("res://batch.gd")
const Trees=preload("res://trees.gd")
const SLATE:="364147"
const STONE:="b9b09d"
const BARK:="504133"
const TRIM:="8b8c80"
const MARBLE:="d8cfb8"
const FIGURE:=Vector2(-45.48,-254.2)
const ROCK:=Vector3(0.,.573,0.)
const HEIGHT_SCALE:=1.163
const SHADOW:="beb298"
const DUST:="d2c5ac"
const BRIGHT:="e1d9c7"
var statue
var carving:=SurfaceTool.new()
var prop
var paving
var detail
var tree:Callable
var rng:=RandomNumberGenerator.new()
var covered:={}
var in_xin:=true
var maples:Array[Transform3D]=[]

static func build(furniture,pavement,plant:Callable):
	var garden:=new()
	garden.prop=furniture
	garden.paving=pavement
	garden.detail=B.new(furniture.node,"鑫园与森园近景")
	garden.tree=plant
	garden.rng.seed=521031
	garden._xin()
	garden.in_xin=false
	garden._sen()
	garden.detail.flush_tiles(34.,97.)

# 两片微地形向路边自然收坡。鑫园东北角退让餐厅，不采用完整外接矩形。
func _height(x:float,z:float)->float:
	if not in_xin:return .027
	if x< -63. or x>12. or z< -296. or z> -243.:return .012
	if x> -8. and z< -270.:return .016
	var edge:=minf(minf(x+63.,12.-x),minf(z+296.,-243.-z))
	edge=minf(edge,maxf(-8.-x,z+270.))
	var ridge:=1.16*exp(-pow((x+34.)/10.8,2.)-pow((z+276.)/7.6,2.))
	ridge+=.65*exp(-pow((x+16.)/11.,2.)-pow((z+269.)/6.6,2.))
	ridge+=.43*exp(-pow((x+4.)/8.9,2.)-pow((z+251.)/7.23,2.))
	ridge+=.51*exp(-pow((x+53.)/6.27,2.)-pow((z+269.)/9.05,2.))
	return .026+ridge*smoothstep(0.,4.81,edge)

func _pos(x:float,z:float,raise:=0.)->Vector3:
	return Vector3(x,_height(x,z)+raise,z)

func _tilt(p:Vector3,yaw:float)->Basis:
	var dx:=_height(p.x+.5,p.z)-_height(p.x-.5,p.z)
	var dz:=_height(p.x,p.z+.5)-_height(p.x,p.z-.5)
	var n:=Vector3(-dx,1.,-dz).normalized()
	var r:=Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var forward:=r.cross(n).normalized()
	return Basis(n.cross(forward),n,forward)

func _mesh(st:SurfaceTool,title:String,tint:String,style:int,collision:=false):
	st.index()
	var mesh:=st.commit()
	mesh.surface_set_material(0,B.meshes[0].material)
	var group:=MultiMesh.new()
	group.transform_format=MultiMesh.TRANSFORM_3D
	group.use_custom_data=true
	group.mesh=mesh
	group.instance_count=1
	var color:=Color(tint).srgb_to_linear()
	color.a=style
	group.set_instance_custom_data(0,color)
	group.set_instance_transform(0,Transform3D.IDENTITY)
	var item:=MultiMeshInstance3D.new()
	item.name=title
	item.multimesh=group
	item.visibility_range_end=363.
	if style!=B.GRANITE:item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	prop.node.add_child(item)
	if collision:
		var body:=StaticBody3D.new()
		var shape:=CollisionShape3D.new()
		shape.shape=mesh.create_trimesh_shape()
		body.add_child(shape)
		prop.node.add_child(body)

func _lawn_mesh():
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points:=[]
	var normals:=[]
	for z in range(-296,-242):
		var row:=PackedVector3Array()
		var dirs:=PackedVector3Array()
		for x in range(-63,13):
			var p:=_pos(x,z)
			row.append(p)
			dirs.append(_tilt(p,0).y)
		points.append(row)
		normals.append(dirs)
	for j in 53:
		for i in 75:
			if i>=55 and j<26:continue
			for k in [0,1,3,0,3,2]:
				var ix:int=i+(k%2)
				var iz:int=j+(k/2)
				st.set_normal(normals[iz][ix])
				st.add_vertex(points[iz][ix])
	_mesh(st,"鑫园草坡","749545",B.GRASS,true)

func _mask(p:Vector3,w:float,d:float):
	for x in range(ceili(p.x-w*.5-1.035),floori(p.x+w*.5+1.035)+1):
		for z in range(ceili(p.z-d*.5-1.035),floori(p.z+d*.5+1.035)+1):
			covered[Vector2i(x,z)]=true

func _grass(x0:int,z0:int,x1:int,z1:int):
	for x in range(x0,x1,2):
		for z in range(z0,z1,2):
			if covered.has(Vector2i(x,z)):continue
			tree.call(_pos(x+rng.randf_range(-.24,.24),z+rng.randf_range(-.24,.24),.004),5,rng.randf_range(.931,1.123))

func _spline(nodes:Array)->Curve3D:
	var curve:=Curve3D.new()
	for i in nodes.size():
		var prev:Vector2=Vector2(nodes[maxi(i-1,0)][0],nodes[maxi(i-1,0)][1])
		var next:Vector2=Vector2(nodes[mini(i+1,nodes.size()-1)][0],nodes[mini(i+1,nodes.size()-1)][1])
		var d:=(next-prev)/6.
		var tangent:=Vector3(d.x,0,d.y)
		curve.add_point(Vector3(nodes[i][0],0,nodes[i][1]),-tangent,tangent)
	curve.bake_interval=.173
	return curve

func _slabs(nodes:Array,width:float,step:=.594,lift:=.027):
	var curve:=_spline(nodes)
	var distance:=curve.get_baked_length()
	var n:=maxi(2,roundi(distance/step))
	var pitch:=distance/n
	for i in n:
		var mid:=curve.sample_baked(pitch*(i+.5),true)
		var v:=curve.sample_baked(pitch*(i+1),true)-curve.sample_baked(pitch*i,true)
		var yaw:=atan2(-v.z,v.x)
		var p:=_pos(mid.x,mid.z,lift-.067)
		_mask(p,width,width)
		var t:=_tilt(p,yaw)
		var tone:String=["ccc6b0","bfbba9","d2cab4","c4c1b4"][rng.randi()%4]
		paving.block(p,Vector3(pitch*.854,.134,width),tone,false,t,B.GRANITE)

func _path(nodes:Array,width:float,tint:String,style:int,lift:=.017):
	var curve:=_spline(nodes)
	var n:=ceili(curve.get_baked_length()/.489)
	var pitch:=curve.get_baked_length()/n
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last_l:Vector3
	var last_r:Vector3
	for j in n+1:
		var center:=curve.sample_baked(pitch*j,true)
		var v:=curve.sample_baked(mini(j+1,n)*pitch,true)-curve.sample_baked(maxi(j-1,0)*pitch,true)
		var side:=v.normalized().cross(Vector3.UP)*width*.5
		var left:=_pos(center.x-side.x,center.z-side.z,lift)
		var right:=_pos(center.x+side.x,center.z+side.z,lift)
		if j:
			var normal:=(right-left).cross(left-last_l).normalized()
			for point in [last_l,left,right,last_l,right,last_r]:
				st.set_normal(normal)
				st.add_vertex(point)
			if not in_xin and (absf(center.x-329.876)>8.638 or absf(center.z+187.174)>7.419):
				for segment in [[last_l,left],[last_r,right]]:
					var a:Vector3=segment[0]
					var c:Vector3=segment[1]
					if _curb_clear((a+c)*.5): detail.beam(a,c,.058,STONE)
		last_l=left
		last_r=right
		_mask(center,width,width)
	_mesh(st,"林下曲径",tint,style)

# 林间路口的镶边在两条道路并入的一侧断开。
func _curb_clear(p:Vector3)->bool:
	var v:=Vector2(p.x,p.z)
	if absf(p.x-329.876)<8.797 and absf(p.z+187.174)<7.525:return false
	if v.distance_to(Vector2(315.98,-187.299))<2.007:return false
	if v.distance_to(Vector2(330.616,-169.98))<2.419:return false
	return true

func _shrub_line(nodes:Array,size:float):
	var curve:=_spline(nodes)
	var n:=ceili(curve.get_baked_length()/(size*.801))
	for i in n+1:
		var p:=curve.sample_baked(curve.get_baked_length()*i/n)
		tree.call(_pos(p.x,p.z),4,size*rng.randf_range(.971,1.029))

func _garden_light(p:Vector3):
	# 矮灯距路边半步，顶部略向外挑出。
	prop.box(p+Vector3.UP*.202,Vector3(.143,.404,.143),SLATE,false,0,B.METAL)
	detail.box(p+Vector3.UP*.033,Vector3(.191,.065,.191),"262a2c")
	detail.box(p+Vector3.UP*.498,Vector3(.132,.201,.132),"fff4d0",false,0,B.LANTERN)
	for k in 4:
		var a:=PI*(.25+.5*k)
		detail.box(p+Vector3(.094*sin(a),.5,.094*cos(a)),Vector3(.018,.223,.017),SLATE,false,0,B.METAL)
	detail.box(p+Vector3.UP*.619,Vector3(.193,.053,.193),TRIM,false,0,B.METAL)
	detail.box(p+Vector3.UP*.64,Vector3(.135,.026,.135),SLATE,false,0,B.METAL)

func _xin():
	_lawn_mesh()
	# 南侧餐饮中心马路，草坪内保留大块开敞面，东西向踏石在雕塑北侧汇合。
	_path([[-58.8,-242.4],[-54.2,-249.42],[-51.9,-258.64],[-54.7,-272.41],[-50.31,-288.71],[-44.05,-296.7]],1.935,"beb8a2",B.PAVERS)
	_slabs([[-36.43,-242.69],[-38.07,-250.1],[-37.22,-254.43],[-34.678,-258.12],[-32.27,-261.93],[-31.45,-271.02],[-23.81,-284.37],[-21.51,-296.1]],1.251)
	_slabs([[-64.39,-268.72],[-52.87,-264.51],[-43.07,-264.43],[-32.27,-261.93],[-24.74,-263.07],[-12.974,-260.48],[-4.71,-261.72],[5.42,-263.19],[13.97,-261.77]],1.144,.634,.036)
	_slabs([[-10.23,-242.51],[-13.41,-248.79],[-13.21,-255.4],[-12.974,-260.48],[-7.86,-265.24],[-4.81,-269.86]],1.013,.521,.038)
	_slabs([[-51.27,-287.69],[-44.83,-283.64],[-32.67,-285.26],[-23.81,-284.37],[-16.89,-283.17],[-8.87,-286.16]],1.237,.547,.042)
	for row in [[-58.5,-246.2],[-52.3,-251.8],[-50.6,-258.3],[-54.21,-266.224],[-52.124,-275.6],[-50.21,-283.16],[-42.77,-244.26],[-34.3,-244.24],[-22.57,-244.52],[-12.42,-244.51],[-2.35,-244.31],[8.81,-244.39],[10.83,-257.42],[-32.74,-267.22],[-30.19,-263.534],[-14.6,-256.27],[-7.04,-260.28],[-14.88,-282.568],[-24.063,-287.21],[-44.21,-285.41]]:
		_garden_light(_pos(row[0],row[1]))
	for row in [[-58.5,-252.2,1,.83],[-58.6,-260.2,1,.86],[-59.85,-268.1,1,.81],[-59.13,-277.7,0,.856],[-60.48,-288.9,2,.866],[-55.36,-290.44,2,.916],[-43.41,-290.82,0,1.03],[-35.63,-292.48,3,.86],[-27.71,-291.4,0,.81],[-17.8,-291.34,1,.76],[-11.29,-292.18,2,.848],[-48.67,-276.11,0,.752],[-38.64,-278.24,2,.777],[-26.21,-276.58,0,.692],[-13.94,-276.14,0,.777],[-43.97,-276.88,2,.74],[-38.27,-282.23,0,.717],[-30.78,-279.74,2,.579],[-19.11,-277.31,0,.804],[-15.48,-271.23,2,.56],[-44.937,-288.203,1,.623],[-10.79,-273.82,1,.556],[9.7,-267.96,1,.567],[6.82,-258.38,0,.544]]:
		tree.call(_pos(row[0],row[1]),row[2],row[3])
	for row in [[-41.91,-270.96,.45],[-46.83,-269.18,.43],[-36.83,-265.73,.393],[-20.94,-273.04,.456],[-13.4,-267.69,.479],[-5.3,-266.74,.448],[2.51,-266.2,.381],[7.23,-249.65,.42],[-47.28,-287.081,.459],[-29.75,-288.952,.418]]:
		_maple(_pos(row[0],row[1]),row[2])
	_shrub_line([[-34.28,-279.2],[-30.92,-274.67],[-26.65,-272.54],[-23.893,-274.39]],1.33)
	_shrub_line([[-22.4,-267.86],[-20.1,-266.78],[-17.81,-267.18],[-16.06,-269.41]],1.124)
	_shrub_line([[-60.58,-264.37],[-58.45,-262.926],[-57.774,-256.77]],1.034)
	_shrub_line([[-9.42,-258.19],[-5.51,-257.63],[-2.91,-255.36],[-2.69,-252.52]],1.14)
	_shrub_line([[-45.78,-279.66],[-40.57,-280.03],[-39.52,-278.24]],1.168)
	_shrub_line([[-60.71,-283.614],[-56.73,-285.261],[-55.26,-289.95]],.94)
	_stone(_pos(-34.817,-267.161),Vector3(2.55,1.37,1.22),"ceb792",.537)
	_stone(_pos(-36.12,-266.72),Vector3(1.01,.623,.87),"b4a181",-.383)
	_stone(_pos(-8.418,-267.66),Vector3(2.09,1.117,1.29),"c1ad8c",-.408)
	_stone(_pos(-53.03,-287.116),Vector3(1.48,.77,.96),"b7a58b",.356)
	_geologist()
	_short_grass()
	_flush_maples()

# 复用校园阔叶树的枝叶几何及树皮，对小型彩叶树设置独立的叶片透光。
func _maple(p:Vector3,size:float):
	var yaw:=rng.randf()*TAU
	maples.append(Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3(size*1.42,size,size*1.42)),p))
	prop.box(p+Vector3.UP*.792,Vector3(size*.349,1.51,size*.349),"",true)

func _flush_maples():
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D sprigs : source_color, filter_linear_mipmap, repeat_disable;
varying float hue;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    hue=.5+.5*sin(MODEL_MATRIX[3].x*4.1);
    VERTEX.xz+=COLOR.b*.054*vec2(.72,.44)*sin(TIME*1.57+p.x*.61+p.z*.39);
}
void fragment(){
    if(!FRONT_FACING)NORMAL=-NORMAL;
    vec4 t=texture(sprigs,UV,-.78);
    ALPHA=t.a;
    ALPHA_SCISSOR_THRESHOLD=.431;
    vec3 maple=mix(vec3(.71,.104,.091),vec3(1.,.272,.112),hue);
    ALBEDO=maple*dot(t.rgb,vec3(.42,1.56,.31))*COLOR.r;
    ROUGHNESS=.89;
    BACKLIGHT=ALBEDO*.62;
}
"""
	var foliage:=ShaderMaterial.new()
	foliage.shader=shader
	foliage.set_shader_parameter("sprigs",preload("res://botany/sprigs.png"))
	var wood:=ShaderMaterial.new()
	wood.shader=Trees.BARK
	wood.set_shader_parameter("bark",preload("res://botany/bark_willow_02_diff_1k.jpg"))
	wood.set_shader_parameter("grain",preload("res://botany/bark_willow_02_nor_gl_1k.jpg"))
	for lod in 2:
		var canopy:=Trees.Canopy.new()
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=canopy.generate(0,lod,wood,foliage)
		mm.instance_count=maples.size()
		for i in maples.size():mm.set_instance_transform(i,maples[i])
		var item:=MultiMeshInstance3D.new()
		item.multimesh=mm
		item.name="鑫园彩叶树"
		item.visibility_range_end=56. if lod==0 else 176.
		item.visibility_range_begin=0. if lod==0 else 56.
		prop.node.add_child(item)

func _stone(p:Vector3,size:Vector3,tint:String,yaw:float):
	var basis:=Basis(Vector3.UP,yaw)
	var t:=Transform3D(basis,p)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r0:=PackedVector3Array()
	var h:=[-.14,.08,.385,.64,.873,.969]
	for j in h.size():
		var ring:=PackedVector3Array()
		for i in 12:
			var a:=TAU*i/12.
			var radius:float=[.412,.501,.462,.384,.273,.107][j]*(.93+.113*sin(3.*a)+.071*cos(5.*a+j))
			var offset:=Vector3(cos(a)*radius-.086*j/5.,h[j]+sin(i*5.43+j)*.059,sin(a)*radius)
			ring.append(t*(offset*size))
		if j>0:
			for i in 12:
				var k:=(i+1)%12
				for tri in [[ring[i],r0[i],r0[k]],[ring[i],r0[k],ring[k]]]:
					_face(st,tri[0],tri[1],tri[2],p+Vector3.UP*size.y*.18)
		r0=ring
	for i in 12:_face(st,r0[i],r0[(i+1)%12],t*(Vector3(-.082,1.04,0)*size),p)
	_mesh(st,"卧石",tint,B.GRANITE)
	prop.box(p+Vector3.UP*size.y*.324,size*Vector3(.729,.72,.736),"",true,yaw)
	_mask(p,size.x,size.z)

func _face(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,inside:Vector3):
	var n:=(c-a).cross(b-a).normalized()
	var reverse:=n.dot(a-inside)<0.
	st.set_normal(-n if reverse else n)
	st.add_vertex(a)
	st.add_vertex(c if reverse else b)
	st.add_vertex(b if reverse else c)


# 教4楼北面保留步行带，林下主路对接综合教学楼台阶。
func _sen():
	paving.box(Vector3(329.82,.008,-187.39),Vector3(41.27,.038,42.53),"668542",false,0,B.GRASS)
	_path([[328.,-214.39],[328.46,-206.28],[329.65,-199.16],[329.89,-192.26],
		[329.89,-183.81],[329.89,-176.06],[330.73,-170.34],[332.24,-163.27]],3.367,"b8af96",B.PAVERS,.022)
	_path([[305.82,-187.6],[312.8,-187.335],[319.29,-187.08],[329.87,-187.06],
		[340.89,-187.084],[347.41,-187.411],[352.21,-188.04]],2.731,"b6ae9c",B.PAVERS,.017)
	_path([[316.61,-211.18],[316.32,-204.67],[318.13,-199.12],[317.57,-194.311],[315.41,-188.27]],1.512,"b4a68b",B.GRANITE,.022)
	_path([[346.148,-211.35],[342.181,-205.64],[338.359,-199.28],[336.414,-192.93],[336.517,-187.49]],1.497,"c1b099",B.GRANITE,.022)
	_path([[316.62,-186.7],[316.721,-178.36],[320.867,-174.92],[324.786,-173.594],[330.616,-169.98]],1.366,"c8bca8",B.GRANITE,.022)
	_path([[336.544,-187.05],[338.669,-179.687],[343.325,-174.58],[342.967,-164.01]],1.703,"c1b6a4",B.GRANITE,.023)
	# 照片中的灰褐色分块地砖、散植大树和低矮围坐石凳。
	var center:=Vector3(329.876,.061,-187.174)
	paving.box(center-Vector3.UP*.031,Vector3(17.314,.063,14.738),"aaa38d",false,0,B.PAVERS)
	_mask(center,17.315,14.74)
	for i in 8:
		for k in 7:
			if (i+k)%3!=1:continue
			var square:=center+Vector3((i-3.5)*2.125,.001,(k-3.)*2.058)
			paving.box(square,Vector3(2.119,.015,2.048),"94886c" if i%2 else "c3a470",false,0,B.PAVERS)
	for h in [-1.,1.]:
		paving.box(center+Vector3(h*8.614,.008,0),Vector3(.148,.029,14.707),"847e6e",false,0,B.GRANITE)
		paving.box(center+Vector3(0,.008,h*7.29),Vector3(17.27,.031,.145),"928c77",false,0,B.GRANITE)
		for i in 3:
			var p:=center+Vector3((i-1.)*6.305,.0,h*5.607)
			if i==1:p.x+=2.31
			if i==2 and h<0:p.x+=1.245
			_sen_tree(p,3,.844 if i==1 else .927)
	# 中央树干两侧各一组石凳；导航点在树西南，可笔直往北走。
	for h in [-1.,1.]:
		_sen_tree(center+Vector3(-4.074,0.,h*2.459),3,.661)
		_sen_tree(center+Vector3(-1.328,0.,h*2.48),3,.646)
	var seat_tree:=center+Vector3(3.697,0,.104)
	_sen_tree(seat_tree,0,1.337)
	for k in 4:
		var yaw:=k*PI/2.
		_bench(seat_tree+Vector3.BACK.rotated(Vector3.UP,yaw)*1.44,yaw,2.189)
	for h in [-1.,1.]:
		_bench(center+Vector3(-2.28,.0,5.875*h),0.,2.412)
		_bench(center+Vector3(-6.44,.0,3.29*h),PI/2,2.262)
	for row in [[312.312,-170.46,1,.948],[315.802,-168.638,0,.789],[321.413,-167.315,3,.827],[326.328,-167.63,2,.747],
		[332.679,-174.31,1,.731],[338.247,-170.371,1,.941],[346.984,-169.273,0,.991],[344.861,-176.163,2,.768],
		[312.21,-177.372,0,1.021],[315.214,-173.43,2,.837],[321.47,-177.437,0,.834],[326.22,-176.851,1,1.05],
		[342.231,-182.578,1,.921],[348.18,-180.329,3,.838],[313.472,-183.371,3,.812],[318.163,-183.003,2,.794],
		[310.851,-196.41,1,.822],[314.513,-200.662,0,.943],[313.531,-191.371,2,.758],[320.89,-197.863,0,1.141],
		[324.43,-201.989,1,.93],[323.871,-207.142,3,.892],[319.272,-205.544,0,.829],[311.35,-206.193,2,.765],
		[326.057,-197.851,1,.798],[333.61,-196.719,2,.647],[333.44,-201.145,1,.931],[332.495,-206.283,3,1.041],
		[337.611,-205.716,0,.837],[343.313,-198.44,1,.957],[345.482,-193.401,0,.989],[348.37,-190.041,2,.748],
		[348.08,-203.637,3,.787],[341.265,-194.232,1,.95],[340.293,-190.34,0,.654],[349.015,-197.141,1,.743]]:
		var p:=_pos(row[0],row[1])
		tree.call(p,row[2],row[3])
		if row[0]<314. or row[0]>346. or row[1]< -198.:
			_tree_tag(p,row[3],row[2])
	# 成排矮篱只做林缘分隔，主要路口保持敞开。
	_shrub_line([[309.73,-170.11],[309.73,-175.17],[309.741,-181.11]],.695)
	_shrub_line([[310.031,-196.6],[310.092,-201.74],[310.387,-207.84],[314.393,-207.85]],.72)
	_shrub_line([[349.625,-190.91],[349.613,-198.03],[349.124,-205.83]],.647)
	_shrub_line([[346.291,-166.904],[349.253,-168.34],[349.823,-175.19]],.639)
	for row in [[311.27,-184.561],[319.571,-191.47],[318.696,-181.701],[327.572,-196.347],
		[326.214,-205.641],[332.27,-177.325],[339.171,-191.427],[340.011,-184.357],
		[336.891,-198.69],[344.01,-185.326],[342.54,-177.678],[320.574,-173.089]]:
		_garden_light(_pos(row[0],row[1]))
	for row in [[319.272,-194.843],[325.325,-178.611],[335.11,-179.003],[335.257,-197.22],
		[345.764,-190.388],[318.007,-205.813],[349.05,-183.353],[312.07,-191.68]]:
		_magnolia(_pos(row[0],row[1]))
	_stone(_pos(323.617,-197.636),Vector3(1.661,.672,1.083),"a39982",-.42)
	_stone(_pos(335.516,-173.041),Vector3(1.762,.81,1.098),"b1a68d",.46)
	_stone(_pos(336.013,-174.036),Vector3(.87,.538,.683),"a59785",.731)
	_forest_sign(_pos(327.37,-173.528),.016)
	_twin_tree(_pos(320.673,-202.169))
	for p in [Vector3(320.45,.026,-189.86),Vector3(340.137,.026,-184.96)]:
		_bin(p)
	_grass(311,-207,350,-165)

func _sen_tree(p:Vector3,kind:int,size:float):
	tree.call(p+Vector3.UP*.009,kind,size)
	prop.box(p+Vector3.UP*.023,Vector3(1.226,.048,1.226),"89775e",false,0,B.EARTH)
	for i in [-1.,1.]:
		detail.box(p+Vector3(.623*i,.043,0),Vector3(.058,.063,1.278),"837e70",false,0,B.GRANITE)
		detail.box(p+Vector3(0,.043,.623*i),Vector3(1.199,.063,.057),"837e70",false,0,B.GRANITE)
	for i in 15:
		var angle:=i*2.371
		var r:=rng.randf_range(.351,.604)
		detail.box(p+Vector3(r*sin(angle),.055,r*cos(angle)),Vector3(.082,.026,.059),"96836d" if i%2 else "c3ab83",false,angle,B.CEMENT)
	for j in 21:
		var angle:=rng.randf()*TAU
		var r:=rng.randf_range(.684,3.34)
		var point:=p+Vector3(r*sin(angle),.014,r*cos(angle))
		detail.box(point,Vector3(.071,.008,.046),"ad8248" if j%2 else "b79e4d",false,angle,B.WOOD)

func _bench(p:Vector3,yaw:float,length:float):
	var frame:=Transform3D(Basis(Vector3.UP,yaw),p)
	for h in [-1.,1.]:
		var q:=frame*Vector3(h*(length*.5-.249),.204,0.)
		prop.box(q,Vector3(.189,.398,.451),"8e887a",false,yaw,B.GRANITE)
		prop.box(q-Vector3.UP*.166,Vector3(.25,.081,.478),"736d5e",false,yaw,B.GRANITE)
	prop.box(p+Vector3.UP*.432,Vector3(length,.124,.518),"b8b1a0",false,yaw,B.GRANITE)
	prop.box(p+Vector3.UP*.503,Vector3(length-.036,.022,.489),"c9c3ae",false,yaw,B.POLISHED)
	prop.box(p+Vector3.UP*.256,Vector3(length,.503,.5),"",true,yaw)

func _tree_tag(p:Vector3,size:float,kind:int):
	var r:float=[.249,.196,.214,.295][kind]*size
	var q:=p+Vector3(0,1.418,r)
	detail.box(q,Vector3(.194,.119,.021),"204857",false,0,B.METAL)
	detail.box(q+Vector3(.0,-.033,.014),Vector3(.171,.012,.006),"a0bfc0")
	detail.sign3d(["国槐","银杏","油松","杨树"][kind],q+Vector3(0,.017,.017),.051)

func _forest_sign(p:Vector3,yaw:float):
	var frame:=Basis(Vector3.UP,yaw)
	var tilt:=frame*Basis(Vector3.RIGHT,-.182)
	var at:=p+Vector3.UP*.869
	prop.block(at,Vector3(.872,.656,.083),"305056",false,tilt,B.METAL)
	detail.block(at+tilt.z*.058,Vector3(.819,.604,.039),"e5debe",false,tilt)
	for k in [-1.,1.]:
		var point=p+frame.x*.318*k
		detail.tube(point,point+Vector3.UP*.726,.054,"324847")
	var name_label=prop.sign3d("森 园",at+tilt.y*.104+tilt.z*.086,.178,0.,"234741",true)
	name_label.outline_size=0
	name_label.basis=tilt
	var small_label=prop.sign3d("十年树木   百年树人",at-tilt.y*.122+tilt.z*.086,.071,0.,"394d44")
	small_label.basis=tilt

func _twin_tree(p:Vector3):
	var meet:=p+Vector3(.228,3.471,-.32)
	for h in [-1.,1.]:
		var foot=p+Vector3.RIGHT*1.351*h
		prop.box(foot+Vector3.UP*.958,Vector3(.271,1.894,.274),"",true)
		var last=foot
		for i in 8:
			var k:float=(i+1.)/8.
			var q=foot.lerp(meet,k)+Vector3.RIGHT*h*.361*sin(k*PI)
			prop.tube(last,q,.347-k*.123,"e3e2ce" if i<2 else BARK,B.WOOD)
			last=q
		var shoulder=meet+Vector3(h*.711,1.016,-.16)
		prop.tube(meet,shoulder,.216,BARK,B.WOOD)
		for i in 4:
			var tip=shoulder+Vector3(h*(.169+i*.457),1.42+.15*i,-1.067+i*.66)
			detail.tube(shoulder,tip,.126,BARK,B.WOOD)
			tree.call(tip-Vector3.UP*.366,4,1.69)

func _magnolia(p:Vector3):
	var ht:=rng.randf_range(2.41,3.14)
	prop.tube(p,p+Vector3.UP*ht,.124,"67584b",B.WOOD)
	prop.tube(p,p+Vector3.UP*.898,.137,"d3d2bf",B.PLASTER)
	for k in 6:
		var v:=Vector3.RIGHT.rotated(Vector3.UP,k*2.411+p.x)
		var to:=p+v*rng.randf_range(.62,1.24)+Vector3.UP*(ht+rng.randf_range(.02,.9))
		detail.tube(p+Vector3.UP*ht*.656,to,.052,BARK,B.WOOD)
		tree.call(to-Vector3.UP*.401,4,.986)
		# 少量象牙色花苞留在树冠外侧。
		for j in 3:
			var bud:=to+v*(.626+.062*j)+Vector3.UP*(j*.129-.074)
			detail.tube(to,bud,.018,BARK,B.WOOD)
			detail.globe(bud,Vector3(.091,.135,.094),"eee4ca" if j%2 else "ead7d1")

func _bin(p:Vector3):
	for i in [-1.,1.]:
		var q:=p+Vector3(i*.259,.459,0.)
		prop.box(q,Vector3(.485,.831,.443),"444a4c",true,0,B.METAL)
		detail.box(q+Vector3(0,.038,.222),Vector3(.391,.685,.039),"bab39e",false,0,B.PANEL)
		detail.box(q+Vector3(0,.13,.245),Vector3(.249,.167,.019),"3b6387" if i<0 else "4b5355")
		detail.box(q+Vector3(0,.418,0),Vector3(.312,.046,.256),"222824")
	prop.box(p+Vector3.UP*.55,Vector3(.055,1.105,.35),SLATE)
	prop.box(p+Vector3.UP*1.067,Vector3(1.099,.066,.55),SLATE,false,0,B.METAL)


# 以实拍中左手举罗盘、右手持锤、右脚踏石的姿态塑形，局部坐标从鞋底起算。

func _loft(rows:Array,tone:String,fold:=.0):
	var color:=Color(tone).srgb_to_linear()
	var prev:=PackedVector3Array()
	var inside:=Vector3.ZERO
	for row in rows:
		var mid:=Vector3(row[0],row[1],row[2])*HEIGHT_SCALE+ROCK
		var ring:=PackedVector3Array()
		for i in 20:
			var t:=i*TAU/20.
			var adjust:=1.+fold*(.43*cos(t*7.)+.31*sin(t*4.-mid.y*7.2)+.33*sin(t*3.1+mid.y*17.))
			var offset:=Vector3(cos(t)*row[3],0,sin(t)*row[4])
			ring.append(mid+offset*adjust*HEIGHT_SCALE)
		if prev.size():
			var ctr:=inside.lerp(mid,.5)
			for i in 20:
				var j:=(i+1)%20
				carving.set_color(color)
				_face(carving,prev[i],prev[j],ring[i],ctr)
				_face(carving,ring[i],prev[j],ring[j],ctr)
		prev=ring
		inside=mid

func _lump(p:Vector3,size:Vector3,color:=MARBLE,ang:=.0):
	statue.block(ROCK+p*HEIGHT_SCALE,size*HEIGHT_SCALE,color,false,Basis(Vector3.RIGHT,ang),B.PLASTER,B.Shape.BALL)

func _cord(a:Vector3,c:Vector3,r:float,color:=DUST):
	statue.tube(ROCK+a*HEIGHT_SCALE,ROCK+c*HEIGHT_SCALE,r*HEIGHT_SCALE,color,B.PLASTER)

func _geologist():
	var p:=_pos(FIGURE.x,FIGURE.y)
	statue=B.new(prop.node,"地质工作者石像",p,.39)
	statue.box(Vector3(0,.046,0),Vector3(1.163,.129,1.146),"ada18a",true,0,B.GRANITE)
	statue.box(Vector3(0,.315,0),Vector3(1.105,.421,1.082),"c6baa6",true,0,B.GRANITE)
	statue.box(Vector3(0,.544,0),Vector3(1.129,.058,1.115),"d2c8b2",true,0,B.GRANITE)
	statue.box(Vector3(0,1.46,.027),Vector3(.56,1.813,.516),"",true)
	_mask(p,.77,.77)
	carving.begin(Mesh.PRIMITIVE_TRIANGLES)
	_loft([[-.19,-.07,.134,.247,.24],[-.233,.064,.13,.213,.233],[-.218,.16,.173,.175,.188],
		[-.211,.214,.189,.131,.14],[-.185,.221,.181,.004,.004]],SHADOW,.249)
	# 胶底靴与两条裤腿，膝盖受力方向不同。
	for i in 2:
		var shoe:=Vector3(-.185,.222,.205) if i else Vector3(.105,0.,-.038)
		_lump(shoe+Vector3(0,.021,.043),Vector3(.134,.062,.293),SHADOW)
		_lump(shoe+Vector3(0,.056,.064),Vector3(.142,.092,.26),DUST)
		_lump(shoe+Vector3(0,.092,-.012),Vector3(.137,.161,.174),MARBLE,-.37)
		for k in 3:
			var laces:=shoe+Vector3(0,.096+.014*k,.091-.017*k)
			_cord(laces-Vector3.RIGHT*.039,laces+Vector3.RIGHT*.04,.013)
	_loft([[.106,.083,-.056,.058,.062],[.106,.106,-.043,.085,.098],[.111,.161,-.047,.072,.104],
		[.101,.184,-.054,.091,.086],[.117,.249,-.066,.079,.093],[.108,.358,-.058,.087,.096],
		[.117,.442,-.041,.083,.105],[.109,.494,-.031,.091,.099],[.113,.517,-.051,.084,.102],
		[.103,.559,-.021,.083,.114],[.094,.691,-.019,.093,.118],[.087,.866,-.017,.107,.128],
		[.061,.981,-.029,.109,.123]],DUST,.113)
	_loft([[-.187,.316,.168,.068,.079],[-.184,.354,.169,.092,.101],[-.171,.407,.198,.079,.109],
		[-.168,.441,.196,.083,.11],[-.159,.489,.215,.093,.097],[-.147,.594,.241,.081,.104],
		[-.141,.636,.234,.09,.116],[-.133,.691,.199,.088,.128],[-.129,.782,.127,.109,.151],
		[-.107,.895,.051,.112,.158],[-.094,.961,.018,.107,.151]],MARBLE,.091)
	_loft([[-.034,.829,-.043,.107,.082],[-.019,.895,.006,.182,.136],[-.019,.966,-.003,.192,.149],
		[-.022,1.075,.012,.171,.134]],DUST,.073)
	# 翻领野外服、胸袋和衣襟。
	_loft([[-.009,.919,.014,.186,.129],[-.007,.932,.004,.207,.174],[-.014,.981,.011,.214,.151],
		[-.019,1.09,.007,.184,.139],[-.021,1.173,.009,.195,.132],[-.027,1.244,.014,.182,.137],
		[-.034,1.335,.018,.206,.136],[-.035,1.422,.017,.213,.137],[-.044,1.464,.019,.232,.126],
		[-.041,1.498,.016,.206,.122],[-.038,1.533,.018,.104,.086],[-.043,1.542,.031,.066,.067]],MARBLE,.064)
	for h in [-1.,1.]:
		var x:float=-.031+h*.099
		statue.box(ROCK+Vector3(x,1.292,.134)*HEIGHT_SCALE,Vector3(.113,.128,.019)*HEIGHT_SCALE,DUST,false,.32*h,B.PLASTER)
		statue.box(ROCK+Vector3(x,1.345,.147)*HEIGHT_SCALE,Vector3(.119,.037,.016)*HEIGHT_SCALE,BRIGHT,false,.32*h,B.PLASTER)
		_cord(Vector3(-.044+.073*h,1.543,.075),Vector3(-.041+.128*h,1.443,.127),.044,BRIGHT)
		_cord(Vector3(-.041+.117*h,1.449,.126),Vector3(-.031,1.376,.151),.04,BRIGHT)
		_lump(Vector3(x,1.338,.156),Vector3(.018,.018,.012),SHADOW)
	_cord(Vector3(-.028,1.397,.154),Vector3(-.016,1.012,.146),.02,BRIGHT)
	for k in 5:_lump(Vector3(-.025,1.014+.083*k,.157),Vector3(.016,.015,.012),SHADOW)
	_sleeves()
	_features()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.889
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var model:=MeshInstance3D.new()
	model.mesh=carving.commit()
	model.material_override=mat
	model.visibility_range_end=164.
	statue.node.add_child(model)
	statue.flush(164.)


func _sleeves():
	_loft([[-.283,.94,.106,.047,.044],[-.284,.96,.111,.063,.061],[-.287,1.007,.094,.06,.059],
		[-.293,1.032,.082,.073,.075],[-.295,1.107,.054,.062,.079],[-.296,1.166,.026,.074,.087],
		[-.291,1.199,.011,.068,.074],[-.289,1.217,.005,.088,.093],[-.291,1.253,-.004,.082,.081],
		[-.279,1.299,.003,.089,.089],[-.265,1.402,-.002,.094,.094],[-.245,1.469,.014,.079,.093],
		[-.228,1.495,.012,.051,.069],[-.219,1.505,.006,.014,.017]],MARBLE,.093)
	_lump(Vector3(-.282,.901,.137),Vector3(.104,.16,.111),MARBLE,-.33)
	for k in 4:
		_lump(Vector3(-.29,.919-.022*k,.18),Vector3(.074,.029,.046),BRIGHT,-.342)
	_lump(Vector3(-.246,.916,.166),Vector3(.032,.078,.039),DUST,.568)
	_cord(Vector3(-.308,.689,.289),Vector3(-.257,.962,.136),.031,SHADOW)
	_loft([[-.321,.634,.294,.016,.014],[-.315,.652,.295,.077,.019],[-.309,.678,.293,.109,.038],
		[-.31,.71,.298,.081,.029],[-.322,.716,.299,.031,.012]],DUST,.063)
	_loft([[.272,1.113,.08,.017,.022],[.274,1.144,.078,.063,.069],[.276,1.192,.072,.083,.098],
		[.279,1.219,.057,.088,.102],[.261,1.27,.034,.087,.092],[.242,1.291,.025,.093,.093],
		[.227,1.374,.014,.094,.089],[.202,1.459,.015,.094,.095],[.166,1.477,.016,.076,.087],
		[.151,1.493,.018,.056,.041],[.147,1.498,.023,.019,.014]],DUST,.093)
	_loft([[.27,1.123,.112,.029,.047],[.277,1.152,.133,.078,.066],[.274,1.217,.175,.086,.108],
		[.265,1.262,.202,.08,.096],[.246,1.315,.224,.077,.089],[.237,1.368,.25,.068,.078],
		[.232,1.391,.273,.072,.072],[.231,1.413,.275,.058,.067],[.213,1.44,.269,.058,.061],
		[.209,1.452,.27,.044,.047]],MARBLE,.115)
	_lump(Vector3(.199,1.478,.277),Vector3(.128,.161,.108),BRIGHT)
	_lump(Vector3(.156,1.522,.277),Vector3(.057,.092,.082),MARBLE)
	# 折叠罗盘的圆形表壳、刻盘及掀起的盖板，均用雕像石材。
	var disk:=Vector3(.166,1.547,.272)
	_cord(disk-Vector3.UP*.032,disk+Vector3.UP*.011,.148,SHADOW)
	_cord(disk+Vector3.UP*.009,disk+Vector3.UP*.014,.131,BRIGHT)
	_cord(disk+Vector3(-.037,.015,.03),disk+Vector3(.037,.015,-.03),.011,SHADOW)
	var hinge:=disk+Vector3(0.,.011,.067)
	_cord(hinge-Vector3.RIGHT*.045,hinge+Vector3.RIGHT*.045,.017,BRIGHT)
	var panel:=Basis(Vector3.RIGHT,.284)
	statue.block(ROCK+(hinge+panel.y*.058)*HEIGHT_SCALE,Vector3(.119,.108,.016)*HEIGHT_SCALE,DUST,false,panel,B.PLASTER)
	statue.block(ROCK+(hinge+panel.y*.061-panel.z*.011)*HEIGHT_SCALE,Vector3(.097,.087,.006)*HEIGHT_SCALE,BRIGHT,false,panel,B.PLASTER)
	for k in 4:_lump(Vector3(.214+.014*k,1.522-.018*k,.314-.012*k),Vector3(.031,.066,.04),BRIGHT,-.422)

func _features():
	_lump(Vector3(-.041,1.551,.027),Vector3(.147,.226,.151),DUST,.242)
	_loft([[-.031,1.568,.097,.013,.012],[-.033,1.58,.086,.04,.047],[-.037,1.605,.066,.065,.064],
		[-.039,1.635,.057,.083,.083],[-.039,1.664,.06,.09,.088],[-.04,1.689,.056,.091,.086],
		[-.04,1.704,.048,.088,.088],[-.041,1.725,.045,.088,.099],[-.041,1.742,.037,.09,.107],
		[-.044,1.797,.029,.094,.094],[-.046,1.834,.017,.054,.072],[-.041,1.846,.019,.008,.009]],MARBLE)
	for h in [-1.,1.]:
		var x:float=-.036+h*.042
		_lump(Vector3(x,1.711,.129),Vector3(.051,.014,.023),SHADOW)
		_lump(Vector3(x,1.718,.135),Vector3(.053,.011,.015),BRIGHT)
		_cord(Vector3(x-h*.027,1.733,.14),Vector3(x+h*.023,1.731,.124),.014,DUST)
		_lump(Vector3(-.039+h*.089,1.681,.019),Vector3(.029,.076,.041),DUST,.184)
		_lump(Vector3(-.036+h*.098,1.688,.019),Vector3(.016,.043,.026),SHADOW,.149)
	_lump(Vector3(-.031,1.691,.144),Vector3(.03,.075,.037),BRIGHT,-.319)
	_lump(Vector3(-.03,1.664,.149),Vector3(.044,.021,.033),DUST)
	_lump(Vector3(-.029,1.636,.139),Vector3(.061,.009,.011),SHADOW)
	_lump(Vector3(-.029,1.627,.138),Vector3(.043,.012,.012),BRIGHT)
	_lump(Vector3(-.031,1.599,.122),Vector3(.069,.047,.042),MARBLE,.058)
	_lump(Vector3(-.043,1.743,-.011),Vector3(.208,.234,.199),DUST,-.456)
	_loft([[-.046,1.748,.024,.091,.097],[-.044,1.791,.031,.114,.113],[-.055,1.819,.032,.101,.11],
		[-.053,1.861,.023,.072,.082],[-.041,1.869,.025,.043,.051],[-.049,1.881,.031,.002,.002]],DUST,.127)
	for k in 6:
		var t:=k*.438+.538
		_lump(Vector3(-.049+cos(t)*.086,1.816,.029+sin(t)*.098),Vector3(.043,.068,.038),DUST,.503)


# 鑫园主草坪采用低矮密草。单片草的顶点高度随镜头距离降低，减少突然出现的色差。
func _short_grass():
	var blade:=Shader.new()
	blade.code="""
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float dist=length(CAMERA_POSITION_WORLD-p);
    float weight=1.-smoothstep(9.,21.,dist);
    VERTEX.xz+=vec2(.011,.003)*COLOR.r*sin(TIME*2.1+dot(p.xz,vec2(.71,1.2)));
    VERTEX.y=VERTEX.y*weight-.009;
}
void fragment(){
    if(!FRONT_FACING)NORMAL=-NORMAL;
    ALBEDO=mix(vec3(.061,.089,.016),vec3(.185,.219,.051),COLOR.g)*mix(.47,1.,COLOR.r);
    BACKLIGHT=ALBEDO*.413;
    ROUGHNESS=.931;
}
"""
	var mat:=ShaderMaterial.new()
	mat.shader=blade
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 477:
		var root:=Vector3(rng.randf_range(-1.008,1.008),0.,rng.randf_range(-1.008,1.008))
		var height:=rng.randf_range(.041,.086)
		var tint:=rng.randf()
		for j in 4:
			var out:=Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
			var delta:=out.cross(Vector3.UP)*rng.randf_range(.0038,.0082)
			var foot:=root+out*rng.randf_range(.003,.021)
			st.set_normal((Vector3.UP+out*.311).normalized())
			st.set_color(Color(.0,tint,.0))
			st.add_vertex(foot+delta)
			st.add_vertex(foot-delta)
			st.set_color(Color(1.,tint,.0))
			st.add_vertex(foot+out*.037+Vector3.UP*height)
	var patch:=st.commit()
	patch.surface_set_material(0,mat)
	var blocks:={}
	for x in range(-62,12,2):
		for z in range(-295,-243,2):
			if x>= -8 and z< -270:continue
			if covered.has(Vector2i(x,z)):continue
			var p:=_pos(x,z)
			var orientation:=_tilt(p,(rng.randi()%4)*PI*.5)
			var cell:=Vector2i(floori(x/9.),floori(z/9.))
			if not blocks.has(cell):blocks[cell]=[]
			blocks[cell].append(Transform3D(orientation,p))
	for key in blocks:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=patch
		mm.instance_count=blocks[key].size()
		for i in mm.instance_count:mm.set_instance_transform(i,blocks[key][i])
		var tile:=MultiMeshInstance3D.new()
		tile.multimesh=mm
		tile.name="草坡近景"
		tile.visibility_range_end=26.
		tile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prop.node.add_child(tile)

