extends Node3D

signal footfall

# model.res 使用米制静止姿态，骨骼顺序与网格内的蒙皮索引一一对应。
# 头颈及手臂来自 MakeHuman Community MPFB 的 CC0 基础模型与形态。
# https://github.com/makehumancommunity/mpfb2/blob/master/LICENSE.md
const MODEL = preload("res://student/model.res")
const TEXTILE = preload("res://student/textile.gdshader")
const PELVIS := 0
const CHEST := 1
const HEAD := 2
const PACK := 3
const THIGH := 0.416
const HEIGHT := 0.914
const ANKLE := 0.082
const HIP_WIDTH := 0.084

var _rig := Skeleton3D.new()
var _time := 0.0
var _phase := 0.0
var _pace := 0.0
var _air := 0.0
var _air_time := 0.0
var _impact := 0.0
var _descent := 0.0


func _ready() -> void:
	add_child(_rig)
	_bone("Pelvis", -1, Vector3(0, HEIGHT, 0))
	_bone("Chest", PELVIS, Vector3(0, 1.005, 0))
	_bone("Head", CHEST, Vector3(0, 1.472, -0.01))
	_bone("Pack", CHEST, Vector3(0, 1.20, 0.167))
	for s in [-1., 1.]:
		var key := "Left" if s < 0 else "Right"
		var shoulder := _bone(key+"Arm", CHEST, Vector3(s*.196, 1.377, 0))
		_bone(key+"Forearm", shoulder, Vector3(s*.196, 1.084, 0))
		var thigh := _bone(key+"Thigh", PELVIS, Vector3(s*HIP_WIDTH, HEIGHT, 0))
		var shin := _bone(key+"Calf", thigh, Vector3(s*HIP_WIDTH, HEIGHT-THIGH, 0))
		_bone(key+"Foot", shin, Vector3(s*HIP_WIDTH, ANKLE, 0))
	for i in 2:
		var s := i*2.-1.
		var key := "Left" if s < 0 else "Right"
		var palm := _bone(key+"Palm", 5+i*5, Vector3(s*.196,.733,-.012))
		_bone(key+"Fingers", palm, Vector3(s*.183,.706,-.009))
	_rig.reset_bone_poses()
	var textile := ShaderMaterial.new()
	textile.shader = TEXTILE
	var model := MeshInstance3D.new()
	model.mesh = MODEL
	model.material_override = textile
	model.skin = _rig.create_skin_from_rest_transforms()
	model.skeleton = NodePath("..")
	_rig.add_child(model)
	animate(0.,0.,true)


func _bone(label: String, parent: int, pivot: Vector3) -> int:
	var id := _rig.add_bone(label)
	if parent >= 0:
		_rig.set_bone_parent(id, parent)
		pivot -= _rig.get_bone_global_rest(parent).origin
	_rig.set_bone_rest(id, Transform3D(Basis.IDENTITY,pivot))
	return id


func _rotate(id: int, angles: Vector3) -> void:
	_rig.set_bone_pose_rotation(id, Quaternion.from_euler(angles))


func animate(delta: float, speed: float, grounded: bool) -> void:
	_time += delta
	_pace = lerpf(_pace,speed,1.-exp(-17.*delta))
	if grounded:
		if _air_time > .17:
			_impact = minf(1.,_air_time/.43)
		_air_time = 0.
	else:
		_air_time += delta
		_descent = smoothstep(.13,.52,_air_time)
	_impact = move_toward(_impact,0.,delta*4.3)
	_air = move_toward(_air,0. if grounded else 1.,delta*8.4)
	var moving := smoothstep(.045,.93,_pace)
	var run := smoothstep(2.20,5.85,_pace)
	var cadence := clampf(.74+_pace*.265,.74,1.43)+.41*run
	var before := _phase
	_phase = fposmod(_phase+delta*cadence*moving*(1.-_air),1.)
	if grounded and speed>.48 and (_phase < before or (before<.5 and _phase>=.5)):
		footfall.emit()

	var advance := moving*(1.-_air)
	var oscillation := sin(TAU*(_phase+.063))*advance
	var twist := cos(TAU*(_phase+.13*run))*advance
	var bounce := cos(TAU*2.*(_phase-.084*run))*advance
	var breath := sin(_time*2.43)
	var crouch := .054*_impact*(1.-_air)
	var sway := -.026*oscillation*(1.-.38*run) + .004*sin(_time*1.63)+.013*(1.-moving)
	var y := HEIGHT-advance*(.046+.039*run)-bounce*(.021+.023*run)-crouch
	var pelvis := Basis.from_euler(Vector3(0,-.084*twist,.024*oscillation))
	var hip := Vector3(sway,y,0.)

	# 两脚共用一个骨盆高度，触地时限制腿长，避免脚跟离地。
	var steps: Array[Vector4] = []
	for i in 2:
		var s := i*2.-1.
		var cycle := fposmod(_phase+.5*i,1.)
		var foot := _target(s,cycle,moving,run,cadence)
		steps.append(foot)
		var pivot := pelvis*Vector3(HIP_WIDTH*s,0.,0.)
		var offset := Vector2(foot.x-sway-pivot.x,foot.z-pivot.z)
		var reach := sqrt(maxf(.08,pow(THIGH*2.-.0005,2.)-offset.length_squared()))
		hip.y = minf(hip.y,foot.y+reach-pivot.y)
	_rig.set_bone_pose_position(PELVIS,hip)
	_rig.set_bone_pose_rotation(PELVIS,pelvis.get_rotation_quaternion())

	var lean := -.037-.047*advance-.161*run*advance-.154*_air-1.04*crouch
	var body := Vector3(lean+.004*breath,.177*twist,-.04*oscillation)
	_rotate(CHEST,body)
	_rig.set_bone_pose_position(CHEST,Vector3(0.,.091+.0027*breath,0.))
	_rotate(HEAD,Vector3(-.87*lean+.013*bounce+.007*breath,-.081*twist+.017*sin(_time*1.38),.011*oscillation))
	_rotate(PACK,Vector3(.018*bounce,-.015*twist,.023*oscillation))
	_rig.set_bone_pose_position(PACK,Vector3(0,.195+.009*bounce+.006*_air,.167+.004*advance))
	for i in 2:
		var s := i*2.-1.
		var id := 4+i*5
		var arm := s*cos(TAU*(_phase+.18*run-.026))*advance
		var lift := -.116-.19*run+arm*(.435+.366*run)+s*.011*breath
		var flare := .082+.028*advance+.24*_air
		var jump := -.14-s*(.76-.46*_descent)
		_rotate(id,Vector3(lerpf(lift,jump,_air),s*(.097+.094*run),s*flare))
		var elbow := .224+.981*run+.156*advance+.115*arm
		_rotate(id+1,Vector3(lerpf(elbow,1.1-.41*_descent,_air),.047*s,-.053*s))
		var grip := .26+.60*run+.11*_air
		_rotate(14+i*2,Vector3(0.,0.,-s*grip*.69))
		_rotate(15+i*2,Vector3(0.,0.,-s*grip*.86))
		_solve_leg(id+2,s,hip,pelvis,steps[i])


# 脚踝目标包含鞋底滚动时的抬升量。支撑期相对躯干向后平移，摆动期平滑收腿。
func _target(s: float, cycle: float, moving: float, run: float, cadence: float) -> Vector4:
	var distance := _pace/cadence
	var stance := minf(.55, .803/maxf(.01,distance))
	var reach := .5*distance*stance
	var swing := clampf((cycle-stance)/(1.-stance),0.,1.)
	var flight := sin(PI*swing)
	var z := -.917*reach+.116*run+distance*minf(cycle,stance)
	if swing>0.:
		z -= 2.*reach*smoothstep(0.,1.,swing)
		z += (.46+.39*run)*swing*(1.-swing)*(1.-2.*swing)-.175*run*flight
	var toe := .19*(1.-run)
	var roll := -.42-.39*run
	var angle := toe*(1.-smoothstep(0.,.31,cycle/stance)) + roll*smoothstep(.60,1.,cycle/stance)
	angle += (toe-roll)*smoothstep(.12,.91,swing)
	angle -= (.15+.49*run)*flight
	var lift := moving*(.061+.201*run)*flight*(1.51-.97*swing)
	var airborne := _descent
	angle = lerpf(angle*moving, (-.52+.32*airborne) if s<0. else (-.066-.18*airborne),_air)
	z = lerpf(z*moving,.30-.15*airborne if s<0. else -.32+.14*airborne,_air)
	lift = lerpf(lift,.20+.046*s-.147*airborne,_air)
	# 鞋跟与鞋尖的支撑点沿弧形鞋底移动，保持支撑面贴地。
	var c := cos(angle)
	var t := sin(angle)
	var height := maxf(ANKLE*c+maxf(.047*t,-.138*t),.0776*c+.078*t)
	height = maxf(height,maxf(.0799*c-.158*t,.0706*c-.194*t))+maxf(0.,lift)
	z += (1.-_air)*(1.-flight)*(.076*t+(.066 if t>=0. else -.185)*(1.-c))
	var x := s*(.084-.022*moving+.016*flight+.027*_air)
	return Vector4(x,height,z,angle)


func _solve_leg(id: int, s: float, hip: Vector3, pelvis: Basis, target: Vector4) -> void:
	var start := hip+pelvis*Vector3(HIP_WIDTH*s,0.,0.)
	var line := Vector3(target.x,target.y,target.z)-start
	# 朝前略向外屈膝，先在角色坐标中求解，再变回各自父骨骼的相对旋转。
	var pole := Vector3(s*.106,0,-1)
	var bend := (pole-pole.project(line)).normalized()*sqrt(maxf(0.,THIGH*THIGH-.25*line.length_squared()))
	var thigh := Quaternion(Vector3.DOWN,(.5*line+bend).normalized())
	var calf := Quaternion(Vector3.DOWN,(.5*line-bend).normalized())
	var foot := Quaternion.from_euler(Vector3(target.w,-.07*s,0))
	_rig.set_bone_pose_rotation(id,pelvis.get_rotation_quaternion().inverse()*thigh)
	_rig.set_bone_pose_rotation(id+1,thigh.inverse()*calf)
	_rig.set_bone_pose_rotation(id+2,calf.inverse()*foot)

