extends RefCounted
const Dorms = preload("res://dorms.gd")
const Light = preload("res://lighting.gd")
const Batch = preload("res://batch.gd")
const Site = preload("res://site.gd")
const HALF_RUN = 3.5
const STAIR_Z = -3.22
const HALL = 1.72
const PLASTER = "ede9dd"
const METAL = "44606b"
const WOOD = "ba7946"
const TEAL = "247671"
const IVORY = "e3d3b8"
var active := {}
var container: Node3D
var places: Array

func _init(parent: Node3D, list: Array):
	container = parent
	places = list

# The shell is permanent. Instantiate neighbouring storeys before the player
# reaches a door or landing. A margin avoids churn near the streaming boundary.
func update(pos: Vector3):
	var needed := {}
	for a in places:
		var p := Site.local_pos(a,pos)
		var edge := maxf(absf(pos.x-a.x)-(a.d if absf(sin(a.turn))>.9 else a.w)*.5,
			absf(pos.z-a.z)-(a.w if absf(sin(a.turn))>.9 else a.d)*.5)
		if edge>44.: continue
		var current := clampi(roundi(p.y/a.step),0,a.levels-1)
		for level in range(maxi(0,current-1),mini(a.levels,current+2)):
			var key := Vector2i(a.id,level)
			# Doors show the ground floor from the approach. Upstairs rooms have
			# opaque street-facing glass and are only needed near the building.
			var range_m := 35. if level==0 else 11.
			if edge>range_m+(8. if active.has(key) else 0.): continue
			needed[key] = true
			if not active.has(key): active[key] = build_floor(container,a,level)
	for key in active.keys():
		if not needed.has(key):
			active[key].queue_free()
			active.erase(key)

static func build_floor(parent:Node3D,a:Dictionary,f:int) -> Node3D:
	var public_floor:=f+2 if a.id==244249227 else f+1
	var b := Batch.new(parent,a.name+" - "+str(public_floor)+"F",a.pos+Vector3.UP*(f*a.step),a.turn)
	var h: float = a.step
	if a.id==299166888:
		preload("res://lecture.gd").furnish(b,a,f)
		_stairs(b,h,f,a.levels)
		b.flush()
		return b.node
	var use:=Site.level_use(a,f)
	if a.id==299166909 and f>=3 and f<=7: b.node.set_meta("carpet",true)
	var left: float = -a.w*.5
	var num := 1
	if a.id==299166889 and f<13: _north_lounge(b,h)
	if a.id==244249228 and f>=9:
		preload("res://museum.gd").furnish(b,a,f)
	else:
		for part in Site.floor_parts(a,f):
			var right: float = part[0]
			var back: float = part[1]
			var front: float = part[2]
			if f==1 and a.id==244249227:
				_slab(b,left,-5.5,back,front)
				_slab(b,5.5,right,back,front)
				_slab(b,-5.5,5.5,back,STAIR_Z-1.17)
				_slab(b,-5.5,-HALF_RUN,STAIR_Z-1.17,STAIR_Z+1.17)
				_slab(b,HALF_RUN,5.5,STAIR_Z-1.17,STAIR_Z+1.17)
				_slab(b,-5.5,5.5,STAIR_Z+1.17,6.)
				_slab(b,-5.5,5.5,19.,front)
			elif f>0 and left < -HALF_RUN and right > HALF_RUN:
				_slab(b,left,-HALF_RUN,back,front)
				_slab(b,HALF_RUN,right,back,front)
				_slab(b,-HALF_RUN,HALF_RUN,back,STAIR_Z-1.17)
				_slab(b,-HALF_RUN,HALF_RUN,STAIR_Z+1.17,front)
			else:
				_slab(b,left,right,back,front)
			# Room partitions stop at footprint changes. The central six metres
			# either side of the entrance are reserved for the lobby and stairs.
			for interval in [[left,minf(right,-6.0)],[maxf(left,6.0),right]]:
				var length: float = interval[1]-interval[0]
				if length<2.5: continue
				var n := maxi(1,roundi(length/(4.8 if use=="宿舍" else 9.4)))
				var w := length/n
				for i in n:
					var x: float = interval[0]+w*(i+.5)
					for side in [-1,1]:
						var depth := (front if side>0 else -back) - HALL
						if a.id==299166889 and depth>30: depth = 31.8-HALL
						if depth < 2.2: continue
						_room(b,x,w,depth,h,side,use,public_floor*100+num,a.id)
						num += 1
					Light.fixture(b,Vector3(x,h-.43,0),Vector2(1.22,.514),1.21 if h>3.55 else .82)
					if w>7.64: Light.fixture(b,Vector3(x+w*.51,h-.43,0),Vector2(1.22,.514),.93)
			left = right
	_stairs(b,h,f,a.levels)
	for i in [-1,1]:
		b.box(Vector3(0,.027,i*1.407),Vector3(a.w-.51,.015,.136),"777168",false,0,Batch.POLISHED)
		for dx in [-1.,1.]:
			b.box(Vector3(dx*(a.w*.25+2.97),h-.338,i*1.253),Vector3(a.w*.5-6.09,.202,.843),"e8e5da",false,0,Batch.PLASTER)
			b.box(Vector3(dx*(a.w*.25+2.97),h-.342,i*.830),Vector3(a.w*.5-6.09,.078,.021),"6e6860")
		Light.fixture(b,Vector3(i*3.4,h-.347,1.6),Vector2(1.27,.585))
		Light.fixture(b,Vector3(i*3.4,h-.347,a.front-1.55),Vector2(1.27,.585),.79)
		if a.id==244249227 and f<2: continue
		for j in floori((a.front-3.)/4.2):
			Light.fixture(b,Vector3(i*3.4,h-.347,5.51+j*4.2),Vector2(1.27,.585),.95)
	preload("res://lobbies.gd").build(b,a,f,public_floor,use)
	if a.id==244249227: preload("res://library_hall.gd").furnish(b,a,f)
	b.flush()
	return b.node

static func _north_lounge(b,h:float):
	_slab(b,-12,12,-42.6,-32.)
	for side in [-1,1]:
		for i in 5:
			var x:float = side*(6.5+i*4.75)
			Light.fixture(b,Vector3(x,h-.33,-37.),Vector2(1.56,.58))
			_desk(b,Vector3(x,0,-34.23),"阅览室")
			_desk(b,Vector3(x,0,-40.27),"阅览室")

static func _slab(b,l:float,r:float,n:float,s:float):
	var carpet:bool = b.node.has_meta("carpet")
	b.box(Vector3((l+r)/2,-.101,(n+s)/2),Vector3(r-l,.24,s-n),"706961" if carpet else "ccc7b9",true,0,Batch.CARPET if carpet else Batch.PORCELAIN)

static func _stairs(b,h:float,f:int,count:int):
	var z := STAIR_Z
	if f<count-1:
		# The visible risers and the continuous walking plane share endpoints.
		var basis := Basis(Vector3.BACK,atan2(h,2*HALF_RUN))
		var size := Vector3(Vector2(2*HALF_RUN,h).length(),.18,2.28)
		var mid := Vector3(0,h*.5+.019,z)-basis.y*.09
		b.block(mid,size,"d2c9b7",true,basis,Batch.POLISHED)
		var steps := ceili(h/.17)
		for i in steps:
			var x := HALF_RUN*((i+.5)*2./steps-1.)
			var step_y:=h*(i+1)/steps
			b.box(Vector3(x,h*(i+.5)/steps,z),Vector3(7./steps,h/steps,2.24),"b5ab98",false,0,Batch.GRANITE)
			for dx in [.022,.056]:
				b.box(Vector3(x-3.5/steps+dx,step_y+.004,z),Vector3(.012,.009,2.189),"665e51",false,0,Batch.METAL)
		for edge in [z-1.135,z+1.135]:
			b.tube(Vector3(-HALF_RUN,.97,edge),Vector3(HALF_RUN,h+.97,edge),.082,"79513c",Batch.WOOD)
			b.tube(Vector3(-HALF_RUN,.797,edge),Vector3(HALF_RUN,h+.797,edge),.024,"9a9995")
			b.tube(Vector3(-HALF_RUN,.149,edge),Vector3(HALF_RUN,h+.149,edge),.035,"a7a39a")
			b.block(mid+basis.y*.7+Vector3.BACK*(edge-z),Vector3(size.x,1.16,.065),"",true,basis)
			for i in 15:
				b.box(Vector3(i*.5-HALF_RUN,h*i/14+.48,edge),Vector3(.046,.98,.046),METAL)
	if f>0:
		for edge in [z-1.16,z+1.16]:
			b.box(Vector3(0,.52,edge),Vector3(7,1.04,.08),"",true)
			b.box(Vector3(0,1.02,edge),Vector3(7,.08,.09),WOOD)
			for i in 15: b.box(Vector3(i*.5-HALF_RUN,.5,edge),Vector3(.052,1,.052),METAL)
		if f==count-1:
			b.box(Vector3(-3.5,.49,z),Vector3(.1,.99,2.3),METAL,true)

static func _room(b,x:float,w:float,d:float,h:float,s:int,use:String,number:int,building_id:int):
	if building_id==299166889 and s<0 and is_equal_approx(x,9.):
		preload("res://washroom.gd").furnish(b,x,w,d,h,number)
		return
	if use=="餐厅":
		preload("res://dining.gd").furnish(b,x,w,d,h,s,number)
		return
	preload("res://partitions.gd").room(b,x,w,d,h,s,use,number)
	if use=="展厅":
		preload("res://history_hall.gd").furnish(b,x,w,d,h,s,number)
		return
	var light_rows := maxi(1,roundi(d/4.5))
	for row in light_rows:
		var p:=Vector3(x,h-.328,s*(HALL+d*(row+.5)/light_rows))
		if w>6.01:
			for dx in [-1,1]: Light.fixture(b,p+Vector3.RIGHT*(w*.247*dx),Vector2(.516,1.365),1.22)
		else:
			Light.fixture(b,p,Vector2(1.238,.39),.93)
	if use=="宿舍":
		Dorms.furnish(b,x,w,d,h,s,number,building_id)
		return
	if d < 3.45 or w < 3.3: return
	var z := s*(HALL+d*.5)
	if use=="阅览室":
		for k in [-1,1]:
			for j in int(d/4):
				var c := Vector3(x+k*(w/2-.55),0,s*(HALL+2.2+j*4))
				b.box(c+Vector3.UP*1.18,Vector3(.69,2.36,3.52),WOOD,true)
				for shelf in 5:
					for col in 8:
						b.box(c+Vector3(-k*.17,.35+.43*shelf,-1.47+col*.42),Vector3(.5,.34,.35),["577382","b88743","883d32","447369"][(col+shelf)%4])
	if use in ["教室","实验室","办公室"]:
		preload("res://classrooms.gd").furnish(b,x,w,d,h,s,number,use)
		return
	# Keep a clear aisle on the door axis, including between the bookcases.
	var cols := maxi(1,floori((d-1.55)/2.21))
	for side in [-1,1]:
		var gap := 1.84 if use=="阅览室" else (.95 if side>0 else 1.5)
		for row in ceili(w/2):
			var dx:float = side*(1.25+row*1.37)
			if absf(dx)+gap>w/2: break
			for col in cols:
				var c := Vector3(x+dx-.2,0,s*(HALL+1.55+(col+.5)*(d-1.55)/cols))
				_desk(b,c,use)

static func _desk(b,c:Vector3,use:String):
	b.box(c+Vector3.UP*.77,Vector3(.65,.09,1.48),IVORY)
	b.box(c+Vector3(.2,.41,0),Vector3(1.07,.81,1.46),"",true)
	for k in [-1,1]:
		b.box(c+Vector3(0,.38,k*.65),Vector3(.46,.74,.063),METAL)
		b.box(c+Vector3(.56,.45,k*.37),Vector3(.41,.09,.46),"975534")
		b.box(c+Vector3(.75,.63,k*.37),Vector3(.055,.43,.46),"965436")
		b.box(c+Vector3(.56,.24,k*.37),Vector3(.08,.48,.32),METAL)
