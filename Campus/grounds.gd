extends RefCounted

const Batch = preload("res://batch.gd")
const Trees = preload("res://trees.gd")
const Props = preload("res://props.gd")
const Sports = preload("res://sports.gd")
const Site = preload("res://site.gd")
const MAIN = "ede6cb"
const PAVING = "cac6b7"
var rng := RandomNumberGenerator.new()
var grove := {}
var occupied := {}
var data: Dictionary
var prop
var paving

func build(parent:Node3D, map:Dictionary):
	data = map
	rng.seed = 195209
	prop = Batch.new(parent,"校园小品")
	paving = Batch.new(parent,"学院路")
	paving.box(Vector3(0,-.25,0),Vector3(3850,.5,3410),"bdbeb0",true,0,Batch.TILE)
	var field := Batch.new(parent,"东操场与西操场")
	Sports.build(field)
	field.flush(455)
	var west := Batch.new(parent,"西区")
	preload("res://west.gd").build(west)
	west.flush(445)
	_border()
	_square()
	_roads()
	preload("res://north_lane.gd").build(self)
	_gardens()
	_scenery()
	preload("res://junction.gd").build(prop,self)
	preload("res://campus_edges.gd").build(self)
	preload("res://west_housing.gd").grounds(self)
	paving.flush()
	prop.flush_tiles(100.,340.)
	_plant(parent)

func _border():
	var gates := [Vector2(525,4),Vector2(138,123),Vector2(140,-330),Vector2(352,-329),Vector2(-281,-322),Vector2(-521,-116),Vector2(-297,333)]
	for i in data.boundary.size():
		var start := Vector2(data.boundary[i-1][0],data.boundary[i-1][1])
		var finish := Vector2(data.boundary[i][0],data.boundary[i][1])
		var n := ceili(start.distance_to(finish)/4.)
		var length := start.distance_to(finish)/n
		var angle := -(finish-start).angle()
		for j in n:
			var p := start.lerp(finish,(j+.5)/n)
			var skip := false
			for g in gates:
				if p.distance_to(g) < (21 if g.x>520 else 7):
					skip = true
					break
			if skip: continue
			var pos := Vector3(p.x,0,p.y)
			prop.box(pos+Vector3.UP*.34,Vector3(length+.1,.68,.43),"9a8576",true,angle)
			prop.box(pos+Vector3.UP*1.34,Vector3(length,1.42,.11),"",true,angle)
			prop.box(pos+Vector3.UP*1.86,Vector3(length,.105,.17),"445253",false,angle)
			for k in 9:
				var offset := Vector3((k/9.-.5)*length,1.34,0).rotated(Vector3.UP,angle)
				prop.box(pos+offset,Vector3(.055,1.49,.055),"405356",false,angle)
			var col := pos + Vector3(-length/2,1.1,0).rotated(Vector3.UP,angle)
			prop.box(col,Vector3(.38,2.2,.42),"9f9282",false,angle)
			prop.box(col+Vector3.UP*1.1,Vector3(.48,.18,.5),MAIN,false,angle)
	for i in range(1,5):
		if i==2:continue
		var p: Vector2 = gates[i]
		for k in [-1,1]:
			for m in [6.,8.]:
				prop.box(Vector3(p.x+k*m,3.12,p.y),Vector3(1.05,6.24,2.85),"b9b2a6",true)
		prop.box(Vector3(p.x,6,p.y),Vector3(18.2,2,3.5),"868985")
		for k in [-1,1]:
			prop.sign3d("中 国 地 质 大 学",Vector3(p.x,6,p.y+k*1.8),1.16,0. if k>0 else PI,"ffcd72",true)
	preload("res://perimeter.gd").build(self)

func _square():
	preload("res://east_gate.gd").build(prop.node)
	# Two sites visible on one axis: the recessed gate apron and 冬旭广场.
	paving.box(Vector3(494,.012,4),Vector3(44,.042,14.6),"95918d",false,0,Batch.PAVEMENT)
	paving.box(Vector3(538.27,.016,4),Vector3(13.84,.038,55),"93918b",false,0,Batch.PAVEMENT)
	for s in [-1,1]:
		paving.box(Vector3(454,.033,4.5+s*12.1),Vector3(27.86,.07,21.46),"71984a",false,0,Batch.GRASS)
		_lawn(Vector3(454,.066,4.5+s*12.1),27.2,21.)
		paving.box(Vector3(454,.047,4.5+s*1.33),Vector3(27.75,.089,.15),"aaa79b",false,0,Batch.GRANITE)
		paving.box(Vector3(467.99,.045,4.5+s*11.2),Vector3(.198,.094,19.74),"bdbeb5",false,0,Batch.GRANITE)
		paving.box(Vector3(440.03,.048,4.5+s*11.2),Vector3(.192,.097,19.74),"bfbfb8",false,0,Batch.GRANITE)
		paving.box(Vector3(495,.027,4+s*10.28),Vector3(39.9,.081,6.0),"6e8d49",false,0,Batch.GRASS)
		_lawn(Vector3(495,.064,4+s*10.28),39.5,5.9)
		paving.box(Vector3(495,.047,4+s*7.20),Vector3(40,.096,.209),"b5b3ab",false,0,Batch.GRANITE)
		for j in 4:
			Props.bench(prop,Vector3(482+j*8.3,0,4+s*6.759),PI if s>0 else 0.)
			if j!=0: Props.lamp(prop,Vector3(479+j*9.4,0,4+s*8.6))
		for j in 7:
			_tree(Vector3(478+j*5.94,.02,4+s*rng.randf_range(9.2,11.4)),0,1.57)
			_tree(Vector3(477+j*6.14,.02,4+s*12.38),2 if j%3==0 else 0,1.08)
		for j in 6:
			_tree(Vector3(490+j*5.34,0,4+s*21.45),0,1.86)
			_tree(Vector3(512+j*.97,0,4+s*(20.3-j*.65)),2,1.17)
		for j in 39:
			_tree(Vector3(476.4+j*.994,.01,4+s*7.93),4,rng.randf_range(.61,.89))
		for j in 5:
			_tree(Vector3(442.6+j*5.7,.038,4+s*20.22),2,1.22)
			_tree(Vector3(442.2+j*5.69,.022,4+s*15.9),0,.59)
			_tree(Vector3(439+j*7.87,.02,4+s*(31.8+j*2.36)),0,1.48)
		for i in 29:
			_tree(Vector3(441+i*.945,.042,4+s*13.4),4,.98)
			_tree(Vector3(441+i*.945,.042,4+s*17.91),4,1.07)
		for j in 4:
			_tree(Vector3(430,0,4+s*(13.5+j*3.6)),2,1.11)
			_tree(Vector3(428,0,4+s*(13.6+j*3.3)),4,1.25)
		for x in [444.4,463.68]:
			Props.lamp(prop,Vector3(x,.064,4+s*9.81))
		# Wide tree belt on either side of the entrance to 学院路.
		for j in 5:
			_tree(Vector3(528.18,0,4+s*(22.1+5.7*j)),0,1.58)
			_tree(Vector3(532.5,0,4+s*(25.3+5.8*j)),0,1.55)
		for i in 8:
			_tree(Vector3(527.9,0,4+s*(20.44+i)),4)
		for j in 3:
			_tree(Vector3(493+j*10.6,.065,4+s*9.1),4,.81)
	paving.box(Vector3(454.2,.026,4.48),Vector3(27.8,.048,2.58),"c1bcb0",false,0,Batch.TILE)
	Props.statue(prop,Vector3(454.27,.01,4.47))

func _roads():
	preload("res://avenue.gd").new().build(self)
	for way in data.roads:
		if way.kind=="unclassified": continue
		var walk: bool = way.kind in ["path","footway","pedestrian","steps"]
		var width := 2.5 if walk else (5. if way.kind=="service" else 6.45)
		for i in range(1,way.points.size()):
			var p: Array = way.points[i-1]
			var q: Array = way.points[i]
			var start := Vector3(p[0],0,p[1])
			var end := Vector3(q[0],0,q[1])
			var length := start.distance_to(end)
			if length<.1: continue
			var dir := start.direction_to(end)
			var across := dir.cross(Vector3.UP)
			var mid := (start+end)/2
			var yaw := atan2(-dir.z,dir.x)
			if int(way.id)==437731462 and mid.x<235.:
				paving.box(mid+Vector3.UP*.014,Vector3(length+.18,.024,11.61),"b3a99a",false,yaw,Batch.PAVERS)
				paving.box(mid+Vector3.UP*.023,Vector3(length+.18,.022,7.93),"afaba4",false,yaw,Batch.CEMENT)
				paving.box(mid+Vector3.UP*.037,Vector3(length-.12,.006,.108),"ceb267",false,yaw,Batch.RUBBER)
				continue
			if walk:
				paving.box(mid+Vector3.UP*.005,Vector3(length+width,.015,width),"c9c6ba",false,yaw,Batch.TILE)
				continue
			paving.box(mid+Vector3.UP*.003,Vector3(length+width,.01,width+3.8),"a3a096",false,yaw,Batch.PAVERS)
			paving.box(mid+Vector3.UP*.013,Vector3(length+width*.88,.012,width),"8a8985",false,yaw,Batch.PAVEMENT)
			for side in [-1,1]:
				if length>4.8:
					paving.box(mid+across*side*(width*.5-.135)+Vector3.UP*.022,Vector3(length-.4,.006,.092),"d6ae5c",false,yaw,Batch.RUBBER)
				for j in int(length/8.8):
					var spot: Vector3 = start+dir*(4+j*8.8)+across*(width*.5+1.19)*side
					if not _clear(spot): continue
					_tree(spot,1 if j%9==2 else 0)
					paving.box(spot+Vector3.UP*.017,Vector3(1.42,.035,1.42),"9f8b6e",false,yaw,Batch.EARTH)

func _clear(p:Vector3) -> bool:
	if p.z< -314. and absf(p.x-140.48)<9.1:return false
	if p.x>164. and p.x<180. and absf(p.z+172.06)<2.1:return false
	if p.x>132. and p.x<206 and p.z> -269. and p.z< -256.: return false
	if p.x>337. and p.x<355. and absf(p.z+233.87)<7.25: return false
	if p.x> -467 and p.x< -402 and p.z> -78 and p.z< -24: return false
	if p.x>153 and p.x<382 and p.z>-107 and p.z<121: return false
	if absf(p.x-264.)<8.3 and p.z> -130. and p.z< -118.: return false
	if p.z> -110.5 and p.z< -106. and ((p.x>=52. and p.x<59.) or (p.x>=82. and p.x<85.)): return false
	if p.x>432 and p.x<469 and absf(p.z-4)<14: return false
	if p.x>435 and absf(p.z-4)<24: return false
	for a in data.buildings:
		if absf(p.x-a.x)>a.w*.65+10 or absf(p.z-a.z)>a.w*.65+10: continue
		var v := Site.local_pos(a,p)
		if absf(v.x) < a.w*.5+1.3 and absf(v.z) < a.d*.5+2: return false
		if a.open and absf(v.x)<7.6 and v.z>a.back-8 and v.z<a.front+8: return false
	return true

func _gardens():
	for area in data.areas:
		if int(area.id) in [437731457,437945145,437731467,437731466]: continue
		if area.kind not in ["park","garden","scrub"]: continue
		var c := Vector3(area.x,0,area.z)
		var yaw := deg_to_rad(area.deg)
		for s in [-1,1]:
			for k in [-1,1]:
				var piece := Vector3(area.w*.25*s,0,area.d*.25*k)
				_lawn(c+piece.rotated(Vector3.UP,yaw)+Vector3.UP*.011,area.w*.5-2,area.d*.5-2,yaw)
				paving.box(c+piece.rotated(Vector3.UP,yaw)+Vector3.UP*.002,Vector3(area.w*.5-2,.022,area.d*.5-2),"91b459",false,yaw,Batch.GRASS)
		for i in int(area.w*area.d/43):
			var x: float = rng.randf_range(-.48,.48)*area.w
			var z: float = rng.randf_range(-.48,.48)*area.d
			if absf(x)<2.35 or absf(z)<2.35: continue
			var spot := c+Vector3(x,0,z).rotated(Vector3.UP,yaw)
			if not _clear(spot): continue
			_tree(spot,rng.randi_range(0,2))
			for k in 4: _tree(spot+Vector3(sin(k)*1.64,0,cos(k)*1.64),4)
	# 淼园、磊园和夏日广场
	preload("res://gardens.gd").build(prop,paving,_tree)
	preload("res://campus_groves.gd").build(prop,paving,_tree)

	# 摇篮路街景
	preload("res://geology/exhibits.gd").build(self)

	for i in 14:
		var p := Vector3(229+i*5,0,-143)
		if absf(p.x-264)>6:
			_tree(p,1 if i%2 else 0)
			Props.bench(prop,p+Vector3(0,0,1.65),0)
	for a in data.places:
		if a.w<30: continue
		# 学9楼南侧紧贴摇篮路，楼前绿植收进人行道外侧的绿化带。
		var setback := 3.6 if a.id==312370921 else 5.6
		for k in [-1,1]:
			var c: Vector3 = a.pos+Vector3(k*(a.w*.5-4),-a.pos.y,a.front+setback).rotated(Vector3.UP,a.turn)
			if _clear(c) and _off_road(c):
				_tree(c,0,.91)
				for j in 4:
					_tree(c+Vector3(-j*k,0,.38).rotated(Vector3.UP,a.turn),4)

func _off_road(p:Vector3)->bool:
	for road in data.roads:
		var clearance:=6. if road.kind=="unclassified" else 3.7
		for i in range(1,road.points.size()):
			var a: Array=road.points[i-1]
			var b: Array=road.points[i]
			var nearest:=Geometry2D.get_closest_point_to_segment(Vector2(p.x,p.z),Vector2(a[0],a[1]),Vector2(b[0],b[1]))
			if nearest.distance_to(Vector2(p.x,p.z))<clearance:return false
	return true

func _scenery():
	for row in [[400,-109,0,"摇篮路"],[146,-124,0,"中北路"],[53,-187,0,"生活区"],[213,-261,0,"求真路"],[443,-55,PI/2,"教5楼"],[281,-135,0,"秋时广场"],[-3,-162,0,"夏日广场"],[499,-5,PI/2,"冬旭广场"]]:
		var pos := Vector3(row[0],0,row[1])
		prop.box(pos+Vector3.UP*1.28,Vector3(.12,2.56,.12),"546363",true)
		prop.box(pos+Vector3.UP*2.4,Vector3(2.67,.74,.16),"215c62",false,row[2])
		for s in [-1,1]:
			prop.sign3d(row[3],pos+Vector3(0,2.4,.083*s).rotated(Vector3.UP,row[2]),.39,row[2]+(PI if s<0 else 0.))

func _tree(p:Vector3,kind:int,scale_factor := 1.0):
	if kind<4:
		var cell := Vector2i(roundi(p.x/2.6),roundi(p.z/2.6))
		if occupied.has(cell): return
		occupied[cell] = true
		var diameter:float = [.41,.32,.36,.49][kind] * scale_factor
		prop.box(p+Vector3.UP*1.57,Vector3(diameter,3.14,diameter),"",true)
	if not grove.has(kind): grove[kind]=[]
	var yaw := rng.randf_range(-PI,PI)
	var size := scale_factor * rng.randf_range(.87,1.14)
	if kind==5:
		yaw = roundf(yaw/(PI*.5))*PI*.5
		size = scale_factor
	grove[kind].append(Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size),p))

func _lawn(center:Vector3,w:float,d:float,yaw:=0.):
	var nx := floori(w*.5)
	var nz := floori(d*.5)
	for x in nx:
		for z in nz:
			var pt := Vector3(1.-nx+x*2,0,1.-nz+z*2)
			_tree(center+pt.rotated(Vector3.UP,yaw),5)

func _plant(parent:Node3D):
	Trees.plant(parent,grove)

