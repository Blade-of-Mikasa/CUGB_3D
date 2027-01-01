extends RefCounted
const Batch = preload("res://batch.gd")
const Heritage=preload("res://heritage.gd")
const Academic = preload("res://academic.gd")
const Modern = preload("res://modern.gd")
const Residences = preload("res://residences.gd")
const Entries = preload("res://entries.gd")
const SLATE = "546273"

static func build(parent: Node, a: Dictionary):
	if a.kind == "grandstand": return
	if a.id==171762248:
		preload("res://gym.gd").build(parent,a)
		return
	if Modern.has(a.id):
		Modern.build(parent,a)
		return
	if a.id == 244249227:
		preload("res://library.gd").build(parent,a)
		return
	var b := Batch.new(parent,a.name if a.name else "院落",a.pos,a.turn)
	if not a.open:
		if a.id == 436059507:
			# The south-west notch clears the east wing of 教一.
			b.node.position = Vector3(494,0,-313.5)
			b.node.rotation.y = 0.
			var east:Dictionary = a.duplicate()
			east.w = 48.8
			east.d = 34.0
			_background(b,east)
			var wing := Batch.new(parent,"海业楼西翼",Vector3(459.85,0,-321.1))
			east.w = 20.9
			east.d = 17.3
			east.name = ""
			_background(wing,east)
			wing.flush(460)
		else:
			_background(b,a)
		b.flush(460)
		return
	var left: float = -a.w/2
	var previous: Array = []
	var height: float = a.levels * a.step
	for part in a.parts:
		var right: float = part[0]
		var span: float = right-left
		var mid: float = (left+right)/2
		Entries.podium(b,a,mid,span,part[1],part[2])
		for side in [-1,1]:
			var z: float = part[1 if side < 0 else 2]
			var door: bool = left < -2 and right > 2
			_wall(b,a,Vector3(mid,0,z),span,0. if side>0 else PI,door)
			if not previous.is_empty():
				var old: float = previous[1 if side<0 else 2]
				if absf(old-z) > .2:
					var inner:float = -32. if a.id==299166889 else minf(old,z)
					var outer:float = maxf(old,z)
					_wall(b,a,Vector3(left,0,(inner+outer)/2),outer-inner,signf((old-z)*side)*PI/2,false)
		if previous.is_empty():
			_wall(b,a,Vector3(left,0,(part[1]+part[2])/2.0),part[2]-part[1],-PI/2,false)
		if part == a.parts.back():
			_wall(b,a,Vector3(right,0,(part[1]+part[2])/2.0),part[2]-part[1],PI/2,false)
		var roof_end:float = maxf(part[1],-32.) if a.id==299166889 else part[1]
		b.box(Vector3(mid,height,(roof_end+part[2])/2.0),Vector3(span,.4,part[2]-roof_end),"99988f",true,0,Batch.CEMENT)
		previous = part
		left = right
	b.box(Vector3(0,height+.98,0),Vector3(minf(13,a.w*.5),1.8,5),"b1b2a9")
	b.box(Vector3(0,height+1.96,0),Vector3(minf(13,a.w*.5)+.35,.2,5.3),SLATE)
	if a.id == 299166889:
		Residences.north_span(b,a)
		b.box(Vector3(0,.001,-20),Vector3(23,.042,22),"d3c7ad",false,0,Batch.TILE)
		for x in [-7,7]:
			b.box(Vector3(x,.36,-20),Vector3(5.2,.72,10),"9c725e",true)
			b.box(Vector3(x,.81,-20),Vector3(4.9,.38,9.7),"81a458")
	if a.id == 244249222: Residences.skywalk(b,a)
	if Academic.has(a.id): Academic.roof(b,a,height)
	elif a.use!="宿舍" and a.id!=627109330: Heritage.roof(b,a,height)

	b.flush(520)

# Local +Z always points outwards. The thin solid collider spans the window bays.
static func _wall(b, a, center: Vector3, width: float, yaw: float, entrance: bool):
	if a.id==627109330:
		preload("res://dining.gd").wall(b,a,center,width,yaw,entrance)
		return
	if a.use=="宿舍":
		Residences.section(b,a,center,width,yaw,entrance)
		return
	if Academic.has(a.id):
		Academic.wall(b,a,center,width,yaw,entrance)
		return
	Heritage.wall(b,a,center,width,yaw,entrance)

static func _background(b, a: Dictionary):
	if preload("res://west_housing.gd").facade(b,a):return
	var w: float = a.w*.98
	var d: float = a.d*.97
	var h: float = 3.25 * a.levels
	var color: String = ["c59475","d7bb9d","cdb196","b78570","d7c5a8"][a.id%5]
	b.box(Vector3(0,h/2,0),Vector3(w,h,d),color,true,0,Batch.BRICK)
	b.box(Vector3(0,h+.18,0),Vector3(w+.8,.46,d+.75),"818986")
	for side in [-1,1]:
		for floor in a.levels:
			for axis in [0,1]:
				var span: float = w if axis==0 else d
				var count := maxi(1,roundi(span/4.3))
				var yaw: float = axis*PI/2
				var plane: float = (d if axis==0 else w)*side/2
				for i in count:
					var loc := Vector3(span*((i+.5)/count-.5),floor*3.25+1.82,plane).rotated(Vector3.UP,yaw)
					b.box(loc,Vector3(span/count*.62,1.93,.13),"56768a",false,yaw+(PI if side<0 else 0.),Batch.WINDOW)
		b.box(Vector3(0,1.42,side*d*.5),Vector3(minf(w*.6,4),2.84,.27),SLATE)
		if a.name:
			b.sign3d(a.name,Vector3(0,h-.98,side*(d*.5+.22)),minf(1.5,w/(a.name.length()+1)),0. if side>0 else PI,"fff2d6",true)
