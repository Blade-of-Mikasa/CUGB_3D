extends Camera3D
## Independent camera for inspecting the model. The player's position never changes.
const VIEWS = [
	["东门  /  学院路",Vector3(546.3,1.65,4),Vector3(520,3.4,4),60.],
	["冬旭广场  /  东西轴线",Vector3(574,33,5),Vector3(435,9,4),41.],
	["教 5 楼  /  东侧正立面",Vector3(487,1.62,-3.3),Vector3(423.,15.43,6.3),42.],
	["教 5 楼  /  门廊",Vector3(439,1.60,-.5),Vector3(424,3.2,4),61.],
	["逸夫实验楼",Vector3(557,67,-34),Vector3(469,23,-80),54.],
	["地质博物馆  /  10 层化石厅",Vector3(514.008,38.534,-76.632),Vector3(506.606,39.167,-84.619),74.],
	["地质博物馆  /  11 层回廊",Vector3(499.551,42.532,-90.929),Vector3(507.57,39.626,-84.971),66.],
	["地质博物馆  /  12 层矿物厅",Vector3(511.603,46.503,-88.49),Vector3(514.163,46.51,-87.304),65.],
	["淼园  /  溪水",Vector3(411.3,1.65,-242.),Vector3(418,.38,-245),58.],
	["综合教学楼  /  北面",Vector3(352.6,1.63,-262.75),Vector3(335,6,-244),73.],
	["摇篮路  /  向西",Vector3(352,1.63,-117.2),Vector3(256,3.3,-117),59.],
	["金石坪  /  岩石标本",Vector3(337,1.6,-110.41),Vector3(330,1.23,-105.78),58.],
	["中国地质图书馆  /  门前",Vector3(263.8,1.62,-124),Vector3(263.8,10.,-157),57.],
	["中国地质图书馆  /  借阅大厅",Vector3(263.801,5.015,-163.19),Vector3(264.266,5.971,-169.386),68.],
	["中国地质图书馆  /  楼上回廊",Vector3(262.684,9.012,-161.84),Vector3(264.49,4.791,-169.919),67.],
	["阶梯教室一  /  后排",Vector3(244.052,3.066,-234.412),Vector3(221.62,1.988,-235.255),55.],
	["校史馆  /  序厅",Vector3(162.133,2.177,-181.764),Vector3(166.06,1.823,-183.476),67.],
	["中北门",Vector3(141.7,1.612,-312.93),Vector3(140.74,3.842,-329.51),56.],
	["摇篮路  /  中北路口",Vector3(154.46,1.644,-115.14),Vector3(137.54,3.07,-114.74),61.],
	["晶园  /  教 5 楼后",Vector3(389.11,1.61,5.12),Vector3(391.74,1.24,12.43),66.],
	["西操场  /  跑道",Vector3(230,1.65,-70),Vector3(205,1.65,-53),63.],
	["东操场  /  篮球场",Vector3(326,1.61,-65),Vector3(338,2.52,-83),57.],
	["学 17 楼  /  南面",Vector3(124,1.66,-257.63),Vector3(92,8.,-261),71.],
	["学生公寓  /  连廊",Vector3(200.1,1.66,-266.37),Vector3(171,6.52,-269),68.],
	["磊园  /  伞廊",Vector3(65,1.62,-83),Vector3(81,2.02,-88),65.],
	["体育馆  /  北门",Vector3(-37.95,1.64,-116.52),Vector3(-44.,3.82,-99.),68.],
	["体育馆  /  篮球赛场",Vector3(.83,6.61,-61.05),Vector3(-12.,2.5,-72.),71.],
	["体育馆  /  游泳馆",Vector3(-48.81,2.15,-85.296),Vector3(-77.,1.99,-71.),64.],
	["体育馆  /  羽毛球馆",Vector3(-76.522,11.17,-89.495),Vector3(-73.,12.16,-71.),66.],
	["餐饮中心  /  北面",Vector3(-70.2,1.62,-237),Vector3(-66,5.,-220.5),71.],
	["餐饮中心  /  学生餐厅",Vector3(-64,1.64,-194.9),Vector3(-86,1.72,-205.3),68.],
	["国际会议中心",Vector3(-95,1.66,-198),Vector3(-109,9.5,-175),74.],
	["学院路校区  /  运动场",Vector3(320,66,60),Vector3(235,6,-22),60.],
	["教 5 楼  /  三层教室",Vector3(416.03,10.94,-9.82),Vector3(420.42,10.43,-5.07),72.],
	["学 17 楼  /  二层走廊",Vector3(107.22,4.93,-273.09),Vector3(91.02,4.75,-273.17),65.],
	["学 17 楼  /  宿舍样间",Vector3(100.28,4.87,-270.86),Vector3(99.84,4.68,-262.99),72.],
	["森园  /  林下广场",Vector3(320.07,1.67,-187.145),Vector3(338.7,1.68,-187.16),60.],
	["鑫园  /  地质工作者",Vector3(-43.07,1.83,-250.38),Vector3(-45.48,1.87,-254.2),59.],
	["求真路  /  向西",Vector3(262.95,1.634,-263.278),Vector3(181.43,3.974,-264.02),55.],
	["西区  /  住宅街道",Vector3(-336.9,1.652,176.),Vector3(-376.2,5.4,186.02),65.],
	["地铁站  /  学院桥",Vector3(545.,1.659,52.217),Vector3(539.,2.215,65.),56.],
	["东门  /  回望学院路",Vector3(489.12,1.63,4.167),Vector3(520.,2.712,4.015),52.]
]
var active:=false
var index:=-1
var previous:=Vector3.INF
var previous_yaw:=0.
var caption:=""
var game
var prior_avatar:=true
var original_pose:=Transform3D.IDENTITY
var original_fov:=66.
var free:=false
var motion:=Vector3.ZERO
var optics:=CameraAttributesPractical.new()
var focus_enabled:=false
var focus_m:=10.
var focus_pending:=false
var reticle_time:=0.

func _focus(distance:float):
	focus_m=clampf(distance,.42,230.)
	focus_enabled=true
	optics.dof_blur_near_enabled=true
	optics.dof_blur_near_distance=maxf(.18,focus_m*.79)
	optics.dof_blur_near_transition=maxf(.25,focus_m*.63)
	optics.dof_blur_far_enabled=true
	optics.dof_blur_far_distance=focus_m*1.23
	optics.dof_blur_far_transition=maxf(2.,focus_m*2.1)
	optics.dof_blur_amount=clampf(.106*55./fov,.057,.218)
	attributes=optics
	reticle_time=.77
	game.hud.queue_redraw()

func _clear_focus():
	focus_pending=false
	focus_enabled=false
	attributes=null
	reticle_time=0.
	game.hud.queue_redraw()

# Centre-spot focus uses the nearest solid surface. Presets can also frame
# decorations that have no physics shape, so use their known target depth.
func _physics_process(_dt):
	if not active or not focus_pending:return
	focus_pending=false
	var point:=global_position
	var query:=PhysicsRayQueryParameters3D.create(point,point-global_basis.z*230.,1,[game.player.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	var dist:float=point.distance_to(hit.position) if hit else 155.
	if not free and index>=0:
		var fixed:float=point.distance_to(VIEWS[index][2])
		if fixed<dist or dist<.15:dist=fixed
	_focus(dist)

func _ready():
	game=get_parent()
	near=.057
	far=1400.
	set_process(false)

func enter():
	if game.player.locked:return
	active=true
	prior_avatar=game.player.avatar.visible
	original_pose=game.player.camera.global_transform
	original_fov=game.player.camera.fov
	game.lock(true)
	game.player.avatar.hide()
	game.doors.set_process(false)
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	current=true
	select(-1)
	set_process(true)

func _resume():
	_clear_focus()
	active=false
	set_process(false)
	game.rooms.update(game.player.position)
	game.doors.update(game.player.position,1.)
	game.doors.set_process(true)
	game.player.camera.current=true
	game.player.avatar.visible=prior_avatar
	game.lock(false)
	game.hud.queue_redraw()

func select(n:int):
	_clear_focus()
	index=posmod(n+1,VIEWS.size()+1)-1
	motion=Vector3.ZERO
	if index<0:
		global_transform=original_pose
		fov=original_fov
		caption="当前机位"
	else:
		var item:Array=VIEWS[index]
		caption=item[0]
		position=item[1]
		look_at(item[2])
		fov=item[3]
	previous=global_position
	previous_yaw=rotation.y
	free=false
	game.rooms.update(global_position)
	game.doors.update(global_position,1.)
	game.hud.queue_redraw()

func _process(dt:float):
	if reticle_time>0.:
		reticle_time-=dt
		if reticle_time<=0.:game.hud.queue_redraw()
	if not active or Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:return
	var travel:=Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0,
		float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	var rise:=float(Input.is_physical_key_pressed(KEY_E))-float(Input.is_physical_key_pressed(KEY_Q))
	var target:=(basis*travel+Vector3.UP*rise).normalized()
	var speed:=28. if Input.is_key_pressed(KEY_SHIFT) else (1.12 if Input.is_key_pressed(KEY_CTRL) else 5.32)
	motion=motion.lerp(target*speed,1.-exp(-13.*dt))
	if motion.length_squared()>.0001:
		global_position=(global_position+motion*minf(dt,.069)).clamp(Vector3(-579.,.24,-364.),Vector3(583.,173.,368.))
	game.doors.update(global_position,dt)
	if previous.distance_squared_to(global_position)>.52 or absf(previous_yaw-rotation.y)>.22:
		previous=global_position
		previous_yaw=rotation.y
		free=true
		game.rooms.update(global_position)
		game.hud.queue_redraw()

func handle(event)->bool:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_P,KEY_ESCAPE:
				_resume()
			KEY_LEFT:select(index-1)
			KEY_RIGHT,KEY_TAB:select(index+1)
			KEY_HOME:select(-1)
			KEY_R:select(index)
			KEY_F:
				if focus_enabled:_clear_focus()
				else:focus_pending=true
			KEY_1:select(0)
			KEY_2:select(5)
			KEY_3:select(12)
			KEY_4:select(15)
			KEY_5:select(22)
			KEY_6:select(25)
			KEY_7:select(29)
			KEY_8:select(33)
			KEY_9:select(35)
			KEY_0:select(36)
			KEY_H,KEY_N,KEY_Y,KEY_F8,KEY_F11,KEY_F12,KEY_T,KEY_B:return false
		return true
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		elif event.button_index==MOUSE_BUTTON_RIGHT:
			focus_pending=true
		elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var forward:bool=event.button_index==MOUSE_BUTTON_WHEEL_UP
			if event.ctrl_pressed:
				_focus(focus_m*(.91 if forward else 1./.91))
			else:
				fov=clampf(fov+(-2. if forward else 2.),23.,86.)
				if focus_enabled:_focus(focus_m)
		game.hud.queue_redraw()
		return true
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		if event.screen_relative.length_squared()>.01:free=true
		var k:=.00206*fov/66.
		rotation=Vector3(clampf(rotation.x-event.screen_relative.y*k,-1.552,1.552),rotation.y-event.screen_relative.x*k,0.)
	return true

func draw(ui):
	if ui.hidden_ui:return
	var w:float=ui.size.x
	var h:float=ui.size.y
	var shade:=Color("0e282fda")
	var title:=caption if not free else "自由取景"
	var label:="原位" if index<0 else "%02d / %02d"%[index+1,VIEWS.size()]
	var source:=label+"     "+title
	var preset:String=game.daylight.NAMES[game.daylight.period]
	ui._box(Rect2(32,32,455,83),shade,10)
	ui._text(source,Vector2(52,66),21,ui.CREAM)
	var focus_note:="焦点 %.1f m"%focus_m if focus_enabled else "全景深"
	ui._text("%s   /   视场 %.0f°   /   标高 %.1f m   /   %s"%[preset,fov,global_position.y,focus_note],Vector2(52,94),15,ui.MINT)
	if reticle_time>0.:
		for sx in [-1.,1.]:
			for sy in [-1.,1.]:
				var corner:Vector2=ui.size*.5+Vector2(18*sx,13*sy)
				ui.draw_line(corner,corner-Vector2(8*sx,0),ui.CREAM,1.6)
				ui.draw_line(corner,corner-Vector2(0,7*sy),ui.CREAM,1.6)
	var controls:="← → 机位    WASD 移动    Q E 降升    滚轮变焦    F 景深    右键对焦    Ctrl + 滚轮调焦    T 光照    F12 拍摄    P 返回"
	var width:float=ui.font.get_string_size(controls,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+43
	ui._box(Rect2((w-width)/2,h-78,width,48),shade,11)
	ui._text(controls,Vector2(w*.5,h-47),16,ui.CREAM,true)
	if ui.toast_left>0.:
		ui._box(Rect2(w*.5-251,h-133,502,40),shade,10)
		ui._text(ui.toast,Vector2(w*.5,h-107),16,ui.GOLD,true)
