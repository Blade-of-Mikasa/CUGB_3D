extends RefCounted
## The square entrance and the rounded north vestibule use the same clear aisle.
const Batch=preload("res://batch.gd")
const Entries=preload("res://entries.gd")
const CLAY="914a42"
const PALE="c7bcaa"
const DARK="3e454b"
const STEEL="787e7c"

static func wall(parent,a,c:Vector3,w:float,yaw:float,entry:bool):
	var b:=Batch.new(parent.node,"餐饮中心",c,yaw)
	var axis:=absf(sin(yaw))>.9
	var north:=axis and yaw>0.
	var east:=absf(yaw)<.01
	var side:=north or entry
	var gap:=4.39 if side else 0.
	var h:float=a.step
	var H:float=h*a.levels
	if side:
		_entrance(b,a,north,east,gap)
		b.box(Vector3(0,(H+2.84)*.5,0),Vector3(gap,H-2.84,.32),"",true)
		for f in range(1,a.levels): _bay(b,0,gap,f,0,h,north,east)
	for s in [-1,1]:
		var section:float=(w-gap)*.5
		var count:=roundi(section/(3.09 if north else 3.58))
		var dx:=section/count
		b.box(Vector3(s*(w+gap)*.25,H*.5,0),Vector3(section,H,.361),"",true)
		for i in count:
			var x:float=s*(gap*.5+(i+.5)*dx)
			for f in a.levels:
				_bay(b,x,dx,f,s*(i+1),h,north,east)
	for row in [[-.103,.29,.803],[.321,.685,.405],[.714,.171,.839]]:
		b.box(Vector3(0,H+row[0],.051),Vector3(w+.36,row[1],row[2]),PALE,false,0,Batch.PANEL)
	if east:
		_round(b,Vector3(-w*.5+8.51,0,-3.35),8.677,h)
		var x:=6.43
		b.box(Vector3(x,H*.55,.737),Vector3(4.161,H*1.1,1.159),"a75446",false,0,Batch.FACE_BRICK)
		b.box(Vector3(x-2.213,H*.52,.525),Vector3(.541,H*1.058,1.844),CLAY,false,0,Batch.PANEL)
		for f in a.levels:
			b.box(Vector3(x+2.64,h*(f+.515),.541),Vector3(1.302,h,.22),"385757",false,0,Batch.GLASS)
			b.box(Vector3(x+3.44,h*(f+.516),.394),Vector3(.277,h,1.289),CLAY,false,0,Batch.PANEL)
	elif north:
		b.box(Vector3(7.406,H*.548,.868),Vector3(5.51,H*1.101,1.928),CLAY,false,0,Batch.FACE_BRICK)
		b.box(Vector3(4.567,H*.507,.537),Vector3(.112,H*1.051,1.52),"9e5049",false,0,Batch.PANEL)
		b.box(Vector3(-9.,3.*h,.429),Vector3(30.73,.323,.988),STEEL,false,0,Batch.METAL)
	b.flush(510.)

static func _bay(b,x:float,w:float,f:int,i:int,h:float,north:bool,east:bool):
	var y:=h*f
	var stone:= PALE if f==3 or (east and i<0) else CLAY
	var portal:= i==0 and east
	if portal: stone="983c32"
	var glass:=w*(.62 if f<3 else .792)
	var lin:float=.947 if not portal else .16
	var head:=3.19 if not portal else 3.71
	var tint:="667985" if i%2 else "466775"
	if east and i< -1 and f>=1 and f<=2:
		glass=w*.927
		lin=.519
	if portal: glass=w*.28
	for s in [-1,1]:
		var leg:float=(w-glass)*.5
		b.box(Vector3(x+s*(w-leg)*.5,y+h*.5,0),Vector3(leg,h,.37),stone,false,0,Batch.PANEL)
		if f<3 and north and i<= -2 and s>0:
			b.box(Vector3(x+s*w*.5,y+h*.5,.333),Vector3(.411,h,.879),"9c9480",false,0,Batch.PANEL)
	b.box(Vector3(x,y+lin*.5,0),Vector3(glass,lin,.355),stone,false,0,Batch.PANEL)
	b.box(Vector3(x,y+(h+head)*.5,0),Vector3(glass,h-head,.355),stone,false,0,Batch.PANEL)
	b.box(Vector3(x,y+(lin+head)*.5,.03),Vector3(glass,head-lin,.081),tint,false,0,Batch.GLASS)
	b.box(Vector3(x,y+lin-.062,.071),Vector3(glass+.12,.112,.476),STEEL,false,0,Batch.METAL)
	for k in [-1,0,1]:
		b.box(Vector3(x+k*glass*.49,y+(lin+head)*.5,.123),Vector3(.073,head-lin,.112),DARK,false,0,Batch.METAL)
	b.box(Vector3(x,y+head-.552,.108),Vector3(glass,.062,.091),DARK,false,0,Batch.METAL)

static func _round(b,origin:Vector3,r:float,h:float):
	var n:=19
	var delta:=2.316/n
	var w:=2.*r*tan(delta*.5)
	for i in n:
		var yaw:=delta*(i+.5-n*.5)
		var dir:=Vector3.BACK.rotated(Vector3.UP,yaw)
		var p:=origin+dir*r
		for f in 4:
			var y:=f*h
			var stone:="b87b5d" if f==3 else PALE
			var pane:=p+Vector3.UP*(y+2.03)
			if f==0: stone="746356"
			b.box(pane,Vector3(w+.04,2.207,.109),"486770",false,yaw,Batch.GLASS)
			b.box(pane+dir*.073,Vector3(.071,2.19,.083),DARK,false,yaw,Batch.METAL)
			b.box(pane+Vector3.UP*.503+dir*.068,Vector3(w,.075,.082),DARK,false,yaw,Batch.METAL)
			for band in [[.484,.976],[3.582,.971]]:
				b.box(p+Vector3.UP*(y+band[0]),Vector3(w+.064,band[1],.431),stone,false,yaw,Batch.PANEL)
			if f<3 and i%4==1:
				b.box(p+Vector3.UP*(y+2.049)+dir*.224,Vector3(.51,h,.723),"ad654a",false,yaw,Batch.FACE_BRICK)
			if f==3: b.box(pane+dir*.45,Vector3(.192,2.39,.942),"d8cdb2",false,yaw,Batch.PANEL)
		b.box(p+Vector3.UP*16.27,Vector3(w+.12,.731,.433),"b96e4d",false,yaw,Batch.FACE_BRICK)
		b.box(p+Vector3.UP*16.762,Vector3(w+.12,.299,.641),"a4aaa4",false,yaw,Batch.METAL)
		b.box(p+Vector3.UP*1.91,Vector3(w,3.82,.23),"",true,yaw)
	b.tube(origin+Vector3.UP*16.23,origin+Vector3.UP*16.51,2.*r,"9c9685",Batch.CEMENT)

static func _entrance(b,a,north:bool,east:bool,w:float):
	var stone:="943e36" if east else DARK
	for side in [-1,1]:
		var p:=Vector3(side*1.674,1.405,0)
		b.box(p,Vector3(1.06,2.811,.135),"556b6d",true,0,Batch.GLASS)
		for t in [-.524,0.,.524]:
			b.box(p+Vector3(t,0,.092),Vector3(.08,2.82,.122),DARK,false,0,Batch.METAL)
		b.box(p+Vector3(0,-.197,.116),Vector3(1.02,.091,.04),"c7cabb")
		b.box(p+Vector3(side*1.039,.72,.146),Vector3(.984,4.253,.356),stone,false,0,Batch.PANEL)
	b.box(Vector3(0,3.547,.151),Vector3(w+2.141,1.467,.427),stone,false,0,Batch.PANEL)
	if north:
		# Wide, shallow arc with the middle three panels open to the hall.
		for i in range(-7,8):
			var yaw:=i*.066
			var p:=Vector3(0,0,-7.044)+Vector3.BACK.rotated(Vector3.UP,yaw)*10.361
			var lo:=2.95 if absi(i)<2 else 0.
			b.box(p+Vector3.UP*((5.48+lo)*.5),Vector3(.703,5.48-lo,.075),"4f6470",true,yaw,Batch.GLASS)
			b.box(p+Vector3.UP*5.913,Vector3(.743,.917,.676),DARK,false,yaw,Batch.METAL)
			b.box(p+Vector3.UP*3.112,Vector3(.742,.32,.375),"6e5450",false,yaw,Batch.METAL)
			if absi(i)>1:
				b.box(p+Vector3.UP*2.677,Vector3(.09,5.41,.349),DARK,false,yaw,Batch.METAL)
		for s in [-1,1]:
			b.box(Vector3(5.026*s,2.759,1.029),Vector3(2.244,5.52,.164),"465d68",true,s*PI*.5,Batch.GLASS)
			b.box(Vector3(5.015*s,5.99,1.054),Vector3(.521,.849,2.221),DARK,false,0,Batch.METAL)
		b.box(Vector3(0,5.513,1.281),Vector3(10.07,.279,2.549),DARK,false,0,Batch.METAL)
		b.sign3d("地 大 食 堂",Vector3(0,5.929,3.723),.696,0.,"d4b770",true)
		for k in 5:
			var p:=Vector3(-5.3-1.7*k,.041,2.31)
			b.box(p+Vector3.UP*.058,Vector3(1.749,.158,1.341),"aea59a",false,0,Batch.GRANITE)
			b.tube(p+Vector3.UP*.09,p+Vector3.UP*1.024,.056,STEEL)
			if k<4: b.tube(p+Vector3.UP*1.024,p+Vector3(-1.705,1.024,0),.052,STEEL)
	else:
		b.sign3d("餐 饮 中 心",Vector3(0,3.543,.387),.689,0.,"eddfca",true)
		for s in [-1,1]:
			for i in 8:
				b.box(Vector3(s*(1.142+i*.109),1.356,.473),Vector3(.123,2.671,.037),"617074",false,.829*s,Batch.METAL)
	Entries.approach(b,a,0.,1,10.19 if north else 6.,3.48 if north else 1.2)

const HALL=1.72
const LIGHT=preload("res://lighting.gd")
const COUNTERS=["北方风味","家常菜","面食","清粥小菜","时令蔬菜","烘焙","米饭","汤粥"]
const SEATING=["95a8a0","c58861","dfb75c","6e9093","b05d45"]
static var seating:= {}

# A continuous dining room occupies each side of the central circulation path.
# Service counters stop short of the glazing and the centre of every bay stays clear.
static func furnish(b,x:float,w:float,d:float,h:float,s:int,n:int):
	var kind:=n%5
	var servings:=d>8.64
	var theme:="2f7085" if int(n/100.)%2 else "894636"
	var number:="%02d"%(n%100)
	var zone:="取餐区" if servings else "就餐区"
	var facing:=0. if s<0 else PI
	var loc:=Vector3(x,2.54,s*HALL)
	for k in [-1,1]:
		var rod:=loc+Vector3(k*.754,.12,0)
		b.tube(rod,rod+Vector3.UP*(h-2.873),.021,STEEL)
	b.box(loc,Vector3(1.956,.362,.089),theme,false,0,Batch.PANEL)
	b.sign3d(zone+"   "+number,loc+Vector3(0,0,-s*.053),.204,facing)
	if w<3.7:return
	var edge:=x+w*.5
	var limit:=d-4.68 if servings else d-.34
	var rows:=maxi(1,floori(limit/3.61))
	var columns:=1 if w<9.877 else 2
	if not seating.has(kind):seating[kind]=_tables(kind)
	for k in [-1,1]:
		for i in rows:
			var t:float = (i+.5)/rows
			var z:float=s*(HALL+t*limit)
			for j in columns:
				var dx:float = (1.583+j*2.396)*k
				var point:=Vector3(x+dx,0,z)
				for mm in seating[kind]:
					var inst:=MultiMeshInstance3D.new()
					inst.multimesh=mm
					inst.visibility_range_end=29.
					inst.position=point
					b.node.add_child(inst)
				b.box(point+Vector3.UP*.416,Vector3(1.509,.782,1.913),"",true)
				if posmod(int(dx*3)+n+i,5)==0:
					var tray:=point+Vector3(.254,.832,.156)
					b.box(tray,Vector3(.423,.027,.282),"965342",false,.119)
					b.tube(tray+Vector3(-.073,.027,0),tray+Vector3(-.073,.073,0),.169,"eeede6",0)
					b.tube(tray+Vector3(.087,.027,0),tray+Vector3(.087,.049,0),.121,"e8e8e0",0)
					b.tube(tray+Vector3(.087,.049,0),tray+Vector3(.087,.055,0),.111,"9f6a39",0)
		var lamp_rows:=maxi(1,roundi(d/4.19))
		for i in lamp_rows:
			var pos:=Vector3(x+k*w*.237,h-.355,s*(HALL+d*(i+.5)/lamp_rows))
			LIGHT.fixture(b,pos,Vector2(.46,1.172),1.39)
	for j in maxi(1,floori(d/7.56)):
		var z:float=s*(HALL+minf(d-.34,1.08+j*7.56))
		var col:=Vector3(edge,h*.5,z)
		b.box(col,Vector3(.446,h,.446),"e8e1d0",true,0,Batch.PANEL)
		b.box(col+Vector3.UP*(h*.5-.457),Vector3(.561,.428,.563),theme,false,0,Batch.PANEL)
		b.box(col-Vector3.UP*(h*.5-.208),Vector3(.476,.371,.479),"585552",false,0,Batch.GRANITE)
	if servings:
		_counter(b,x,w,HALL+d-2.41,s,n,theme,facing)
	else:
		var side:=Vector3(edge-.632,.582,(HALL+d-.65)*s)
		b.box(side,Vector3(.579,1.141,.561),"7e8987",true,0,Batch.METAL)
		b.box(side+Vector3.UP*.581,Vector3(.615,.057,.606),DARK,false,0,Batch.METAL)

static func _tables(kind:int):
	var scratch:=Node3D.new()
	var b:=Batch.new(scratch,"餐桌")
	b.box(Vector3(0,.767,0),Vector3(1.437,.065,.792),"e4cfad",false,0,Batch.WOOD)
	b.box(Vector3(0,.723,0),Vector3(1.392,.052,.727),"c5aa73")
	b.box(Vector3(0,.854,0),Vector3(.153,.111,.091),"e9e4d8")
	for k in [-1,1]:
		b.box(Vector3(k*.542,.409,0),Vector3(.076,.719,.354),STEEL,false,0,Batch.METAL)
		b.box(Vector3(k*.542,.051,0),Vector3(.166,.057,.616),DARK,false,0,Batch.METAL)
		for s in [-1,1]:
			var p:=Vector3(k*.337,0,s*.688)
			b.box(p+Vector3.UP*.453,Vector3(.435,.056,.421),SEATING[kind])
			b.block(p+Vector3(0,.735,s*.211),Vector3(.44,.295,.044),SEATING[kind],false,Basis(Vector3.RIGHT,.18*s),Batch.BEECH)
			for m in [-1,1]:
				for j in [-1,1]:
					var back:bool = j==s
					var h:=.721 if back else .467
					b.box(p+Vector3(m*.165,h*.5,.171*j),Vector3(.031,h,.031),STEEL,false,0,Batch.METAL)
	b.flush()
	var pieces:=[]
	for child in b.node.get_children():
		if child is MultiMeshInstance3D:pieces.push_back(child.multimesh)
	scratch.free()
	return pieces

static func _counter(b,x:float,w:float,z:float,s:int,n:int,theme:String,yaw:float):
	var p:=Vector3(x,0,z*s)
	var span:=w-.852
	b.box(p+Vector3.UP*.535,Vector3(span,1.036,1.214),"d8d1b9",true,0,Batch.PANEL)
	b.box(p+Vector3.UP*1.062,Vector3(span+.09,.096,1.409),"89918f",false,0,Batch.METAL)
	b.box(p+Vector3(0,.166,-s*.613),Vector3(span,.272,.079),"414646",false,0,Batch.POLISHED)
	b.box(p+Vector3(0,.895,-s*.632),Vector3(span,.163,.104),theme)
	b.box(p+Vector3.UP*2.666,Vector3(span,.817,1.421),theme,false,0,Batch.PANEL)
	b.box(p+Vector3(0,2.253,-s*.58),Vector3(span-.12,.048,.117),"faf3df",false,0,Batch.LAMP)
	b.sign3d(COUNTERS[n%8],p+Vector3(0,2.685,-s*.724),.338,yaw,"ffefc2",true)
	for k in [-1,1]:
		var m:=p+Vector3(k*span*.337,2.683,-s*.739)
		b.box(m,Vector3(span*.249,.67,.087),DARK)
		b.box(m+Vector3(0,0,-s*.047),Vector3(span*.236,.59,.015),"91a7ae",false,0,Batch.LAMP)
		for j in 3:
			b.box(m+Vector3(0,.151-j*.163,-s*.058),Vector3(span*(.151+.019*j),.041,.011),STEEL)
		for j in [0.,.32]:
			b.box(p+Vector3((span*.48-j*span)*k,1.684,-s*.54),Vector3(.045,1.137,.052),STEEL,false,0,Batch.METAL)
		var reader:=p+Vector3(span*.227*k,1.204,-s*.048)
		b.box(reader,Vector3(.276,.189,.22),DARK)
		b.box(reader+Vector3(0,.065,-s*.172),Vector3(.208,.131,.116),"568386",false,0,Batch.LAMP)
	for i in floori(span/.509):
		var tray:=p+Vector3(-span*.5+.369+i*.494,1.153,-s*.23)
		b.box(tray,Vector3(.462,.079,.326),STEEL,false,0,Batch.METAL)
		b.box(tray+Vector3.UP*.041,Vector3(.39,.021,.274),["b2794e","708e49","bb9e63","b87144","e2c99e","b6a36b"][(i+n)%6])
	b.box(p+Vector3(0,1.62,-s*.53),Vector3(span,.051,.25),STEEL,false,0,Batch.METAL)
