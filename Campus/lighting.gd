extends Node3D
## Pool the closest ceiling fixtures across all streamed buildings.
## A distant row only contributes the luminous material on its diffuser.
const Batch=preload("res://batch.gd")
const MAX_LIGHTS := 30
const DISTANCE := 14.5
var slots:Array[SpotLight3D]=[]
var last:=Vector3.INF
var next_scan:=.0
var last_count:=-1

static func fixture(b,position:Vector3,size:Vector2,brightness:=1.0):
	b.box(position+Vector3.UP*.06,Vector3(size.x+.074,.138,size.y+.07),"abaea8",false,0,Batch.METAL)
	b.box(position,Vector3(size.x,.049,size.y),"fff4df",false,0,Batch.LAMP)
	if brightness>0.:
		record(b,position,brightness)

static func record(b,position:Vector3,brightness:=1.):
	if not b.node.has_meta("fixtures"):
		b.node.set_meta("fixtures",[])
		b.node.add_to_group("ceilings")
	var list:Array = b.node.get_meta("fixtures")
	var p:Vector3 = b.node.transform*(position-Vector3.UP*.137)
	list.push_back(Vector4(p.x,p.y,p.z,brightness))

func _ready():
	for k in MAX_LIGHTS:
		var light:=SpotLight3D.new()
		light.rotation.x=-PI*.5
		light.light_color=Color("fff0d8")
		light.spot_angle=71.
		light.spot_range=5.86
		light.spot_attenuation=1.27
		light.spot_angle_attenuation=.65
		light.light_specular=.363
		light.shadow_bias=.028
		light.shadow_normal_bias=.83
		light.shadow_blur=1.5
		light.shadow_opacity=.59
		light.hide()
		add_child(light)
		slots.append(light)

func _process(delta:float):
	var camera:=get_viewport().get_camera_3d()
	if not camera or slots.is_empty():return
	var p:=camera.global_position
	next_scan-=delta
	if p.distance_squared_to(last)<.087 and next_scan>0.:return
	next_scan=.24
	var floors:=get_tree().get_nodes_in_group("ceilings")
	if p.distance_squared_to(last)<.041 and last_count==floors.size():return
	last_count=floors.size()
	last=p
	var selected:=[]
	for floor_node in floors:
		var level:float = p.y-floor_node.global_position.y
		if level<-.51 or level>4.03: continue
		var list:Array=floor_node.get_meta("fixtures")
		for item:Vector4 in list:
			var pos:=Vector3(item.x,item.y,item.z)
			var length:=p.distance_squared_to(pos)
			if length<DISTANCE*DISTANCE and p.y<pos.y+.45:
				selected.append([length,pos,item.w])
	selected.sort_custom(func(a,b):return a[0]<b[0])
	var n:=mini(MAX_LIGHTS,selected.size())
	for j in MAX_LIGHTS:
		var spot:=slots[j]
		if j>=n:
			if spot.visible:spot.hide()
			continue
		var q:Array=selected[j]
		var dist:=sqrt(q[0])
		var strength:float=q[2]*(1.-smoothstep(8.,DISTANCE,dist))
		spot.global_position=q[1]
		spot.light_energy=strength*3.18
		spot.shadow_enabled=j<2 and dist<5.2
		if not spot.visible: spot.show()
