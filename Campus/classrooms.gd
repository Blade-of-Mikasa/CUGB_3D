extends RefCounted
## Lecture seats and lab benches are cached in rows, shared by neighbouring rooms.
const Batch=preload("res://batch.gd")
const Light=preload("res://lighting.gd")
const HALL=1.72
const STEEL="454845"
const OAK="d4ad70"
const EDGE="92663b"
const SILVER="a6a9a4"
const PAPER="e4dfd1"
const BLUE="344e6b"
const STAINLESS="aaa99f"
const JACKETS=["a55346","577481","34515d","975e47","deb15e","45695f","aca18b","d1cfe0"]
const LESSONS=["构造地质学","地层与古生物","沉积岩石学","普通地质学"]
static var cache:Dictionary={}

static func furnish(b,x:float,w:float,d:float,h:float,s:int,n:int,use:String):
	var lab:=use=="实验室"
	var office:=use=="办公室"
	var kind:=2 if office else (1 if lab else 0)
	var z:=s*(HALL+d*.5)
	var pitch:=.986 if kind==0 else 1.551
	var cols:=maxi(1,floori((d-.794)/1.533))
	if office: cols=maxi(1,floori((d-1.1)/2.752))
	var size:=1.51 if not office else 2.246
	var row_space:=1.12 if not office else 1.365
	var leftmargin:=1.712 if not office else 1.03
	var rows:=[[],[]]
	for k in 2:
		var length:float=w*.5-(leftmargin if k==0 else .416)-row_space
		var count:=maxi(0,floori(length/pitch)+1)
		for j in count:
			var dx:float = (row_space+j*pitch)*(k*2.-1.)
			rows[k].append(dx)
	var width:=size*cols
	var center:=Vector3(x,0,z)
	var key:=Vector4i(kind,rows[0].size(),rows[1].size(),cols)
	if not cache.has(key):
		cache[key]=_make_rows(kind,rows,cols,size)
	for multi in cache[key]:
		var inst:=MultiMeshInstance3D.new()
		inst.multimesh=multi
		inst.position=center
		inst.visibility_range_end=24.8
		b.node.add_child(inst)
	for set_rows in rows:
		for dx in set_rows:
			var point:=center+Vector3(dx,.424,0)
			b.box(point,Vector3(.894,.815,width-.125),"",true)
			var seedval:=absi(n*973+roundi(dx*100))
			for j in cols:
				if (seedval+j*3)%8<3:
					var pos:=center+Vector3(dx-.214,.803+(0.048 if lab else 0.),(j-(cols-1)*.5)*size+.36)
					_stationery(b,pos,seedval+j)
	if not office:
		_blackboard(b,x-w*.5,z,w,d,h,n,lab)
	else:
		_shelves(b,x-w*.5,z,d,h,n)
	_windows(b,x,w,d,h,s,n,kind)
	if h>3.58 and d>4.18 and w>5.4:
		_overhead(b,center,h,d,kind)

static func _make_rows(kind:int,rows:Array,cols:int,span:float)->Array:
	var holder:=Node3D.new()
	var b:=Batch.new(holder,"课桌")
	for group in rows:
		for dx in group:
			for j in cols:
				var p:=Vector3(dx-.212,0,(j-(cols-1)*.5)*span)
				if kind==0: _lecture(b,p)
				elif kind==1: _lab(b,p,int(dx*16.+j))
				else: _office(b,p,int(dx*16.+j))
	b.flush()
	var parts:=[]
	for child in b.node.get_children():
		if child is MultiMeshInstance3D: parts.append(child.multimesh)
	holder.free()
	return parts

static func _lecture(b,p:Vector3):
	b.box(p+Vector3.UP*.761,Vector3(.452,.053,1.49),OAK,false,0,Batch.WOOD)
	b.box(p+Vector3.UP*.717,Vector3(.425,.039,1.464),EDGE,false,0,Batch.WOOD)
	b.box(p+Vector3(-.179,.578,0),Vector3(.038,.239,1.394),"b98d57",false,0,Batch.WOOD)
	b.box(p+Vector3(.061,.627,0),Vector3(.317,.031,1.303),"93918a",false,0,Batch.METAL)
	for s in [-1,1]:
		var foot:=p+Vector3(.218,.049,.644*s)
		b.box(foot,Vector3(.754,.056,.112),STEEL,false,0,Batch.METAL)
		b.block(foot+Vector3(-.283,.346,0),Vector3(.094,.693,.057),STEEL,false,Basis(Vector3.BACK,.11),Batch.METAL)
		b.box(foot+Vector3(-.105,.327,0),Vector3(.37,.06,.044),STEEL,false,0,Batch.METAL)
		var chair:=p+Vector3(.448,0,.352*s)
		_chair(b,chair,OAK)
	b.box(p+Vector3(.356,.375,0),Vector3(.097,.078,1.331),STEEL,false,0,Batch.METAL)

static func _chair(b,p:Vector3,color:String):
	var slope:=Basis(Vector3.BACK,-.153)
	b.box(p+Vector3.UP*.448,Vector3(.373,.041,.441),color,false,0,Batch.WOOD)
	b.box(p+Vector3(-.188,.44,0),Vector3(.041,.043,.406),"c29558",false,0,Batch.WOOD)
	b.block(p+Vector3(.205,.768,0),Vector3(.447,.239,.034),color,false,slope*Basis(Vector3.UP,PI*.5),Batch.BEECH)
	b.block(p+Vector3(.226,.892,0),Vector3(.411,.027,.034),color,false,slope*Basis(Vector3.UP,PI*.5),Batch.WOOD)
	for k in [-1,1]:
		b.block(p+Vector3(.169,.567,.178*k),Vector3(.044,.394,.038),STEEL,false,slope,Batch.METAL)
		b.box(p+Vector3(0,.407,.167*k),Vector3(.384,.052,.035),STEEL,false,0,Batch.METAL)
		b.block(p+Vector3(.203,.682,.207*k),Vector3(.043,.059,.034),STEEL,false,slope,Batch.METAL)

static func _lab(b,p:Vector3,seedval:int):
	b.box(p+Vector3(-.026,.803,0),Vector3(.721,.062,1.499),"3c4749",false,0,Batch.POLISHED)
	b.box(p+Vector3(-.334,.456,0),Vector3(.057,.692,1.417),"c9c8bd")
	b.box(p+Vector3(.003,.444,.538),Vector3(.528,.66,.358),"697f8a",false,0,Batch.METAL)
	for j in 3:
		b.box(p+Vector3(.28,.227+j*.211,.539),Vector3(.031,.197,.331),"8fa6ae")
		b.box(p+Vector3(.307,.279+j*.211,.54),Vector3(.026,.015,.15),SILVER,false,0,Batch.METAL)
	for k in [-1,1]:
		b.box(p+Vector3(-.025,.412,k*.714),Vector3(.668,.748,.046),"d9d8d1")
	var seat:=p+Vector3(.521,0,-.027)
	b.box(seat+Vector3.UP*.445,Vector3(.351,.071,.357),"53686f")
	b.box(seat+Vector3.UP*.223,Vector3(.095,.43,.095),"6d7370",false,0,Batch.METAL)
	b.box(seat+Vector3.UP*.043,Vector3(.361,.034,.304),SILVER,false,0,Batch.METAL)
	if seedval%3:
		_computer(b,p+Vector3(-.152,.843,-.223),seedval)
	else:
		var scope:=p+Vector3(0,.847,-.267)
		b.box(scope+Vector3.UP*.021,Vector3(.281,.047,.214),"b8bab4")
		b.box(scope+Vector3.UP*.161,Vector3(.246,.034,.179),STEEL)
		b.block(scope+Vector3(-.083,.18,0),Vector3(.074,.345,.064),"c6c3b5",false,Basis(Vector3.BACK,.179))
		b.box(scope+Vector3(-.027,.34,0),Vector3(.184,.081,.092),"cbc9bb")
		b.box(scope+Vector3(.049,.308,0),Vector3(.064,.145,.064),STEEL)
		b.block(scope+Vector3(.039,.426,0),Vector3(.067,.182,.059),STEEL,false,Basis(Vector3.BACK,-.423))
		for k in 3:
			var tray:=scope+Vector3(-.069,.093,.341+k*.087)
			b.block(tray,Vector3(.112,.082,.087),JACKETS[k],false,Basis.from_euler(Vector3(.28*k,.31,.188*k)))
		b.box(scope+Vector3(.04,.029,.416),Vector3(.288,.048,.324),"c0bcab",false,0,Batch.WOOD)

static func _computer(b,p:Vector3,seedval:int):
	b.box(p+Vector3.UP*.015,Vector3(.188,.02,.267),STEEL,false,0,Batch.METAL)
	b.box(p+Vector3.UP*.153,Vector3(.061,.286,.052),STEEL,false,0,Batch.METAL)
	b.box(p+Vector3(.064,.284,0),Vector3(.052,.326,.546),"2a2e30")
	b.box(p+Vector3(.094,.294,0),Vector3(.009,.284,.512),"45627a" if seedval%4 else "20232a")
	if seedval%4:
		b.box(p+Vector3(.101,.297,0),Vector3(.006,.249,.423),"abbaaf")
		b.box(p+Vector3(.105,.387,0),Vector3(.004,.045,.422),"396284")
		for i in 6:
			b.box(p+Vector3(.105,.197+i*.026,.025),Vector3(.006,.009,.338-.02*i),"7d9093")
	b.box(p+Vector3(.33,.02,0),Vector3(.163,.031,.408),"414547")
	for i in 5: b.box(p+Vector3(.272+.027*i,.038,0),Vector3(.019,.01,.399),"797b77")
	b.box(p+Vector3(.347,.024,-.319),Vector3(.091,.047,.053),STEEL)

static func _office(b,p:Vector3,seedval:int):
	b.box(p+Vector3.UP*.758,Vector3(.711,.071,1.673),"bd9971",false,0,Batch.WOOD)
	for s in [-1,1]:
		b.box(p+Vector3(-.062,.38,.769*s),Vector3(.575,.717,.058),"855e40",false,0,Batch.WOOD)
	b.box(p+Vector3(-.3,.493,0),Vector3(.049,.543,1.546),"b2875c",false,0,Batch.WOOD)
	var c:=p+Vector3(.554,0,0)
	b.box(c+Vector3.UP*.467,Vector3(.427,.091,.475),STEEL)
	b.block(c+Vector3(.214,.7,0),Vector3(.096,.49,.434),"364043",false,Basis(Vector3.BACK,-.153))
	b.box(c+Vector3.UP*.258,Vector3(.079,.437,.085),SILVER)
	for i in 4:
		var a:=i*PI*.5
		b.box(c+Vector3(.113,.069,0).rotated(Vector3.UP,a),Vector3(.239,.075,.055),STEEL,false,a)
		b.box(c+Vector3(.221,.04,0).rotated(Vector3.UP,a),Vector3(.063,.041,.064),STEEL,false,a)
	_computer(b,p+Vector3(-.198,.793,-.124),seedval)

static func _stationery(b,p:Vector3,r:int):
	var color:String=JACKETS[r%8]
	var yaw:=sin(r)*.18
	b.box(p,Vector3(.313,.034,.228),"eae4d3",false,yaw)
	b.box(p+Vector3.UP*.021,Vector3(.318,.009,.236),color,false,yaw)
	b.box(p+Vector3(.053,.027,0),Vector3(.022,.004,.141),"e5d5ac",false,yaw)
	b.box(p+Vector3(.03,.004,.166),Vector3(.161,.011,.012),"494446",false,yaw+.3)
	if r%3==0:
		var q:=p+Vector3(-.06,-.008,-.264)
		b.box(q+Vector3.UP*.107,Vector3(.069,.215,.069),JACKETS[(r+2)%8])
		b.box(q+Vector3.UP*.223,Vector3(.061,.029,.064),STEEL,false,0,Batch.METAL)

static func _blackboard(b,x:float,z:float,w:float,d:float,h:float,n:int,lab:bool):
	var span:=minf(6.12,d-.84)
	var wood:="896749"
	var pos:=Vector3(x+.164,1.794,z)
	b.box(pos,Vector3(.137,1.908,span),wood,false,0,Batch.WOOD)
	b.box(pos+Vector3.RIGHT*.079,Vector3(.043,1.837,span-.077),"315b47",false,0,Batch.SLATE)
	for k in [-1.,1.]:
		b.box(pos+Vector3(.11,.934*k,0),Vector3(.085,.045,span),SILVER,false,0,Batch.METAL)
		b.box(pos+Vector3(.103,0,(span*.5-.035)*k),Vector3(.062,1.868,.06),SILVER,false,0,Batch.METAL)
	b.box(pos+Vector3(.166,-.929,0),Vector3(.183,.051,span+.025),STAINLESS,false,0,Batch.METAL)
	b.box(pos+Vector3(.168,-.884,-.31),Vector3(.093,.048,.123),"595244")
	for i in 3:
		b.box(pos+Vector3(.183,-.894,-.084+.11*i),Vector3(.017,.015,.085),"f7eecf",false,.218*i)
	var full:=span>4.91
	var dx:= .144
	var at:=pos+Vector3(dx,.614,-span*.217 if full else 0.)
	var course:String = "矿物鉴定" if lab else LESSONS[n%4]
	b.sign3d(course,at,.209,PI*.5,"dbe2cc",true)
	b.sign3d("Ⅰ    产状与剖面" if not lab else "Ⅰ    晶体形态",at+Vector3(0,-.33,.045),.123,PI*.5,"c0d3b3",true)
	var sketch:=at+Vector3(0,-.961,.873)
	for k in 4:
		var prev:=sketch+Vector3.UP*(k*.167)
		for j in 24:
			var r:float=(j+1)/24.
			var dy:=k*.167+sin(r*TAU)*.181-.139*r
			if r>.55:dy-=.186
			var tp:=sketch+Vector3(0,dy,-1.76*r)
			b.beam(prev,tp,.011,"cddcc6" if k%2==0 else "dec48b")
			prev=tp
	b.beam(sketch+Vector3(.01,.713,-1.329),sketch+Vector3(.01,-.54,-.631),.018,"d99a7a")
	if full:
		var screen:=pos+Vector3(.206,.113,span*.231)
		var sz:=minf(2.63,span*.43)
		b.box(screen,Vector3(.051,1.953,sz+.047),"424647")
		b.box(screen+Vector3(.032,0,0),Vector3(.023,1.821,sz-.071),"bbcac9")
		b.box(screen+Vector3(.051,0,0),Vector3(.007,1.647,sz-.123),"788b90",false,0,Batch.LAMP)
		b.box(screen+Vector3(.066,.565,0),Vector3(.012,.02,sz*.81),"66878b")
		b.sign3d("地球科学  /  "+course,screen+Vector3(.077,.694,0),.102,PI*.5,"375360")
		for i in 21:
			var t:float=float(i)/20.
			for j in 6:
				var q:=screen+Vector3(.071,-.458+.112*j+.139*sin(6.28*t)+(.112 if i>=11 else -.067),sz*.814*(.5-t))
				b.box(q,Vector3(.015,.114,sz*.042),["84584d","b7825b","9d8e67","ddb887","8a8f87","659d85"][j])
		b.box(screen+Vector3(0,1.058,0),Vector3(.224,.127,sz+.161),"dad9d0")
		b.box(screen+Vector3(.028,-.991,0),Vector3(.045,.042,sz+.09),STEEL,false,0,Batch.METAL)
	b.box(Vector3(x+.821,.088,z),Vector3(1.409,.154,span-.198),"ad9268",false,0,Batch.WOOD)
	b.box(Vector3(x+1.488,.139,z),Vector3(.032,.048,span-.175),EDGE,false,0,Batch.WOOD)
	if w<4.05: return
	var stand:=Vector3(x+1.072,0,z)
	b.box(stand+Vector3.UP*.594,Vector3(.717,1.079,1.577),"cfab73",true,0,Batch.WOOD)
	b.box(stand+Vector3.UP*1.129,Vector3(.859,.085,1.782),"a7784f",false,0,Batch.WOOD)
	b.box(stand+Vector3(.356,.687,0),Vector3(.034,.578,1.367),"cec3a7",false,0,Batch.PANEL)
	b.box(stand+Vector3(.373,.698,0),Vector3(.017,.492,1.316),"846444",false,0,Batch.WOOD)
	b.sign3d("中 国 地 质 大 学",stand+Vector3(.39,.711,0),.105,PI*.5,"dec399",true)
	b.block(stand+Vector3(.078,1.239,.29),Vector3(.284,.118,.493),STEEL,false,Basis(Vector3.BACK,.336))
	var rod:=stand+Vector3(.127,1.186,-.616)
	b.tube(rod,rod+Vector3.UP*.256,.011,STEEL)
	b.tube(rod+Vector3.UP*.256,rod+Vector3(-.164,.341,.015),.015,STEEL)
	b.globe(rod+Vector3(-.174,.341,.018),Vector3(.061,.032,.028),STEEL)
	if d>5.703:
		var hub:=Vector3(x+.171,h-.951,z-d*.5+.438)
		b.tube(hub,hub+Vector3.RIGHT*.06,.472,STEEL)
		b.tube(hub+Vector3.RIGHT*.061,hub+Vector3.RIGHT*.083,.415,"f1eadd",0)
		for k in 12:
			var yaw:=k*TAU/12.
			var tip:=hub+Vector3(.096,.176*cos(yaw),.176*sin(yaw))
			b.block(tip,Vector3(.018,.044,.013),STEEL,false,Basis(Vector3.RIGHT,yaw))
		b.beam(hub+Vector3.RIGHT*.108,hub+Vector3(.108,.053,-.101),.016,STEEL)
		b.beam(hub+Vector3.RIGHT*.108,hub+Vector3(.108,.076,.127),.014,STEEL)

static func _overhead(b,c:Vector3,h:float,d:float,kind:int):
	if kind==0:
		var p:=c+Vector3(1.151,h-.688,.626)
		b.tube(p,p+Vector3.UP*.493,.076,SILVER)
		b.box(p,Vector3(.326,.134,.416),"dedbd2")
		b.box(p+Vector3(-.167,.005,.071),Vector3(.021,.096,.152),STEEL)
		b.tube(p+Vector3(-.185,0,.066),p+Vector3(-.205,0,.066),.071,"caedff",Batch.LAMP)
		for i in 5:
			b.box(p+Vector3(-.167,-.048+i*.021,-.116),Vector3(.037,.009,.108),"707170")
	if kind!=2:
		for k in 2 if d>6.03 else 1:
			var p:=c+Vector3(-.26,h-.736,d*(k-.5)*.534 if d>6.03 else 0.)
			b.tube(p,p+Vector3.UP*.523,.029,"c0b8a2")
			b.tube(p-Vector3.UP*.043,p+Vector3.UP*.068,.212,"ded6be",0)
			for i in 3:
				var yaw:=i*TAU/3.+.45
				b.box(p+Vector3(.408,0,0).rotated(Vector3.UP,yaw),Vector3(.632,.019,.119),"d7d0c1",false,yaw)

static func _windows(b,x:float,w:float,d:float,h:float,s:int,n:int,kind:int):
	var center:=Vector3(x,0,s*(HALL+d-.385))
	var groups:=maxi(1,roundi(w/3.678))
	var span:float=(w-.47)/groups
	b.tube(center+Vector3(-w*.5+.216,h-.497,0),center+Vector3(w*.5-.216,h-.497,0),.032,SILVER)
	for k in groups+1:
		var p:=center+Vector3((k-groups*.5)*span,0,0)
		var width:=.413 if k==0 or k==groups else .644
		if k==0:p.x+=width*.5
		if k==groups:p.x-=width*.5
		var shade:String=[BLUE,"3a5770","53687b","536369"][posmod(n+kind,4)]
		for j in 8:
			var at:=p+Vector3(((j+.5)/8.-.5)*width,h*.5-.104,0)
			b.box(at,Vector3(width*.204,h-.867,.036),shade,false,.88 if j%2 else -.88,Batch.LINEN)
		b.box(p+Vector3(0,h-.482,0),Vector3(width,.076,.146),shade)
		if k==groups:continue
		var r:=p+Vector3(span*.5,.471,0)
		b.box(r,Vector3(1.382,.621,.124),"c9c8ba")
		for j in 15:
			b.box(r+Vector3((j-7)*.088,.001,-s*.056),Vector3(.064,.591,.062),"e4dfd3")
	if w>=7.05 and kind==0 and d>5.22:
		var loc:=center+Vector3(-w*.5+.59,0,-s*.42)
		b.box(loc+Vector3.UP*1.012,Vector3(.666,1.984,.519),"dcd8c9",true)
		for j in 9:
			b.box(loc+Vector3(0,1.737-.028*j,-s*.259),Vector3(.527,.017,.033),"5e5d53")

static func _shelves(b,x:float,z:float,d:float,h:float,n:int):
	for i in maxi(1,floori((d-.9)/1.593)):
		var q:=Vector3(x+.42,0,z-d*.5+1.159+i*1.593)
		b.box(q+Vector3.UP*1.197,Vector3(.566,2.367,1.521),"96734f",true,0,Batch.WOOD)
		for j in 4:
			var p:=q+Vector3(.248,.83+.399*j,0)
			b.box(p,Vector3(.094,.35,1.467),"4b4135")
			for k in 15:
				var at:=p+Vector3(.063,.009*sin((k+1)*.53),-.656+k*.091)
				b.box(at,Vector3(.207,.272+.051*sin(k),.083),JACKETS[(k+j+n)%8])
				b.box(at+Vector3(.108,-.088,0),Vector3(.009,.039,.057),PAPER)
