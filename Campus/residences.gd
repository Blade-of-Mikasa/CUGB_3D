extends RefCounted
## Older residences, open south balconies, and glazed high-rise bays.
const Batch = preload("res://batch.gd")
const WHITE = "deddd1"
const STONE = "705b52"
const DARK = "41484f"
const SILVER = "b8bdbd"
const PEACH = [244249225,346765171,361378723]
const X9 = 312370921
const X10 = 244249226
const X17 = 299166889
const X18 = 244249223
const X19 = 244249222
const PALETTE = ["7d99c3","586780","b98578","eee0d3","4a5668","98acb0","a58a80","c5bdce"]

static func wall(parent,a,center:Vector3,span:float,yaw:float,entrance:bool,crown:=true):
	var b := Batch.new(parent.node,"宿舍外墙",center,yaw)
	var d := Batch.new(b.node,"栏杆与晾晒")
	var h:float = a.step
	var H:float = h*a.levels
	var x0 := -center.x*cos(yaw) if entrance else 0.
	var side := absf(sin(yaw))>.98
	var id:int = a.id
	var small := id in [X9,X10,980542745,743552440,658100010]
	var pitch := 2.65 if small else (4.18 if id==X17 else 3.69)
	var gap := 4.52 if entrance else 0.
	var left := -span*.5
	var sections := [[left,span*.5]]
	if entrance:
		sections = [[left,x0-gap*.5],[x0+gap*.5,span*.5]]
		_hall(b,d,x0,a)
		b.box(Vector3(x0,(H+2.66)*.5,0),Vector3(gap,H-2.66,.38),"",true)
		for f in range(1,a.levels):
			_bay(b,d,x0,gap,0,f,a,side,true)
	for segment in sections:
		var w:float = segment[1]-segment[0]
		if w<.025: continue
		var mid:float = (segment[0]+segment[1])*.5
		b.box(Vector3(mid,H*.5,0),Vector3(w,H,.39),"",true)
		var count := maxi(1,roundi(w/pitch))
		if side and id==X9: count=3
		if side and id==X10: count=4
		for i in count:
			var x:float = segment[0]+w*(i+.5)/count
			for f in a.levels:
				_bay(b,d,x,w/count,i+roundi(mid),f,a,side,false)
	var coping := "f0e3d5" if id!=X17 else "ae6746"
	for band in [] if not crown else [[H-.02,.25,.84,coping],[H+.22,.31,.48,"989286"],[H+.43,.127,.66,coping]]:
		b.box(Vector3(0,band[0],.06),Vector3(span+.24,band[1],band[2]),band[3],false,0,Batch.PANEL)
	if id in [X9,X10]:
		for s in [-1,1]:
			b.box(Vector3(s*(span*.5-.228),H*.5,.172),Vector3(.51,H,.225),WHITE,false,0,Batch.PANEL)
		b.box(Vector3(0,H*.5,.142),Vector3(span+.18,.21,.41),WHITE,false,0,Batch.PANEL)
		b.box(Vector3(0,H+.032,.087),Vector3(span+.85,.366,1.21),WHITE,false,0,Batch.PANEL)
	if id==X18:
		b.box(Vector3(0,H+1.16,.04),Vector3(span,.72,.43),WHITE,false,0,Batch.PANEL)
		for i in maxi(1,int(span/5.)+1):
			b.box(Vector3(i*5.-span*.5,H+.652,.05),Vector3(.27,1.24,.38),WHITE)
	if span>4. and not id in [X17,X19]:
		for s in [-1,1]:
			var x:float = s*(span*.5-.223)
			d.tube(Vector3(x,.15,.372),Vector3(x,H-.061,.372),.093,"a0a09a")
			for f in a.levels: d.box(Vector3(x,h*f+.225,.28),Vector3(.126,.065,.207),"7d796e",false,0,Batch.METAL)
	b.flush(472.)
	d.flush_tiles(23.,64.)

static func _bay(b,d,x:float,w:float,i:int,f:int,a,side:bool,lobby:bool):
	if w<.29: return
	var id:int = a.id
	var h:float = a.step
	var y := h*f
	var warm := id in PEACH
	var glazed := (id==X17 and f>0 and not lobby) or (id==X19 and f>=4 and not side)
	if id==361378723 and f>0 and not side: glazed=true
	var open := not lobby and f>0 and ((warm and not side and not glazed) or (id==X18 and side and f>=2))
	var old := id in [X9,X10,980542745,743552440,658100010]
	var curtain := id==X18 and lobby
	var dark := f==0 and id in [X17,X18,X19]
	var shade:String = a.brick
	if warm: shade="d38f79"
	if id==X17:shade="b67148"
	if id in [X18,X19]:shade="bc724e"
	if old:shade="a75048" if id in [X9,X10] else "ad5c4a"
	if dark:shade="5d5554"
	var finish := Batch.PLASTER if warm or old else Batch.FACE_BRICK
	if dark:finish=Batch.PANEL
	var pane := w*(.54 if old else .625)
	if side and old: pane=minf(1.526,w*.5)
	if glazed or curtain: pane=w*(.947 if curtain else .915)
	if open: pane=w*.78
	var frame := (w-pane)*.5
	var sill := .915 if old else .857
	var cap := h-.554
	if glazed: sill=.725
	if curtain: sill=.058;cap=h-.045
	if dark:cap=h-.347;sill=.42
	for s in [-1,1]:
		var edge:float = x+s*(w-frame)*.5
		b.box(Vector3(edge,y+h*.5,0),Vector3(frame,h,.38),shade,false,0,finish)
		d.box(Vector3(edge,y+h*.5,-.194),Vector3(frame,h,.036),"e8e4db")
	b.box(Vector3(x,y+sill*.5,0),Vector3(pane,sill,.35),shade,false,0,finish)
	b.box(Vector3(x,y+(cap+h)*.5,0),Vector3(pane,h-cap,.35),shade,false,0,finish)
	d.box(Vector3(x,y+sill*.5,-.189),Vector3(pane,sill,.036),"e7e4dc")
	d.box(Vector3(x,y+(cap+h)*.5,-.189),Vector3(pane,h-cap,.036),"e7e4dc")
	var glass:String=["547688","5c818b","496374","728e9c"][posmod(i*7+f,4)]
	var front := .026
	if glazed:
		front=.58 if id!=X19 else .38
		for s in [-1,1]:
			b.box(Vector3(x+s*w*.464,y+h*.5,front*.5),Vector3(w*.094,h,front+.19),shade,false,0,Batch.FACE_BRICK)
		b.box(Vector3(x,y+sill*.5,front*.5),Vector3(w,sill,front+.22),shade,false,0,Batch.PANEL)
		b.box(Vector3(x,y+(cap+h)*.5,front*.5),Vector3(w,h-cap,front+.217),shade,false,0,Batch.PANEL)
	var center := Vector3(x,y+(sill+cap)*.5,front)
	b.box(center,Vector3(pane,cap-sill,.077),glass,false,0,Batch.GLASS if curtain else Batch.WINDOW)
	b.box(Vector3(x,y+sill-.047,front+.055),Vector3(pane+.1,.103,.386),"cbc7bb",false,0,Batch.PANEL)
	d.box(Vector3(x,y+sill-.029,-.192),Vector3(pane+.166,.092,.266),WHITE)
	d.box(Vector3(x,y+sill+(cap-sill)*.735,front-.065),Vector3(pane,.057,.071),SILVER,false,0,Batch.METAL)
	var parts := 4 if glazed else (3 if pane>2.125 else 2)
	for k in range(1,parts):
		d.box(center+Vector3(pane*(float(k)/parts-.5),0,-.059),Vector3(.055,cap-sill,.071),SILVER,false,0,Batch.METAL)
	if glazed:
		for k in 3:
			d.box(Vector3(x,y+.19+k*.169,front+.157),Vector3(w,.041,.099),"dbc4af",false,0,Batch.PANEL)
	elif open:
		_balcony(b,d,x,w,y,h,shade,i+5*f+id)
	elif not old and not curtain:
		if not dark and w>2.77 and posmod(i+f,6)!=0:
			var ac := Vector3(x-w*.36,y+.438,.425)
			b.box(ac,Vector3(.763,.481,.39),"cecabc",false,0)
			d.box(ac+Vector3.BACK*.207,Vector3(.744,.475,.033),"d5d4cd",false,0,Batch.FAN)
	if (id==X9 and i%3!=0) or (id==X10 and i%2==0):
		b.box(Vector3(x+w*.5,y+h*.5,.206),Vector3(.27,h,.172),WHITE,false,0,Batch.PANEL)
	if f==0:
		b.box(Vector3(x,.194,.046),Vector3(w,.388,.45),"575151",false,0,Batch.GRANITE)
	if id in [X10,X18,X19] and f>=1:
		b.box(Vector3(x,y+.054,.133),Vector3(w,.131,.343),WHITE)
	if old and f==0:
		for k in 8:
			d.box(Vector3(x+pane*(k/8.-.4375),y+(sill+cap)*.5,.245),Vector3(.023,cap-sill,.023),SILVER,false,0,Batch.METAL)
	if id==X10 and f==a.levels-1:
		b.box(Vector3(x,y+.32,.421),Vector3(w,.68,.705),"d8d5ca",false,0,Batch.PANEL)

static func _balcony(b,d,x:float,w:float,y:float,h:float,paint:String,seed_value:int):
	b.box(Vector3(x,y+.049,.823),Vector3(w,.172,1.42),WHITE)
	b.box(Vector3(x-w*.5,y+h*.5,.807),Vector3(.115,h,1.372),WHITE,false,0,Batch.PANEL)
	b.box(Vector3(x,y+.32,1.49),Vector3(w,.613,.142),paint,false,0,Batch.PANEL)
	b.box(Vector3(x,y+.653,1.493),Vector3(w,.092,.208),WHITE)
	d.tube(Vector3(x-w*.5,y+1.17,1.515),Vector3(x+w*.5,y+1.17,1.515),.042,SILVER)
	for j in 9:
		d.box(Vector3(x+(j/9.-.5)*w,y+.91,1.515),Vector3(.021,.53,.02),SILVER,false,0,Batch.METAL)
	if w<2.:return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value*1619
	d.tube(Vector3(x-w*.5,y+h-.395,1.1),Vector3(x+w*.5,y+h-.395,1.1),.034,SILVER)
	for j in rng.randi_range(0,4):
		var p := Vector3(x-w*.37+.63*j,y+h-.57,1.13)
		var c:String = PALETTE[rng.randi()%PALETTE.size()]
		var size := rng.randf_range(.61,1.11)
		d.box(p+Vector3(0,-size*.54,0),Vector3(.427,size,.065),c)
		d.tube(p+Vector3.UP*.172,p,.014,"777877")
		for s in [-1,1]:
			d.beam(p,p+Vector3(s*.189,-.069,0),.019,"b2b2ad")
			if j%2==0:
				d.block(p+Vector3(s*.205,-.21,0),Vector3(.175,.285,.057),c,false,Basis(Vector3.BACK,s*.38))

static func _hall(b,d,x:float,a):
	var high:bool = a.id in [X17,X18,X19]
	var peach:bool = a.id in PEACH
	var width:=8.2 if high else 6.46
	var shade := "585353" if high else ("bb7865" if peach else "7f4940")
	var cap := 2.91
	b.box(Vector3(x,3.066,0),Vector3(4.56,.508,.37),shade)
	b.box(Vector3(x,cap,1.23),Vector3(width,.231,2.77),shade,false,0,Batch.PANEL)
	b.box(Vector3(x,cap+.175,1.277),Vector3(width+.146,.135,2.874),"b8bab7",false,0,Batch.METAL)
	b.box(Vector3(x,cap,2.681),Vector3(width-.04,.405,.149),"625350",false,0,Batch.PANEL)
	b.sign3d(a.name,Vector3(x,cap,2.779),.299,0.,"fff0c9")
	for s in [-1,1]:
		var pillar := Vector3(x+s*(width*.5-.325),cap*.5,2.08)
		b.box(pillar,Vector3(.446,cap,.563),shade,true,0,Batch.PANEL)
		b.box(pillar-Vector3.UP*1.2,Vector3(.511,.592,.624),"575253",false,0,Batch.GRANITE)
		var pos := Vector3(x+s*1.73,1.365,0)
		b.box(pos,Vector3(1.045,2.73,.184),"425667",true,0,Batch.GLASS)
		for j in [-.517,.517]:
			b.box(pos+Vector3(j,0,.097),Vector3(.089,2.787,.105),DARK,false,0,Batch.METAL)
		for y in [-1.242,-.198,.89,1.34]:
			d.box(pos+Vector3(0,y,.124),Vector3(1.08,.085,.112),SILVER,false,0,Batch.METAL)
		d.tube(pos+Vector3(-s*.386,-.624,.221),pos+Vector3(-s*.386,.046,.221),.034,"c9b597")
		b.box(Vector3(x+s*.935,2.766,1.483),Vector3(.612,.05,.24),"e6d9b6",false,0,Batch.LAMP)
	b.box(Vector3(x,.017,1.63),Vector3(width+.38,.034,3.34),"aba59a",false,0,Batch.GRANITE)
	b.box(Vector3(x,.04,1.04),Vector3(2.48,.017,1.712),"66342d",false,0,Batch.RUBBER)

# Heights and recesses are matched by Site.floor_parts for the playable storeys.
static func section(b,a,c:Vector3,w:float,yaw:float,door:bool):
	if a.id==X17 and c.z< -42.5:
		wall(b,_storeys(a,13),c,w,yaw,false)
	elif a.id==X17 and w>53. and absf(cos(yaw))<.1:
		wall(b,_storeys(a,13),Vector3(c.x,0,-37.3),10.6,yaw,false)
		wall(b,a,Vector3(c.x,0,-10.7),42.6,yaw,false)
	elif a.id==X19 and c.z>=27.9:
		wall(b,_storeys(a,1),c-Vector3.BACK*9.,w,yaw,false, false)
		wall(b,_storeys(a,a.levels-1),c+Vector3.UP*a.step,w,yaw,false)
		b.box(c+Vector3(0,a.step-.121,-4.5),Vector3(w,.272,9.2),"9a7662",true,0,Batch.PANEL)
		for row in 2:
			for j in 4:
				var p := c+Vector3(w*(j/3.-.5)*.943,a.step*.5,-.646-row*4.6)
				b.box(p,Vector3(.734,a.step,.86),"ba714e",true,0,Batch.FACE_BRICK)
				b.box(p-Vector3.UP*1.419,Vector3(.83,.489,.96),"6f5c57",false,0,Batch.GRANITE)
				b.box(p+Vector3.UP*1.37,Vector3(w/3.88,.468,.875),"a26040",false,0,Batch.PANEL)
		for j in 3:
			b.box(c+Vector3((j-1)*6.,a.step-.297,-4.4),Vector3(1.72,.061,.421),"ffebc5",false,0,Batch.LAMP)
	elif a.id==X19 and absf(sin(yaw))>.99 and c.z+w*.5>27.9:
		wall(b,a,c-Vector3.BACK*4.5,w-9.,yaw,false)
		wall(b,_storeys(a,a.levels-1),Vector3(c.x,a.step,23.5),9.,yaw,false)
	else:
		wall(b,a,c,w,yaw,door)

static func _storeys(a,count:int)->Dictionary:
	var short:Dictionary = a.duplicate()
	short.levels = count
	return short

static func north_span(b,a):
	var lower := _storeys(a,13)
	var y:float = a.step*13.
	for z in [-42.6,-32.]:
		wall(b,lower,Vector3(0,0,z),24.,PI if z< -40 else 0.,true)
	b.box(Vector3(0,y,-37.3),Vector3(a.w,.39,10.6),"967f72",true,0,Batch.CEMENT)
	for s in [-1,1]:
		wall(b,_storeys(a,2),Vector3(s*20.75,y,-32.),17.5,PI,false)
		b.box(Vector3(s*11.21,y+.39,-37.13),Vector3(.28,.66,10.5),"b3745e")
	# Grey corner study rooms project from tall bronze stair wells.
	for side in [-1,1]:
		var x:float = side*27.2
		var z := 10.6
		b.box(Vector3(x,24.96,z+.849),Vector3(5.46,49.9,.491),"bf6b46",false,0,Batch.FACE_BRICK)
		for k in [-1.,1.]:
			b.tube(Vector3(x+k*1.91,0,z+1.54),Vector3(x+k*1.91,y,z+1.54),.496,"d2c1a2",Batch.PANEL)
		for f in range(1,13):
			var pos := Vector3(x,(f+.5)*a.step,z+1.44)
			if f%4==0: continue
			b.box(pos,Vector3(4.84,a.step,2.19),"817e80",false,0,Batch.PANEL)
			for k in 3:
				b.box(pos+Vector3(k-1.52,.25,1.13),Vector3(.486,1.37,.14),"698595",false,0,Batch.WINDOW)
			b.box(pos+Vector3(1.68,.02,1.21),Vector3(1.438,2.085,.19),"638492",false,0,Batch.GLASS)
			b.box(pos+Vector3(side*2.46,.02,.39),Vector3(1.45,2.085,.19),"638492",false,side*PI*.5,Batch.GLASS)
		for j in 24:
			b.box(Vector3(x,1.52+j*.08,z+1.12),Vector3(4.64,.046,.125),"474547",false,0,Batch.METAL)

static func skywalk(b,a):
	# The west end of the southern arcade faces the small block across 求真路.
	var start := Vector3(-24.89,12.28,27.78)
	var stop := Vector3(-24.89,12.28,-255.12-a.pos.z)
	var length := stop.z-start.z
	var center := start.lerp(stop,.5)
	var steel := "5b6268"
	for s in [-1,1]:
		var base := start+Vector3(s*1.475,0,0)
		b.box(base+Vector3.BACK*(length*.5),Vector3(length,2.37,.122),"749096",false,s*PI*.5,Batch.GLASS)
		b.box(center+Vector3(0,1.25*s,0),Vector3(3.24,.192,length),"7a7976",false,0,Batch.METAL)
		for i in 9:
			var p := base+Vector3(s*.09,0,length*i/8.)
			b.box(p,Vector3(.137,2.59,.164),steel,false,0,Batch.METAL)
			if i<8:
				var dy := 1.19 if i%2==0 else -1.19
				b.beam(p+Vector3.UP*dy,p+Vector3(0,-dy,length/8.),.162,steel)
		for k in 3:
			var p := start+Vector3(s*1.52,6.,.35+k*.96)
			b.box(p,Vector3(.179,12.,.19),steel,false,0,Batch.METAL)
		for k in 5:
			var p := start+Vector3(s*1.52,k*2.22-12.,2.21)
			b.beam(p,p+Vector3(-3.04*s,2.22,0),.14,steel)
