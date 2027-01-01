extends RefCounted
## The dates follow the nine public exhibition chapters. Photos in the panels
## are drawn from this project's own rendered courtyard panoramas.
const B=preload("res://batch.gd")
const Light=preload("res://lighting.gd")
const TITLES=["序 厅","求 索","摇 篮","野外教学","淬 炼","重 生","砥 砺","校园建设","前 行","奋 进","地学印记","未 来 厅"]
const PERIODS=["1952","— 1952","1952 – 1966","地质实习","1966 – 1978","1978 – 1987","1987 – 2002","学院路 29 号","2002 – 2012","2012 – 2022","标本与记录","面向未来"]
const RUST="862e23"
const DARK="302e2a"
const WHITE="eee0ca"
const METAL="5e635c"
const GOLD="c69e61"
const WOOD="855d42"

static func furnish(b,x:float,w:float,d:float,h:float,s:int,number:int):
	var k:=clampi(floori(number/100.)*4-4+(number%100)-1,0,TITLES.size()-1)
	var deep:=1.72+d-.409
	var yaw:=PI if s>0 else 0.
	var end:=Vector3(x,0,deep*s)
	var fill:=RUST if k%3!=1 else "504b41"
	b.box(end+Vector3.UP*(h*.45),Vector3(w-.38,h*.89,.12),fill,false,0,B.PANEL)
	b.box(end+Vector3(0,.211,-s*.092),Vector3(w-.35,.282,.164),DARK,false,0,B.METAL)
	b.box(end+Vector3(0,3.047,-s*.093),Vector3(w-1.45,.026,.031),GOLD)
	b.sign3d("中国地质大学（北京）   校史馆",end+Vector3(0,2.786,-s*.095),.18,yaw,"eddcc1",true)
	b.sign3d("校园模型影像",end+Vector3(0,.853,-s*.096),.094,yaw,"e2be95")
	b.sign3d(TITLES[k],end+Vector3(0,2.056,-s*.096),.646,yaw,"f8e4bd",true)
	b.sign3d(PERIODS[k],end+Vector3(0,1.363,-s*.096),.226,yaw,"f5d48e")
	for side in [-1,1]:
		var img:=end+Vector3(w*.302*side,1.983,-s*.16)
		_panel(b,img,2.691,1.578,yaw)
		var edge:=Vector3(x+(w*.5-.277)*side,0,s*(1.72+d*.51))
		var normal:Vector3=Vector3.LEFT*side
		var turn:float=-side*PI*.5
		b.box(edge+Vector3.UP*1.751,Vector3(.163,3.539,d-.74),RUST if side>0 else "d2b995",true,0,B.PANEL)
		for j in 2:
			var at:=edge+Vector3(0,2.185,(j-.5)*(d*.426))
			_panel(b,at+normal*.187,2.176,1.368,turn)
			b.sign3d(["地学教育","校园一角","地质考察","学术交流"][posmod(k+j+side,4)],at+normal*.209-Vector3.UP*.914,.145,turn,WHITE if side>0 else DARK)
			var table:=at+normal*.625+Vector3.DOWN*2.185
			_case(b,table,turn,k+j+side)
		var spotlight:=Vector3(x+side*w*.231,h-.663,s*(deep-2.09))
		for j in 3:
			var spot:=spotlight+Vector3(0,0,s*(j-1)*1.72)
			b.tube(spot,spot+Vector3.UP*.246,.146,DARK)
			b.tube(spot,spot-Vector3.UP*.024,.125,"ffe7bf",B.LAMP)
			Light.record(b,spot,1.573)
		b.box(spotlight+Vector3.UP*.233,Vector3(.089,.089,d*.768),DARK,false,0,B.METAL)
	# A black linear baffle ceiling with gallery track lights under it.
	var ceiling:=Vector3(x,h-.314,s*(1.72+d*.5))
	b.box(ceiling,Vector3(w-.244,.18,d-.287),"262625")
	for i in floori((d-.32)/.143):
		var at:=Vector3(x,h-.413,s*(1.977+i*.143))
		b.box(at,Vector3(w-.293,.073,.041),METAL,false,0,B.METAL)
	var plinth:=end+Vector3(0,.017,-s*2.4)
	b.box(plinth,Vector3(2.705,.028,1.439),"443b35",false,0,B.POLISHED)
	b.box(plinth+Vector3.UP*.46,Vector3(2.449,.904,1.191),WOOD,true,0,B.WOOD)
	b.box(plinth+Vector3.UP*.923,Vector3(2.519,.067,1.261),WHITE,false,0,B.POLISHED)
	b.box(plinth+Vector3(0,.575,-s*.61),Vector3(1.54,.265,.037),DARK)
	var title:String=["学 院 路   ·   校 门","测 绘 仪 器","野 外 地 质 记 录"][k%3]
	b.sign3d(title,plinth+Vector3(0,.578,-s*.642),.121,yaw,"f6ddb0")
	if k%3==0:
		_maquette(b,plinth+Vector3.UP*.958)
	elif k%3==1:
		_transit(b,plinth+Vector3.UP*.958)
	else:
		_notebook(b,plinth+Vector3.UP*.958)
	# Central pendant.
	var q:=Vector3(x,h-.757,plinth.z)
	b.tube(q,q+Vector3.UP*.381,.231,DARK)
	b.tube(q,q+Vector3.DOWN*.026,.186,"ffe2a4",B.LAMP)
	Light.record(b,q,2.55)

static func _panel(b,p:Vector3,w:float,h:float,yaw:float):
	var dir:=Vector3.BACK.rotated(Vector3.UP,yaw)
	b.box(p,Vector3(w+.226,h+.223,.086),DARK,false,yaw,B.METAL)
	b.box(p+dir*.052,Vector3(w+.166,h+.166,.019),WHITE,false,yaw)
	b.box(p+dir*.069,Vector3(w,h,.019),"dbc391",false,yaw,B.ARCHIVE)

static func _case(b,p:Vector3,turn:float,k:int):
	var t:=Basis(Vector3.UP,turn)
	b.box(p+Vector3.UP*.407,Vector3(1.967,.803,.811),WOOD,true,turn,B.WOOD)
	b.box(p+Vector3.UP*.824,Vector3(2.038,.061,.874),WHITE,false,turn,B.GRANITE)
	for i in 3:
		var q:=p+t*Vector3((i-1)*.561,.879,.063)
		var n:=posmod(k+i,4)
		b.box(q,Vector3(.421,.044,.517),["62493f","814833","505954","ad956f"][n],false,turn,B.LINEN)
		b.box(q+Vector3.UP*.033,Vector3(.396,.041,.492),"e5d8b8",false,turn)
		for j in 6:
			b.box(q+t*Vector3(0,.056,(j-2.5)*.052),Vector3(.302-.027*((j+n)%3),.006,.008),"887964",false,turn)
		b.box(q+t*Vector3(0,.056,-.197),Vector3(.242,.009,.036),"8e3925",false,turn)
		for s in [-1,1]:
			b.box(q+t*Vector3(s*.236,.044,.287),Vector3(.038,.094,.083),GOLD,false,turn,B.METAL)

static func _maquette(b,p:Vector3):
	b.box(p+Vector3.UP*.03,Vector3(2.272,.061,.926),"a88e60",false,0,B.WOOD)
	for s in [-1,1]:
		for k in 7:
			var a:=k*.105
			var at:=p+Vector3(s*(.225+1.28*sin(a)),.066,1.28*(1.-cos(a))-.179)
			b.box(at+Vector3.UP*.169,Vector3(.043,.338,.093),WHITE,false,-s*a,B.GRANITE)
			b.box(at+Vector3.UP*.392,Vector3(.154,.127,.104),WHITE,false,-s*a,B.GRANITE)
			if k<6:b.box(at+Vector3(s*.065,.046,.026),Vector3(.081,.091,.04),RUST,false,-s*a)
	for i in 2:
		b.box(p+Vector3(0,.06+i*.027,.294),Vector3(.461,.051,.101),WHITE)

static func _transit(b,p:Vector3):
	for k in 3:
		var base:=p+Vector3(.423,.0,0).rotated(Vector3.UP,k*TAU/3.)
		b.tube(base,p+Vector3.UP*.615,.043,WOOD,B.WOOD)
		b.tube(base,base.lerp(p+Vector3.UP*.615,.3),.061,METAL)
	b.tube(p+Vector3.UP*.581,p+Vector3.UP*.651,.412,BRONZE_COLOR)
	b.tube(p+Vector3.UP*.649,p+Vector3.UP*.745,.252,GOLD)
	b.tube(p+Vector3.UP*.745,p+Vector3.UP*.86,.133,METAL)
	var center:=p+Vector3.UP*.885
	b.tube(center-Vector3.RIGHT*.232,center+Vector3.RIGHT*.232,.129,GOLD)
	b.tube(center+Vector3.RIGHT*.191,center+Vector3.RIGHT*.264,.172,DARK)
	for s in [-1,1]:
		var at:=p+Vector3(s*.834,.046,0)
		b.tube(at-Vector3.UP*.042,at+Vector3.UP*.021,.418,BRONZE_COLOR)
		b.tube(at+Vector3.UP*.014,at+Vector3.UP*.036,.364,WHITE)
		b.box(at+Vector3.UP*.038,Vector3(.27,.025,.025),RUST,false,s*.735)

const BRONZE_COLOR="896233"
static func _notebook(b,p:Vector3):
	for k in [-1,1]:
		var at:=p+Vector3(k*.442,.063,0)
		var rot:=Basis(Vector3.BACK,k*.106)
		b.block(at,Vector3(.839,.055,.861),"764731",false,rot,B.LINEN)
		b.block(at+rot.y*.048,Vector3(.816,.057,.843),"efddbc",false,rot)
		for i in 12:
			b.block(at+rot*Vector3(0,.078,(i-5.5)*.057),Vector3(.652-i%4*.038,.006,.011),"6e6049",false,rot)
		b.block(at+rot*Vector3(.244,.079,-.274),Vector3(.095,.008,.116),"a14736",false,rot)
