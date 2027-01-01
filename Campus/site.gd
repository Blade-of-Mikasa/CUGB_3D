extends RefCounted

# 从西侧到东侧的局部开间。每段记录右端、北墙、南墙（米）。
# 门面朝局部 +Z，中央过道一律位于 z=0。分段保留转角和凹进的庭院。
# 名称、用途、层数、主色、绕 Y 的角度、走廊相对轮廓中心的偏移、分段。
const PLANS = {
	171762553: ["教1楼","教室",4,"9b5845",0,0,[[-34,-14,14],[34,-8.5,8.5],[47.5,-14,14]]],
	171762556: ["教2楼","教室",4,"a15946",0,0,[[-34,-14,14],[34,-8.5,8.5],[47.5,-14,14]]],
	171762555: ["教3楼","教室",3,"995043",0,4,[[-18,-16.5,5.2],[18,-7,8],[32,-16.5,5.2]]],
	381398540: ["教4楼","教室",3,"994b40",0,4,[[-18,-16.5,5.2],[18,-7,8],[32,-16.5,5.2]]],
	171762249: ["教5楼","教室",5,"9b604c",90,1,[[-33,-17,15],[33,-9,9],[48.5,-17,15]]],
	437731456: ["教10楼 · 南翼楼","教室",2,"ac5d45",180,6.6,[[-10.3,-21.1,7.9],[25.9,-7.9,7.9]]],
	338591561: ["教11楼 · 测试楼","实验室",6,"d9d7cd",180,-11,[[-16,-7,29],[35,-7,7]]],
	299166720: ["教12楼 · 探工楼","实验室",7,"ba7861",0,0,[]],
	244249221: ["教13楼 · 综合教学楼","教室",9,"c8cecb",0,0,[]],
	1213749876: ["教14楼 · 地调楼","实验室",7,"d9d8d1",90,0,[]],
	299166888: ["阶一阶二教室","教室",2,"c08264",0,0,[]],
	244249220: ["综合科研楼","实验室",12,"d1cfc4",0,0,[]],
	244249228: ["逸夫实验楼","实验室",12,"c5c5ba",0,-9,[[16,-10,10],[34,-10,28]]],
	244249227: ["中国地质图书馆","阅览室",4,"d8bc94",0,0,[]],
	299166714: ["综合办公楼","办公室",7,"ce9164",90,5,[[-8,-22,11],[31,-9,11]]],
	980542745: ["学1楼","宿舍",5,"b5684d",0,4,[[13,-6.4,6.4],[26.5,-15,6.4]]],
	743552440: ["学2楼","宿舍",5,"b56349",0,-4,[[13,-6.4,6.4],[26.5,-6.4,15]]],
	312370921: ["学9楼","宿舍",4,"b04942",0,0,[]],
	244249226: ["学10楼","宿舍",5,"b8544b",0,0,[[-32,-4,12],[32,-12,5],[64,-4,9]]],
	244249225: ["学14楼","宿舍",5,"c67e60",90,7.5,[[-14,-22,7.5],[14,-7,7.5],[29.75,-22,7.5]]],
	346765171: ["学15楼","宿舍",6,"c17759",0,7,[[-14,-21,8],[14,-7,8],[28.4,-21,8]]],
	361378723: ["学16楼","宿舍",6,"c9795d",90,2,[[10,-8,10],[30.5,-15,10]]],
	299166889: ["学17楼","宿舍",15,"bc633e",0,16,[[-12,-42.6,10.6],[12,-8,10.6],[29.5,-42.6,10.6]]],
	244249223: ["学18楼","宿舍",16,"be7556",0,5,[[-11,-19,9],[12,-7.5,9],[22,-19,9]]],
	244249222: ["学19楼","宿舍",13,"d77950",0,-5,[[-18,-18,28],[18,-9,9],[40,-18,28]]],
	299166909: ["国际会议中心 · 学20楼暂定","宿舍",13,"b5856b",90,13.5,[[40,-38,11]]],
	1474758829: ["1A楼","宿舍",12,"c8795b",90,0,[]],
	658100010: ["眷38楼","宿舍",6,"c4836c",0,0,[]],
	627109330: ["餐饮中心","餐厅",4,"b45947",90,0,[]],
	299166891: ["教工餐厅","餐厅",2,"ac5640",90,0,[]],
	361378572: ["清真餐厅","餐厅",2,"cd9476",0,0,[]],
	980542746: ["校史馆","展厅",3,"c6bdac",-90,0,[]],
}
# 校园局部米制坐标，X 向东、Z 向南。保留原始底图，单独列出按楼面面积、
# 屋顶相对轮廓、入口照片校准后的中心 X、Z、总长、进深和入口高差估值。
const SURVEY = {
	171762553: [411.,-284.5,95.,28.,.90],
	171762556: [411.,-187.3,95.,28.,.90],
	171762555: [478.,-151.,64.,24.5,.60],
	381398540: [342.,-150.,64.,24.5,.60],
	171762249: [412.9,4.,97.,32.,1.35],
	437731456: [480.61,86.35,51.8,29.,.45],
	338591561: [368.03,98.23,70.,36.,.45],
	1213749876: [201.99,-227.19,60.1,18.07,.60],
	980542746: [159.2,-172.06,34.2,17.1,.45],
	299166891: [32.04,-259.25,33.77,18.34,.45],
	244249227: [263.88,-181.5,63.5,48.,3.39],
	980542745: [98.1,-210.,53.,21.4,0.],
	743552440: [95.6,-244.,53.,21.4,0.],
	312370921: [88.4,-133.9,60.7,14.,0.],
	244249225: [25.,-194.3,59.5,29.5,0.],
	346765171: [89.1,-172.5,56.8,29.,0.],
	361378723: [108.5,-69.9,61.,25.,0.],
	299166889: [91.02,-289.17,59.,53.2,0.],
	244249223: [-131.5,-283.6,44.,28.,0.],
	299166909: [-132.15,-170.98,80.,49.,.75],
	244249220: [302.15,-300.2,69.9,26.4,.45],
	244249221: [327.99,-233.87,36.8,31.3,.9],
	244249228: [481.46,-89.68,68.,38.,.9],
	299166714: [196.35,-159.11,62.,33.,.6],
	299166720: [268.41,-236.43,32.8,31.6,0.]
}
const OTHER = {
	171762248: ["体育馆",3],658096480:["眷29楼",12],
	436059504: ["工会",3], 436059505: ["校医院",3], 980542747: ["后勤集团",6],
	436059507: ["海业楼",5], 1213749875: ["",3],
}

static func load_site() -> Dictionary:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://campus.json"))
	var places := []
	for item in data.buildings:
		item.id = int(item.id)
		var rise := 0.
		if SURVEY.has(item.id):
			var survey: Array = SURVEY[item.id]
			item.x = survey[0]
			item.z = survey[1]
			item.w = survey[2]
			item.d = survey[3]
			rise = survey[4]
		item.pos = Vector3(item.x, rise, item.z)
		item.turn = deg_to_rad(item.deg)
		if item.id==1474758829: item.w = 42.0
		item.open = PLANS.has(item.id)
		if item.open:
			var p: Array = PLANS[item.id]
			item.name = p[0]
			item.use = p[1]
			item.levels = p[2]
			item.brick = p[3]
			item.turn = deg_to_rad(p[4])
			item.pos += Vector3(0,0,p[5]).rotated(Vector3.UP, item.turn)
			item.step = 3.32 if item.use == "宿舍" else 4.0
			if item.id==299166889: item.step = 3.33
			if item.id==299166888: item.step=4.6
			if item.id==299166909: item.step = 3.68
			if item.id in [299166891,361378572]: item.step=3.36
			item.parts = p[6] if not p[6].is_empty() else [[item.w/2,-item.d/2,item.d/2]]
			for part in item.parts:
				if part[0] > 0:
					item.front = part[2]
					item.back = part[1]
					break
			item.door = item.pos + Vector3(0,0,item.front).rotated(Vector3.UP,item.turn)
			if SURVEY.has(item.id): item.points = _outline(item)
			places.append(item)
		else:
			item.levels = int(item.levels) if item.levels else (1 if item.d < 10 else 6)
			if OTHER.has(item.id):
				item.name = OTHER[item.id][0]
				item.levels = OTHER[item.id][1]
	# Move all four linked segments at the two intersections north of 教四 together.
	for way in data.roads:
		match int(way.id):
			1478721486: way.kind = "footway"
			1478721513:
				way.kind="footway"
				way.points=[[ -40.93,-237.03],[-35.14,-223.56],[-35.14,-168.3],[-40.9,-155.14]]
			868296017:
				way.kind = "footway"
				way.points = [[138.83,-257.45],[122.6,-258.54],[61.,-258.54],[48.34,-259.16]]
			437731460: way.points = [way.points[0],[410.48,-167.5]]
			437731461: way.points = [[410.48,-167.5],[354.56,-167.5],way.points.back()]
			627111140: way.points = [[354.56,-167.5],[303.9,-167.5]]
			437731465: way.points[2] = [303.9,-167.5]
	data.places = places
	return data

# The north study bridge ends at 13F. At 学19 the two forward ends
# stand on piers, leaving an open arcade under the first row of rooms.
static func floor_parts(a:Dictionary,level:int) -> Array:
	if a.id==299166889 and level>=13:
		return [[-12,-32.,10.6],[12,-8,10.6],[29.5,-32.,10.6]]
	if a.id==299166909 and level>=2: return [[40,-11,11]]
	if a.id==244249222 and level==0:
		return [[-18,-18,19.],[18,-9,9],[40,-18,19.]]
	return a.parts

static func _outline(item: Dictionary) -> Array:
	var outline := []
	for side in [1,2]:
		var row := []
		var left: float = -item.w/2.
		for part in item.parts:
			for x in [left,part[0]]:
				var p: Vector3 = item.pos+Vector3(x,0,part[side]).rotated(Vector3.UP,item.turn)
				row.append([p.x,p.z])
			left = part[0]
		if side == 2: row.reverse()
		outline.append_array(row)
	return outline

static func local_pos(item: Dictionary, world: Vector3) -> Vector3:
	return (world - item.pos).rotated(Vector3.UP, -item.turn)

static func inside(item: Dictionary, p: Vector3) -> bool:
	if p.x < -item.w/2: return false
	if item.id==299166889 and absf(p.x)<=12 and p.z>=-42.6 and p.z<=-32: return p.y<13*item.step
	for part in floor_parts(item,floori(p.y/item.step)):
		if p.x <= part[0]:
			return p.z >= part[1] and p.z <= part[2]
	return false

static func level_use(a:Dictionary,f:int)->String:
	var use: String = a.use
	if a.id==244249222 and f==1: use = "教室"
	if a.id==244249220 and f in [1,2,3]: use = "教室"
	if a.id==244249220 and f==5: use = "办公室"
	if a.id==171762553 and f==0: use = "实验室"
	if a.id==299166720 and f==6: use = "阅览室"
	if a.id==1213749876 and f==5: use = "教室"
	if a.id==1213749876 and f in [1,2,3]: use="办公室"
	if a.id==338591561 and f in [1,2]: use="办公室"
	if a.id==171762555 and f==1: use = "办公室"
	if a.id==299166909 and f not in range(3,8): use = "办公室"
	if a.id==244249228 and f>=9: use = "展厅"
	if a.id==171762249 and f in [0,1]: use = "实验室"
	return use
