extends RefCounted
## Floors 10–12 of 逸夫实验楼. Keep the same stair void and hall centreline
## as the laboratory floors below. The east hall rises through two levels.
const Batch = preload("res://batch.gd")
const Light = preload("res://lighting.gd")
const Cases = preload("res://museum/cases.gd")
const Atrium = preload("res://museum/atrium.gd")
const Worlds = preload("res://museum/worlds.gd")
const NAMES = [
	["地球科学厅","地质作用","地学标本","序厅","恐龙厅"],
	["地球与生命演化历史厅","海洋生命","化石标本","地质年表","恐龙厅回廊"],
	["主题展厅","地球物质厅","矿产资源","岩石天地","矿物世界"]]
const WALL = "ded9cd"
const STONE = "62564b"
const LACQUER = "454441"
const BRASS = "bb9c68"

static func furnish(b,a:Dictionary,f:int):
	var names:Array = NAMES[f-9]
	_floor(b,f)
	_portal(b,-34.,-6.,1,names[0],1)
	_portal(b,-34.,-6.,-1,names[1],2)
	_portal(b,6.,34.,-1,names[2],3)
	_portal(b,6.,16.,1,names[3],4)
	_portal(b,16.,34.,1,names[4],5)
	_corridor(b,a.step,names,f)
	for s in [-1,1]:
		_room(b,-20.,s,f==9 or (s==1 and f==10),f==11 and s==1)
	_room(b,20.,-1,false)
	_foyer(b,names,f)
	match f:
		9:
			Worlds.earth(b)
			Worlds.landforms(b)
			_cases(b,20.,-1,0)
			Atrium.hall(b)
		10:
			Worlds.history(b)
			_cases(b,-20.,-1,1)
			_cases(b,20.,-1,2)
			Atrium.gallery(b)
		11:
			Worlds.exploration(b)
			_cases(b,-20.,-1,3)
			_cases(b,20.,-1,4)
			_minerals(b)

static func _floor(b,f:int):
	_slab(b,-34.,-3.5,-10.,10.)
	_slab(b,-3.5,3.5,-10.,-4.39)
	_slab(b,-3.5,3.5,-2.05,10.)
	_slab(b,3.5,16.,-10.,10.)
	if f!=10:
		_slab(b,16.,34.,-10.,28.)
		return
	_slab(b,16.,34.,-10.,5.26)
	_slab(b,16.,18.74,5.26,24.66)
	_slab(b,31.26,34.,5.26,24.66)
	_slab(b,16.,34.,24.66,28.)

static func _slab(b,x0:float,x1:float,z0:float,z1:float):
	b.box(Vector3((x0+x1)*.5,-.101,(z0+z1)*.5),Vector3(x1-x0,.24,z1-z0),
		"c5bfb2",true,0,Batch.PORCELAIN)

static func _portal(b,l:float,r:float,s:int,title:String,no:int):
	var x := (l+r)*.5
	var span := r-l
	var frame := 1.32
	var face := Vector3.BACK*s
	var center := Vector3(x,0,s*1.72)
	var yaw := PI if s==1 else 0.
	for k in [-1,1]:
		var q := center+Vector3(k*(span*.25+frame*.5),0,0)
		b.box(q+Vector3.UP*1.896,Vector3(span*.5-frame,3.794,.263),WALL,true,0,Batch.PLASTER)
		b.box(q-face*.131+Vector3.UP*.113,Vector3(span*.5-frame,.186,.052),STONE,false,0,Batch.POLISHED)
		var jamb := center+Vector3(k*frame,1.182,0)
		b.box(jamb,Vector3(.183,2.36,.472),LACQUER)
		b.box(jamb-face*.242,Vector3(.043,2.357,.018),BRASS,false,0,Batch.METAL)
		var side := center+Vector3(k*2.167,1.59,0)-face*.177
		b.box(side,Vector3(.417,.602,.078),BRASS,false,0,Batch.METAL)
		b.box(side-face*.046,Vector3(.374,.558,.023),LACQUER)
		b.sign3d("%02d" % no,side-face*.066,.169,yaw,"fff1c9")
	b.box(center+Vector3.UP*3.018,Vector3(frame*2.,1.545,.263),WALL,true)
	b.box(center+Vector3.UP*2.529,Vector3(3.65,.556,.482),LACQUER)
	b.sign3d("出口  EXIT",center+Vector3.UP*2.532+face*.253,.132,yaw+PI,"b0eabe")
	b.box(center+Vector3.UP*2.273,Vector3(3.58,.059,.511),BRASS,false,0,Batch.METAL)
	b.sign3d(title,center+Vector3.UP*2.54-face*.253,.247,yaw,"ffe7b1")
	b.box(center+Vector3.UP*.024,Vector3(2.422,.009,.492),STONE,false,0,Batch.POLISHED)

static func _corridor(b,h:float,names:Array,f:int):
	for s in [-1,1]:
		b.box(Vector3(6.*s,1.89,-5.754),Vector3(.171,3.781,7.941),WALL,true)
		b.box(Vector3(6.*s,1.89,5.754),Vector3(.171,3.781,7.941),WALL,true)
		var gate := Vector3(6.*s,2.934,0)
		var title:String = "%s  ·  %s"%[names[0],names[1]] if s<0 else "%s  ·  %s  ·  %s"%[names[2],names[3],names[4]]
		b.box(gate,Vector3(.138,.544,3.061),"33434a",false,0,Batch.PANEL)
		b.box(gate-Vector3.UP*.249,Vector3(.155,.035,3.066),BRASS,false,0,Batch.METAL)
		b.sign3d(title,gate+Vector3(-s*.084,0,0),.147,-s*PI*.5,"f8e4bb")
		b.sign3d("楼梯间  ·  电梯",gate+Vector3(s*.084,0,0),.168,s*PI*.5)
		for k in [-1,1]:
			var at := gate+Vector3(0,.258,k*1.187)
			b.tube(at,at+Vector3.UP*.61,.023,BRASS)
		for i in 7:
			Light.fixture(b,Vector3((8.88+i*3.96)*s,h-.393,0),Vector2(1.18,.43),.98)
	b.box(Vector3(16.,1.89,5.774),Vector3(.182,3.781,8.),WALL,true)
	var p:=Vector3(0,0,9.436)
	b.box(p+Vector3.UP*1.876,Vector3(9.88,3.759,.172),"4c443e",true,0,Batch.PANEL)
	b.box(p+Vector3(0,2.684,-.099),Vector3(6.268,.021,.037),BRASS)
	b.sign3d("中国地质大学（北京）博物馆",p+Vector3(0,2.968,-.126),.322,PI,"f2dab2")
	for i in 3:
		var x := 2.167*(1-i)
		var at := p+Vector3(x,1.586,-.113)
		var current := f==i+9
		b.box(at,Vector3(2.019,1.75,.081),"996a43" if current else "37464b")
		b.sign3d("%d F" % (10+i),at+Vector3(0,.575,-.061),.244,PI)
		var text:String = "\n".join([NAMES[i][0],NAMES[i][1],NAMES[i][4]])
		b.sign3d(text,at+Vector3(0,-.1,-.061),.151,PI)
		if current:b.sign3d("所在楼层",at+Vector3(0,-.674,-.067),.095,PI,"ffdf93")
	for s in [-1,1]:
		var at := p+Vector3(s*4.026,0,-1.147)
		b.box(at+Vector3.UP*.378,Vector3(1.279,.727,1.356),STONE,true,0,Batch.POLISHED)
		b.box(at+Vector3.UP*.757,Vector3(1.322,.064,1.398),BRASS)
		Cases.rock(b.node,at+Vector3.UP*.785,Vector3(1.055,1.163+.181*s,.894),f+s+2,.416*s)
		Light.record(b,at+Vector3.UP*3.511,1.531)

static func _room(b,x:float,s:int,dark:bool,polished:=false):
	var hue := "34383a" if dark else "a9acad"
	var c := Vector3(x,0,s*5.758)
	var floor_color := "5b534b" if polished or dark else "908e87"
	b.box(c+Vector3.UP*.023,Vector3(27.234,.009,7.712),floor_color,false,0,Batch.POLISHED if polished else Batch.CARPET)
	b.box(c+Vector3.UP*3.661,Vector3(27.87,.145,8.18),hue,false,0,Batch.ACOUSTIC)
	for k in [-1,1]:
		b.box(c+Vector3(k*13.58,1.812,0),Vector3(.142,3.629,7.98),hue,true)
	b.box(c+Vector3(0,1.814,s*3.835),Vector3(27.19,3.631,.128),hue,true)
	if polished:return
	for i in 7:
		var p := c+Vector3((i-3)*3.827,3.539,0)
		if dark:
			b.tube(p-Vector3.UP*.189,p+Vector3.UP*.047,.192,"242323")
			b.tube(p-Vector3.UP*.192,p-Vector3.UP*.185,.147,"ffc97b",Batch.LAMP)
			Light.record(b,p,.649)
		else:
			Light.fixture(b,p,Vector2(1.044,.364),1.04)

static func _foyer(b,names:Array,f:int):
	var p := Vector3(11.,0,9.618)
	b.box(Vector3(11.,3.727,5.705),Vector3(9.784,.138,7.708),"dddcd2",false,0,Batch.ACOUSTIC)
	b.box(p+Vector3.UP*1.864,Vector3(9.711,3.74,.174),STONE,true,0,Batch.POLISHED)
	var d := Batch.new(b.node,names[3],p+Vector3.FORWARD*.119,PI)
	match f:
		9:
			d.sign3d("中国地质大学博物馆",Vector3(0,2.741,0),.373,0,"f4d096")
			d.sign3d("GEOLOGICAL  MUSEUM",Vector3(0,2.314,0),.131,0,"ead7b6")
			d.box(Vector3(0,2.035,0),Vector3(5.176,.019,.017),BRASS)
			for i in [0,1,2,4]:
				var x := -1.273 if i<2 else 1.328
				var y := 1.636 if i in [0,2] else 1.197
				d.sign3d("%02d    %s"%[i+1,names[i]],Vector3(x,y,.021),.187)
		10: _chronology(d)
		11: _rocks(d)
	for k in [-1,1]:
		for i in 11:
			var q := Vector3(k*(3.531+i*.107),1.871,.079)
			d.box(q+Vector3.BACK*.276,Vector3(.061,3.704,.682),"976e52",false,0,Batch.WOOD)
		Light.record(b,Vector3(11.+k*1.915,3.576,8.664),1.074)
	d.flush(26.)
	for i in [-1,1]:
		var at := Vector3(11.+i*3.064,0,5.956)
		Light.fixture(b,at+Vector3.UP*3.56,Vector2(1.11,.566),1.27)
		b.box(at+Vector3.UP*.459,Vector3(1.578,.892,1.407),"493f3c",true,0,Batch.POLISHED)
		b.box(at+Vector3.UP*.926,Vector3(1.608,.062,1.449),"ceb790")
		Cases.rock(b.node,at+Vector3.UP*.948,Vector3(1.172,1.208+.228*i,.989),f+i,f*.411)

# Period boundaries in Ma from ICS, International Chronostratigraphic Chart
# (2024-12). Equal widths keep the names legible, not proportional in time.
static func _chronology(d):
	var periods := ["寒武纪","奥陶纪","志留纪","泥盆纪","石炭纪","二叠纪","三叠纪","侏罗纪","白垩纪","古近纪","新近纪","第四纪"]
	var ages := ["538.8","486.85","443.1","419.62","358.86","298.9","251.9","201.4","143.1","66.0","23.04","2.58"]
	d.sign3d("显生宙地质年表",Vector3(0,3.038,.027),.31,0,"e9ce99")
	for era in [[0,6,"古生代","457973"],[6,3,"中生代","487596"],[9,3,"新生代","ad7943"]]:
		var x:float=(era[0]+era[1]*.5-6.)*.554
		d.box(Vector3(x,2.45,0),Vector3(era[1]*.554-.019,.481,.057),era[3])
		d.sign3d(era[2],Vector3(x,2.45,.041),.198)
	for i in 12:
		var p := Vector3((i-5.5)*.554,1.69,0)
		d.box(p,Vector3(.535,.971,.057),"e4d6b9" if i%2 else "d7c8a7")
		d.sign3d(periods[i],p+Vector3(0,.148,.041),.122,0,"392e26")
		d.sign3d(ages[i],p+Vector3(0,-.182,.042),.121,0,"553624")
	d.sign3d("各纪开始时间约值（距今百万年）   ·   国际地层委员会   2024.12",Vector3(0,.862,.018),.118)

static func _rocks(d):
	d.sign3d("岩 石 天 地",Vector3(0,3.022,.021),.336,0,"ead6bc")
	for i in 3:
		var p := Vector3((i-1)*2.134,1.863,0)
		d.box(p,Vector3(2.044,1.671,.071),["864934","536558","445963"][i],false,0,Batch.PANEL)
		d.sign3d(["岩浆岩","沉积岩","变质岩"][i],p+Vector3(0,.486,.063),.214)
		d.box(p+Vector3(0,.233,.049),Vector3(1.514,.025,.012),BRASS)
		d.sign3d(["岩浆或熔岩冷却凝固","沉积物堆积并固结成岩","原岩在固态下发生变化"][i],p+Vector3(0,-.032,.06),.137)
		d.sign3d(["花岗岩  ·  玄武岩","砂岩  ·  砾岩","大理岩  ·  片麻岩"][i],p+Vector3(0,-.429,.06),.139,0,"e9d6b5")

static func _cases(b,x:float,s:int,theme:int):
	var turn := PI if s>0 else 0.
	Cases.row(b,Vector3(x,0,s*8.88),turn,10,theme)
	for k in [-1,1]:
		Cases.row(b,Vector3(x+7.95*k,0,s*2.662),turn+PI,4,[0,2,1,5,3][theme])

static func _minerals(b):
	var c := Vector3(25.,0,14.82)
	b.box(c+Vector3.UP*.023,Vector3(17.17,.008,25.43),"847e75",false,0,Batch.CARPET)
	b.box(c+Vector3.UP*3.679,Vector3(17.5,.17,25.51),"c6c5bc",false,0,Batch.ACOUSTIC)
	b.box(c+Vector3.UP*1.533,Vector3(1.098,3.031,14.15),"33506a",true)
	for k in [-1,1]:
		b.box(c+Vector3(k*8.612,1.849,0),Vector3(.168,3.712,25.53),"485361",true)
		Cases.row(b,c+Vector3(k*7.824,0,0),-k*PI*.5,10,5)
		Cases.row(b,c+Vector3(k*1.119,0,0),k*PI*.5,6,5)
		var yaw := PI if k==-1 else 0.
		var cap := c+Vector3(0,0,k*7.147)
		b.box(cap+Vector3.UP*1.558,Vector3(3.471,3.062,.143),"28404c",true,0,Batch.PANEL)
		b.box(cap+Vector3(0,2.223,k*.08),Vector3(2.843,.035,.02),BRASS)
		b.sign3d("矿 物 世 界",cap+Vector3(0,2.572,k*.092),.293,yaw,"f2e3c4")
		b.sign3d("MINERAL  KINGDOM",cap+Vector3(0,2.052,k*.092),.104,yaw)
		var at := cap+Vector3(0,.39,k*.588)
		b.box(at,Vector3(2.656,.732,1.093),STONE,true,0,Batch.POLISHED)
		b.box(at+Vector3.UP*.366,Vector3(2.663,.054,1.105),BRASS)
		Cases.rock(b.node,at+Vector3.UP*.386,Vector3(1.537,.96,.879),4+k,.063*k)
		Light.record(b,at+Vector3(0,2.77,k*.49),2.103)
		b.box(c+Vector3(k*3.784,3.39,0),Vector3(.162,.154,23.6),STONE,false,0,Batch.METAL)
		for j in 7:
			var p := c+Vector3(4.153*k,3.38,(j-3)*3.517)
			Light.fixture(b,p,Vector2(.663,.352),1.36)
	b.box(c+Vector3(0,1.813,12.627),Vector3(17.083,3.641,.21),"3d4c5b",true)
	b.sign3d("矿 物 世 界",c+Vector3(0,2.582,12.487),.42,PI)

