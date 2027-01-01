extends RefCounted
## Shortcuts to known landing positions. Floor indices are zero-based internally.
const Site = preload("res://site.gd")
const COLUMNS:=3
var active:=false
var floor_index:=0
var hovered:=-1
var cells:Array[Rect2]=[]

func open(ui):
	if ui.map_open or ui.player.locked or ui.room_floor<=0:return
	floor_index=ui.room_floor-1
	hovered=-1
	cells.clear()
	active=true
	ui.game.lock(true)

func close(ui):
	active=false
	ui.game.lock(false)

static func go(ui,level:int):
	var b:Dictionary=ui.building
	if b.is_empty():return
	var p:Vector3=b.pos+Vector3(0,level*b.step,2.).rotated(Vector3.UP,b.turn)
	ui.game.travel(p,b.turn)
	ui._locate()
	ui.queue_redraw()

func _hit(p:Vector2)->int:
	for i in cells.size():
		if cells[i].has_point(p):return i
	return -1

func input(ui,event):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE,KEY_E:
				close(ui)
				return
			KEY_M:
				close(ui)
				ui.game.set_map(true)
				return
			KEY_LEFT: floor_index-=1
			KEY_RIGHT: floor_index+=1
			KEY_UP: floor_index-=COLUMNS
			KEY_DOWN: floor_index+=COLUMNS
			KEY_HOME: floor_index=0
			KEY_END: floor_index=ui.building.levels-1
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:
				go(ui,floor_index)
				close(ui)
				return
		floor_index=clampi(floor_index,0,ui.building.levels-1)
		ui.queue_redraw()
	if event is InputEventMouseMotion:
		var idx:=_hit(event.position)
		if idx!=hovered:
			hovered=idx
			ui.queue_redraw()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			close(ui)
		elif event.button_index==MOUSE_BUTTON_LEFT:
			var idx:=_hit(event.position)
			if idx>=0:
				go(ui,idx)
				close(ui)

static func _label(b,i:int)->String:
	if b.id==299166888:return ["阶梯一","阶梯二"][i]
	if b.id==244249227 and i==0:return "借阅大厅"
	if b.id==244249228 and i>=9:return ["化石展厅","展厅回廊","矿物展厅"][i-9]
	if b.id==627109330:return ["学一餐厅","学二餐厅","风味餐厅","餐厅"][i]
	return Site.level_use(b,i)

func draw(ui):
	var b:Dictionary=ui.building
	var rows:=ceili(float(b.levels)/COLUMNS)
	var h:=169.+rows*72.
	var p:Vector2=ui.size*.5-Vector2(298,h/2)
	ui.draw_rect(Rect2(Vector2.ZERO,ui.size),Color("07181da9"))
	ui._box(Rect2(p,Vector2(596,h)),Color("102d33fc"),16)
	ui._text("楼层导览",p+Vector2(28,48),26,ui.CREAM)
	ui._text(b.name,p+Vector2(306,46),17,ui.MINT)
	ui._text("选择楼层可直接到达楼梯间。楼内布置按公开样本推定。",p+Vector2(28,82),15,ui.MINT)
	cells.clear()
	var offset:=2 if b.id==244249227 else 1
	for i in b.levels:
		var q:=p+Vector2(28+(i%COLUMNS)*183.,104+floorf(float(i)/COLUMNS)*72.)
		var cell:=Rect2(q,Vector2(173,61))
		cells.append(cell)
		var on:bool=floor_index==i
		var current:bool=i+1==ui.room_floor
		ui._box(cell,ui.GOLD if on else (Color("296259") if current else Color("24434b")),8)
		ui._text("%02d F"%(i+offset),q+Vector2(13,38),19,ui.INK if on else ui.CREAM)
		ui._text(_label(b,i),q+Vector2(76,37),16,ui.INK if on else ui.MINT)
		if hovered==i and not on:ui.draw_rect(cell.grow(-1.),ui.MINT,false,1.3,true)
		if current:ui.draw_circle(q+Vector2(161,12),4.,ui.INK if on else ui.GOLD)
	ui._text("方向键选择     Enter 前往     E 或 Esc 返回     ● 当前楼层",p+Vector2(28,h-24),15,ui.CREAM)
