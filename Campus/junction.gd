extends RefCounted
## 摇篮路与中北路交叉口。X 向东、Z 向南。所有坐标均以米计。
const B=preload("res://batch.gd")
const INK:="273138"
const STEEL:="899395"
const SILVER:="b9bfbf"
const BLUE:="1955a4"
const NAVY:="252853"
const WHITE:="ecece5"
const FRAME:="7a3a2e"
const FENCE:="a57b49"
const ASPHALT:="8c8c88"
const WALK:=.107

var b
var detail
var grounds
var case_art:=ShaderMaterial.new()

static func build(batch, g=null):
	var j:=new()
	j.b=batch
	j.grounds=g
	j.detail=B.new(batch.node,"摇篮路口近景")
	j._marks()
	j._green()
	j._booth(Vector3(150.886,.062,-104.286))
	j._shade(Vector3(144.443,WALK,-109.055))
	j._road_sign(Vector3(152.939,WALK,-109.441))
	j._gateway()
	j._poster_corner()
	j._marker()
	j._directory()
	j.detail.flush_tiles(30.,108.)

func _street(x:float)->float:
	if x>=137.59:return -114.29-.01571*(x-137.59)
	return -114.29-.00091*(x-137.59)

func _avenue(z:float)->float:
	if z<=-114.29:return 137.59-.02075*(z+114.29)
	return 137.59+.00243*(z+114.29)

# 四向过街线略高于现有路面漆。固定碰撞只留给路外物件。
func _marks():
	for x in [127.081,145.559,57.197,84.74]:
		var yaw:=.01571 if x>138. else .00091
		var center:=Vector3(x,.04,_street(x))
		_stripes(center,yaw)
	# 结合北侧近年实拍的双黄线及白色分流线。
	for z in [-121.202,-107.606]:
		var yaw:=PI/2-.02075 if z< -114.29 else PI/2+.00243
		_stripes(Vector3(_avenue(z),.042,z),yaw)
	for interval in [[-185.1,-124.14],[-104.397,-76.83]]:
		var a:=Vector3(_avenue(interval[0]),.035,interval[0])
		var c:=Vector3(_avenue(interval[1]),.035,interval[1])
		var yaw:=atan2(c.x-a.x,c.z-a.z)
		var line:=(a+c)*.5
		var width:=a.distance_to(c)
		b.box(line,Vector3(.577,.005,width),ASPHALT,false,yaw,B.PAVEMENT)
		for s in [-1.,1.]:
			var right:=Vector3.RIGHT.rotated(Vector3.UP,yaw)
			b.box(line+right*(.117*s)+Vector3.UP*.006,Vector3(.112,.005,width),"dcaf58",false,yaw,B.RUBBER)
			b.box(line+right*(2.782*s)+Vector3.UP*.004,Vector3(.116,.008,width),"d3d2bc",false,yaw,B.RUBBER)
	# 低护栏沿路缘设置，在四向斑马线、园区步道与宿舍入口处断开。
	for pair in [[38.43,53.761],[60.222,81.49],[88.51,90.12],[98.215,121.27]]:
		for h in [-1.,1.]:
			var a=Vector3(pair[0],.03,_street(pair[0])+3.783*h)
			var c=Vector3(pair[1],.03,_street(pair[1])+3.783*h)
			_guard(a,c)
	for s in [-1.,1.]:
		var p=Vector3(_avenue(-126.)+3.714*s,.031,-126.)
		var q=Vector3(_avenue(-151.6)+3.714*s,.031,-151.6)
		_guard(p,q)
	# 路柱和道路均无阻挡，中心各留约 1.4 m 通过缝隙。
	for i in 6:
		var p:=Vector3(143.34,.025,-114.4+(i-2.5)*1.53)
		_bollard(p)
	# 地面导向箭头。旧路中心保留原黄虚线。
	for p in [Vector3(117.185,.041,-112.343),Vector3(155.85,.041,-116.59)]:
		var yaw:=0. if p.x<138. else PI+.0157
		var t:=Transform3D(Basis(Vector3.UP,yaw),p)
		detail.box(p,Vector3(2.312,.006,.148),"c3c0ad",false,yaw,B.RUBBER)
		for k in [-1.,1.]:
			detail.box(t*Vector3(.688,.002,.208*k),Vector3(1.036,.006,.148),"c3c0ad",false,yaw+k*.437,B.RUBBER)

func _stripes(center:Vector3,yaw:float):
	var t:=Transform3D(Basis(Vector3.UP,yaw),center)
	for k in 10:
		var p:=t*Vector3(.0,0,(k-4.5)*.809)
		b.box(p,Vector3(3.056,.008,.402),"dddbc4",false,yaw,B.RUBBER)
	for k in [-1.,1.]:
		b.box(t*Vector3(-2.377*k,.001,2.012*k),Vector3(.283,.008,3.858),"d4d2bb",false,yaw,B.RUBBER)

func _bollard(p:Vector3):
	detail.tube(p,p+Vector3.UP*.036,.279,INK)
	detail.tube(p,p+Vector3.UP*.491,.228,"565d59")
	for h in [.087,.313]:
		detail.tube(p+Vector3.UP*h,p+Vector3.UP*(h+.097),.233,"f1bd44",B.RUBBER)
	detail.tube(p+Vector3.UP*.471,p+Vector3.UP*.508,.249,STEEL)
	detail.globe(p+Vector3.UP*.504,Vector3(.224,.094,.224),SILVER,B.METAL)

func _guard(a:Vector3,c:Vector3):
	var length:=a.distance_to(c)
	var n:=maxi(1,roundi(length/3.03))
	var span:=length/n
	var dir:=a.direction_to(c)
	var yaw:=atan2(-dir.z,dir.x)
	for j in n+1:
		var base:=a+dir*span*j
		b.box(base+Vector3.UP*.048,Vector3(.29,.087,.468),"343836",false,yaw,B.RUBBER)
		b.box(base+Vector3.UP*.134,Vector3(.187,.127,.197),"484c4a",false,yaw,B.METAL)
		b.box(base+Vector3.UP*.45,Vector3(.086,.683,.087),WHITE,false,yaw,B.METAL)
		b.box(base+Vector3.UP*.806,Vector3(.123,.039,.123),SILVER,false,yaw,B.METAL)
		detail.globe(base+Vector3.UP*.826,Vector3(.105,.086,.105),WHITE)
		if j in [0,n]:
			detail.box(base+Vector3.UP*.652,Vector3(.099,.146,.101),"d36245",false,yaw,B.RUBBER)
	for y in [.224,.714]:
		b.box((a+c)*.5+Vector3.UP*y,Vector3(length,.046,.047),"e6e8e6",false,yaw,B.METAL)
	for i in n:
		var bars:=maxi(5,roundi(span/.173))
		for k in range(1,bars):
			var base:=a+dir*span*(i+k/float(bars))
			detail.box(base+Vector3.UP*.467,Vector3(.027,.468,.029),"dddfdf",false,yaw,B.METAL)

# 在已有行道树带后收进一小段草坪，留出人行道净宽。
func _green():
	_lawn(Vector3(125.735,0,-132.033),7.389,19.257)
	_lawn(Vector3(108.235,0,-124.305),27.15,4.131)
	_lawn(Vector3(115.619,0,-103.59),26.708,5.15)
	_lawn(Vector3(151.17,0,-99.64),11.08,13.18)
	_lawn(Vector3(157.382,0,-138.326),17.59,22.7)
	_fence(Vector3(151.29,.064,-106.238),10.941)
	_fence(Vector3(145.797,.064,-99.64),13.155,PI/2)
	_fence(Vector3(115.512,.064,-106.148),26.77)
	_fence(Vector3(129.012,.064,-103.435),5.224,PI/2)
	_fence(Vector3(108.30,.064,-122.243),27.02)
	if grounds==null:return
	for p in [Vector3(124.32,0,-136.13),Vector3(125.971,0,-141.),Vector3(114.05,0,-124.979),Vector3(100.78,0,-124.53)]:
		grounds._tree(p,0,.664)
	for p in [Vector3(162.42,0,-131.48),Vector3(153.16,0,-133.64),Vector3(151.29,0,-144.84),Vector3(163.69,0,-145.91)]:
		grounds._tree(p,1,.966)
	for p in [Vector3(155.32,0,-101.37),Vector3(155.56,0,-97.41),Vector3(152.77,0,-97.68)]:
		grounds._tree(p,2,.913)
	for i in 11:
		grounds._tree(Vector3(128.72,.046,-129.241-1.088*i),4,.662)
		grounds._tree(Vector3(146.587,.046,-95.12-.671*i),4,.497)
		grounds._tree(Vector3(154.084,.046,-96.177-.813*i),4,.58)
		grounds._tree(Vector3(103.76+i*.931,.046,-104.957),4,.63)

func _lawn(p:Vector3,w:float,d:float):
	b.box(p+Vector3.UP*.018,Vector3(w,.082,d),"6c8b49",false,0,B.GRASS)
	for s in [-1.,1.]:
		b.box(p+Vector3(s*w*.5,.037,0),Vector3(.117,.117,d+.117),"aca89b",false,0,B.GRANITE)
		b.box(p+Vector3(0,.037,s*d*.5),Vector3(w,.117,.117),"ada99d",false,0,B.GRANITE)
	if grounds!=null:grounds._lawn(p+Vector3.UP*.058,w-.246,d-.246)

func _fence(at:Vector3,width:float,yaw:=0.):
	var frame:=Basis(Vector3.UP,yaw)
	for y in [.112,.306]:
		b.box(at+Vector3.UP*y,Vector3(width,.051,.039),"815636",false,yaw,B.WOOD)
	var n:=ceili(width/.159)
	for i in n:
		var post:=at+frame.x*((i+.5)/n-.5)*width
		detail.box(post+Vector3.UP*.217,Vector3(.071,.438,.061),FENCE,false,yaw,B.WOOD)
		detail.box(post+Vector3.UP*.449,Vector3(.048,.024,.061),FENCE,false,yaw,B.WOOD)


# 北、 西两面开窗，近红色屋面，深蓝坡檐与木栏依照校方揭牌合影。
func _booth(p:Vector3):
	b.box(p+Vector3.UP*1.326,Vector3(3.381,2.652,2.721),"e9e6d6",true,0,B.PANEL)
	b.box(p+Vector3.UP*.317,Vector3(3.469,.624,2.812),NAVY,false,0,B.METAL)
	b.box(p+Vector3.UP*.079,Vector3(3.553,.157,2.896),"3c3a32",false,0,B.CEMENT)
	for level in [.664,.991]:
		b.box(p+Vector3.UP*level,Vector3(3.418,.062,2.769),NAVY,false,0,B.METAL)
	for side in [-1.,1.]:
		for h in [-1.,1.]:
			b.box(p+Vector3(side*1.688,1.56,h*1.362),Vector3(.147,2.15,.149),NAVY,false,0,B.METAL)
		for k in 7:
			detail.box(p+Vector3(0,.149+k*.065,1.416*side),Vector3(3.42,.023,.027),"455079")
			detail.box(p+Vector3(1.743*side,.149+k*.065,0),Vector3(.023,.023,2.751),"455079")
		for k in 9:
			detail.box(p+Vector3(0,1.093+k*.187,1.367*side),Vector3(3.326,.012,.015),"a9a79b")
			detail.box(p+Vector3(1.695*side,1.093+k*.187,0),Vector3(.012,.012,2.615),"a9a79b")
		var yaw:=PI if side<0 else 0.
		var face:=p+Vector3(0,1.782,side*1.398)
		if side<0:_booth_window(face,2.174,1.285,yaw,3)
		else:_booth_window(face-Vector3.RIGHT*.637,1.395,1.247,yaw,2)
		var end:=p+Vector3(side*1.746,1.809,.0)
		_booth_window(end,1.35 if side<0 else 1.841,1.294,side*PI/2,2)
		var eave:=p+Vector3(.0,2.646,side*1.414)
		var heading:=p+Vector3(0.,2.607,side*1.449)
		b.box(heading,Vector3(1.534,.317,.078),INK,false,0,B.METAL)
		detail.sign3d("校 园 值 班",heading+Vector3.BACK*.049*side,.195,yaw,"f05c45")
		for j in 5:
			detail.box(eave+Vector3.UP*(.047+j*.087),Vector3(3.07-j*.589,.092,.063),"d9d8cc")
		var slope:=Basis(Vector3.BACK,-side*.298)
		var at:=p+Vector3(side*.963,2.869,0.)
		b.block(at,Vector3(2.062,.123,3.241),"8c3939",false,slope,B.PANEL)
		for k in 24:
			detail.block(at+slope.y*.076+Vector3.BACK*(k-11.5)*.132,Vector3(2.061,.04,.035),"ab5246",false,slope,B.METAL)
		for h in [-1.,1.]:
			b.block(at+Vector3.BACK*h*1.599,Vector3(2.068,.162,.128),NAVY,false,slope,B.METAL)
		b.box(p+Vector3(side*1.928,2.551,0),Vector3(.126,.193,3.291),NAVY,false,0,B.METAL)
		for k in 6:
			var logo=p+Vector3((k-2.5)*.526,.845,1.39*side)
			detail.tube(logo,logo+Vector3.BACK*.022*side,.101,BLUE)
			detail.box(logo+Vector3(.187,.008,0.),Vector3(.234,.023,.016),BLUE)
	b.tube(p+Vector3(0,3.211,-1.671),p+Vector3(0,3.211,1.671),.131,NAVY)
	_bump(p+Vector3(-1.745,2.644,0.),-PI/2)
	b.box(p+Vector3(-2.003,2.538,0),Vector3(.076,.249,1.402),NAVY)
	detail.sign3d("校园服务",p+Vector3(-2.058,2.536,0),.173,-PI/2,"ead8ae")
	# 南面为检修门，退离人行路口。
	var door:=p+Vector3(1.012,1.394,1.473)
	b.box(door,Vector3(1.086,2.508,.088),NAVY)
	b.box(door+Vector3.BACK*.056,Vector3(.934,2.39,.066),"e4e4d8")
	detail.box(door+Vector3(0,.426,.107),Vector3(.758,1.087,.026),"5c7880",false,0,B.GLASS)
	detail.tube(door+Vector3(-.348,-.361,.147),door+Vector3(-.348,-.119,.147),.032,STEEL)
	detail.box(p+Vector3(1.016,.06,1.864),Vector3(1.126,.145,.602),"9f9c94",false,0,B.GRANITE)

func _bump(at:Vector3,yaw:float):
	var t:=Transform3D(Basis(Vector3.UP,yaw),at)
	for j in 4:
		b.box(t*Vector3(0,.093*j,.148),Vector3(2.226-.511*j,.096,.116),"d6d6cc",false,yaw)
	for h in [-1.,1.]:
		var frame:=t.basis*Basis(Vector3.BACK,-h*.309)
		b.block(t*Vector3(.633*h,.193,-.277),Vector3(1.365,.138,1.014),"853937",false,frame,B.METAL)
		b.block(t*Vector3(.632*h,.193,.206),Vector3(1.386,.132,.115),NAVY,false,frame,B.METAL)

func _booth_window(center:Vector3,w:float,h:float,yaw:float,n:int):
	var t:=Transform3D(Basis(Vector3.UP,yaw),center)
	b.box(center,Vector3(w+.126,h+.116,.066),NAVY,false,yaw)
	b.box(t*Vector3(0,0,.041),Vector3(w,h,.069),"47636d",false,yaw,B.GLASS)
	for i in n+1:
		detail.box(t*Vector3(w*(i/float(n)-.5),0,.108),Vector3(.063,h+.084,.059),WHITE,false,yaw,B.METAL)
	for k in [-1.,1.]:
		detail.box(t*Vector3(0,h*.5*k,.109),Vector3(w+.08,.065,.066),WHITE,false,yaw,B.METAL)
	detail.box(t*Vector3(0,-h*.5-.071,.102),Vector3(w+.155,.069,.216),NAVY,false,yaw,B.METAL)
	detail.box(t*Vector3(w*(1./n-.5)-.051,-.14,.148),Vector3(.034,.147,.048),INK,false,yaw,B.METAL)

# 岗亭外蓝色方伞、偏心支架与咨询桌，位置避开人行道通行带。
func _shade(p:Vector3):
	var frame:=SurfaceTool.new()
	frame.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat:=StandardMaterial3D.new()
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.86
	for i in 4:
		var side:=Basis(Vector3.UP,i*PI/2)
		var center:=p+Vector3.UP*2.797
		for j in 6:
			var x:float=(j-3.)*.48
			var q=p+side*Vector3(x,2.283,1.44)
			var r=p+side*Vector3(x+.48,2.283,1.44)
			var t=p+side*Vector3(x+.24,2.242,1.44)
			var a:Vector3=q-Vector3.UP*.178
			var b0:Vector3=t-Vector3.UP*.203
			var c:Vector3=r-Vector3.UP*.178
			_triangle(frame,q,t,center,"1e54ab")
			_triangle(frame,t,r,center,"2859a6")
			_triangle(frame,q,t,a,"184795")
			_triangle(frame,t,a,b0,"1d4f9a")
			_triangle(frame,r,t,c,"133f93")
			_triangle(frame,t,b0,c,"1e4793")
			if j%3==0:
				detail.tube(q-Vector3.UP*.014,center-Vector3.UP*.039,.023,SILVER)
				detail.tube(center-Vector3.UP*.424,q.lerp(center,.511)-Vector3.UP*.042,.021,STEEL)
		var apex:=p+Vector3.UP*2.947
		var left:=p+side*Vector3(-.341,2.751,.341)
		var right:=p+side*Vector3(.341,2.751,.341)
		_triangle(frame,apex,left,right,"19417f")
	_put_mesh(detail,"深蓝遮阳伞",frame,mat)
	var post:=p+Vector3(.848,0,.772)
	b.tube(post,post+Vector3.UP*2.189,.076,"414b54")
	b.tube(post+Vector3.UP*2.152,p+Vector3.UP*2.711,.071,"414b54")
	b.tube(p+Vector3.UP*2.198,p+Vector3.UP*2.748,.089,INK)
	b.tube(post,post+Vector3.UP*.118,.394,"434e56")
	var desk:=p+Vector3(-.516,0,-.268)
	b.box(desk+Vector3.UP*.47,Vector3(.633,.936,1.392),BLUE,false,0,B.METAL)
	b.box(desk+Vector3.UP*.948,Vector3(.77,.074,1.54),"aa855e",false,0,B.BEECH)
	b.box(desk+Vector3.UP*.065,Vector3(.657,.126,1.42),"343844")
	detail.sign3d("校 园 服 务",desk+Vector3(-.324,.531,0),.181,-PI/2)
	detail.box(desk+Vector3(0,1.013,.419),Vector3(.391,.057,.348),"e1dcd6",false,.14)
	var stool:=p+Vector3(.255,0,-.34)
	detail.box(stool+Vector3.UP*.536,Vector3(.391,.05,.365),"c99e65",false,0,B.BEECH)
	for s in [-1.,1.]:
		for k in [-1.,1.]:
			detail.tube(stool+Vector3(.16*s,0,.15*k),stool+Vector3(.122*s,.51,.115*k),.033,STEEL)

func _road_sign(p:Vector3):
	for x in [-.418,.418]:
		var base:=p+Vector3.RIGHT*float(x)
		detail.box(base+Vector3.UP*1.223,Vector3(.063,2.446,.088),STEEL,false,0,B.METAL)
		detail.box(base+Vector3.UP*.036,Vector3(.246,.065,.206),SILVER,false,0,B.METAL)
	var center:=p+Vector3.UP*1.537
	b.box(center,Vector3(.859,1.676,.097),"dee0d9",false,0,B.METAL)
	detail.box(center+Vector3(0,.68,-.059),Vector3(.828,.225,.035),BLUE)
	detail.sign3d("摇 篮 路",center+Vector3(0,.68,-.083),.153,PI)
	detail.sign3d("YAOLAN ROAD",center+Vector3(0,.495,-.069),.075,PI,"174882")
	detail.box(center+Vector3(0,-.177,-.055),Vector3(.761,1.103,.015),"276752",false,PI,B.GLASS)
	detail.box(center+Vector3(0,-.393,-.074),Vector3(.634,.325,.01),"184681")
	detail.sign3d("金 石 坪",center+Vector3(0,-.392,-.084),.123,PI)

func _triangle(st:SurfaceTool,a:Vector3,c:Vector3,d:Vector3,color:String):
	var n:=(c-a).cross(d-a).normalized()
	if n.y<0:n=-n
	for p in [a,c,d]:
		st.set_normal(n)
		st.set_color(Color(color).srgb_to_linear())
		st.add_vertex(p)

func _put_mesh(group,title:String,st:SurfaceTool,mat:Material)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.name=title
	item.mesh=st.commit()
	item.material_override=mat
	item.visibility_range_end=144.
	group.node.add_child(item)
	return item



# 路口西北角的摇篮石。字面做成平切面，背面由两圈不等厚的粗劈面收口。
func _marker():
	var p:=Vector3(125.674,.071,-124.533)
	var yaw:=.695
	var frame:=Transform3D(Basis(Vector3.UP,yaw),p)
	var profile:=[Vector2(-1.357,.0),Vector2(-1.365,.564),Vector2(-1.091,1.216),Vector2(-.989,2.014),
		Vector2(-.317,2.761),Vector2(.143,2.951),Vector2(.651,2.523),Vector2(.862,2.237),
		Vector2(1.155,1.582),Vector2(1.282,.706),Vector2(1.474,.027),Vector2(.45,-.054)]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flat:=PackedVector3Array()
	var body:=PackedVector3Array()
	var tail:=PackedVector3Array()
	for i in profile.size():
		var pt:Vector2=profile[i]
		flat.append(Vector3(pt.x,pt.y,.563))
		body.append(Vector3(pt.x*1.135-.055+.097*sin(i*1.745),maxf(-.19,pt.y*1.082-.066+.181*sin(i*3.72)),.187+.119*sin(i*7.338)))
		tail.append(Vector3(pt.x*.936+.124,pt.y*.858-.072,-.59+.143*cos(i*7.946)))
	for i in profile.size():
		var j:=(i+1)%profile.size()
		_facet(st,flat[i],flat[j],Vector3(0,1.272,.563))
		_facet(st,tail[i],tail[j],Vector3(.143,1.025,-.747))
		for ring in [[flat,body],[body,tail]]:
			var u:PackedVector3Array=ring[0]
			var v:PackedVector3Array=ring[1]
			_facet(st,u[i],u[j],v[j])
			_facet(st,u[i],v[i],v[j])
	var granite:=ShaderMaterial.new()
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
render_mode cull_disabled;
uniform sampler2DArray stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray relief : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 point;
void vertex(){point=VERTEX;}
void fragment(){
    vec2 uv=vec2(point.x+point.z*.48,point.y+point.z*.38);
    vec3 grain=texture(stone,vec3(uv*.191+vec2(.495,.242),4.)).rgb;
    vec3 mottle=texture(stone,vec3(uv*1.943+vec2(.4,.17),4.)).rgb;
    float vein=uv.x+.151*sin(uv.y*3.54)+.086*cos(uv.y*5.85+uv.x*2.85)+mottle.g*.28+grain.r*.524;
    float trace=abs(vein-.276*uv.y-.472);
    float fault=abs(uv.y-.717*uv.x-.616+sin(uv.x*8.17)*.079+grain.r*.235);
    float quartz=(1.-smoothstep(.016,.061,trace))+.25*(1.-smoothstep(.003,.029,fault));
    vec4 bump=texture(relief,vec3(uv*.191+vec2(.495,.242),4.));
    vec3 stone_base=vec3(.853,1.,1.084)*(grain*1.36+mottle*.668);
    float shade=mix(.62,1.,smoothstep(.0,.57,point.y));
    ALBEDO=clamp(stone_base*shade+quartz*vec3(.294,.286,.239),vec3(.012),vec3(.74));
    NORMAL=normalize(NORMAL+vec3(bump.rg-.5,0.)*.23);
    ROUGHNESS=.84;
}
"""
	granite.shader=shader
	granite.set_shader_parameter("stone",preload("res://surfaces/finish_2k.jpg"))
	granite.set_shader_parameter("relief",preload("res://surfaces/surface_2k.png"))
	var rock:=_put_mesh(b,"摇篮石",st,granite)
	rock.transform=frame
	b.box(frame*Vector3(0,.896,0),Vector3(2.42,1.94,1.135),"",true,yaw)
	for i in 2:
		var letter:String=["摇","篮"][i]
		var q:=frame*Vector3(-.218,1.973-i*.826,.576)
		var label=b.sign3d(letter,q,.779,yaw,"b11e1d",true)
		label.outline_size=2
		label.outline_modulate=Color("734438")
		label.shaded=true
		label.visibility_range_end=88.
	for i in 4:
		for j in 2:
			var at:=frame*Vector3((i-1.5)*.639,.019,.992+j*.663)
			detail.box(at,Vector3(.618,.053,.643),"a9a596",false,yaw,B.GRANITE)
	var plaque:=frame*Vector3(1.977,.491,.32)
	var tilt:=frame.basis*Basis(Vector3.RIGHT,-.283)
	b.block(plaque,Vector3(.604,.745,.091),"315780",false,tilt,B.METAL)
	b.block(plaque+tilt.z*.052,Vector3(.55,.592,.018),"e2e3db",false,tilt)
	detail.block(plaque+tilt.z*.063+tilt.y*.203,Vector3(.487,.129,.011),BLUE,false,tilt)
	var heading=detail.sign3d("摇 篮",plaque+tilt.z*.074+tilt.y*.206,.088,yaw)
	heading.basis=tilt
	for j in 8:
		detail.block(plaque+tilt.z*.069+tilt.y*(.068-.04*j),Vector3(.426-j%3*.046,.016,.009),"617582",false,tilt)
	detail.tube(plaque-Vector3.UP*.463,plaque-Vector3.UP*.246,.054,STEEL)

func _facet(st:SurfaceTool,a:Vector3,c:Vector3,d:Vector3):
	var normal:=(c-a).cross(d-a).normalized()
	if normal.dot((a+c+d)/3.-Vector3(0,1.167,0))<0:normal=-normal
	for point in [a,c,d]:
		st.set_normal(normal)
		st.add_vertex(point)

# 学16东北角草地的立柱横屏。背板、走线箱与边缘散热口均可绕到背面观察。
func _directory():
	var p:=Vector3(123.477,.074,-103.126)
	var yaw:=2.41
	var t:=Transform3D(Basis(Vector3.UP,yaw),p)
	var metal:="75685c"
	b.tube(p,p+Vector3.UP*.194,1.137,metal)
	b.tube(p,p+Vector3.UP*1.991,.728,"5f544b")
	b.box(p+Vector3.UP*1.121,Vector3(.588,2.33,.599),"",true,yaw)
	b.box(t*Vector3(.0,1.991,0),Vector3(1.209,.174,.633),metal,false,yaw,B.METAL)
	b.box(t*Vector3(.0,3.417,0),Vector3(5.281,2.892,.468),metal,false,yaw,B.METAL)
	b.box(t*Vector3(.0,3.417,.254),Vector3(5.033,2.678,.083),"17252d",false,yaw,B.METAL)
	b.box(t*Vector3(.0,3.417,.303),Vector3(4.936,2.584,.022),"20282d",false,yaw,B.SLATE)
	b.box(t*Vector3(.0,3.461,-.279),Vector3(4.932,2.431,.113),"6f685f",false,yaw,B.METAL)
	b.box(t*Vector3(0,4.89,.031),Vector3(5.413,.088,.605),"554d43",false,yaw,B.METAL)
	for i in 6:
		var x:=.832*(i-2.5)
		detail.box(t*Vector3(x,3.431,-.353),Vector3(.799,2.284,.042),"686051",false,yaw,B.METAL)
		for j in 9:
			detail.box(t*Vector3(x,4.349-.049*j,-.379),Vector3(.561,.018,.019),"3e3c36",false,yaw)
		for h in [-1.,1.]:
			detail.box(t*Vector3(x+.239*h,2.424,-.386),Vector3(.067,.067,.025),SILVER,false,yaw,B.METAL)
	for i in 3:
		var q=t*Vector3(-.32+.074*i,1.619,-.304)
		detail.tube(q,q+Vector3.UP*.702,.046,INK)
	# 西行路上的限速标志朝向来车，杆脚放在两棵行道树之间。
	var base:=Vector3(126.339,WALK,-109.16)
	b.tube(base,base+Vector3.UP*3.127,.077,STEEL)
	b.tube(base,base+Vector3.UP*.147,.229,INK)
	var top:=base+Vector3.UP*2.824
	b.tube(top+Vector3.RIGHT*.034,top-Vector3.RIGHT*.044,.641,SILVER)
	b.tube(top-Vector3.RIGHT*.04,top-Vector3.RIGHT*.059,.633,"aa221e",B.RUBBER)
	b.tube(top-Vector3.RIGHT*.058,top-Vector3.RIGHT*.073,.505,WHITE,B.RUBBER)
	b.sign3d("25",top-Vector3.RIGHT*.085,.269,-PI/2,"13232a")
	b.box(top+Vector3(-.072,-.499,0),Vector3(.538,.207,.055),WHITE,false,-PI/2,B.METAL)
	b.sign3d("全路段",top+Vector3(-.111,-.498,0),.14,-PI/2,"1a222a")


# 红色校训横幅与树间竖旗。道路中间净高大于 4.65 米。
func _gateway():
	var p:=Vector3(151.416,WALK,_street(151.416))
	var fabric:=SurfaceTool.new()
	fabric.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cloth:=StandardMaterial3D.new()
	cloth.cull_mode=BaseMaterial3D.CULL_DISABLED
	cloth.vertex_color_use_as_albedo=true
	cloth.roughness=.897
	var last:=p+Vector3(0.,5.197,-5.112)
	for i in 24:
		var k:=(i+1.)/24.
		var q:=p+Vector3(sin(k*14.)*.014,4.67+.527*pow((k-.5)*2.,2.),(k-.5)*10.224)
		_triangle(fabric,last,q,q+Vector3.UP*.614,"b1171e")
		_triangle(fabric,last,q+Vector3.UP*.614,last+Vector3.UP*.614,"ad181c")
		detail.tube(last+Vector3.UP*.62,q+Vector3.UP*.62,.016,"824831")
		last=q
	_put_mesh(detail,"校训横幅",fabric,cloth)
	var words:="艰苦朴素求真务实"
	for i in 8:
		var z:float=(i-3.5)*.963+(-.468 if i<4 else .468)
		var h:float=4.983+.527*pow(z/5.112,2.)
		for s in [-1.,1.]:
			var index:int=i if s<0 else 7-i
			var text=detail.sign3d(words[index],p+Vector3(s*.034,h,z),.412,s*PI/2,"fff0c6",true)
			text.outline_size=1
			text.rotation.z=-s*.04*z
	for side in [-1.,1.]:
		var foot=p+Vector3.BACK*5.112*side
		b.tube(foot,foot+Vector3.UP*6.247,.097,"898e88")
		b.tube(foot,foot+Vector3.UP*.542,.171,"4e5855")
		detail.tube(foot,foot+Vector3.UP*.059,.318,STEEL)
		detail.globe(foot+Vector3.UP*6.259,Vector3.ONE*.141,SILVER,B.METAL)
		for s in [-1.,1.]:
			var mid=foot+Vector3(.0,3.528,s*.363)
			for dy in [-.721,.721]:
				detail.tube(mid+Vector3(0,dy,-.353),mid+Vector3(0,dy,.353),.032,SILVER)
			detail.box(mid,Vector3(.04,1.414,.594),"d78437",false,0,B.LINEN)
			detail.box(mid+Vector3.UP*.349,Vector3(.045,.692,.593),"dcb958")
			detail.box(mid-Vector3.UP*.496,Vector3(.045,.388,.591),"b25837")
			detail.sign3d("地\n大",mid+Vector3.LEFT*.028,.254,-PI/2,WHITE,true)
			detail.sign3d("地\n大",mid+Vector3.RIGHT*.028,.254,PI/2,WHITE,true)

# 东北转角的红棕色双向宣传廊。背景山形和地层纹理由着色器生成。
func _poster_corner():
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
render_mode cull_disabled;
float hash(float x){return fract(sin(x*37.9)*24447.6);}
float smooth_noise(float x){
    float t=fract(x);
    return mix(hash(floor(x)),hash(floor(x)+1.),t*t*(3.-2.*t));
}
float hills(float x, float base){
    return base+.125*smooth_noise(x*4.)+.092*smooth_noise(x*12.)+.04*smooth_noise(x*24.)+.009*smooth_noise(x*132.);
}
void fragment(){
    float key=fract(MODEL_MATRIX[3].x*.418+MODEL_MATRIX[3].z*.609);
    vec2 uv=UV;
    float x=uv.x+key*2.61;
    float y=uv.y;
    vec3 navy=vec3(.009,.038,.185);
    vec3 sky=mix(navy,vec3(.242,.638+.184*key,.965),smoothstep(.021,.588,y));
    float band=clamp(1.-abs(y-.599)*6.32,0.,1.);
    sky+=vec3(.343,.236,.237)*band*band;
    float sun=length((uv-vec2(.641+key*.225,.317))*vec2(2.62,1.));
    sky+=vec3(.659,.422,.207)*(1.-smoothstep(.036,.058,sun));
    vec3 color=sky;
    for(int i=0;i<4;i++){
        float n=float(i);
        float ridge=hills(x+n*2.12,.294+.062*n);
        float mask=smoothstep(ridge-.002,ridge+.002,y);
        vec3 alpine=mix(vec3(.217,.509,.777),vec3(.007,.08,.231),n/3.);
        alpine+=vec3(.323,.317,.301)*(1.-smoothstep(.0,.039,y-ridge))*smoothstep(.0,.52,.627-ridge);
        color=mix(color,alpine,mask);
    }
    if(y>.711){
        float wave=.914+.041*sin(x*5.13)-.028*cos(x*14.21);
        float detail=fract((wave-y)*23.13);
        color=mix(vec3(.013,.041,.167),vec3(.032,.187,.529),abs(wave-y)*5.71);
        color+=vec3(.036,.042,.09)*smoothstep(.868,.996,detail);
    }
    float contour=abs(fract(.25+19.*(y+.18*sin(x*3.04)+.044*cos(x*9.1)))-.5);
    color+=vec3(.032,.104,.13)*(1.-smoothstep(.013,.039,contour))*smoothstep(.23,.48,abs(uv.x-.5));
    float diagonal=1.-smoothstep(.022,.069,abs(uv.x-.267+.254*y));
    ALBEDO=color+diagonal*.038;
    METALLIC=.159;
    ROUGHNESS=.235;
    SPECULAR=.751;
    EMISSION=color*.184;
}
"""
	case_art.shader=shader
	# 现有中北路路牌在 (146,−124)，从路牌向后退约两米再设置展柜。
	_cases(Vector3(156.953,.012,-125.669),0.,3,0)
	_cases(Vector3(148.419,.012,-135.298),-PI/2,3,3)
	# 遮住两排展柜间的直角缝隙。
	b.box(Vector3(148.451,1.521,-126.473),Vector3(.413,3.027,1.865),"a49c91",true,0,B.PANEL)
	b.box(Vector3(148.47,3.132,-126.514),Vector3(.481,.233,1.942),FRAME,false,0,B.METAL)
	_litter(Vector3(152.286,WALK,-119.782),.017)
	_litter(Vector3(143.138,WALK,-133.216),-PI/2)

func _cases(center:Vector3,yaw:float,n:int,first:int):
	var frame:=Basis(Vector3.UP,yaw)
	var width:=5.511
	var length:=width*n
	var t:=Transform3D(frame,center)
	b.box(t*Vector3(0,1.463,-.147),Vector3(length,2.926,.27),"979587",true,yaw,B.PANEL)
	b.box(t*Vector3(0,.135,.013),Vector3(length,.284,.561),"938976",false,yaw,B.GRANITE)
	b.box(t*Vector3(0,.043,.847),Vector3(length,.07,1.817),"a3a294",false,yaw,B.PAVERS)
	for end in [-1.,1.]:
		b.box(t*Vector3(end*length*.5,1.475,-.031),Vector3(.361,2.927,.553),"b3b09f",false,yaw,B.GRANITE)
	for i in n+1:
		var x:=width*(i-.5*n)
		b.box(t*Vector3(x,1.543,.217),Vector3(.244,3.044,.234),FRAME,false,yaw,B.METAL)
		b.box(t*Vector3(x,.224,.219),Vector3(.301,.387,.282),"503937",false,yaw,B.METAL)
		b.box(t*Vector3(x,2.944,.601),Vector3(.217,.171,1.847),"743123",false,yaw,B.METAL)
		detail.beam(t*Vector3(x,2.63,.311),t*Vector3(x,2.967,1.147),.091,FRAME)
	# 细木檩覆哑光顶板，向步道一侧出檐。
	b.box(t*Vector3(0,3.063,.59),Vector3(length+.624,.102,1.911),"c9c2ae",false,yaw,B.PANEL)
	b.box(t*Vector3(0,3.105,1.542),Vector3(length+.732,.22,.134),FRAME,false,yaw,B.METAL)
	b.box(t*Vector3(0,3.137,-.327),Vector3(length+.732,.211,.138),"864837",false,yaw,B.METAL)
	for k in n*5+1:
		var x:=width*(k*.2-n*.5)
		detail.box(t*Vector3(x,3.109,.618),Vector3(.123,.167,1.952),FRAME,false,yaw,B.METAL)
		detail.box(t*Vector3(x,2.929,.618),Vector3(.104,.093,1.746),"683227",false,yaw,B.BEECH)
	for i in n:
		var x:=width*(i-(n-1.)*.5)
		var k:=first+i
		var p:=t*Vector3(x,1.491,.057)
		b.box(p,Vector3(4.793,2.119,.152),"525c5c",false,yaw,B.METAL)
		detail.box(p+frame.z*.094,Vector3(4.673,2.014,.063),SILVER,false,yaw,B.METAL)
		var art:=MeshInstance3D.new()
		var mesh:=QuadMesh.new()
		mesh.size=Vector2(4.564,1.814)
		mesh.material=case_art
		art.name="地质风景"
		art.mesh=mesh
		art.transform=Transform3D(frame,p+frame.z*.148)
		art.visibility_range_end=134.
		art.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		detail.node.add_child(art)
		for h in [-1.,1.]:
			detail.box(p+frame.y*.939*h+frame.z*.158,Vector3(4.653,.059,.072),"8d9a96",false,yaw,B.METAL)
			detail.box(p+frame.x*2.31*h+frame.z*.158,Vector3(.046,1.956,.067),"718585",false,yaw,B.METAL)
			detail.box(p+frame.x*2.363*h+frame.z*.228,Vector3(.118,.048,.039),SILVER,false,yaw,B.METAL)
		detail.box(p+frame.y*1.278+frame.z*.441,Vector3(3.941,.075,.124),WHITE,false,yaw,B.LANTERN)
		var headline:String=["地大学子","校园风采","攀登精神","地学之美","北地足迹","地球科学"][k]
		var text:String=["向 大 地 学 习","摇 篮 路 的 四 季","山 高 人 为 峰","岩 石 里 的 时 间","走 进 地 质 野 外","从 山 川 到 海 洋"][k]
		var small:String=["野外实践","校园摄影","体育文化","岩矿标本","野外教学","科学普及"][k]
		detail.sign3d(headline,p+Vector3.UP*1.142+frame.z*.069,.215,yaw,"fff1d4")
		detail.sign3d(text,p+Vector3.UP*.528+frame.z*.159,.267,yaw,"f3edce",true)
		detail.sign3d("中国地质大学（北京）    ·    "+small,p+Vector3.DOWN*.665+frame.z*.164,.107,yaw,"deeeee")

func _litter(p:Vector3,yaw:float):
	var t:=Transform3D(Basis(Vector3.UP,yaw),p)
	for h in [-1.,1.]:
		var q:=t*Vector3(.282*h,.458,0)
		b.box(q,Vector3(.537,.834,.522),"625c50",true,yaw,B.METAL)
		for i in 6:
			detail.box(t*Vector3(.282*h+(i-2.5)*.076,.469,.267),Vector3(.063,.741,.021),"7c6a57",false,yaw,B.WOOD)
		detail.box(t*Vector3(.282*h,.875,0),Vector3(.449,.027,.328),INK,false,yaw)
		detail.box(t*Vector3(.282*h,.606,.294),Vector3(.271,.226,.037),BLUE if h<0 else "464948",false,yaw)
		detail.sign3d("可回收" if h<0 else "其 他",t*Vector3(.282*h,.611,.324),.079,yaw,WHITE)
	b.box(t*Vector3(0,.614,-.098),Vector3(.067,1.166,.376),"443e36",false,yaw)
	b.box(t*Vector3(0,1.146,0),Vector3(1.244,.089,.604),"514e45",false,yaw,B.METAL)

