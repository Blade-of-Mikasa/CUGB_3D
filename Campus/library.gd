extends RefCounted
## 秋时广场南向立面。浅弧带窗独立于下部平面玻璃，梯段和平台逐段碰撞。
const Batch = preload("res://batch.gd")
const Entries = preload("res://entries.gd")
const WALL = "d6cfc5"
const STONE = "665753"
const METAL = "495456"
const CURTAIN = "619296"
const HALF = 10.55
const STAIRS = 8.13
const RUN = 3.38
const LANDING = 1.60

static func build(parent:Node3D,a):
	var shell := Batch.new(parent,a.name,a.pos,a.turn)
	var height:float = a.levels*a.step
	var half:float = a.w*.5
	Entries.podium(shell,a,0.,a.w,-a.d*.5,a.d*.5)
	shell.box(Vector3(0,height,0),Vector3(a.w,.39,a.d),"a6a29b",true,0,Batch.CEMENT)
	var front := Batch.new(shell.node,"南向大阶梯",Vector3(0,0,a.front))
	_glass(front,a)
	_steps(front,a.pos.y)
	for s in [-1,1]:
		var dx:float = s*(HALF+half)*.5
		var wing := Batch.new(front.node,"阅览室通窗",Vector3(dx,0,1.12))
		_bays(wing,a,half-HALF,8)
		wing.box(Vector3(-s*((half-HALF)*.5-.15),height*.5,-.52),Vector3(.47,height,1.51),WALL,false,0,Batch.PANEL)
		wing.flush(480.)
		var side := Batch.new(shell.node,"侧翼",Vector3(s*half,0,.52),s*PI*.5)
		_bays(side,a,a.d+1.14,17)
		side.flush(480.)
		_banking(front,s,a.pos.y)
		var back := Batch.new(shell.node,"北侧",Vector3(s*(half+2.53)*.5,0,a.back),PI)
		_bays(back,a,half-2.53,11)
		back.flush(480.)
		for j in 3:
			shell.box(Vector3(s*19.4,height+.69,-7.+j*4.8),Vector3(5.2,1.36,4.),"8b9596",false,0,Batch.PANEL)
			shell.box(Vector3(s*19.4,height+1.39,-7.+j*4.8),Vector3(5.31,.12,4.1),"706c69")
	shell.box(Vector3(0,(height+2.95)*.5,a.back),Vector3(5.1,height-2.95,.37),WALL,true,0,Batch.PANEL)
	for j in range(1,a.levels):
		shell.box(Vector3(0,a.step*j+2.,a.back-.26),Vector3(4.52,2.58,.2),CURTAIN,false,PI,Batch.WINDOW)
	shell.box(Vector3(0,3.26,a.back-1.6),Vector3(6.9,.38,3.56),STONE)
	Entries.approach(shell,a,a.back,-1,6.4,2.6)
	# Skylight ribs and roof parapets.
	shell.box(Vector3(0,height+.39,.1),Vector3(14,.52,23.),"6c8082",false,0,Batch.METAL)
	for k in range(-5,6):
		shell.box(Vector3(k*1.36,height+.72,.1),Vector3(.091,.28,23.),"acb4b5")
	shell.flush(490.)
	front.flush(500.)

static func _bays(b,a,width:float,count:int):
	var height:float=a.levels*a.step
	var pitch := width/count
	var opening := pitch*.551
	var gap := (pitch-opening)*.5
	b.box(Vector3(0,height*.5,0),Vector3(width,height,.55),"",true)
	b.box(Vector3(0,height+.25,0),Vector3(width+.2,.94,.76),WALL,false,0,Batch.PANEL)
	b.box(Vector3(0,height+.746,0),Vector3(width+.32,.093,.865),"97958d",false,0,Batch.METAL)
	b.box(Vector3(0,-a.pos.y*.5,.021),Vector3(width,a.pos.y+.07,.72),STONE,false,0,Batch.GRANITE)
	b.box(Vector3(0,.024,.116),Vector3(width,.22,.812),"554947",false,0,Batch.POLISHED)
	for j in count:
		var x := pitch*(j+.5-count*.5)
		for s in [-1,1]:
			b.box(Vector3(x+s*(pitch-gap)*.5,height*.5,0),Vector3(gap,height,.617),WALL,false,0,Batch.PANEL)
		if j%2==0 or j==count-1:
			var seam := x+pitch*.5
			b.box(Vector3(seam,height*.5,.355),Vector3(.112,height+.75,.095),"999189",false,0,Batch.PANEL)
			b.box(Vector3(seam-.102,height*.5,.353),Vector3(.071,height+.65,.126),WALL)
		for f in a.levels:
			var y:float = f*a.step
			b.box(Vector3(x,y+.443,0),Vector3(opening,.886,.61),WALL,false,0,Batch.PANEL)
			b.box(Vector3(x,y+a.step-.493,0),Vector3(opening,.992,.61),WALL,false,0,Batch.PANEL)
			b.box(Vector3(x,y+a.step*.5-.052,-.154),Vector3(opening,a.step-1.844,.088),"537483",false,0,Batch.WINDOW)
			b.box(Vector3(x,y+.851,.149),Vector3(opening+.203,.149,.633),"dfd8c8",false,0,Batch.GRANITE)
			b.box(Vector3(x,y+a.step-1.04,.248),Vector3(opening+.13,.145,.242),"bcb5ad")
			b.box(Vector3(x,y+a.step-1.57,-.063),Vector3(opening,.069,.154),METAL,false,0,Batch.METAL)
		if j%3==1:
			b.box(Vector3(x,-1.48,.402),Vector3(opening,1.62,.135),"3f505c",false,0,Batch.WINDOW)
			b.box(Vector3(x,-2.35,.395),Vector3(opening+.2,.18,.39),"574e48")

static func _glass(b,a):
	var h:float = a.levels*a.step
	var top:float = h-4.97
	for s in [-1,1]:
		b.box(Vector3(s*(HALF+1.615)*.5,top*.5,-.04),Vector3(HALF-1.615,top,.38),"",true)
		for k in [3.69,7.38]:
			var col_h:float = top if k<4 else 8.06
			b.box(Vector3(k*s,col_h*.5,.373),Vector3(.863,col_h,.694),"67514d",false,0,Batch.GRANITE)
	b.box(Vector3(0,3.69,.264),Vector3(HALF*2,.782,.73),"685650",false,0,Batch.GRANITE)
	b.box(Vector3(0,(h+2.78)*.5,-.023),Vector3(3.25,h-2.78,.29),"",true)
	b.box(Vector3(0,3.03,.026),Vector3(6.86,.586,.53),"564b46",false,0,Batch.METAL)
	var stride := HALF/12.
	for i in range(-12,12):
		var x := stride*(i+.5)
		var y := 3.55 if absf(x)<1.76 else 0.
		b.box(Vector3(x,(y+top)*.5,.12),Vector3(stride+.01,top-y,.068),CURTAIN,false,0,Batch.GLASS)
		b.box(Vector3(x-stride*.5,(y+top)*.5,.185),Vector3(.057,top-y,.118),METAL,false,0,Batch.METAL)
		if i%4==1:
			for yy in [5.32,9.30]:
				b.box(Vector3(x,yy,.22),Vector3(stride*.88,.947,.05),"324650",false,0,Batch.WINDOW)
	for r in range(1,12):
		var y := r*top/12.
		if y<3.1:
			for s in [-1,1]:
				b.box(Vector3(s*6.23,y,.184),Vector3(8.62,.053,.103),METAL,false,0,Batch.METAL)
		else:
			b.box(Vector3(0,y,.183),Vector3(HALF*2,.06,.13),METAL,false,0,Batch.METAL)
	# Bow window above the lobby. Only the top ribbon projects beyond the columns.
	for i in range(-12,12):
		var x := stride*(i+.5)
		var z := 3.36-2.41*pow(x/HALF,2)
		var yaw := atan(4.82*x/(HALF*HALF))
		var width := stride/cos(yaw)+.009
		var out := Vector3.BACK.rotated(Vector3.UP,yaw)
		var across := Vector3.RIGHT.rotated(Vector3.UP,yaw)
		var center := Vector3(x,top+2.85,z)
		b.box(center,Vector3(width,3.08,.155),"628c9d",false,yaw,Batch.GLASS)
		b.box(center-across*width*.5+out*.094,Vector3(.057,3.147,.112),METAL,false,yaw,Batch.METAL)
		b.box(center+Vector3.UP*.512+out*.087,Vector3(width,.061,.094),METAL,false,yaw,Batch.METAL)
		for s in [-1,1]:
			var band:Vector3 = center+Vector3.UP*(s*2.226)
			b.box(band,Vector3(width+.037,1.384,.292),WALL,false,yaw,Batch.PANEL)
			b.box(band+Vector3.UP*(s*.72),Vector3(width+.033,.104,.43),"b3ada3",false,yaw,Batch.METAL)
			b.box(Vector3(x,band.y-s*.559,z*.5),Vector3(stride+.035,.151,z+.317),WALL,false,0,Batch.PANEL)
		if i%3==0:
			b.box(Vector3(x,top+3.,-1.02),Vector3(.75,5.78,1.82),WALL)
	for i in 3:
		var x := (i-1)*4.42
		var z := 3.55-2.41*pow(x/HALF,2)
		var yaw := atan(4.82*x/(HALF*HALF))
		b.sign3d("图书馆"[i],Vector3(x,top+5.11,z),1.15,yaw,"bc8736",true)
	# Frames around an open pair of outer doors.
	for s in [-1,1]:
		var x:float=s*1.65
		b.tube(Vector3(x,0,.43),Vector3(x,2.86,.43),.144,"acaa9a")
		b.box(Vector3(s*2.36,1.356,.419),Vector3(1.326,2.74,.098),"455558",false,0,Batch.GLASS)
		for row in [.106,1.11,2.63]:
			b.box(Vector3(s*2.36,row,.526),Vector3(1.446,.072,.086),"aca596",false,0,Batch.METAL)
		b.tube(Vector3(s*1.857,.68,.6),Vector3(s*1.857,1.87,.6),.039,"c4af75")
	b.box(Vector3(0,2.834,.50),Vector3(6.4,.26,1.081),"3a3b39",false,0,Batch.METAL)
	b.box(Vector3(0,.023,1.46),Vector3(5.87,.013,1.77),"493d36",false,0,Batch.RUBBER)

static func _steps(b,rise:float):
	var y := .019
	var depth := 3.04
	var z := depth
	_deck(b,0.,depth,y,HALF*2.,rise)
	_flight(b,z,y,3,1.08,rise-3.,9.8,rise)
	z += 1.08
	y -= rise-3.
	_deck(b,z,1.67,y,STAIRS*2.+.55,rise)
	z += 1.67
	for j in 2:
		_flight(b,z,y,10,RUN,1.5,STAIRS,rise)
		z += RUN
		y -= 1.50
		if j==0:
			_deck(b,z,LANDING,y,STAIRS*2.+.01,rise)
			for s in [-1,1]:
				var p := Vector3(s*(STAIRS+.19),y,z)
				b.box(p+Vector3(0,-.42,LANDING*.5),Vector3(.42,2.343,LANDING+.03),STONE,true,0,Batch.POLISHED)
				b.tube(p+Vector3.UP*.99,p+Vector3(0,.99,LANDING),.078,"b3afad")
			z+=LANDING
	for s in [-1,1]:
		var p := Vector3(s*(STAIRS+.193),.019-(rise-3.),4.02)
		b.box(p+Vector3(0,.37,.85),Vector3(.39,.74,1.822),STONE,true,0,Batch.POLISHED)
		b.tube(p+Vector3.UP*.99,p+Vector3(0,.99,1.82),.078,"babdc1")
		p = Vector3(s*4.64,-rise+.042,z+.71)
		for k in 4: b.box(p+Vector3(.0,.0,k*.091),Vector3(7.14,.027,.037),"b3a685",false,0,Batch.PANEL)

static func _deck(b,z:float,depth:float,y:float,width:float,rise:float):
	var height := y+rise+.03
	b.box(Vector3(0,y-height*.5,z+depth*.5),Vector3(width,height,depth+.004),"b6ab9a",true,0,Batch.GRANITE)
	b.box(Vector3(0,y-.019,z+depth-.031),Vector3(width+.023,.045,.082),"e3d8bd",false,0,Batch.PANEL)

static func _flight(b,z:float,y:float,n:int,run:float,drop:float,half:float,rise:float):
	var angle := atan2(drop,run)
	var slope := Basis(Vector3.RIGHT,angle)
	var length := Vector2(run,drop).length()
	var at := Vector3(0,y-drop*.5,z+run*.5)
	b.block(at-slope.y*.081,Vector3(half*2.,.162,length),"",true,slope)
	for j in n:
		var level := y-drop*(j+1)/n
		var height := level+rise+.04
		var t := z+run*(j+.5)/n
		b.box(Vector3(0,level-height*.5,t),Vector3(half*2.,height,run/n+.002),"b4a99a",false,0,Batch.GRANITE)
		b.box(Vector3(0,level-.016,t+.5*run/n-.01),Vector3(half*2.,.042,.036),"857768",false,0,Batch.METAL)
		if n<4: continue
		for s in [-1,1]:
			b.box(Vector3(s*(half+.2),level-height*.5+.291,t),Vector3(.422,height+.706,run/n+.001),STONE,false,0,Batch.POLISHED)
	if n<4:return
	for s in [-1,1]:
		var x:float = s*(half+.194)
		b.block(at+Vector3(x,.631,0),Vector3(.45,.192,length+.043),"665c57",true,slope,Batch.GRANITE)
		var start := Vector3(x,y+.986,z)
		var end := Vector3(x,y-drop+.986,z+run)
		b.tube(start,end,.08,"d7d7d3")
		for j in 5:
			var p := start.lerp(end,j*.25)
			b.tube(p-Vector3.UP*.30,p,.042,"93918a")

static func _banking(b,s:int,rise:float):
	var x := s*12.18
	var front := 5.01
	# Retail façades under the main landing are decorative. Entry is above.
	b.box(Vector3(x,-rise*.5,2.54),Vector3(7.44,rise,4.94),"564d4b",true,0,Batch.POLISHED)
	for j in [-1,1]:
		var p := Vector3(x+j*.584,-rise+1.12,front+.039)
		b.box(p,Vector3(1.113,2.3,.093),"2e464e",false,0,Batch.GLASS)
		b.box(p+Vector3(j*.536,0,.113),Vector3(.096,2.27,.18),"abada9",false,0,Batch.METAL)
		b.tube(p+Vector3(-j*.424,-.33,.195),p+Vector3(-j*.424,.398,.195),.036,"cbcac1")
	b.box(Vector3(x,-rise+1.13,front+.154),Vector3(.111,2.32,.124),"acafab",false,0,Batch.METAL)
	b.box(Vector3(x,-rise+2.577,front+.35),Vector3(3.91,.171,1.34),"535250",false,0,Batch.METAL)
	b.box(Vector3(x,-.451,front+.339),Vector3(5.88,.723,.251),"196b67")
	b.sign3d("中国农业银行" if s==1 else "24h   自助银行",Vector3(x,-.452,front+.486),.39)
	for i in 11: b.box(Vector3(x+s*2.23,-1.81+.062*i,front+.07),Vector3(1.00,.047,.14),"888480",false,0,Batch.METAL)
	b.box(Vector3(x,-rise+.012,front+3.57),Vector3(3.31,.066,7.16),"b5b3aa",false,0,Batch.TILE)
