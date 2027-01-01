extends RefCounted
## Stair landing, directories and shared seating. All offsets are relative to the stair axis.
const Batch=preload("res://batch.gd")
const STONE="cfc5b2"
const TRIM="60584e"
const WHITE="eee9df"
const STEEL="9e9d95"
const OAK="be925d"
const BRASS="b4925f"
const COLOURS=["446663","6e4c3d","47596d","795038","824838","455862"]
const READING="阅览室"

static func build(b,a:Dictionary,f:int,number:int,use:String):
	var h:float=a.step
	var theme:String=COLOURS[posmod(a.id,COLOURS.size())]
	var guide:="←   上楼             下楼   →"
	if f==0:guide="←   楼梯             出口   →"
	if f==a.levels-1:guide="楼梯间       下楼   →"
	if a.id==627109330:
		use=["学一餐厅","学二餐厅","风味餐厅","餐厅"][f]
	if a.id==244249227 and f==0:use="借阅大厅"
	var title:String=a.name.get_slice(" · ",0)
	var plate:=Vector3(0,0,-1.698)
	b.box(plate+Vector3.UP*(h*.485),Vector3(3.92,h*.97,.284),STONE,true,0,Batch.POLISHED)
	b.box(plate+Vector3.UP*.179,Vector3(3.98,.318,.339),TRIM,false,0,Batch.PANEL)
	for side in [-1,1]:
		var p:=plate+Vector3(side*1.722,h*.486,.126)
		for j in 7:
			b.box(p+Vector3((j-3)*.062,0,.056),Vector3(.045,h*.953,.122),"866044",false,0,Batch.WOOD)
		b.box(plate+Vector3(side*1.456,1.471,.161),Vector3(.039,2.18,.072),BRASS,false,0,Batch.METAL)
	var pad:=plate+Vector3(0,1.746,.154)
	b.box(pad,Vector3(2.853,1.028,.078),theme,false,0,Batch.PANEL)
	b.box(pad+Vector3(-.301,0,.053),Vector3(.017,.702,.011),BRASS,false,0,Batch.METAL)
	b.sign3d("%02d"%number,pad+Vector3(-.916,-.005,.066),.573)
	b.sign3d("F",pad+Vector3(-.486,-.149,.066),.181)
	b.sign3d(title,pad+Vector3(.569,.167,.065),.154,0.,"f6efe6")
	b.sign3d(use,pad+Vector3(.569,-.173,.065),.167,0.,"efc68a")
	b.sign3d(guide,plate+Vector3(0,.866,.17),.172,0.,"4d4a42")
	b.box(plate+Vector3(0,2.477,.271),Vector3(2.947,.063,.263),TRIM,false,0,Batch.METAL)
	b.box(plate+Vector3(0,2.442,.29),Vector3(2.813,.022,.144),"ffdea4",false,0,Batch.LAMP)
	b.box(plate+Vector3(0,h-.297,.006),Vector3(4.02,.294,.374),TRIM,false,0,Batch.PANEL)
	if f==0:
		# Backlit exit sign suspended just above head height.
		var at:=Vector3(0,h-.739,a.front-1.998)
		if a.id==244249227:at.z=21.793
		b.box(at,Vector3(.819,.297,.09),"296054")
		for s in [-1,1]:
			var q:=at+Vector3(.267*s,.157,0)
			b.tube(q,q+Vector3.UP*.438,.01,STEEL)
			b.sign3d("安全出口",at+Vector3(0,.034,s*.054),.119,0. if s>0 else PI,"d4f5c8")
			b.sign3d("E X I T",at+Vector3(0,-.083,s*.054),.064,0. if s>0 else PI,"d4f5c8")
	for side in [-1,1]:
		var z:=minf(a.front-1.394,3.641)
		var wall:=Vector3(5.823*side,0,z)
		if f==0:
			if side<0 or a.levels<7:
				_directory(b,wall,side,title,number,theme,a,use)
			_plant(b,Vector3(4.46*side,0,minf(a.front-1.039,2.662)),a.id+side)
		if (side>0 and a.levels>=7):
			_lift(b,wall,side,number,h)
	if (a.id==244249227 and f<=1) or (a.id==244249228 and f>=9):return
	if f>0:
		var bench:=Vector3(0,0,a.front-.859)
		_bench(b,bench,theme)
		_plant(b,bench+Vector3(2.268,0,0),a.id+14)
		_plant(b,bench-Vector3(2.268,0,0),a.id+7)
	if a.front<7.38:return
	for side in [-1,1]:
		if f==0 and side<0:
			_reception(b,Vector3(-4.26,0,minf(a.front-2.341,6.52)),theme)
		elif f>0 and use==READING:
			_bench(b,Vector3(side*4.311,0,7.63),theme)
		for j in maxi(0,floori((a.front-6.4)/5.72)):
			if j==0 and side<0 and f==0: continue
			var p:=Vector3(side*5.038,0,6.734+j*5.72)
			b.box(p+Vector3.UP*.396,Vector3(.804,.764,2.695),OAK,true,0,Batch.WOOD)
			b.box(p+Vector3.UP*.844,Vector3(.868,.105,2.773),WHITE,false,0,Batch.WOOD)
			for k in [-1,0,1]:
				var seat:=p+Vector3(-side*.613,0,k*.822)
				b.box(seat+Vector3.UP*.446,Vector3(.414,.052,.453),theme,true)
				b.box(seat+Vector3(-side*.19,.751,0),Vector3(.061,.376,.446),theme)
				b.box(seat+Vector3.UP*.222,Vector3(.104,.454,.253),TRIM,false,0,Batch.METAL)
				if (k+j)%2==0: b.box(p+Vector3(.09,.921,k*.82),Vector3(.287,.044,.21),theme,false,.142)

static func _directory(b,p:Vector3,s:int,title:String,number:int,theme:String,a,use:String):
	var at:=p+Vector3(0,1.458,0)
	var face:float=-s*PI*.5
	b.box(at,Vector3(.186,2.751,2.593),STONE,true,0,Batch.PANEL)
	b.box(at+Vector3(-s*.119,.11,0),Vector3(.096,1.668,2.062),TRIM,false,0,Batch.METAL)
	b.box(at+Vector3(-s*.178,.11,0),Vector3(.024,1.611,2.016),WHITE)
	b.box(at+Vector3(-s*.204,.768,0),Vector3(.027,.288,2.008),theme)
	b.sign3d(title+"   导览",at+Vector3(-s*.227,.769,0),.139,face)
	var levels:=mini(5,a.levels)
	for i in levels:
		var y:=.469-.223*i
		b.box(at+Vector3(-s*.207,y-.108,0),Vector3(.018,.009,1.734),"a59f94")
		b.sign3d("10F+" if a.id==244249228 and i==0 else "%02dF"%(levels+number-i-1),at+Vector3(-s*.226,y,-s*.647),.119,face,"464b4c")
		var label:String=a.use if i<levels-1 else use
		if a.id==244249228: label="地质博物馆" if i==0 else "实验室"
		if a.id==627109330: label=["学一餐厅","学二餐厅","风味餐厅","餐厅"][levels-i-1]
		b.sign3d(label,at+Vector3(-s*.225,y,s*.227),.109,face,"50504b")

static func _lift(b,p:Vector3,s:int,level:int,h:float):
	var front:float=-s
	var yaw:float=front*PI*.5
	var at:=p+Vector3(0,1.194,0)
	b.box(p+Vector3.UP*(h*.474),Vector3(.248,h*.947,2.579),STONE,true,0,Batch.PANEL)
	b.box(at+Vector3(front*.146,.044,0),Vector3(.17,2.463,1.992),TRIM,false,0,Batch.METAL)
	for k in [-1,1]:
		b.box(at+Vector3(front*.239,.015,.432*k),Vector3(.041,2.374,.85),"a7a6a0",false,0,Batch.METAL)
		for line in 3:
			b.box(at+Vector3(front*.262,0,(.701-line*.063)*k),Vector3(.008,2.321,.014),"737477",false,0,Batch.METAL)
	var key:=at+Vector3(front*.202,-.046,.997)
	b.box(key,Vector3(.211,.483,.134),TRIM,false,0,Batch.METAL)
	for j in [-1,1]:
		var q:=key+Vector3(front*.117,j*.068,0)
		b.tube(q,q+Vector3.RIGHT*front*.021,.067,STEEL)
	b.box(at+Vector3(front*.197,1.427,0),Vector3(.13,.235,.58),"272a2b")
	b.sign3d("▲  %02d"%level,at+Vector3(front*.271,1.43,0),.155,yaw,"f4995b")

static func _plant(b,p:Vector3,n:int):
	b.tube(p+Vector3.UP*.018,p+Vector3.UP*.488,.469,"8d725a",Batch.POLISHED)
	b.tube(p+Vector3.UP*.421,p+Vector3.UP*.521,.511,"b8a996",Batch.PANEL)
	b.tube(p+Vector3.UP*.519,p+Vector3.UP*.536,.445,"483629",Batch.EARTH)
	b.box(p+Vector3.UP*.236,Vector3(.384,.457,.39),"",true)
	var shades:=["51724a","407040","78904a","52713b","7c964b"]
	for k in 15:
		var a:float=k*2.399+n%7
		var reach:=.193+.17*(k%4)/3.
		var up:=.39+.321*cos(float(k*2+n%34))+.24
		var start:=p+Vector3.UP*.523
		var dir:=Vector3(cos(a),0,sin(a))
		var tip:=start+Vector3.UP*up+dir*reach
		var middle:=tip-dir*.097-Vector3.UP*.163
		b.beam(start,middle,.014,"789148")
		var rot:=Basis(Quaternion(Vector3.UP,middle.direction_to(tip)))
		b.block(middle.lerp(tip,.5),Vector3(.143,.383,.029),shades[k%5],false,rot,0,Batch.Shape.BALL)

static func _bench(b,p:Vector3,color:String):
	b.box(p+Vector3.UP*.247,Vector3(3.174,.472,.647),"",true)
	b.box(p+Vector3.UP*.285,Vector3(3.206,.087,.679),TRIM,false,0,Batch.METAL)
	for k in [-1,0,1]:
		var c:=p+Vector3(k*1.047,0,0)
		b.box(c+Vector3.UP*.421,Vector3(1.027,.188,.691),color,false,0,Batch.LINEN)
		b.box(c+Vector3(0,.678,.271),Vector3(1.027,.538,.154),color,false,0,Batch.LINEN)
	for s in [-1,1]:
		b.box(p+Vector3(s*1.339,.144,0),Vector3(.053,.271,.579),STEEL,false,0,Batch.METAL)

static func _reception(b,p:Vector3,color:String):
	b.box(p+Vector3.UP*.508,Vector3(1.218,.974,2.446),OAK,true,0,Batch.WOOD)
	b.box(p+Vector3.UP*1.047,Vector3(1.346,.132,2.57),WHITE,false,0,Batch.POLISHED)
	b.box(p+Vector3(.618,.609,0),Vector3(.023,.387,1.351),color)
	b.sign3d("服 务 台",p+Vector3(.641,.613,0),.166,PI*.5)
	b.box(p+Vector3(.068,1.242,.012),Vector3(.076,.304,.107),STEEL)
	b.box(p+Vector3(.068,1.467,.012),Vector3(.097,.406,.669),"3d464a")
	b.box(p+Vector3(-.142,1.13,.095),Vector3(.139,.029,.487),TRIM)
	_plant(b,p+Vector3(.091,0,-1.823),111)
