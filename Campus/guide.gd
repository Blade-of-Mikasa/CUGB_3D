extends Control

const Site = preload("res://site.gd")
const Batch = preload("res://batch.gd")
const INK = Color("112f36")
const CREAM = Color("faf7e9")
const GOLD = Color("ffcd75")
const MINT = Color("99d6bd")
const GLASS = Color("102c33ed")
const SHORT = {
	244249220:"科研", 244249227:"图书馆",244249228:"逸夫",299166714:"办公",
	299166888:"阶教",299166909:"学20*",627109330:"食堂",299166891:"教工",
	361378572:"清真",980542746:"校史",1474758829:"1A",658100010:"眷38"
}
const OUTSIDE = [
	["东门",540,4,90],["南门",138,117,0],["中北门",140,-319,180],
	["西北门",-280,-311,180],["东北门",352,-318,180],["西操场",229,10,90],
	["东操场",344,19,0],["篮球场",330,-68,0],["摇篮路",312,-117,90],
	["夏日广场",-17,-193,90],["体育馆",-44,-106.4,180],
	["冬旭广场",466.4,4.48,90],["淼园",409.,-236.,90],["磊园",65.,-83.,-90],
	["金石坪",337.,-110.41,90],["鑫园",-25.55,-249.,0],["秋时广场",263.88,-129.,0],
	["学院桥",539.27,54.,180],["森园",329.89,-178.,0]
]
var map_open := false
var measure := PackedVector2Array()
var pointer := Vector2.ZERO
var gym := {}
var in_gym := false
var selector:=preload("res://floor_select.gd").new()
var toast := ""
var toast_left := 0.
var capturing:=false
var hidden_ui := false
var show_life := true
var game
var player
var entries := []
var hovered := -1
var tracking := -1
var font := Batch.font()
var elapsed := 0.
var last_position := Vector3.INF
var last_yaw := -100.
var current := ""
var subtitle := ""
var room_floor := 0
var building := {}
var map_scale := 1.
var center := Vector2.ZERO
var shapes := {}
var chart := {}
var style := StyleBoxFlat.new()

func _ready():
	game = get_parent()
	player = game.player
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for b in game.data.buildings:
		var poly := PackedVector2Array()
		for p in b.points: poly.append(Vector2(p[0],p[1]))
		shapes[b.id] = poly
		if b.id==171762248: gym=b
		if not b.open: continue
		var dest: Vector3 = b.door + Vector3(0,0,2.4).rotated(Vector3.UP,b.turn)
		var short: String = SHORT.get(b.id,b.name.get_slice(" ",0).trim_suffix("楼"))
		entries.append({"name":b.name,"short":short,"pos":Vector2(b.x,b.z),"where":dest,"angle":b.turn,
			"anchor":Vector2(b.door.x,b.door.z),"info":_guide_info(b),"dorm":b.use=="宿舍","out":false})
	for row in OUTSIDE:
		entries.append({"name":row[0],"short":row[0],"pos":Vector2(row[1],row[2]),"where":Vector3(row[1],0,row[2]),
			"angle":deg_to_rad(row[3]),"info":"3 层    /    篮球、游泳、羽毛球" if row[0]=="体育馆" else "校园地标    /    室外","dorm":false,"out":true})
	_locate()

func _guide_info(b:Dictionary)->String:
	match b.id:
		244249228: return "12 层    /    地质博物馆在 10–12 层"
		244249227: return "2–5 层    /    借阅大厅从 2 层进入"
		299166909: return "13 层    /    公寓部分楼号与房间推定"
	return "%d 层    /    %s    /    室内推定" % [b.levels,b.use]

func notify(text:String):
	toast=text
	toast_left=2.5
	queue_redraw()

func _process(dt):
	if toast_left>0.:
		toast_left-=dt
		if toast_left<=0.: queue_redraw()
	elapsed += dt
	if elapsed<.075: return
	elapsed = 0.
	if not map_open and (last_position.distance_to(player.position)>.095 or absf(last_yaw-player.yaw)>.025):
		last_position = player.position
		last_yaw = player.yaw
		_locate()
		queue_redraw()

func _locate():
	var p: Vector3 = player.position
	room_floor = 0
	building = {}
	var nearest := INF
	if p.x>533.5 and absf(p.z-67.)<16.: current = "学院桥站 A 口"
	elif p.x>545.: current = "学院路"
	elif p.x>437 and absf(p.z-4)<22: current = "东门  /  冬旭广场"
	elif absf(p.x-412)<46 and absf(p.z+238)<24: current="淼园"
	elif absf(p.x-62)<24 and absf(p.z+70)<28: current="磊园"
	elif absf(p.x+25.55)<36 and absf(p.z+270)<25: current="鑫园"
	elif absf(p.x-330)<22 and absf(p.z+185)<17: current="森园"
	elif absf(p.x-264)<34 and absf(p.z+138)<14: current="秋时广场"
	elif absf(p.x+16)<18 and absf(p.z+193)<28: current="夏日广场"
	elif p.x>160 and p.x<370 and absf(p.z+108.75)<3.: current="金石坪"
	elif absf(p.z+115)<9: current = "摇篮路"
	elif absf(p.x-139)<9: current = "中北路"
	elif p.x>150 and p.x<380 and p.z>-107: current = "西操场" if p.x<280 else "东操场"
	elif p.x>390 and absf(p.z)<63: current = "教5楼前广场"
	elif p.x>145: current = "教学区"
	elif p.x> -165: current = "学生生活区"
	else: current = "西区"
	subtitle = "中国地质大学（北京）  /  学院路"
	for a in game.data.places:
		if absf(a.x-p.x)>a.w+9 or absf(a.z-p.z)>a.w+9: continue
		var v := Site.local_pos(a,p)
		if Site.inside(a,v):
			building = a
			room_floor = clampi(roundi(v.y/a.step)+1,1,a.levels)
			current = a.name
			subtitle = "%02d F   /   %02d F      ·      室内推定布局" % [room_floor,a.levels]
			if a.id==244249228 and room_floor>=10: current="地质博物馆  /  逸夫实验楼"
			if a.id==244249227: subtitle = "%02d F   /   05 F      ·      2F 入口层，室内推定" % (room_floor+1)
			break
		var proximity := Vector2(v.x,minf(absf(v.z-a.front),absf(v.z-a.back))+(.0 if v.z>=0 else 2.)).length()
		if proximity < minf(8.,nearest):
			nearest = proximity
			current = a.name
			subtitle = "入口     /     可步行进入"
	in_gym = false
	if not gym.is_empty():
		var q:=Site.local_pos(gym,p)
		in_gym = absf(q.x)<62.89 and absf(q.z)<28.92 and p.y>.285
		if in_gym:
			current = "体育馆"
			if q.x < -6. and q.z> -21.:
				current += "  /  羽毛球馆" if p.y>7.8 else "  /  游泳馆"
			elif q.x>1. and absf(q.z)<22.:
				current += "  /  篮球馆"
			var tier:=3 if p.y>=8.91 else (2 if p.y>4.42 else 1)
			subtitle = "%02d F    /    看台与内外楼梯可步行" % tier
	player.indoors = room_floor > 0 or in_gym
	if tracking>=0 and player.position.distance_to(entries[tracking].where)<3.5: tracking = -1

func _box(r:Rect2, color:Color, radius:=8):
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,r)

func _text(t:String,at:Vector2,px:int,col:Color,centered:=false):
	if centered: at.x -= font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2.
	draw_string(font,at,t,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func _arrow(pos:Vector2,rot:float,color:Color):
	draw_circle(pos,13,INK,true,-1,true)
	var poly := PackedVector2Array()
	for v in [Vector2(0,-11),Vector2(-7,8),Vector2(0,5),Vector2(7,8)]: poly.append(pos+v.rotated(-rot))
	draw_colored_polygon(poly,color)

func _draw():
	if game.survey.active:
		game.survey.draw(self)
		return
	if selector.active:
		selector.draw(self)
		return
	if map_open:
		_draw_map()
		return
	if hidden_ui and not player.locked: return
	var w := maxf(268,font.get_string_size(current,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+52)
	_box(Rect2(32,32,w,84),GLASS,13)
	_box(Rect2(32,54,4,39),GOLD,2)
	_text(current,Vector2(53,69),23,CREAM)
	_text(subtitle,Vector2(53,96),14,MINT)
	_mini()
	if room_floor>0:
		_box(Rect2(32,123,254,33),GLASS,7)
		_text("E  选层     PgUp / PgDn  上下楼",Vector2(47,146),15,CREAM)
	if toast_left>0.:
		var tw:=font.get_string_size(toast,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+44
		_box(Rect2((size.x-tw)*.5,size.y-138,tw,41),GLASS,10)
		_text(toast,Vector2(size.x*.5,size.y-111),16,GOLD,true)
	if player.muted:
		_box(Rect2(size.x-137,197,105,32),GLASS,7)
		_text("B  已静音",Vector2(size.x-123,219),15,CREAM)
	var labels := [["WASD","移动"],["Shift","跑步"],["空格","跳跃"],["V","视角"],["M","地图"],["T","光照"],["P","摄影"],["H","隐藏"],["Esc","鼠标"]]
	var length := 0.
	for pair in labels: length += 76+font.get_string_size(pair[0],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
	var x := (size.x-length)/2
	var y := size.y-79
	if player.locked:
		_box(Rect2(size.x*.5-136,y,272,50),GLASS,12)
		_text("点击画面继续漫游",Vector2(size.x*.5,y+32),18,CREAM,true)
		return
	_box(Rect2(x-10,y,length+20,50),GLASS,14)
	for pair in labels:
		var bw := font.get_string_size(pair[0],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+16
		_box(Rect2(x+7,y+11,bw,28),GOLD if pair[0]=="M" else Color("315158"),6)
		_text(pair[0],Vector2(x+15,y+31),15,INK if pair[0]=="M" else CREAM)
		_text(pair[1],Vector2(x+15+bw,y+31),15,CREAM)
		x += bw+60
	if tracking>=0:
		var target: Dictionary = entries[tracking]
		var delta: Vector3 = target.where-player.position
		var compass: float = atan2(-delta.x,-delta.z)-player.yaw
		_box(Rect2(size.x/2-180,34,360,46),GLASS,11)
		_arrow(Vector2(size.x/2-155,57),compass,GOLD)
		_text("%s    %d m" % [target.name,delta.length()],Vector2(size.x/2+8,63),17,CREAM,true)

func _mini():
	var panel := Rect2(size.x-224,32,192,156)
	var mid := panel.get_center()
	var pos := Vector2(player.position.x,player.position.z)
	_box(panel,GLASS,12)
	var frame := panel.grow(-8)
	for way in game.data.roads:
		var p: Vector2
		for i in way.points.size():
			var point := mid + (Vector2(way.points[i][0],way.points[i][1])-pos)*.65
			if i>0 and Rect2(p,Vector2.ZERO).expand(point).grow(3).intersects(frame):
				var a := p.clamp(frame.position,frame.end)
				var b := point.clamp(frame.position,frame.end)
				if a.distance_to(b)>1: draw_line(a,b,Color("446168"),5 if way.kind=="unclassified" else 2.3,true)
			p = point
	for a in game.data.buildings:
		var pt := mid+(Vector2(a.x,a.z)-pos)*.65
		if pt.distance_to(mid)>181: continue
		var extent := Vector2(a.w,a.d)*.61
		if absf(a.turn)>1 and absf(a.turn)<2: extent=Vector2(extent.y,extent.x)
		var r := Rect2(pt-extent*.5,extent).intersection(frame)
		if r.has_area(): draw_rect(r,Color("77b9a3") if a.open or a.id==171762248 else Color("547479"))
	for gate in [Vector2(521,4),Vector2(138,123),Vector2(140,-330),Vector2(352,-329),Vector2(-281,-322)]:
		var loc: Vector2 = mid+(gate-pos)*.65
		var vertical:bool = gate.x>500
		for side in [-1,1]:
			var pillar: Vector2 = loc+Vector2(0,side*12) if vertical else loc+Vector2(side*10,0)
			if frame.grow(-10).has_point(pillar):
				var dim := Vector2(4,13) if vertical else Vector2(12,4)
				draw_rect(Rect2(pillar-dim/2,dim),CREAM)
	for point in OUTSIDE:
		var mark := mid+(Vector2(point[1],point[2])-pos)*.65
		if frame.grow(-6).has_point(mark): draw_circle(mark,4.,GOLD)
	_arrow(mid,player.yaw,GOLD)
	_text("N",Vector2(panel.end.x-19,55),13,CREAM,true)
	_box(Rect2(panel.position.x+9,panel.end.y-32,81,25),INK,6)
	_text("M  导览",Vector2(panel.position.x+49,panel.end.y-14),14,CREAM,true)

func _project(point:Vector2) -> Vector2:
	return center+point*map_scale

func _draw_map():
	draw_rect(Rect2(Vector2.ZERO,size),Color("0d242cef"))
	map_scale = minf((size.x-200)/1110.,(size.y-183)/692.)
	center = size*.5+Vector2(0,10)
	var paper := Rect2(_project(Vector2(-565,-354)),Vector2(1130,708)*map_scale)
	_box(paper,Color("e0eadc"),15)
	var top := paper.position
	_text("校园导览",top+Vector2(0,-24),32,CREAM)
	_text("左键前往入口     右键标记方向     Ctrl + 左键测距     M  返回",Vector2(paper.end.x-500,top.y-24),17,CREAM)
	var boundary := PackedVector2Array()
	for p in game.data.boundary: boundary.append(_project(Vector2(p[0],p[1])))
	draw_colored_polygon(boundary,Color("c7d9c0"))
	for way in game.data.roads:
		var line := PackedVector2Array()
		for p in way.points: line.append(_project(Vector2(p[0],p[1])))
		draw_polyline(line,Color("fffff5"),(10 if way.kind=="unclassified" else 5)*map_scale,true)
	for field in game.data.areas:
		if field.kind not in ["pitch","park","garden","stadium","construction"]: continue
		var poly := PackedVector2Array()
		for p in field.points: poly.append(_project(Vector2(p[0],p[1])))
		if field.kind=="construction":
			draw_colored_polygon(poly,Color("d9c9ab"))
			_text("西区改造地块",_project(Vector2(field.x,field.z)),16,INK,true)
			continue
		draw_colored_polygon(poly,Color("9cc4a4") if field.kind!="stadium" else Color("cf9a81"))
	for a in game.data.buildings:
		var poly := PackedVector2Array()
		for p in shapes[a.id]: poly.append(_project(p))
		var fill := Color("568987") if a.id==171762248 else Color("aeb6a9")
		if a.open:
			fill = Color("ca9065") if a.use=="宿舍" else Color("568987")
			var left: float = -a.w/2
			for part in a.parts:
				var path := PackedVector2Array()
				for pt in [Vector2(left,part[1]),Vector2(part[0],part[1]),Vector2(part[0],part[2]),Vector2(left,part[2])]:
					path.append(_project(Vector2(a.pos.x,a.pos.z)+pt.rotated(-a.turn)))
				draw_colored_polygon(path,fill)
				left = part[0]
			if a.id==299166889:
				draw_rect(Rect2(_project(Vector2(a.pos.x-12,a.pos.z-42.6)),Vector2(24,10.6)*map_scale),fill)
		else:
			draw_colored_polygon(poly,fill)
	chart.clear()
	for i in entries.size():
		var e: Dictionary = entries[i]
		var p := _project(e.pos)
		var width := font.get_string_size(e.short,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+12
		if e.short in ["教工","清真"]: p.x += 6 if e.short=="教工" else -7
		if e.short=="东门": p.x -= 18
		if e.short=="夏日广场": p.y -= 30
		if e.short=="阶教": p.y -= 23
		if e.short=="校史": p.x -= 6
		if e.short=="办公": p.x += 4
		if e.short=="教12": p.x += 3
		if e.short=="摇篮路": p.x -= 28
		if e.short=="学院桥":p.x-=22.
		if e.short=="体育馆":p.y+=28.
		if e.short=="金石坪":p+=Vector2(14,12)
		if e.short=="秋时广场":p+=Vector2(-28,12)
		var r := _free_label(p,width,paper)
		p = r.get_center()
		if p.distance_to(_project(e.pos))>13.:
			draw_line(_project(e.pos),p,Color("506d66"),1.3,true)
			draw_circle(_project(e.pos),2.65,Color("385e56"))
		chart[i] = r
		var fill := Color("8b4d28") if e.dorm else Color("175b5d")
		if e.out and e.short!="体育馆": fill = Color("425747")
		var active := i==hovered or i==tracking
		_box(r,GOLD if active else fill,5)
		_text(e.short,p+Vector2(0,5),14,INK if active else Color.WHITE,true)
	var cursor := _project(Vector2(player.position.x,player.position.z))
	var marker := cursor
	for i in 18:
		var ok := paper.grow(-10).has_point(marker)
		for rect in chart.values():
			if rect.grow(12).has_point(marker): ok = false
		if ok: break
		marker = cursor + Vector2.DOWN.rotated(i*TAU/8)*(26. if i<8 else 49.)
	if cursor!=marker: draw_line(cursor,marker,INK,1.6,true)
	draw_circle(cursor,3,GOLD)
	_arrow(marker,player.yaw,GOLD)
	if not measure.is_empty(): _draw_distance(paper)
	var info := _project(Vector2(140,240))
	var selection := hovered if hovered>=0 else tracking
	if selection>=0:
		var e: Dictionary = entries[selection]
		_text(e.name,info+Vector2(0,-11),23,INK,true)
		_text(e.info+"     "+str(roundi(player.position.distance_to(e.where)))+" m",info+Vector2(0,25),17,INK,true)
	else:
		_text("中国地质大学（北京）",info+Vector2(0,-13),25,INK,true)
		_text("学院路 29 号     /     %d 栋可进入     /     * 位置推定" % (game.data.places.size()+1),info+Vector2(0,21),16,INK,true)
	var key := _project(Vector2(-162,304))
	for item in [["教学与公共楼宇","175b5d",167],["宿舍","8b4d28",92],["地标","425747",92],["仅外观","aeb6a9",90]]:
		draw_circle(key,6,Color(item[1]))
		_text(item[0],key+Vector2(14,6),15,INK)
		key.x+=item[2]
	var scale_start := _project(Vector2(388,304))
	draw_line(scale_start,scale_start+Vector2(100*map_scale,0),INK,3.)
	_text("100 m",scale_start+Vector2(50*map_scale,-10),14,INK,true)
	_arrow(_project(Vector2(515,295)),0,CREAM)
	_text("N",_project(Vector2(515,295))+Vector2(0,-19),14,INK,true)
	_text("© OpenStreetMap contributors   ·   ODbL 1.0",Vector2(top.x,paper.end.y+31),14,MINT)
	_text("Y  雨后     N  行人     B  声音     R  东门     F8  流畅     F11  全屏",Vector2(paper.end.x-505,paper.end.y+31),14,CREAM)

func _hit(mouse:Vector2) -> int:
	for key in chart:
		if chart[key].has_point(mouse): return key
	return -1

func _input(event):
	if game.survey.active and game.survey.handle(event):
		get_viewport().set_input_as_handled()
		return
	if selector.active:
		selector.input(self,event)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_M: game.set_map(not map_open)
			KEY_E: selector.open(self)
			KEY_P: game.survey.enter()
			KEY_F12:
				if not map_open and not capturing: _shutter()
			KEY_ESCAPE:
				if map_open: game.set_map(false)
				else: game.lock(not player.locked)
			KEY_R:
				game.travel(game.START,PI/2)
				tracking = -1
				game.set_map(false)
			KEY_T:
				game.daylight.set_time(game.daylight.period+1)
				notify(game.daylight.NAMES[game.daylight.period]+"     /     T  切换光照")
			KEY_N:
				show_life = not show_life
				get_tree().call_group("campus_life","show" if show_life else "hide")
				notify("已显示校园行人" if show_life else "已隐藏校园行人")
			KEY_Y:
				game.daylight.wet_paving(not game.daylight.damp)
				notify("雨后路面" if game.daylight.damp else "干燥路面")
			KEY_F8:
				game.daylight.economy(not game.daylight.economical)
				notify("流畅模式" if game.daylight.economical else "高画质模式")
			KEY_B:
				player.muted = not player.muted
			KEY_PAGEUP,KEY_PAGEDOWN:
				if not map_open and not player.locked and room_floor>0:
					var level := clampi(room_floor+(1 if event.keycode==KEY_PAGEUP else -1),1,building.levels)
					if level!=room_floor:
						selector.go(self,level-1)
			KEY_F11:
				var full := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
			KEY_H:
				hidden_ui = not hidden_ui
			_: return
		queue_redraw()
		get_viewport().set_input_as_handled()
	if map_open and event is InputEventMouseMotion:
		pointer=event.position
		if measure.size()==1:queue_redraw()
		var next := _hit(event.position)
		if hovered!=next:
			hovered = next
			queue_redraw()
	if event is InputEventMouseButton and event.pressed:
		if not map_open:
			if player.locked: game.lock(false)
			return
		if _measure_click(event):return
		var idx := _hit(event.position)
		if event.button_index==MOUSE_BUTTON_RIGHT:
			tracking = idx
			game.set_map(false)
		elif idx>=0 and event.button_index==MOUSE_BUTTON_LEFT:
			game.travel(entries[idx].where,entries[idx].angle)
			tracking = -1
			game.set_map(false)

func _free_label(p:Vector2,width:float,paper:Rect2)->Rect2:
	var half:=Vector2(.5*width,11.)
	var area:=paper.grow(-5.)
	for i in 81:
		var d:=Vector2.ZERO if i==0 else Vector2.DOWN.rotated((i-1)*TAU/10.)*(12.+float(floori((i-1)/10.))*9.)
		var q:=(p+d).clamp(area.position+half,area.end-half)
		var r:=Rect2(q-half,half*2)
		var clear:=true
		for other in chart.values():
			if other.grow(2.5).intersects(r):
				clear=false
				break
		if clear:return r
	return Rect2(p-half,half*2)

func _pick_anchor(mouse:Vector2)->Vector2:
	var idx:=_hit(mouse)
	if idx>=0:
		var row:Dictionary=entries[idx]
		if row.short=="东门":return Vector2(525.24,1.48)
		if row.short=="中北门":return Vector2(140.78,-329.85)
		return row.get("anchor",row.pos)
	return (mouse-center)/map_scale

func _measure_click(e:InputEventMouseButton)->bool:
	if e.button_index==MOUSE_BUTTON_RIGHT and not measure.is_empty():
		measure.clear()
		queue_redraw()
		return true
	if not e.ctrl_pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
	var pt:=_pick_anchor(e.position)
	if absf(pt.x)>565. or absf(pt.y)>354.:return true
	if measure.size()>=2:measure.clear()
	measure.append(pt)
	pointer=e.position
	queue_redraw()
	return true

func _draw_distance(paper:Rect2):
	var p:=measure[0]
	var end:=measure[1] if measure.size()>1 else _pick_anchor(pointer)
	var a:=_project(p)
	var b:=_project(end).clamp(paper.position,paper.end)
	var c:=Color("a64229")
	if a.distance_to(b)>.5:
		draw_line(a,b,CREAM,4.3,true)
		draw_line(a,b,c,2.1,true)
	for v in [a,b]:
		draw_circle(v,6.,CREAM)
		draw_circle(v,4.,c)
	var text:="平面直距  %.1f m"%(a.distance_to(b)/map_scale)
	var mid:Vector2=(a.lerp(b,.5)+Vector2(0,-24)).clamp(paper.position+Vector2(86,20),paper.end-Vector2(86,20))
	_box(Rect2(mid-Vector2(81,17),Vector2(162,34)),INK,8)
	_text(text,mid+Vector2(0,6),17,GOLD,true)
	_text("楼名吸附主门    /    右键清除",paper.position+Vector2(0,-4),13,MINT)

func _shutter():
	capturing=true
	hide()
	await RenderingServer.frame_post_draw
	var photo:=get_viewport().get_texture().get_image()
	var folder:=ProjectSettings.globalize_path("user://相册")
	var filename:=Time.get_datetime_string_from_system(false,true).replace(":","-")+"-%03d.png"%(Time.get_ticks_msec()%1000)
	var ok:=DirAccess.make_dir_recursive_absolute(folder)
	if ok==OK:ok=photo.save_png(folder.path_join(filename))
	show()
	capturing=false
	if ok==OK:notify("已保存到相册　"+filename)
	else:notify("保存失败，请检查磁盘空间和写入权限")
