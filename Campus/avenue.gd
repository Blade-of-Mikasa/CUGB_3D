extends RefCounted
## Tree-lined streets. The planting strip counts toward the footpath width.
const Batch = preload("res://batch.gd")
const Props = preload("res://props.gd")
const HALF := 4.20
const WALK := 3.55
const KERB := .111
const TOP := .105
const VERGE := HALF + WALK
var rng := RandomNumberGenerator.new()
var foot
var small
var g
var junctions := {}

func build(grounds):
	g = grounds
	rng.seed = 195210
	foot = Batch.new(g.prop.node,"路面与步道")
	small = Batch.new(g.prop.node,"路缘与树池")
	for way in g.data.roads:
		if way.kind not in ["residential","service","unclassified"]: continue
		for i in way.points.size():
			var p := _point(way.points[i])
			if not junctions.has(p): junctions[p]=[]
			for j in [i-1,i+1]:
				if j>=0 and j<way.points.size():
					junctions[p].append([p.direction_to(_point(way.points[j])),way.kind])
	for way in g.data.roads:
		if way.kind!="unclassified": continue
		var distance := 0.
		for i in range(1,way.points.size()):
			var p := _point(way.points[i-1])
			var q := _point(way.points[i])
			if p.distance_squared_to(q)<.04: continue
			_segment(p,q,distance)
			distance += p.distance_to(q)
	foot.flush_tiles(76.,428.)
	small.flush_tiles(28.,79.,false)

func _point(p:Array)->Vector3:
	return Vector3(p[0],0,p[1])

func _setback(point:Vector3,across:Vector3)->float:
	var result := 0.
	for other in junctions[point]:
		var dot:float = other[0].dot(across)
		if dot<.275: continue
		var radius := 4.79 if other[1]=="unclassified" else 3.68
		result = maxf(result,minf(8.,radius/dot))
	return result

func _segment(p:Vector3,q:Vector3,distance:float):
	var span := p.distance_to(q)
	var dir := p.direction_to(q)
	var normal := dir.cross(Vector3.UP)
	var yaw := atan2(-dir.z,dir.x)
	var ext := 4.4 if junctions[p].size()>2 else .2
	var end := 4.4 if junctions[q].size()>2 else .2
	var mid := (p+q)*.5 + dir*(end-ext)*.5
	foot.box(mid+Vector3.UP*.011,Vector3(span+ext+end,.028,HALF*2.),"8c8c88",false,yaw,Batch.PAVEMENT)
	var stripe := fposmod(1.5-distance,6.)
	while stripe<span:
		foot.box(p+dir*stripe+Vector3.UP*.028,Vector3(2.83,.006,.118),"e5bf69",false,yaw,Batch.RUBBER)
		stripe += 6.
	for s in [-1.,1.]:
		var across:Vector3 = normal*s
		var start := _setback(p,across)
		var stop := span-_setback(q,across)
		var length := stop-start
		if length<.52: continue
		var base := p+dir*((start+stop)*.5)
		var edge := base+across*HALF
		foot.box(edge+across*WALK*.5+Vector3.UP*.045,Vector3(length+.02,.12,WALK),"85847e",false,yaw,Batch.PAVERS)
		# Keep both pavement edges walkable at shallow and oblique approach angles.
		foot.box(edge+across*WALK*.5+Vector3.UP*.021,Vector3(length+.1,.056,WALK+.10),"",true,yaw)
		foot.box(edge+across*WALK*.5+Vector3.UP*.042,Vector3(length-.16,.115,WALK-.22),"",true,yaw)
		foot.box(edge+across*.077+Vector3.UP*.055,Vector3(length,.113,.166),"c5c2b8",false,yaw,Batch.GRANITE)
		foot.box(edge-across*.12+Vector3.UP*.029,Vector3(length,.009,.087),"dfd6a6",false,yaw,Batch.RUBBER)
		foot.box(edge+across*(WALK-.08)+Vector3.UP*.057,Vector3(length,.12,.16),"bab6ae",false,yaw,Batch.GRANITE)
		for k in int(length/1.16):
			var joint := edge+dir*(k*1.16-length*.5+.42)
			small.box(joint+across*.074+Vector3.UP*.057,Vector3(.012,.115,.17),"5e5b52",false,yaw)
		var i := ceili((distance+start+.72)/6.25)
		var x := i*6.25-distance
		while x<stop-1.03:
			var spot := p+dir*x+across*(HALF+.96)
			if g._clear(spot):
				g._tree(spot,3,1.04)
				_pit(spot,dir,across,yaw)
				if i%4==2 and x<stop-2.68 and g._clear(spot+dir*2.54):
					_lamp(spot+dir*2.54,across,yaw)
					if i%8==2: _bin(spot+dir*3.56,dir,across,yaw)
				if i%5==3: _drain(spot-across*1.29+dir*.34,dir,yaw)
			i += 1
			x += 6.25

func _pit(at:Vector3,along:Vector3,out:Vector3,yaw:float):
	var p := at + Vector3.UP*(TOP+.003)
	foot.box(p,Vector3(1.35,.009,1.35),"9a805a",false,yaw,Batch.EARTH)
	for s in [-1,1]:
		small.box(p+out*(s*.702),Vector3(1.46,.055,.071),"968e81",false,yaw,Batch.CEMENT)
		small.box(p+along*(s*.702),Vector3(.071,.055,1.35),"aaa79b",false,yaw,Batch.CEMENT)
	for j in 18:
		var r := rng.randf_range(.39,.67)
		var theta := TAU*rng.randf()
		var gravel := p + along*cos(theta)*r + out*sin(theta)*r
		small.box(gravel+Vector3.UP*.018,Vector3(.068,.042,.075),["a69d88","76695d","c8bca6"][j%3],false,theta,Batch.CEMENT)
	for j in 5:
		var leaf := p+along*rng.randf_range(-2.9,2.9)+out*rng.randf_range(-.83,2.5)
		small.box(leaf+Vector3.UP*.013,Vector3(.064,.005,.028),"baa14e" if j%2 else "746435",false,rng.randf()*PI)

func _lamp(at:Vector3,across:Vector3,yaw:float):
	var foot_point := at + Vector3.UP*TOP
	foot.box(foot_point+Vector3.UP*1.3,Vector3(.19,2.6,.19),"",true)
	foot.tube(foot_point,foot_point+Vector3.UP*.16,.42,"393e43")
	foot.tube(foot_point+Vector3.UP*.16,foot_point+Vector3.UP*.74,.255,"565954")
	foot.tube(foot_point+Vector3.UP*.65,foot_point+Vector3.UP*5.84,.141,"a4a9ab")
	var corner := foot_point+Vector3.UP*5.84
	var last := corner
	for i in range(1,9):
		var a := i*PI/16.
		var pos := corner + Vector3.UP*(1.515*sin(a))-across*(1.-cos(a))*1.515
		foot.tube(last,pos,.095,"a4a9ab")
		last=pos
	foot.box(last-across*.22,Vector3(.37,.12,.82),"787d81",false,yaw,Batch.METAL)
	foot.box(last-across*.26-Vector3.UP*.064,Vector3(.305,.023,.632),"d3d5ce",false,yaw,Batch.LANTERN)
	preload("res://atmosphere.gd").lamp(foot.node,last-across*.26-Vector3.UP*.128,21.6,16.7,"ffe2b0",Vector3.DOWN-across*.16)

func _bin(at:Vector3,dir:Vector3,across:Vector3,yaw:float):
	for s in [-1.,1.]:
		var p:Vector3 = at + dir*(s*.274)+Vector3.UP*TOP
		foot.box(p+Vector3.UP*.403,Vector3(.517,.775,.443),"393836",true,yaw,Batch.METAL)
		for k in 7:
			var slat := p+dir*((k-3)*.064)
			for n in [-1,1]:
				small.box(slat+across*(n*.23)+Vector3.UP*.428,Vector3(.051,.611,.026),"995531",false,yaw,Batch.WOOD)
		foot.box(p+Vector3.UP*.80,Vector3(.548,.095,.52),"4f5854",false,yaw,Batch.METAL)
		foot.box(p+Vector3.UP*.852,Vector3(.39,.016,.27),"1b1d1e",false,yaw)
	foot.box(at+Vector3.UP*1.122,Vector3(1.16,.063,.543),"576265",false,yaw,Batch.METAL)
	foot.box(at+Vector3.UP*.69,Vector3(.066,.88,.515),"494b4a",false,yaw,Batch.METAL)

func _drain(at:Vector3,dir:Vector3,yaw:float):
	small.box(at+Vector3.UP*.031,Vector3(.725,.014,.38),"393b37",false,yaw,Batch.METAL)
	for i in 11:
		small.box(at+Vector3.UP*.041+dir*((i-5)*.06),Vector3(.032,.009,.321),"1e2021",false,yaw)
