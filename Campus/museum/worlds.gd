extends RefCounted
## West galleries. The globe uses NASA's Blue Marble (2002) equirectangular
## land/ocean/ice/cloud mosaic, not a photograph of the exhibit.
const Batch = preload("res://batch.gd")
const Cases = preload("res://museum/cases.gd")
const Light = preload("res://lighting.gd")
const Fossil = preload("res://fossil.gd")
const EARTH = preload("res://museum/blue_marble.jpg")
const GOLD = "bf9b62"
const COAL = "343940"
const CREAM = "dbd8c6"
static var globe:SphereMesh
static var mantle:ArrayMesh
static var volcano:ArrayMesh
static var dripstone:ArrayMesh
static var seascape:ArrayMesh

static func earth(b):
	var d := Batch.new(b.node,"地球科学",Vector3(-20.,0,8.16),PI)
	var origin := Vector3(-3.72,.389,.407)
	d.box(Vector3(-3.72,1.746,-1.196),Vector3(6.179,3.485,.213),"553d31",false,0,Batch.PANEL)
	d.sign3d("地 球 的 内 部 结 构",Vector3(-3.72,3.262,-1.06),.268,0,"f3d7ad")
	d.sign3d("EARTH'S  INTERIOR",origin+Vector3(0,-.166,1.002),.108,0,"d4c19f")
	d.box(origin-Vector3.UP*.194,Vector3(4.827,.381,1.963),COAL,true,0,Batch.POLISHED)
	d.box(origin+Vector3(0,.779,-.346),Vector3(4.412,1.661,.937),"",true)
	_section(d,origin)
	_globe(d,Vector3(3.782,1.687,.366),.409)
	for i in 6:
		var at := Vector3(-12.136+1.622*(i%3),1.093+1.264*(i/3)+.126*sin(i),-1.097)
		d.tube(at-Vector3.BACK*.264,at,.981,GOLD)
		d.tube(at,at+Vector3.BACK*.024,.877,"abdcec",Batch.LAMP)
		d.tube(at+Vector3.BACK*.024,at+Vector3.BACK*.036,.769,"205071",0)
		d.sign3d(["重力场","地磁场","地震波","岩石圈","水圈","大气圈"][i],at+Vector3.BACK*.061,.149)
	for i in 3:
		var at := Vector3(7.273+i*2.03,0,.078)
		_sample(d,at,i+1,["岩浆岩","沉积岩","变质岩"][i])
	for x in [-24.,-16.41]: Light.record(b,Vector3(x,3.491,6.614),1.756)
	d.flush(33.)

static func _sample(b,p:Vector3,index:int,name:String):
	b.box(p+Vector3.UP*.445,Vector3(1.388,.852,1.247),"504845",true,0,Batch.POLISHED)
	b.box(p+Vector3.UP*.891,Vector3(1.41,.081,1.276),"b39572")
	b.box(p+Vector3.UP*.933,Vector3(1.335,.015,1.164),"e1daca",false,0,Batch.LAMP)
	Cases.rock(b.node,p+Vector3.UP*.931,Vector3(.987,1.064+.219*sin(index),.941),index,.741*index)
	b.sign3d(name,p+Vector3(0,.564,.644),.151,0,"ffe2ae")

static func _globe(b,p:Vector3,tip:float):
	if not globe:
		globe = SphereMesh.new()
		globe.radial_segments = 72
		globe.rings = 39
		var material := StandardMaterial3D.new()
		material.albedo_texture = EARTH
		material.emission_texture = EARTH
		material.emission_enabled = true
		material.emission = Color("a0afb9")
		material.emission_energy_multiplier = .22
		material.albedo_color = Color("adb6c2")
		material.metallic_specular = .225
		material.roughness = .412
		globe.material = material
	var rot := Basis(Vector3.BACK,tip)
	var ball := _object(b.node,globe,p)
	ball.basis = rot*Basis(Vector3.UP,2.103)*Basis.from_scale(Vector3.ONE*2.47)
	b.box(p-Vector3.UP*.331,Vector3(2.31,2.648,2.31),"",true)
	b.tube(Vector3(p.x,.029,p.z),p-Vector3.UP*1.481,2.209,COAL,Batch.POLISHED)
	b.tube(p-Vector3.UP*1.489,p-Vector3.UP*1.337,.317,GOLD)
	var previous := p-rot.y*1.392
	for i in range(1,43):
		var point := p+rot*Vector3(-sin(i*PI/42.),-cos(i*PI/42.),0)*1.392
		b.tube(previous,point,.061,GOLD)
		if i%3==0: b.tube(point,point.lerp(p,.051),.024,CREAM)
		previous=point
	for i in [-1,1]:
		b.tube(p+rot.y*(1.202*i),p+rot.y*(1.427*i),.116,GOLD)

static func _section(b,p:Vector3):
	if not mantle:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# Exposed radial section and the curved back of the half dome.
		for i in 52:
			var a := i*PI/52.
			var u := Vector3(cos(a),sin(a),0)
			var v := Vector3(cos(a+PI/52.),sin(a+PI/52.),0)
			var prev := .0
			for layer in [[.417,"f7d665"],[1.184,"e48938"],[2.078,"bb4529"],[2.177,"65251b"]]:
				var radius:float = layer[0]
				st.set_color(Color(layer[1]).srgb_to_linear())
				for point in [u*prev,v*radius,u*radius,u*prev,v*prev,v*radius]:
					st.add_vertex(point)
				prev=radius
			st.set_color(Color("724532").srgb_to_linear())
			for j in 12:
				var t := j*PI/24.
				var t1 := t+PI/24.
				var near := Vector3.BACK*(-1.061*sin(t))
				var far := Vector3.BACK*(-1.061*sin(t1))
				var n := 2.177*cos(t)
				var f := 2.177*cos(t1)
				for point in [near+u*n,near+v*n,far+v*f,near+u*n,far+v*f,far+u*f]: st.add_vertex(point)
		mantle = _finish(st,.537,.35)
	_object(b.node,mantle,p)
	for i in 3:
		var at := p+Vector3(0,[.172,.793,1.591][i],.029)
		b.sign3d(["内核","外核","地幔"][i],at,.13,0,"59341f" if i<2 else "ffe2ab")
	b.sign3d("地壳",p+Vector3(1.773,1.834,.017),.132,0,"f2dbad")
	b.tube(p+Vector3(1.432,1.577,.03),p+Vector3(1.677,1.781,.03),.017,GOLD)

static func landforms(b):
	var d := Batch.new(b.node,"火山与喀斯特地貌",Vector3(-20,0,-8.091))
	var p := Vector3(-5.48,.548,.094)
	d.box(p-Vector3.UP*.267,Vector3(5.518,.526,2.772),COAL,true,0,Batch.POLISHED)
	d.box(p+Vector3.UP*.726,Vector3(4.117,1.806,2.294),"",true)
	d.sign3d("火 山 地 貌",p+Vector3(0,-.262,1.409),.203,0,"f4d8a4")
	if not volcano:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 9:
			for k in 48:
				var u := k*TAU/48.
				var v := u+TAU/48.
				var a := _cone(u,j)
				var n := _cone(v,j)
				var c := _cone(u,j+1)
				var q := _cone(v,j+1)
				st.set_color(Color("7b5942" if j<7 else "562d20").srgb_to_linear())
				for point in [a,n,c,n,q,c]: st.add_vertex(point)
		volcano = _finish(st,.954,0.)
		var mat := volcano.surface_get_material(0) as StandardMaterial3D
		mat.albedo_texture = preload("res://geology/moon_rock_04_moon_rock_04_diff.jpg")
		mat.albedo_color = Color(1.582,1.471,1.422)
		mat.normal_enabled = true
		mat.normal_texture = preload("res://geology/moon_rock_04_moon_rock_04_nor_gl.jpg")
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE*.572
	_object(d.node,volcano,p)
	d.tube(p+Vector3.UP*1.629,p+Vector3.UP*1.678,.58,"e9591f",Batch.LAMP)
	for i in [2,10,17,21,32]:
		var prev := p+_cone(i*TAU/48.,8)
		for j in range(7,0,-1):
			var t:float = i*TAU/48.+.118*sin(j*3.97+i)
			var curr := p+_cone(t,j)+Vector3.UP*.01
			d.tube(prev,curr,.023+.009*j,"e45e23",Batch.LAMP)
			prev=curr
	_glow(d.node,p+Vector3.UP*1.977,"fe7136",3.746,2.312)
	var cave := Vector3(5.348,.21,.129)
	d.box(cave,Vector3(6.2,.39,2.974),"60554b",true,0,Batch.GRANITE)
	d.box(cave+Vector3.UP*1.04,Vector3(5.971,1.993,2.726),"",true)
	d.sign3d("喀 斯 特 地 貌",cave+Vector3(0,.011,1.509),.162,0,"f3d7a8")
	for s in [-1,1]:
		Cases.rock(d.node,cave+Vector3(2.05*s,0,-.048),Vector3(2.021,2.316,1.901),5+s,.107*s)
	Cases.rock(d.node,cave+Vector3(0,2.063,-.124),Vector3(4.588,.662,1.664),5,.057)
	_drips(d,cave)
	_glow(d.node,cave+Vector3(-.25,.69,-.431),"7adbe7",1.422,2.38)
	_glow(d.node,cave+Vector3(.279,1.389,.798),"edb46c",.897,2.237)
	d.box(Vector3(0,1.851,-1.318),Vector3(2.984,3.022,.213),"72624e",false,0,Batch.PANEL)
	d.sign3d("地 质 作 用",Vector3(0,2.9,-1.182),.288,0,"f0d4a1")
	d.sign3d("内力作用与外力作用",Vector3(0,2.49,-1.184),.145)
	d.sign3d("岩浆沿裂隙上升\n喷出地表，形成火山\n\n水沿岩石裂隙流动\n溶蚀与沉淀塑造洞穴",Vector3(0,1.631,-1.184),.164)
	for i in [-1,1]: _sample(d,Vector3(i*11.029,0,.163),3+i,"野外标本")
	d.flush(31.)

static func _glow(parent:Node3D,p:Vector3,hue:String,energy:float,radius:float):
	var lamp := OmniLight3D.new()
	lamp.position = p
	lamp.light_color = Color(hue)
	lamp.light_energy = energy
	lamp.omni_range = radius
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 12.
	parent.add_child(lamp)

static func _drips(b,p:Vector3):
	if not dripstone:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 45:
			var x := (j%23)*.154-1.693
			var z := .344*cos(j*1.63)+.124
			var size := .53+.414*sin(j*.887)+.137*cos(j*.336)
			var h := 1.464*size
			if j>=23: h=-.925*size
			var base := Vector3(x,2.241 if j<23 else .138,z)
			for k in 10:
				var u := k/9.
				var r := (.153-.138*u+.008*sin(k*4.77))*(.83+size*.36)
				if k==9: r=.002
				for i in 9:
					var t := TAU*i/9.
					var width := r*(1.+.154*sin(i*2.453+j*.425))
					var at := Vector3(cos(t)*width+.031*sin(j+u*2.3),-h*u,sin(t)*width)
					var c := .833+.139*sin(i*1.477+j*2.684)
					st.set_color(Color(c,c*.865,c*.666))
					st.add_vertex(base+at)
					if k>0:
						var idx := (j*10+k-1)*9+i
						var n := (j*10+k-1)*9+(i+1)%9
						for id in [idx,n,n+9,idx,n+9,idx+9]:st.add_index(id)
		# The ceiling joins all pendant roots to the two flanking blocks.
		for i in 34:
			for j in 18:
				var angle := j*TAU/18.
				var width := .966+.066*cos(i*2.341+j*1.017)
				var level := 2.258+.033*sin(i*3.423)
				st.set_color(Color(.665,.558,.449))
				st.add_vertex(Vector3((i-16.5)*.134,level+.188*sin(angle),width*cos(angle)))
				if i>0:
					var a := 45*10*9+(i-1)*18+j
					var n := 45*10*9+(i-1)*18+(j+1)%18
					for id in [a,n,a+18,n,n+18,a+18]:st.add_index(id)
		dripstone = _finish(st,.58,0.)
		var mat := dripstone.surface_get_material(0) as StandardMaterial3D
		mat.albedo_texture = preload("res://geology/rock_07_rock_07_diff.jpg")
		mat.albedo_color = Color(2.156,2.341,2.626)
		mat.normal_enabled = true
		mat.normal_texture = preload("res://geology/rock_07_rock_07_nor_gl.jpg")
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE*1.161
	_object(b.node,dripstone,p)
	b.globe(p+Vector3(0,.194,.179),Vector3(3.653,.032,1.659),"386f7f")

static func _cone(t:float,i:int)->Vector3:
	var radial:float = [2.543,2.087,1.796,1.421,1.162,.929,.671,.493,.359,.219][i]
	var y:float = [.013,.187,.386,.611,.879,1.204,1.536,1.814,1.851,1.573][i]
	var radius := radial*(1.+.068*cos(t*7+i*.28)+.037*sin(t*16.))
	return Vector3(radius*cos(t),y*(1.+.028*sin(t*5)),.503*radius*sin(t))

static func _object(parent:Node3D,mesh:Mesh,p:Vector3)->MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.position = p
	obj.visibility_range_end = 35.
	parent.add_child(obj)
	return obj

static func _finish(st:SurfaceTool,roughness:float,glow:float)->ArrayMesh:
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = roughness
	if glow>0:
		mat.emission_enabled = true
		mat.emission = Color("bd5124")
		mat.emission_energy_multiplier = glow
	st.set_material(mat)
	return st.commit()


# Representative sequence, ordered from older rocks at the left.
static func history(b):
	var d := Batch.new(b.node,"地球与生命演化历史厅",Vector3(-20.,0,8.16),PI)
	var limits := [-13.41,-8.29,-2.53,5.155,13.41]
	for i in 4:
		var x:float = (limits[i]+limits[i+1])*.5
		var w:float = limits[i+1]-limits[i]
		var at := Vector3(x,1.804,-1.236)
		d.box(at,Vector3(w-.043,3.454,.219),["424958","345665","726041","4c5542"][i],false,0,Batch.PANEL)
		d.sign3d(["前 寒 武 纪","古 生 代","中 生 代","新 生 代"][i],at+Vector3(0,1.177,.136),.28,0,"f3d9a0")
		d.sign3d(["PRECAMBRIAN","PALEOZOIC","MESOZOIC","CENOZOIC"][i],at+Vector3(0,.857,.137),.111,0,"d6d5ce")
		d.box(at+Vector3(0,.654,.117),Vector3(w,.015,.016),GOLD)
		d.box(at+Vector3(-w*.5,.651,.125),Vector3(.079,.079,.023),GOLD)
		for j in 10:
			d.box(at+Vector3(w*(j*.1-.5),.613,.122),Vector3(.015,.073,.018),CREAM)
		Light.record(b,Vector3(-20.-x,3.415,6.973),1.597)
	var plinth := Vector3(1.313,.282,-.055)
	d.box(plinth,Vector3(7.573,.515,2.237),"463b36",true,0,Batch.POLISHED)
	d.box(plinth+Vector3.UP*.265,Vector3(7.588,.093,2.274),"967a5a",false,0,Batch.EARTH)
	d.box(plinth+Vector3.UP*.17,Vector3(7.594,.016,2.261),GOLD)
	d.box(plinth+Vector3.UP*1.007,Vector3(6.8,1.649,1.659),"",true)
	Fossil.mount(d.node,plinth+Vector3.UP*.312,PI,6.769)
	d.sign3d("恐龙骨架复原模型",plinth+Vector3(0,-.031,1.139),.156,0,"f5e1ab")
	_sample(d,Vector3(-11.019,0,-.09),6,"古老岩石")
	_sample(d,Vector3(-5.42,0,.03),5,"海相沉积")
	_sample(d,Vector3(10.867,0,.03),1,"第四纪地层")
	for i in [-1,1]:
		var o := Vector3(7.812*i,1.177,-.036)
		d.box(o-Vector3.UP*.586,Vector3(1.33,1.119,1.017),COAL,true,0,Batch.POLISHED)
		d.box(o-Vector3.UP*.045,Vector3(1.396,.085,1.057),CREAM)
		for j in 18:
			var a := Basis(Vector3.FORWARD,.186)
			var p := o+Vector3(.117*sin(j*.272),.083*j+.151,0)
			d.block(p,Vector3(1.04-.107*sin(j*.457),.086,.779),["72503b","bb996c","795738","997653","d1b58e"][j%5],false,a,Batch.GRANITE)
		d.sign3d("岩层模型",o+Vector3(0,-.446,.523),.127)
	d.flush(32.)

# Interpretation of the 2026 donation exhibition entrance. The display
# subjects follow the broad chapters, not the inventory of a single cabinet.
static func exploration(b):
	var d := Batch.new(b.node,"沧浪观复",Vector3(-20.,0,8.16),PI)
	var c := Vector3(0,0,.154)
	d.box(c+Vector3.UP*1.817,Vector3(6.62,3.581,.201),"73848b",true,0,Batch.LAMP)
	d.sign3d("沧 浪 观 复",c+Vector3(0,2.452,.127),.413,0,"25568d",true)
	d.box(c+Vector3(0,2.048,.108),Vector3(6.605,.252,.023),"298ab1")
	d.sign3d("中国地质大学（北京）博物馆捐赠藏品展",c+Vector3(0,2.052,.139),.143)
	d.sign3d("2026",c+Vector3(0,1.587,.129),.134,0,"2f5b74")
	d.box(c+Vector3(-2.55,3.209,.116),Vector3(1.52,.226,.024),"276795")
	d.sign3d("中国地质大学博物馆",c+Vector3(-2.55,3.208,.143),.116)
	_sea(d,c+Vector3(0,0,.119))
	for sign0 in [-1,1]:
		var x:float = 6.856*sign0
		var p := c+Vector3(x,3.472,1.537)
		d.box(p,Vector3(13.146,.059,.081),"212528",false,0,Batch.METAL)
		for i in 7:
			var q := p+Vector3((i-3)*2.044,0,0)
			var r := q-Vector3(.094*cos(i),.334,.172)
			d.tube(q,r,.126,"222321")
			d.tube(r,r-Vector3(0,.006,.003),.109,"ffe5c8",Batch.LAMP)
			if i%2==0: Light.record(b,Vector3(-20.-q.x,3.162,6.711),1.287)
		for i in 4:
			_donation(d,Vector3((4.472+i*2.537)*sign0,0,-.386),i+(4 if sign0>0 else 0))
	d.flush(30.)

static func _sea(b,at:Vector3):
	if not seascape:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for layer in 8:
			var hue := Color(["3e6581","376d85","317b90","32859a","349aa7","56a8ad","7db5b8","99c6c3"][layer])
			for j in 97:
				var t := j/96.
				var wave := .014*sin(t*28.+layer*2.)+.009*cos(t*69.+layer)
				var height := .918-.102*layer+wave
				st.set_color(hue.srgb_to_linear())
				st.add_vertex(Vector3((t-.5)*6.603,height,.002*layer))
				st.set_color(hue.darkened(.128).srgb_to_linear())
				st.add_vertex(Vector3((t-.5)*6.603,.021,.002*layer))
				if j>0:
					var k := 194*layer+j*2
					for id in [k-2,k-1,k,k,k-1,k+1]:st.add_index(id)
		seascape = _finish(st,.734,0.)
	_object(b.node,seascape,at)

static func _donation(d,c:Vector3,i:int):
	var titles := ["岩石中的时间","地球的时空边界","海洋的印记","矿物的晶形","科学探索的第一现场","典藏与研究","稀缺与珍藏","来自野外的礼物"]
	var text := [
		"留意岩石表面的纹层\n比较深浅不同的条带",
		"在标本中寻找地层的线索\n试着辨认沉积时的层面",
		"观察海相沉积岩的颗粒\n寻找生命活动的痕迹",
		"从多个角度观察晶面\n比较矿物的颜色与光泽",
		"从露头到展柜\n野外记录让标本保留来历",
		"采集地点与地层信息\n伴随标本进入馆藏档案",
		"每块标本都有独特的纹理\n近观它的形态与构造",
		"致谢捐赠者\n让野外见闻走进校园"]
	d.box(c+Vector3(0,1.796,-.834),Vector3(2.479,3.463,.175),"b7b5a9",false,0,Batch.METAL)
	d.box(c+Vector3(0,2.277,-.742),Vector3(2.393,2.047,.057),"8d8471",false,0,Batch.LAMP)
	d.box(c+Vector3(0,2.829,-.696),Vector3(2.287,.036,.014),"979951")
	d.sign3d(titles[i],c+Vector3(0,3.025,-.696),.167,0,"546135")
	d.sign3d(text[i],c+Vector3(0,2.464,-.695),.098,0,"4c463a")
	var p := c+Vector3(0,.94,.189)
	d.box(c+Vector3(0,1.863,-.689),Vector3(2.215,.016,.011),"b39062")
	d.sign3d("捐赠藏品展   /   %02d" % (i+1),c+Vector3(0,2.045,-.679),.076,0,"706751")
	d.box(p-Vector3.UP*.464,Vector3(2.49,.909,1.211),"8e8980",true,0,Batch.PANEL)
	d.box(p-Vector3.UP*.063,Vector3(2.494,.102,1.22),CREAM)
	d.box(p+Vector3.UP*.162,Vector3(2.489,.382,1.215),"",true)
	for k in [-1,0,1]:
		var s := .518+.164*sin(i+k)
		var at := p+Vector3(k*.774,-.012,.073*sin(i))
		Cases.rock(d.node,at,Vector3(s,s*.688,s*.831),i*3+k,.186*(i-k))
		d.block(p+Vector3(k*.774,.023,.485),Vector3(.25,.097,.018),"faf6ed",false,Basis(Vector3.RIGHT,-.789))
		var card:Label3D=d.sign3d("岩石标本   %02d"%(i*3+k+2),p+Vector3(k*.774,.034,.497),.026,0,"533d2b")
		card.rotation.x=-.789
		card.visibility_range_end=4.1
	Cases.cover(d.node,p,Vector3(2.452,.688,1.157))

