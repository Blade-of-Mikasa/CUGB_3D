extends RefCounted
## 西区住宅、学校和沿街配楼的外观。保持开放楼宇独立的入口、楼层和室内加载逻辑。
const B = preload("res://batch.gd")
const Props = preload("res://props.gd")
const Parked = preload("res://parked.gd")
const NORTH_FLATS = 658096480
# 依据校方平面图中的相邻关系标注；经改造的西北工地区域不沿用旧楼号。
const HOUSING = {
	658096481:"眷25楼", 658096482:"眷26楼", 658096483:"眷27楼", NORTH_FLATS:"眷29楼",
	1046049741:"眷33楼", 1046049742:"眷34楼", 1046049743:"眷37楼",
	658100011:"眷39楼", 658100012:"眷40楼"
}
const STONE = "888176"
const LIGHT = "dcd8cb"
const IRON = "515c61"
const GLASS = ["506370","687c86","5a7282","637a84","798585","687580","546776"]
const FINISHES = [
	["d7c8af","945e4b","b6a38c"],
	["c5b199","975449","b9ab96"],
	["c8c2b2","ac7561","a5a398"],
	["c9ac86","82614e","b29075"],
	["c7baa2","964938","cbb9a5"]
]

# 将 OSM 折线按本地坐标近似为正交开间，保留转角、凹进的院落和车道。
# 每一段依次给出 X 右边界、Z 北边界、Z 南边界。相邻边界的小台阶合并。
const PLANS = {
	1474758830: [[10.1,-15.6,15.6],[18.2,-15.6,2.6]],
	1474758833: [[-9.,-14.4,3.6],[7.4,-14.4,14.4],[15.,-14.4,3.6]],
	1474758834: [[-11.2,-14.1,3.5],[11.3,-14.1,14.1],[17.9,-14.1,11.8]],
	658100011: [[18.3,-14.7,5.4],[36.6,-14.7,14.7]],
	1046049739: [[-20.2,-3.7,8.2],[32.6,-8.2,4.]],
	658100019: [[-20.2,-3.7,8.2],[32.6,-8.2,4.]],
	1046049737: [[-20.2,-3.7,8.2],[32.6,-8.2,4.]],
	1046049751: [[-15.9,-16.,9.3],[47.9,3.2,16.]],
	1046049774: [[-11.8,-19.5,19.3],[30.3,-19.5,-2.3]],
	1046049744: [[-23.,-12.9,3.],[42.5,-2.3,12.9]],
	1046049745: [[-26.3,-1.1,9.9],[43.5,-9.9,1.3]],
	1046049748: [[-16.4,-7.4,7.4],[22.7,-7.4,4.2]],
	1046049746: [[-16.3,-5.1,8.5],[-8.,-8.5,8.5],[26.5,-8.5,6.1]],
	122345932: [[-11.7,-2.2,14.9],[-3.6,2.,14.9],[5.1,2.,20.],[25.1,-20.,20.]]
}

# 各立面共用同一组网格，局部 +Z 朝外。高频小件单独裁剪。
class Face:
	var shell
	var trim
	var pose:Transform3D
	var title := ""
	var bay := 0.
	var span := 0.
	func _init(wall,detail,center:Vector3,yaw:float,width:float):
		shell=wall
		trim=detail
		pose=Transform3D(Basis(Vector3.UP,yaw),center)
		span=width
	func box(at:Vector3,size:Vector3,color:String,style:=0,close:=false,solid:=false):
		var target=trim if close else shell
		target.block(pose*at,size,color,solid,pose.basis,style)
	func sign(text:String,at:Vector3,h:float,color:String):
		var plaque=trim.sign3d(text,pose*at,h,pose.basis.get_euler().y,color)
		plaque.shaded=true
		plaque.visibility_range_end=42.

static func _western(a:Dictionary)->bool:
	return not a.open and (a.x< -150. or a.id==NORTH_FLATS)

static func _parts(a:Dictionary)->Array:
	return PLANS.get(a.id,[[a.w*.491,-a.d*.486,a.d*.486]])

static func _flats(a:Dictionary)->bool:
	return a.kind in ["residential","apartments"] or (a.kind=="yes" and a.z<190. and a.d>9. and a.w>24.)

static func _bays(span:float,flats:bool)->int:
	var count:=maxi(1,roundi(span/(3.29 if flats else 3.77)))
	return count+1 if count>2 and count%2==0 else count

static func _front(a:Dictionary)->int:
	return -1 if a.id==1474758830 else 1  # 47号楼南墙紧邻1A楼，门面朝北路。

static func facade(b,a:Dictionary)->bool:
	if not _western(a): return false
	var roof := B.new(b.node,"住宅远景")
	var wall := B.new(b.node,"楼体与阳台")
	var detail := B.new(b.node,"窗台与街面")
	var rng := RandomNumberGenerator.new()
	rng.seed = a.id
	var flats:=_flats(a)
	var warm:bool = a.id==NORTH_FLATS
	var stories:int = 12 if warm else int(a.levels)  # 眷29楼按新园北望实拍估层
	var height := 3.03 if flats else 3.51
	var h:=stories*height
	var colors:Array=FINISHES[a.id%FINISHES.size()]
	if warm: colors=["dbd6c5","a84b3c","cdb4a8"]
	if not flats: colors=["cbb9a2","816357","b78e73"]
	if a.kind=="school": colors=["b66c53","884738","d5c2ab"]
	var parts:=_parts(a)
	var left:float=-a.w*.491
	var longest:=0.
	var main_part:=0
	for j in parts.size():
		var right:float=parts[j][0]
		if right-left>longest:
			longest=right-left
			main_part=j
		left=right
	left=-a.w*.491
	var previous: Array = []
	for j in parts.size():
		var part:Array=parts[j]
		var right:float=part[0]
		var front:float=part[2]
		var back:float=part[1]
		var center:=Vector3((left+right)*.5,0.,(front+back)*.5)
		var w:=right-left
		var d:=front-back
		var dim:=Vector3(w,h,d)
		var c:=center+Vector3.UP*h*.5
		b.box(c,dim,"",true)
		roof.box(c,dim,colors[0],false,0,B.SKYLINE)
		roof.box(center+Vector3.UP*(h+.126),Vector3(w+.39,.252,d+.37),"837e75")
		var style:=B.FACE_BRICK if a.kind=="school" else B.PLASTER
		wall.box(c,dim,colors[0],false,0,style)
		wall.box(center+Vector3.UP*.346,Vector3(w+.089,.692,d+.089),STONE,false,0,B.GRANITE)
		for layer in [[h-.09,.217,.4,colors[1]],[h+.17,.31,.14,colors[2]],[h+.36,.093,.423,"867c6c"]]:
			wall.box(center+Vector3.UP*layer[0],Vector3(w+layer[2],layer[1],d+layer[2]),layer[3],false,0,B.PANEL)
		if j==main_part and w>10 and d>7 and stories>1:
			_roof(wall,center,h,w,d,colors,stories>=10)
		for side in [-1,1]:
			var z:=front if side>0 else back
			var f:=Face.new(wall,detail,Vector3(center.x,0,z),.0 if side>0 else PI,w)
			var entrance:bool=j==main_part and side==_front(a)
			if entrance and flats: f.title=a.name if a.name else HOUSING.get(a.id,"")
			_elevation(f,stories,height,colors,flats,side==1,entrance,warm,rng)
			if entrance and a.name and (stories>=10 or not flats):
				var label_h:=minf(.78,w*.712/(a.name.length()+1.))
				var depth:=.832 if flats and side>0 else .324
				f.box(Vector3(0,h+.106,depth*.5),Vector3(a.name.length()*label_h*1.18,.264+label_h,depth),colors[1],B.PANEL)
				var nameplate=wall.sign3d(a.name,Vector3(center.x,h+.106,z+(depth+.019)*side),label_h,.0 if side>0 else PI,"f7efd7")
				nameplate.shaded=true
				nameplate.visibility_range_end=149.
		# 在相邻体块的错层处补短墙，避免封闭原有通道。
		if previous.is_empty(): _end(wall,detail,left,back,front,-1,stories,height,colors,flats,rng)
		else:
			for k in [1,2]:
				var delta:float=part[k]-previous[k]
				if absf(delta)<.55:continue
				var s:=signi(roundi(delta))*(1 if k==1 else -1)
				_end(wall,detail,left,minf(part[k],previous[k]),maxf(part[k],previous[k]),s,stories,height,colors,flats,rng)
		if j==parts.size()-1: _end(wall,detail,right,back,front,1,stories,height,colors,flats,rng)
		previous=part
		left=right
	var split:float=149.+minf(42.,a.w*.32)
	wall.flush(split)
	roof.flush(461.,false,split)
	# 楼体与远景共用同一包围盒中心，在完全一致的视距处切换。
	var extent:=Vector3(a.w+4.,h+5.,a.d+5.)
	for shell in [roof,wall]:
		for child in shell.node.get_children():
			if child is MultiMeshInstance3D:
				child.multimesh.custom_aabb=AABB(Vector3(-extent.x*.5,-.06,-extent.z*.5),extent)
	detail.flush_tiles(43.,104.,false)
	return true

static func _roof(b,c:Vector3,h:float,w:float,d:float,colors:Array,tall:bool):
	var count:=maxi(1,roundi(w/37.))
	for i in count:
		var q:=c+Vector3((float(i)+.5)*w/count-w*.5,h,-d*.119)
		var height:=3.52 if tall else 1.52
		b.box(q+Vector3.UP*height*.5,Vector3(5.2,height,4.),colors[2],false,0,B.PLASTER)
		b.box(q+Vector3.UP*(height+.066),Vector3(5.65,.132,4.36),"827969",false,0,B.PANEL)
		for side in [-1,1]:
			b.box(q+Vector3(1.1,1.,side*2.04),Vector3(1.41,.719,.08),IRON,false,0,B.METAL)
			b.box(q+Vector3(3.42*side,.661,.44),Vector3(.74,1.32,.83),"978f81",false,0,B.CEMENT)

static func _end(b,d,x:float,z1:float,z2:float,s:int,n:int,h:float,colors:Array,flats:bool,rng:RandomNumberGenerator):
	var f:=Face.new(b,d,Vector3(x,0,(z1+z2)*.5),s*PI/2.,z2-z1)
	var count:=roundi(f.span/(6.2 if flats else 4.27))
	if count==0:return
	for i in count:
		var z:=((i+.5)/count-.5)*f.span
		var w:=1.6 if flats else 2.18
		f.box(Vector3(z,n*h*.5,.024),Vector3(w+.45,n*h,.082),colors[2],B.PANEL)
		for j in n:
			var p:=Vector3(z,j*h+1.71,.081)
			f.box(p,Vector3(w,1.52,.057),GLASS[rng.randi()%GLASS.size()],B.WINDOW)
			f.box(p+Vector3(0,-.811,.052),Vector3(w+.19,.115,.241),LIGHT,B.CEMENT,true)

static func _elevation(f:Face,n:int,h:float,colors:Array,flats:bool,south:bool,entrance:bool,warm:bool,rng:RandomNumberGenerator):
	var count:=_bays(f.span,flats)
	f.bay=f.span/count
	if f.bay<1.2:return
	var anchor:=floori(count*.5)
	var interval:=6 if flats else 12
	var unit:=0
	for i in count:
		var x:float=(i-anchor)*f.bay
		if count==2:x=(i-.5)*f.bay
		var stairs:=absi(i-anchor)%interval==0 and count>=3
		var door:=entrance and (stairs or (count<3 and i==0))
		var balcony:=flats and south and not stairs and (warm or i%3!=1) and f.bay>2.3
		var out:=.659 if balcony else (.105 if stairs else .0)
		var frame:String=colors[1] if stairs else colors[2]
		if out>.0:
			f.box(Vector3(x,n*h*.5,out*.5),Vector3(f.bay*.954,h*n,out),frame,B.PANEL,false,balcony)
		if i%5==0 and f.bay>2.7:
			f.box(Vector3(x-f.bay*.48,n*h*.5,.122),Vector3(.091,n*h,.092),"b9b9ac",B.METAL,true)
		for level in n:
			var y:=h*level
			if door and level==0:
				unit+=1
				_portal(f,x,out,colors[1],unit if flats else 0)
				continue
			var w:=f.bay*(.876 if balcony else (.437 if stairs else (.61 if flats else .744)))
			var pane:=1.62 if flats else 1.96
			if stairs:pane=1.88
			var sill:=.88 if not stairs else .66
			var pos:=Vector3(x,y+sill+pane*.5,out)
			var tone:String=GLASS[rng.randi()%GLASS.size()]
			if balcony:
				var face:String=LIGHT if warm or rng.randf()>.34 else colors[0]
				f.box(Vector3(x,y+.46,out+.022),Vector3(f.bay*.937,.903,.115),face,B.PANEL)
				f.box(Vector3(x,y+.05,out+.065),Vector3(f.bay*.995,.156,.184),"a79480",B.CEMENT)
				f.box(Vector3(x,y+h-.249,out+.054),Vector3(f.bay*.963,.48,.162),face,B.PANEL)
				if rng.randf()<.37:
					f.box(Vector3(x,y+2.46,out+.221),Vector3(w+.18,.078,.613),["796858","acada0","597e75"][rng.randi()%3],B.METAL,true)
					f.box(Vector3(x,y+2.37,out+.503),Vector3(w+.18,.118,.048),"857663",B.PANEL,true)
			elif level==0 and flats:
				for k in 7:
					f.box(pos+Vector3((k-3)*w/7.,0,.169),Vector3(.018,pane,.019),IRON,B.METAL,true)
				for k in [-1.,1.]:
					f.box(pos+Vector3(0,.491*k,.171),Vector3(w,.025,.024),IRON,B.METAL,true)
			f.box(pos+Vector3(0,-pane*.5-.059,.108),Vector3(w+.176,.111,.257),LIGHT,B.CEMENT,true)
			f.box(pos+Vector3.BACK*.101,Vector3(w,pane,.071),tone,B.WINDOW)
			if not stairs and rng.randf()<(.44 if flats else .19):
				_cooler(f,Vector3(x-.243*w,y+.51,out))

static func _cooler(f:Face,p:Vector3):
	f.box(p+Vector3.BACK*.218,Vector3(.738,.47,.38),"c8c6b9",B.PANEL,true)
	f.box(p+Vector3.BACK*.422,Vector3(.727,.459,.034),"dbd9cf",B.FAN,true)
	for s in [-1.,1.]:
		f.box(p+Vector3(s*.267,-.268,.188),Vector3(.036,.042,.4),IRON,B.METAL,true)
	f.box(p+Vector3(.453,.146,.142),Vector3(.175,.062,.072),"ccc7b4",B.METAL,true)

static func _portal(f:Face,x:float,z:float,color:String,unit:int):
	var w:=minf(f.bay*.89,2.54)
	var p:=Vector3(x,0.,z)
	f.box(p+Vector3(0,1.27,.091),Vector3(w,2.54,.226),"524838",B.METAL)
	f.box(p+Vector3(0,2.62,.516),Vector3(w+.36,.179,1.169),color,B.PANEL)
	f.box(p+Vector3(0,2.753,.528),Vector3(w+.51,.087,1.307),"b3ac9e",B.CEMENT)
	for s in [-1.,1.]:
		var door:=p+Vector3(w*.219*s,1.12,.225)
		f.box(door,Vector3(w*.413,2.22,.04),IRON,B.METAL)
		f.box(door+Vector3(0,.36,.027),Vector3(w*.34,1.217,.041),"45606b",B.GLASS)
		f.box(door+Vector3(-w*.129*s,-.05,.087),Vector3(.031,.422,.032),"b8b4a0",B.METAL,true)
		f.box(p+Vector3(w*.491*s,1.21,.17),Vector3(.126,2.39,.223),"7c7168",B.GRANITE)
	var text:="%s  %d单元"%[f.title,unit] if f.title else "%d 单元"%unit
	if unit==0:text="门 厅"
	var width:=minf(w*.887,text.length()*.159+.17)
	f.box(p+Vector3(0,2.417,.219),Vector3(width+.032,.298,.048),"d8dfdd",B.METAL,true)
	f.box(p+Vector3(0,2.417,.244),Vector3(width,.266,.011),"255b75",B.METAL,true)
	f.box(p+Vector3(0,2.493,.683),Vector3(.532,.046,.153),"f9d4a6",B.LANTERN,true)
	f.sign(text,p+Vector3(0,2.417,.255),.156,"f5f4e6")
	f.box(p+Vector3(.435*w,1.21,.264),Vector3(.171,.298,.12),"3b3d40",B.PANEL,true)
	for k in 3:
		f.box(p+Vector3(.435*w,1.193-.044*k,.33),Vector3(.121,.012,.017),"ccc4ae",B.METAL,true)

# 保留道路中心线和已经布设的树池，新增灰砖步道、种植池、长椅与车棚。
static func grounds(g):
	var court:=B.new(g.prop.node,"西区院落")
	var furniture:=B.new(court.node,"居民楼前")
	var lots:=[
		[[Vector3(-473.46,0,-71.94),4,Parked.WEST,Parked.CAMPUS]],
		[[Vector3(-473.38,0,-54.57),8,Parked.WEST,Parked.VERGE], [Vector3(-473.31,0,-44.31),6,Parked.WEST,Parked.VERGE]],
		[[Vector3(-502.42,0,-51.92),13,Parked.EAST,Parked.CAMPUS]],
		[[Vector3(-373.30,0,-64.73),9,Parked.NORTH,Parked.VERGE]],
		[[Vector3(-355.21,0,-31.64),7,Parked.NORTH,Parked.CAMPUS]],
		[[Vector3(-291.64,0,-43.75),8,Parked.NORTH,Parked.VERGE]],
		[[Vector3(-233.44,0,-43.40),8,Parked.NORTH,Parked.CAMPUS]],
		[[Vector3(-420.41,0,51.66),7,Parked.NORTH,Parked.VERGE]]
	]
	Parked.build(court.node,lots)
	_shelter(furniture,Vector3(-502.42,0,-51.92))
	_fitness(furniture,Vector3(-439.69,.024,-94.4))
	_green(g,court,furniture)
	var segments:=[]
	for way in g.data.roads:
		var radius:=2.5 if way.kind=="service" else 3.23
		if way.kind=="unclassified": radius=7.75
		if way.kind in ["path","footway","steps","pedestrian"]:radius=1.25
		for i in range(1,way.points.size()):
			var p:=Vector2(way.points[i-1][0],way.points[i-1][1])
			var q:=Vector2(way.points[i][0],way.points[i][1])
			if minf(p.x,q.x)< -135.: segments.append([p,q,radius+1.65])
	var rng:=RandomNumberGenerator.new()
	rng.seed=195278
	for a in g.data.buildings:
		if not _western(a) or a.id==NORTH_FLATS or a.levels<2:continue
		var left:float=-a.w*.491
		for part in _parts(a):
			var w:float=part[0]-left
			if w>11.:
				for side in [1,-1]:
					var z:float=part[2 if side==1 else 1]
					var basis:=Basis(Vector3.UP,a.turn)
					var p:Vector3=a.pos+basis*Vector3(left+w*.5,.001,z+1.52*side)
					court.box(p,Vector3(w+.12,.018,2.14),"bcb5a8",false,a.turn,B.PAVERS)
					if w<20.: continue
					var flats:=_flats(a)
					var pitch:float=w*(6. if flats else 12.)/_bays(w,flats)
					for k in int(w/8.9):
						var dx:=4.44+k*8.9-w*.5
						var point:=p+basis*Vector3(dx,-.001,2.655*side)
						# 依照各单元门柱间距退让，树池和长椅不封住正面通道。
						if side==_front(a) and absf(dx-snappedf(dx,pitch))<3.65:continue
						if not _free(g,segments,lots,point):continue
						if rng.randf()<.17:
							Props.bench(furniture,point,a.turn+(.0 if side==1 else PI))
						else:
							_planter(g,court,point,basis,rng)
			left=part[0]
	court.flush_tiles(73.,218.)
	furniture.flush_tiles(48.,102.)

static func _free(g,roads:Array,lots:Array,point:Vector3)->bool:
	if not g._clear(point): return false
	if point.x> -510. and point.x< -398. and point.z> -100. and point.z< -23.:return false
	if point.x> -365. and point.x< -307. and point.z>169. and point.z<187.:return false
	var cell:=Vector2i(roundi(point.x/2.6),roundi(point.z/2.6))
	for dx in [-1,0,1]:
		for dz in [-1,0,1]:
			if g.occupied.has(cell+Vector2i(dx,dz)):return false
	for lot in lots:
		for row in lot:
			if point.distance_to(row[0])<row[1]*.5+2.3: return false
	var p:=Vector2(point.x,point.z)
	for road in roads:
		var closest:=Geometry2D.get_closest_point_to_segment(p,road[0],road[1])
		if p.distance_to(closest)<road[2]:return false
	return true

static func _planter(g,b,point:Vector3,axes:Basis,rng:RandomNumberGenerator):
	var grass:=rng.randf()>.31
	b.block(point+Vector3.UP*.049,Vector3(3.48,.115,1.83),"809b4e" if grass else "8d7657",false,axes,B.GRASS if grass else B.EARTH)
	for side in [-1.,1.]:
		b.block(point+axes*Vector3(0,.086,side*.929),Vector3(3.68,.183,.124),"aaa99e",false,axes,B.CEMENT)
		b.block(point+axes*Vector3(side*1.777,.086,0),Vector3(.124,.183,1.926),"b6b3a7",false,axes,B.CEMENT)
	g._tree(point+Vector3.UP*.104,1 if rng.randi()%5==0 else 0,rng.randf_range(.86,1.27))
	if grass:
		for side in [-1.,1.]:
			g._tree(point+axes*Vector3(1.02*side,.106,.07),4,rng.randf_range(.56,.88))

static func _shelter(b,p:Vector3):
	for side in [-1.,1.]:
		for k in [-1.,0.,1.]:
			var q:=p+Vector3(side*1.14,0,k*6.16)
			b.box(q+Vector3.UP*1.17,Vector3(.082,2.34,.082),IRON,true,0,B.METAL)
			b.box(q+Vector3.UP*.146,Vector3(.166,.292,.166),STONE,false,0,B.CEMENT)
		b.box(p+Vector3(side*1.14,2.299,0),Vector3(.112,.122,12.83),IRON,false,0,B.METAL)
		var slope:=Basis(Vector3.BACK,-side*.227)
		b.block(p+Vector3(.694*side,2.524,0),Vector3(1.46,.071,13.31),"497580",false,slope,B.METAL)
		for i in 29:
			b.block(p+Vector3(.694*side,2.574,-6.44+i*.46),Vector3(1.449,.031,.043),"61929a",false,slope,B.METAL)
		b.box(p+Vector3(side*1.411,2.312,0),Vector3(.081,.145,13.31),"376369",false,0,B.METAL)
	for k in [-1.,0.,1.]:
		b.box(p+Vector3(0,2.283,k*6.16),Vector3(2.79,.09,.091),IRON,false,0,B.METAL)
	b.box(p+Vector3(0,2.687,0),Vector3(.127,.069,13.34),"66979f",false,0,B.METAL)

# 地图标出的 48、49 号楼间健身场，器材样式为示意。
static func _fitness(b,p:Vector3):
	const YELLOW="e6ac3b"
	const BLUE="276ea2"
	b.box(p-Vector3.UP*.014,Vector3(10.84,.028,8.73),"a67059",false,0,B.RUBBER)
	var bars:=p+Vector3(-2.21,0,-3.07)
	for i in 3:
		var q:=bars+Vector3(i*1.68,0,0)
		var h:=2.46 if i<2 else 2.01
		b.tube(q,q+Vector3.UP*h,.116,BLUE)
		b.globe(q+Vector3.UP*h,Vector3.ONE*.121,YELLOW,B.METAL)
		b.box(q+Vector3.UP,Vector3(.118,2.,.118),"",true)
		if i>0:
			var top:=q+Vector3.UP*(h-.128)
			b.tube(top,top-Vector3.RIGHT*1.68,.049,YELLOW)
	# 双人漫步机与转轮。
	for i in 2:
		var q:=p+Vector3(2.39,0,1.1-i*3.12)
		var y:=1.31 if i==0 else 1.62
		for s in [-1.,1.]:
			var foot:=q+Vector3(s*.743,0,0)
			var top:=foot+Vector3.UP*y
			b.tube(foot,top,.114,BLUE)
			b.tube(foot,foot+Vector3.UP*.091,.199,IRON)
			b.globe(top,Vector3.ONE*.118,YELLOW,B.METAL)
			if i==0:
				for t in [s*.116,s*.515]:
					b.tube(q+Vector3(t,1.04,0),q+Vector3(t,.202,s*.264),.051,YELLOW)
				b.tube(foot+Vector3.UP*1.04,q+Vector3(s*.062,1.04,0),.086,YELLOW)
				b.box(q+Vector3(s*.316,.202,s*.264),Vector3(.43,.061,.395),BLUE,false,0,B.METAL)
			else:
				var hub:=q+Vector3(.501*s,1.183,.187)
				b.tube(hub,foot+Vector3.UP*1.259,.085,BLUE)
				for k in 16:
					var t:=k*TAU/16.
					var a:=hub+Vector3(cos(t),sin(t),0)*.376
					var end:=hub+Vector3(cos(t+TAU/16.),sin(t+TAU/16.),0)*.376
					b.tube(a,end,.041,YELLOW)
					if k%4==0: b.tube(hub,a,.047,YELLOW)
		b.tube(q+Vector3(-.749,y,0),q+Vector3(.749,y,0),.067,YELLOW)
		b.box(q+Vector3.UP*y*.5,Vector3(1.6,y,.8),"",true)
	Props.bench(b,p+Vector3(-4.285,0,-.1),PI*.5)

# 西南侧折线楼与车道之间围合的院落，留南北向中间步道。
static func _green(g,b,f):
	var center:=Vector3(-336.93,0.,177.52)
	b.box(center+Vector3.UP*.001,Vector3(52.8,.018,15.04),"b4aa9d",false,0,B.PAVERS)
	for s in [-1.,1.]:
		var p:=center+Vector3(s*12.6,.022,0)
		b.box(p,Vector3(21.51,.072,10.63),"88a449",false,0,B.GRASS)
		g._lawn(p+Vector3.UP*.036,21.,10.)
		for side in [-1.,1.]:
			b.box(p+Vector3(side*10.76,.045,0),Vector3(.163,.115,10.83),"aea797",false,0,B.CEMENT)
			b.box(p+Vector3(0,.045,side*5.347),Vector3(21.39,.115,.153),"c1bcae",false,0,B.CEMENT)
			Props.bench(f,p+Vector3(-s*11.26,-.012,side*2.33),-s*PI*.5)
			for j in 3:
				var at:=p+Vector3(7.*(j-1)+s*.69,.038,side*2.68)
				g._tree(at,1 if j==1 else 0,1.18 if side*s>0 else 1.39)
			for k in 15:
				g._tree(p+Vector3(-9.91*s+k*.86*s,.035,side*(4.62-.12*sin(k*1.41))),4,.72+.14*sin(k*.73))
		Props.lamp(f,p+Vector3(-s*11.19,-.012,0))
