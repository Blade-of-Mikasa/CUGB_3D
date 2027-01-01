extends Node3D
## Doors are visual guides. The movement capsule is never blocked by an animating leaf.
const Batch=preload("res://batch.gd")
const Academic=preload("res://academic.gd")
const Modern=preload("res://modern.gd")
var doors:Array[Door]=[]
var glass:=StandardMaterial3D.new()
var student:CharacterBody3D

class Door:
	var center:Vector3
	var left:Node3D
	var right:Node3D
	var width:float
	var fraction:=0.
	var open:=false

func install(player:CharacterBody3D,places:Array):
	name="入口门扇"
	student=player
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color(.218,.345,.381,.427)
	glass.metallic=.361
	glass.roughness=.135
	glass.cull_mode=BaseMaterial3D.CULL_DISABLED
	for a in places:
		var size:=Vector2(4.,2.875)
		if Academic.has(a.id):size=Vector2(2.24,2.59)
		if a.use=="宿舍":size=Vector2(2.408,2.681)
		if Modern.has(a.id):size=Vector2(2.34,2.784)
		if a.id==627109330:size=Vector2(2.287,2.815)
		for side in [-1,1]:
			var dim:=size
			var pos:=Vector3(0,0,a.front if side==1 else a.back)
			if a.id==244249227:
				dim=Vector2(3.18,2.694) if side==1 else Vector2(5.,2.955)
				if side==1:pos.z+=.571
			if a.id in [171762249,171762553,171762556] and side==1:dim.x=2.63
			_add(a,pos,0. if side>0 else PI,dim)
		if a.id==299166889:
			for z in [-42.6,-32.]:
				_add(a,Vector3(0,0,z),PI if z< -40. else 0.,size)
		if a.id==244249221 or a.id==627109330:
			_add(a,Vector3(a.w*.5,0,0),PI*.5,size)
		if a.id==171762249:
			for s in [-1,1]:
				_add(a,Vector3(a.w*.5*s,0,-1),s*PI*.5,size)

func _add(a,p:Vector3,angle:float,size:Vector2):
	var origin:Vector3=a.pos+p.rotated(Vector3.UP,a.turn)
	var d:=Door.new()
	d.center=origin
	d.width=size.x*.5
	var anchor:=Node3D.new()
	add_child(anchor)
	anchor.position=origin
	anchor.rotation.y=a.turn+angle
	var h:=size.y
	var w:=d.width
	for s in [-1,1]:
		var b:=Batch.new(anchor,"滑门",Vector3(w*.5*s,0,-.137))
		var pane:=MeshInstance3D.new()
		var quad:=QuadMesh.new()
		quad.size=Vector2(w-.055,h-.114)
		quad.material=glass
		pane.mesh=quad
		pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pane.visibility_range_end=112.
		pane.position.y=h*.5
		b.node.add_child(pane)
		var finish:="555b57" if a.use=="宿舍" else "807a6d"
		for k in [-1.,1.]:
			b.box(Vector3((w*.5-.031)*k,h*.5,0),Vector3(.057,h,.079),finish,false,0,Batch.METAL)
			b.box(Vector3(0,h*.5+k*(h*.5-.051),0),Vector3(w,.091,.105),finish,false,0,Batch.METAL)
		b.box(Vector3(0,.153,0),Vector3(w-.055,.142,.048),"a7a79d",false,0,Batch.METAL)
		b.box(Vector3(0,1.235,0),Vector3(w-.055,.067,.036),"cdccc2")
		b.box(Vector3(0,1.188,0),Vector3(w-.055,.016,.036),"b48d5f")
		for j in 5:
			var p0:=Vector3(-.245+j*.122,1.233,.021)
			b.box(p0,Vector3(.076,.033,.009),"6f877b")
		b.flush(114.)
		if s<0:d.left=b.node
		else:d.right=b.node
	doors.append(d)

func _process(dt:float):
	update(student.global_position,dt)

func update(p:Vector3,dt:float):
	for door in doors:
		var dist:=door.center.distance_squared_to(p)
		var open:=dist < (20.25 if door.open else 15.21) and absf(p.y-door.center.y)<2.17
		if not open and door.fraction<=0.:continue
		door.open=open
		var f:=move_toward(door.fraction,1. if open else 0.,dt*(2.83 if open else 1.539))
		if door.fraction==f:continue
		door.fraction=f
		var slide:float=door.width*(.5+smoothstep(0.,1.,f))
		door.left.position.x=-slide
		door.right.position.x=slide
