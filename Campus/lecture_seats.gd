extends RefCounted
## Shared rounded, blue-upholstered shell and attached folding seat.
const Batch = preload("res://batch.gd")
const ALLOY = "605f5a"
const BLACK = "303339"
const WOOD = "dabd8d"
const SPACING = .515
static var shell:ArrayMesh

static func build(b,start:float,pitch:float,rise:float,f:int):
	var desks := Batch.new(b.node,"联排课桌")
	if not shell: shell=_shell()
	var seating := MultiMesh.new()
	seating.transform_format=MultiMesh.TRANSFORM_3D
	seating.mesh=shell
	seating.instance_count=260
	var idx:=0
	for i in 20:
		var x := -1.246+(i-8)*pitch if i<9 else start+(i-8.5)*pitch
		var y := .019+maxi(i-8,0)*rise
		for group in 2:
			var n := 6+group
			var left := .718 if group==0 else 5.058
			var at := Vector3(x,y,left+SPACING*n*.5)
			_table(desks,at,n,i,group)
			for k in n:
				var seat := Vector3(x,y,left+(k+.5)*SPACING)
				seating.set_instance_transform(idx,Transform3D(Basis.IDENTITY,seat))
				idx+=1
				_frame(desks,seat)
				var seed:=idx+f*73
				match posmod(seed*23+5,59):
					0,1,2,3,4: _books(desks,seat,seed)
					6: _laptop(desks,seat)
					8,9: _bag(desks,seat,seed)
	var chairs := MultiMeshInstance3D.new()
	chairs.name="蓝色翻板座椅"
	chairs.multimesh=seating
	chairs.visibility_range_end=32.
	desks.node.add_child(chairs)
	desks.flush(34.)

static func _table(b,p:Vector3,n:int,row:int,group:int):
	var w:=n*SPACING
	# Individual partitions follow each tier so collisions stay simple.
	b.box(p+Vector3(-.016,.485,0),Vector3(.844,.971,w),"",true)
	b.box(p+Vector3(-.28,.779,0),Vector3(.342,.039,w),WOOD,false,0,Batch.WOOD)
	b.box(p+Vector3(-.277,.751,0),Vector3(.338,.018,w-.015),"976e44")
	b.box(p+Vector3(-.41,.649,0),Vector3(.034,.216,w-.054),"a78657",false,0,Batch.WOOD)
	b.box(p+Vector3(-.271,.547,0),Vector3(.298,.026,w-.07),"c5a56e",false,0,Batch.WOOD)
	b.box(p+Vector3(.093,.337,0),Vector3(.076,.094,w-.067),BLACK,false,0,Batch.METAL)
	for i in n+1:
		var v:=p+Vector3(.0,0,(i-n*.5)*SPACING)
		if i==0:v.z+=.028
		if i==n:v.z-=.028
		if i%2==0 or i==n:
			b.box(v+Vector3(-.332,.396,0),Vector3(.059,.733,.045),BLACK,false,0,Batch.METAL)
			b.box(v+Vector3(-.082,.047,0),Vector3(.621,.072,.065),ALLOY,false,0,Batch.METAL)
		if i>0 and i<n and i%2==0:
			b.box(v+Vector3(-.28,.799,0),Vector3(.332,.002,.004),"906b45")
	var side:=1 if group==0 else -1
	var id:=p+Vector3(-.296,.658,side*w*.5)
	b.box(id,Vector3(.156,.082,.016),"514b42")
	var card:Label3D=b.sign3d("%02d"%(row+1),id+Vector3(0,0,side*.012),.056,0. if side==1 else PI)
	card.visibility_range_end=6.2

static func _frame(b,p:Vector3):
	for s in [-1,1]:
		var at := p+Vector3(.194,.43,s*.216)
		b.box(at+Vector3(-.056,-.124,0),Vector3(.046,.582,.029),BLACK,false,0,Batch.METAL)
		b.box(at+Vector3(-.057,-.409,0),Vector3(.201,.042,.069),BLACK)
		b.tube(at,at+Vector3(0,0,s*.033),.081,ALLOY)
		b.tube(at+Vector3(0,0,s*.033),at+Vector3(0,0,s*.038),.033,"adaca4")
		b.block(at+Vector3(.057,.136,0),Vector3(.042,.413,.037),BLACK,false,Basis(Vector3.BACK,-.352),Batch.METAL)

static func _books(b,p:Vector3,i:int):
	var at:=p+Vector3(-.286,.813,.04)
	var angle:=sin(i)*.151
	b.box(at,Vector3(.25,.029,.184),"ebe6dc",false,angle)
	b.box(at+Vector3.UP*.017,Vector3(.255,.006,.189),["466377","924638","577357"][i%3],false,angle)
	b.box(at+Vector3.UP*.02,Vector3(.044,.004,.123),"dbd8c3",false,angle)
	if i%2==0:
		var v:=at+Vector3(-.023,-.017,-.142)
		var shell_color:String=["75989b","ae7160","ddd7be","667272"][(i/2)%4]
		b.tube(v,v+Vector3.UP*.191,.069,shell_color)
		b.tube(v+Vector3.UP*.189,v+Vector3.UP*.196,.065,"414e51")
		b.tube(v+Vector3.UP*.194,v+Vector3.UP*.223,.066,shell_color)
	else:
		b.box(at+Vector3(.016,-.007,-.163),Vector3(.155,.013,.012),"294a68",false,.213)

static func _laptop(b,p:Vector3):
	var base:=p+Vector3(-.276,.807,.041)
	b.box(base,Vector3(.228,.019,.341),"969ba1",false,0,Batch.METAL)
	b.box(base+Vector3(.077,.011,0),Vector3(.047,.004,.091),"7d8182")
	for j in 5:
		b.box(base+Vector3(-.073+.026*j,.011,0),Vector3(.022,.005,.296),BLACK)
	var angle:=Basis(Vector3.BACK,.198)
	var hinge:=base+Vector3(-.098,.014,0)
	var screen:=hinge+angle.y*.106
	b.block(screen,Vector3(.01,.212,.336),BLACK,false,angle,Batch.METAL)
	b.block(screen+angle.x*.007,Vector3(.006,.19,.317),"304550",false,angle,Batch.LAMP)
	b.block(screen+angle*Vector3(.012,.009,.059),Vector3(.005,.143,.149),"a4a7a8",false,angle,Batch.LAMP)
	for i in 5:
		b.block(screen+angle*Vector3(.016,.051-i*.021,.064),Vector3(.003,.008,.095+.014*cos(i)),"47626b",false,angle)

static func _bag(b,p:Vector3,i:int):
	# A few bags rest on seat cushions instead of interrupting an aisle.
	var at:=p+Vector3(.093,.467,.014)
	var fabric:String=["634441","565552","364d64","b25b41","405957"][i%5]
	var edge:="343236"
	b.box(at+Vector3.UP*.172,Vector3(.193,.344,.251),fabric,false,0,Batch.LINEN)
	b.globe(at+Vector3.UP*.334,Vector3(.196,.187,.254),fabric,Batch.LINEN)
	b.box(at+Vector3(-.119,.131,0),Vector3(.066,.205,.227),fabric,false,0,Batch.LINEN)
	b.box(at+Vector3(-.148,.206,0),Vector3(.017,.009,.203),edge)
	b.box(at+Vector3(-.15,.162,0),Vector3(.013,.042,.078),"b09774")
	b.tube(at+Vector3(0,.445,-.057),at+Vector3(0,.445,.057),.019,edge)
	for s in [-1,1]:
		b.tube(at+Vector3(0,.383,.057*s),at+Vector3(0,.445,.057*s),.016,edge)
		var pos:=at+Vector3(.094,.351,.078*s)
		b.tube(pos,pos+Vector3(.049,-.195,.054*s),.028,edge)
		b.tube(pos+Vector3(.049,-.195,.054*s),at+Vector3(.074,.039,.113*s),.024,edge)

static func _shell()->ArrayMesh:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var back := Basis(Vector3.BACK,-.144)
	var p := Vector3(.313,.728,0)
	_pad(surface,p,back,Vector3(.044,.461,.44),.063,"e0c896")
	_pad(surface,p-back.x*.027,back,Vector3(.027,.438,.425),.061,"2e488a")
	_pad(surface,p+back.x*.021,back,Vector3(.013,.441,.431),.061,"334988")
	var seat := Basis(Vector3.BACK,PI*.5-.056)
	_pad(surface,Vector3(.104,.417,0),seat,Vector3(.039,.396,.436),.051,"d8b87f")
	_pad(surface,Vector3(.104,.448,0),seat,Vector3(.034,.392,.427),.049,"304b8b")
	surface.generate_normals()
	var material:=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.roughness=.784
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	surface.set_material(material)
	return surface.commit()

static func _pad(st:SurfaceTool,p:Vector3,basis:Basis,dims:Vector3,r:float,hue:String):
	var rim := PackedVector3Array()
	var edge := basis.x*dims.x*.5
	for i in 4:
		var y0:float=(dims.y*.5-r)*(1 if i in [0,3] else -1)
		var z0:float=(dims.z*.5-r)*(1 if i<2 else -1)
		for j in 4:
			var t:float=(i+j/3.)*PI*.5
			rim.append(p+basis*Vector3(0,y0+r*cos(t),z0+r*sin(t)))
	var tone:=Color(hue).srgb_to_linear()
	for i in rim.size():
		var a:=rim[i]
		var n:=rim[(i+1)%rim.size()]
		st.set_color(tone)
		for v in [p+edge,n+edge,a+edge,p-edge,a-edge,n-edge]:st.add_vertex(v)
		st.set_color(tone.darkened(.215))
		for v in [a-edge,a+edge,n-edge,n-edge,a+edge,n+edge]:st.add_vertex(v)

