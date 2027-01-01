extends RefCounted
## Stone buildings on 求真路, the museum cap above 逸夫 and the conference centre.
const Batch = preload("res://batch.gd")
const Entries = preload("res://entries.gd")
const RESEARCH = 244249220
const TEACHING = 244249221
const MUSEUM = 244249228
const OFFICE = 299166714
const EXPLORATION = 299166720
const CENTRE = 299166909
const METAL = "798285"
const GRAPHITE = "474c51"
const SILVER = "bec3be"
const LIGHT = "dedcd1"
const LIMESTONE = "c6bdad"
const GLASS = ["53717f","72828b","556e77","56717c","536878"]
const FINISH = {
	RESEARCH:"cfc1ae",TEACHING:"dcdedb",MUSEUM:"c7bba3",
	OFFICE:"ddded9",EXPLORATION:"d6d5cc",CENTRE:"b9aa95"
}

static func has(id:int) -> bool:
	return FINISH.has(id)

static func build(parent:Node3D,a:Dictionary):
	var b := Batch.new(parent,a.name,a.pos,a.turn)
	var h:float = a.step
	var H:float = h*a.levels
	var left:float = -a.w*.5
	var prev := []
	for seg in a.parts:
		var right:float = seg[0]
		var w := right-left
		var mid := (left+right)*.5
		var rear:float = seg[1]
		var front:float = seg[2]
		var is_door := left< -2.5 and right>2.5
		Entries.podium(b,a,mid,w,rear,front)
		var sides := []
		if a.id==CENTRE:
			# Two-storey plinth with a 22 m deep slab on its east edge.
			sides = [[0,2,rear,front],[2,a.levels,-11.,front]]
		else:
			sides = [[0,a.levels,rear,front]]
		for row in sides:
			var first:int = row[0]
			var end:int = row[1]
			var back:float = row[2]
			_skin(b,a,Vector3(mid,0,back),PI,w,first,end,is_door)
			_skin(b,a,Vector3(mid,0,front),0.,w,first,end,is_door)
			for s in [-1,1]:
				if (s<0 and left== -a.w*.5) or (s>0 and seg==a.parts.back()):
					var side_door:bool = a.id==TEACHING and s>0
					_skin(b,a,Vector3(left if s<0 else right,0,(front+back)*.5),s*PI*.5,front-back,first,end,side_door)
				if prev.is_empty(): continue
				var z0:float = prev[1 if s<0 else 2]
				var z1:float = back if s<0 else front
				if absf(z0-z1)>.12:
					_skin(b,a,Vector3(left,0,(z0+z1)*.5),signf((z0-z1)*s)*PI*.5,absf(z0-z1),first,end,false)
			var edge := -11. if a.id==CENTRE and first==0 else front
			b.box(Vector3(mid,h*end,(back+edge)*.5),Vector3(w,.41,edge-back),"96978c",true,0,Batch.CEMENT)
		prev=seg
		left=right
	_roof(b,a,H)
	b.flush(570.)

static func _skin(parent,a,c:Vector3,turn:float,width:float,first:int,end:int,entrance:bool):
	var b := Batch.new(parent.node,"石材与窗洞",c,turn)
	var d := Batch.new(b.node,"窗扇五金")
	var h:float = a.step
	var id:int = a.id
	var axis := absf(sin(turn))>.95
	var face := absf(turn)<.01
	var along := Vector3.RIGHT.rotated(Vector3.UP,turn)
	var centre := -c.dot(along)
	var door := entrance and first==0
	var strip := id==RESEARCH and width>42.
	var x0 := -width*.5
	var pitch := 3.54
	match id:
		TEACHING: pitch=4.4
		OFFICE: pitch=3.48
		RESEARCH: pitch=3.83 if not axis else 2.41
		MUSEUM: pitch=3.11
		CENTRE: pitch=4.12
	var gap := 7.46 if id in [OFFICE,MUSEUM,RESEARCH,TEACHING] else 5.87
	if axis: gap=4.14
	if door: gap=minf(gap,width-2.*absf(centre)-1.)
	var spans := [[x0,-x0]]
	if door:
		spans = [[x0,centre-gap*.5],[centre+gap*.5,-x0]]
		var hall := Batch.new(b.node,"门厅与雨篷",Vector3(centre,0,0))
		_entry(hall,a,gap,face,axis)
		hall.flush(206.)
		if end>1:
			b.box(Vector3(centre,h*(1.+end)*.5,0),Vector3(gap,h*(end-1),.36),"",true)
			for f in range(1,end):
				var divs := maxi(1,roundi(gap/pitch)) if f>1 or id!=MUSEUM else 1
				for k in divs:
					var at:float = centre+gap*((k+.5)/divs-.5)
					_window(b,d,a,at,gap/divs,f,k,false,axis,id==MUSEUM and f==1)
	for span in spans:
		var w:float = span[1]-span[0]
		if w<.025: continue
		var divisions := maxi(1,roundi(w/pitch))
		var bay := w/divisions
		b.box(Vector3((span[0]+span[1])*.5,h*(first+end)*.5,0),Vector3(w,h*(end-first),.35),"",true)
		for i in divisions:
			var x:float = span[0]+(i+.5)*bay
			var stair:bool = strip and absf(width*.5-absf(x)-9.7)<bay*.49
			for f in range(first,end): _window(b,d,a,x,bay,f,i,stair,axis,false)
	# Horizontal courses, caps and roof parapets.
	var cap:float = end*h
	var stone:String = FINISH[id]
	if id==MUSEUM: stone="8e8a79"
	if end==a.levels or (not face and not axis):
		for row in [[-.062,.278,.813,stone],[.32,.686,.41,stone],[.689,.108,.63,"949895"]]:
			b.box(Vector3(0,cap+row[0],.031),Vector3(width+.44,row[1],row[2]),row[3],false,0,Batch.PANEL)
	elif id==CENTRE:
		b.box(Vector3(0,cap,.262),Vector3(width+.34,.47,.84),"938e81",false,0,Batch.PANEL)
	if id==RESEARCH:
		for t in [[-.146,.19,.98,"827463"],[.108,.339,1.09,"a49b85"],[.33,.105,1.21,"6f6b64"]]:
			b.box(Vector3(0,3*h+t[0],.17),Vector3(width+.7,t[1],t[2]),t[3],false,0,Batch.PANEL)
	if id==TEACHING:
		for s in [-1,1]:
			var x:float = s*(width*.5-1.76)
			var hub := Vector3(x,cap+1.128,.41)
			b.box(Vector3(x,(cap+2.14)*.5,.229),Vector3(3.53,cap+2.14,.254),"dcdcd6",false,0,Batch.PANEL)
			b.tube(hub,hub+Vector3.BACK*.115,1.574,"aab0a8")
			b.tube(hub+Vector3.BACK*.11,hub+Vector3.BACK*.149,1.312,"786e61")
			for k in range(-4,5):
				b.box(hub+Vector3(0,k*.119,.157),Vector3(sqrt(.4-pow(k*.119,2.))*2.,.045,.067),METAL,false,0,Batch.METAL)
	if id==MUSEUM:
		_cantilever(b,a,width,face,axis)
	if id==CENTRE and end==a.levels and axis and turn<0.: _portal(b,a,width)
	b.flush(523.)
	d.flush_tiles(35.,83.,false)

static func _window(b,d,a,x:float,w:float,f:int,i:int,shaft:bool,axis:bool,wide:bool):
	var id:int = a.id
	var h:float = a.step
	var y := h*f
	var high := f>=9 and id==MUSEUM
	var tint:String = FINISH[id]
	var frame := SILVER
	var protrusion := .225
	var sill := .858
	var head := h-.627
	var opening := .657
	var n := 2
	var band := false
	var louvre := false
	var stone := Batch.PANEL
	match id:
		RESEARCH:
			frame = "54544a"
			if f<3:
				protrusion=.43
				opening=.724 if i%3==1 or shaft else .56
				if i%3==1 or shaft:
					sill=.371 if f==0 else .035
					head=h-.368 if f==2 else h-.035
					n=3
					band=true
				else:
					head=h-.827
					louvre=f==0 and i%3==0
			elif shaft:
				band=true
				protrusion=.29
				sill=.049
				head=h-.043
				opening=.913
			elif axis:
				opening=.461
				protrusion=.492
				n=1
			elif absf(x)>a.w*.39:
				opening=.469
				n=1
		TEACHING:
			tint = "b59f90" if f==0 else "d1d5d1"
			opening=.766
			protrusion=.144
			head=h-.899
			n=4
			frame="ddddda"
		OFFICE:
			tint = "565556" if f==0 else "dfdfdb"
			opening=.559 if f>0 else .63
			protrusion=.401 if f>0 else .23
			head=h-.543
			frame="deded9"
		EXPLORATION:
			opening=.697
			n=3
			stone=Batch.PLASTER
		MUSEUM:
			frame="625e52"
			opening=.527
			if high:
				tint="908b7b"
				protrusion=.71
				opening=.677
				head=h-.69
				sill=.476
				n=2
			elif f==8:
				tint="494744"
				sill=.112
				head=h-.491
				opening=.95
				n=3
				band=true
			elif wide:
				sill=.12
				head=h-.47
				opening=.95
				n=5
			elif axis:
				opening = .35 if i%5==0 else .811
				band=i%5!=0
				protrusion=.416
			elif i%5==2:
				opening=.915
				band=true
				protrusion=.323
		CENTRE:
			frame="47484a"
			if f>=2:
				opening=.878
				protrusion=.472
				tint="8e8878" if not axis else "625e56"
				sill=.39
				head=h-.41
				band=true
				n=3
			else:
				opening=.747
				head=h-.43
				protrusion=.34
	var pane := w*opening
	var post := (w-pane)*.5
	var thickness := protrusion+.196
	var pz := (protrusion-.196)*.5
	for side in [-1,1]:
		var jamb := Vector3(x+side*(w-post)*.5,y+h*.5,pz)
		b.box(jamb,Vector3(post,h,thickness),tint,false,0,stone)
		if id==MUSEUM and high:
			b.box(jamb+Vector3(0,0,.659),Vector3(post*.944,h,1.032),tint,false,0,Batch.PANEL)
		d.box(Vector3(jamb.x,jamb.y,-.197),Vector3(post,h,.029),"e0ded2")
	for pair in [[sill*.5,sill],[(h+head)*.5,h-head]]:
		b.box(Vector3(x,y+pair[0],pz),Vector3(pane,pair[1],thickness),tint,false,0,stone)
		d.box(Vector3(x,y+pair[0],-.199),Vector3(pane,pair[1],.029),"e4e0d3")
	var depth := .24 if high else .015
	var center := Vector3(x,y+(sill+head)*.5,depth)
	var tall := head-sill
	var color:String = GLASS[posmod(i*8+f*11,GLASS.size())]
	b.box(center,Vector3(pane,tall,.06),color,false,0,Batch.GLASS)
	b.box(Vector3(x,y+sill-.043,pz+.039),Vector3(pane+.09,.093,thickness+.13),METAL if band else "bdb6a8",false,0,Batch.METAL)
	if high or (id==CENTRE and f>=2):
		var finish := "655f56" if high else "5c5b56"
		b.box(Vector3(x,y+head+.086,protrusion+.079),Vector3(pane+.25,.186,.347),finish,false,0,Batch.METAL)
		if high:
			b.box(Vector3(x,y+h*.5,protrusion-.043),Vector3(.276,h,.64),tint,false,0,Batch.PANEL)
	if id==OFFICE and f>0:
		for j in 5: d.box(Vector3(x,y+sill-.579+.113*j,protrusion+.064),Vector3(pane,.087,.101),"adb0a8",false,0,Batch.METAL)
	if louvre:
		for j in 12: d.box(Vector3(x,y+sill+.094+j*tall/12.,protrusion-.035),Vector3(pane,.102,.152),"737064",false,0,Batch.METAL)
	if (id==EXPLORATION or (id==TEACHING and f in [1,2]) or (id==CENTRE and f==0)) and (i*5+f)%4!=0:
		var unit := Vector3(x-pane*.287,y+.465,protrusion+.228)
		b.box(unit,Vector3(.91,.589,.432),"c8c5b9")
		d.box(unit+Vector3.BACK*.224,Vector3(.89,.577,.036),"cccabc",false,0,Batch.FAN)
	var sash := .067 if not band else .098
	for k in n+1:
		var upright := center+Vector3(pane*(float(k)/n-.5),0,.057)
		var geom = b if band or (k>0 and k<n and pane>2.) else d
		geom.box(upright,Vector3(sash,tall,.126),frame,false,0,Batch.METAL)
	for v in [0.,.731,1.]:
		var rail := center+Vector3(0,tall*(v-.5),.061)
		var geom = b if v>.2 and v<.9 and not high else d
		geom.box(rail,Vector3(pane,.063,.116),frame,false,0,Batch.METAL)
	d.box(Vector3(x,y+sill-.019,-.221),Vector3(pane+.11,.066,.267),"e1dfd7",false,0,Batch.POLISHED)
	if wide:
		b.box(Vector3(x,y+.052,.634),Vector3(w+.07,.224,1.74),tint,false,0,Batch.PANEL)
		d.tube(Vector3(x-w*.5,y+1.17,1.38),Vector3(x+w*.5,y+1.17,1.38),.076,SILVER)
		for j in roundi(w/.125):
			d.box(Vector3(x-w*.5+.125*j,y+.623,1.384),Vector3(.022,1.074,.024),"56605f",false,0,Batch.METAL)

static func _entry(b,a,w:float,main:bool,axis:bool):
	var id:int = a.id
	var h:float = a.step
	var head := 2.84
	var pane := 1.17
	var entry_color := GRAPHITE if id in [TEACHING,OFFICE] else ("5c635c" if id==MUSEUM else "544b44")
	var stone:String = GRAPHITE if id==OFFICE else FINISH[id]
	var lintel := .861 if id==MUSEUM else .581
	var thick := .477 if id==MUSEUM else .251
	b.box(Vector3(0,h-lintel*.5,.041),Vector3(w,lintel,thick+.27),stone,true,0,Batch.PANEL)
	b.box(Vector3(0,(h-lintel+head)*.5,.012),Vector3(w,h-lintel-head,.1),"506e79",true,0,Batch.GLASS)
	b.box(Vector3(0,head,.14),Vector3(w,.137,.19),entry_color,false,0,Batch.METAL)
	b.box(Vector3(0,.045,.428),Vector3(pane*2.31,.024,.891),"4f4140",false,0,Batch.RUBBER)
	for s in [-1,1]:
		var span := w*.5-pane
		var n := maxi(1,roundi(span/1.09))
		for i in n:
			var p := Vector3(s*(pane+(i+.5)*span/n),head*.5,.03)
			b.box(p,Vector3(span/n,head,.11),"566977",true,0,Batch.GLASS)
			b.box(p+Vector3(0,-.164,.101),Vector3(span/n,.103,.025),"d9d6c6")
			b.box(p+Vector3(0,-1.346,.09),Vector3(span/n,.118,.092),SILVER,false,0,Batch.METAL)
		for k in n+1:
			b.box(Vector3(s*(pane+k*span/n),(h-lintel)*.5,.117),Vector3(.071,h-lintel,.127),entry_color,false,0,Batch.METAL)
		var rail := Vector3(s*(pane+.141),.772,.224)
		b.tube(rail,rail+Vector3.UP*1.063,.042,SILVER)
		for y in [.073,.985]:
			b.tube(rail+Vector3.UP*y,rail+Vector3(0,y,-.111),.031,SILVER)
		var jamb := w*.5+.247
		b.box(Vector3(s*jamb,h*.5,.261),Vector3(.545,h,.54),stone,false,0,Batch.PANEL)
		var badge := Vector3(s*jamb,2.134,.564)
		b.box(badge,Vector3(.431,1.09,.056),"a1956b",false,0,Batch.METAL)
		b.sign3d("中 国 地 质 大 学",badge+Vector3(0,.14,.038),.034,0.,"4d412d")
		for j in 3:
			b.box(badge+Vector3(0,.053-j*.056,.034),Vector3(.27-j*.031,.021,.013),"69553a")
	var nameplate:String={RESEARCH:"综 合 科 研 楼",TEACHING:"综 合 教 学 楼",OFFICE:"综 合 办 公 楼",MUSEUM:"逸 夫 实 验 楼",EXPLORATION:"探 工 楼",CENTRE:"地 大 国 际 会 议 中 心"}[id]
	var canopy := 3.45 if main or id==TEACHING else 2.26
	var broad := w+1.64
	if id==MUSEUM:
		canopy = 1.23
		b.box(Vector3(0,h-.48,.314),Vector3(w+1.128,1.104,.699),stone,false,0,Batch.PANEL)
		b.sign3d(nameplate,Vector3(.02,h-.494,.68),.573,0.,"594e3f")
		b.sign3d(nameplate,Vector3(0,h-.465,.719),.573,0.,"e1dbcc")
		for k in 3:
			b.box(Vector3(2.1*(k-1),h-1.043,.4),Vector3(.49,.04,.219),"f0dab9",false,0,Batch.LAMP)
	elif id==TEACHING:
		broad = (12.8 if axis else 19.8)
		b.box(Vector3(0,3.75,canopy*.5),Vector3(broad,.45,canopy),GRAPHITE,false,0,Batch.PANEL)
		b.box(Vector3(0,3.931,canopy*.5),Vector3(broad+.245,.239,canopy+.296),"b7b7b0",false,0,Batch.METAL)
		b.box(Vector3(0,3.21,.661),Vector3(w+1.12,.503,.219),"302c2b",false,0,Batch.METAL)
		b.sign3d("中国地质大学（北京）     •     综合教学楼",Vector3(0,3.21,.784),.214,0.,"fa674e")
		for s in [-1,1]:
			for j in 3:
				b.box(Vector3(s*(1.755+j*1.75),3.524,2.14),Vector3(.641,.072,.231),"eee2c4",false,0,Batch.LAMP)
	elif id==OFFICE or id==RESEARCH:
		var fascia := "6e7476" if id==OFFICE else "8c8069"
		broad = w+(1.81 if id==OFFICE else 2.49)
		for i in 11:
			var x := broad*(i*.1-.5)
			b.box(Vector3(x,3.53,canopy*.5),Vector3(.095,.167,canopy),fascia,false,0,Batch.METAL)
			if i<10: b.box(Vector3(x+broad*.05,3.595,canopy*.5),Vector3(broad*.1-.06,.024,canopy),"96a7a1",false,0,Batch.METAL)
			if not i%2:
				b.tube(Vector3(x,3.603,canopy-.344),Vector3(x,h+2.15,.288),.039,SILVER)
				b.tube(Vector3(x,3.603,canopy-.308),Vector3(x,3.891,canopy-.711),.072,SILVER)
		for k in 4: b.box(Vector3(0,3.571,canopy*(k+1)/4.),Vector3(broad+.11,.121,.096),fascia,false,0,Batch.METAL)
		if id==RESEARCH:
			for s in [-1,1]:
				b.box(Vector3(s*(broad*.5-.321),1.78,canopy-.21),Vector3(.575,3.56,.376),fascia,true,0,Batch.PANEL)
		b.sign3d(nameplate,Vector3(0,3.209,.279),.324)
	else:
		b.box(Vector3(0,3.161,canopy*.5),Vector3(broad,.43,canopy),stone,false,0,Batch.PANEL)
		b.box(Vector3(0,3.16,canopy),Vector3(broad,.473,.141),"5b534a",false,0,Batch.METAL)
		b.sign3d(nameplate,Vector3(0,3.16,canopy+.081),.314,0.,"e9d9b5",true)
	Entries.approach(b,a,0.,1,broad,canopy)

static func _cantilever(b,a,w:float,face:bool,axis:bool):
	var h:float = a.step
	var rib := "968f7c"
	var base := 9*h
	# Three suspended exhibition floors, separated from the main body by a shadow gap.
	for row in [[-.666,.34,.26,"443f3d"],[-.248,.523,.941,rib],[3*h+.221,.69,.903,rib],[3*h+.674,.179,.968,"b7b3a6"]]:
		b.box(Vector3(0,base+row[0],row[2]),Vector3(w+row[2]*2.,row[1],row[2]*2+.093),row[3],false,0,Batch.PANEL)
	for s in [-1,1]:
		b.box(Vector3(s*w*.5,base+1.5*h,.721),Vector3(1.57,h*3.08,1.9),rib,false,0,Batch.PANEL)
		b.box(Vector3(s*(w*.5-.876),h*4.43,.395),Vector3(1.8,h*8.864,.557),LIMESTONE,false,0,Batch.PANEL)
	var n := roundi(w/3.3)
	for i in n:
		var x := w*((i+.5)/n-.5)
		b.box(Vector3(x,base+h*1.5,1.341),Vector3(.267,h*3+.23,.692),rib,false,0,Batch.PANEL)
		if i%3==0:
			b.box(Vector3(x,base-.48,.26),Vector3(.915,1.258,.861),LIMESTONE,false,0,Batch.PANEL)
	if (face and w<19.) or (axis and w>30.):
		# Blue circular geological motif in the location of the distant roundel.
		var p := Vector3(0,base+1.51*h,1.785)
		b.tube(p,p+Vector3.BACK*.112,4.67,"1d4c71",Batch.PANEL)
		b.tube(p+Vector3.BACK*.11,p+Vector3.BACK*.164,4.226,"85939c",Batch.PANEL)
		b.tube(p+Vector3.BACK*.161,p+Vector3.BACK*.217,4.011,"164066",Batch.PANEL)
		for j in range(-3,4):
			var r := sqrt(1.953-j*j*.178)
			b.tube(p+Vector3(-r,.417*j,.248),p+Vector3(r,.417*j,.248),.083,"b8c9d3")
		for j in 3:
			var x := (j-1)*.682
			b.tube(p+Vector3(x,-1.25,.248),p+Vector3(x,1.25,.248),.074,"b7ccd5")

static func _portal(b,a,w:float):
	var H:float = a.step*a.levels
	# Enclosing high frame visible above the conference centre's two-storey wing.
	var span := w+19.2
	for s in [-1,1]:
		b.box(Vector3(-8.75+(span-3.1)*.5*s,H*.5,.635),Vector3(3.16,H,1.591),LIMESTONE,true,0,Batch.PANEL)
		for f in a.levels:
			var x:float = -8.75+(span-3.1)*.5*s
			b.box(Vector3(x,a.step*(f+.5),1.449),Vector3(.19,a.step*.646,.104),"425867",false,0,Batch.GLASS)
	b.box(Vector3(-8.75,H-.856,.811),Vector3(span,3.46,2.08),LIMESTONE,false,0,Batch.PANEL)
	b.box(Vector3(-18.,H-3.12,-4.2),Vector3(21.,1.28,1.),GRAPHITE,false,0,Batch.METAL)
	for i in 8:
		b.box(Vector3(-9.86-i*2.7,H-2.568,-2.84),Vector3(.294,.646,6.73),GRAPHITE,false,0,Batch.METAL)
	for j in 4:
		b.box(Vector3(-18.,H-2.67,-1.66*j),Vector3(19.6,.452,.159),"5a5b59",false,0,Batch.METAL)
	for i in 4:
		var x := -12.2-5.64*i
		b.tube(Vector3(x,0,4.52),Vector3(x,a.step*2.13,4.52),.677,LIGHT,Batch.PANEL)
		b.box(Vector3(x,a.step*2.065,2.192),Vector3(5.67,.613,5.71),LIMESTONE,false,0,Batch.PANEL)

static func _roof(b,a,H:float):
	b.box(Vector3(0,H+1.465,0),Vector3(12.1,3.,6.24),"b1aea1",false,0,Batch.PANEL)
	b.box(Vector3(0,H+3.063,0),Vector3(12.73,.274,6.64),"c5c4ba",false,0,Batch.PANEL)
	for s in [-1,1]:
		for j in 3:
			var p := Vector3(s*8.08,H+.795,-3.86+j*2.61)
			b.box(p,Vector3(2.1,1.417,2.14),"b3b9b4",false,0,Batch.METAL)
			b.tube(p+Vector3.UP*.71,p+Vector3.UP*.83,1.71,"666861")
			b.tube(p+Vector3.UP*.812,p+Vector3.UP*.84,1.42,"424647")
			for k in 6:
				b.box(p+Vector3(s*1.051,-.469+.177*k,0),Vector3(.078,.076,1.723),"69716e",false,0,Batch.METAL)
		for j in 8:
			b.box(Vector3(0,H+.638+.196*j,s*3.14),Vector3(8.2,.092,.099),METAL,false,0,Batch.METAL)
	if a.id==TEACHING:
		for s in [-1,1]:
			for z in [-1,1]:
				b.box(Vector3(s*(a.w*.5-1.76),H+1.013,z*(a.d*.5-1.76)),Vector3(3.628,2.219,3.628),"d9d8d0",false,0,Batch.PANEL)
