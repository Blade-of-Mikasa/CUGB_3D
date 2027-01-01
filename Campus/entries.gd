extends RefCounted
## Door threshold is always at local Y=0. The public approach can sit a storey below.
const Batch = preload("res://batch.gd")
const COPING = "aea598"
const THRESHOLD = .019

static func podium(b,a,mid:float,span:float,back:float,front:float):
	var rise: float = a.pos.y
	if rise <= 0.: return
	var stone := "6d5655" if a.id==244249227 else ("774237" if a.id==171762249 else "7e756e")
	var z := (back+front)*.5
	b.box(Vector3(mid,-rise*.5,z),Vector3(span,rise,front-back),stone,true,0,Batch.PANEL)
	b.box(Vector3(mid,-.115,z),Vector3(span+.26,.22,front-back+.32),"756963",false,0,Batch.GRANITE)
	b.box(Vector3(mid,-rise+.12,z),Vector3(span+.21,.24,front-back+.28),"554b49",false,0,Batch.CEMENT)

static func approach(b,a,z:float,side:int,w:float,reach:float):
	var rise:float = a.pos.y
	if rise<=0.:
		b.box(Vector3(0,.004,z+side*2.4),Vector3(w+.6,.036,4.8),"c4bdad",false,0,Batch.GRANITE)
		return
	var library:bool = a.id==244249227 and side==1
	var major:bool = a.id in [171762249,171762553,171762556]
	var depth := maxf(3.06,reach+.52)
	if library:
		w = 20.
		depth = 6.56
	if side<0:
		w = 6.1
		depth = 3.04
	var steps := ceili(rise/.154)
	var run := (.355 if major else .335)*steps
	var stone := "c7b9a5" if major else "aba69f"
	var center := Vector3(0,(THRESHOLD-rise)*.5,z+side*depth*.5)
	b.box(center,Vector3(w+.08,rise+THRESHOLD,depth+.03),"9e9384",true,0,Batch.GRANITE)
	b.box(Vector3(0,-.011,z+side*depth*.5),Vector3(w+.21,.067,depth+.025),stone,false,0,Batch.GRANITE)
	# The capsule follows a shallow continuous plane, matching both step endpoints.
	var head := z+depth*side
	var angle := atan2(rise+.037,run)
	var slope := Basis(Vector3.RIGHT,side*angle)
	var length := Vector2(run,rise+.037).length()
	var contact := Vector3(0,THRESHOLD-(rise+.037)*.5,head+side*run*.5)
	b.block(contact-slope.y*.13,Vector3(w,.26,length),"",true,slope)
	for i in steps:
		var top := THRESHOLD-rise*(float(i+1)/steps)
		var step_z := head+side*run*(i+.5)/steps
		var high := top+rise+.074
		b.box(Vector3(0,top-high*.5,step_z),Vector3(w,high,run/steps+.002),stone,false,0,Batch.GRANITE)
		b.box(Vector3(0,top-.014,step_z+side*(.5*run/steps-.009)),Vector3(w+.016,.028,.047),"71685d",false,0,Batch.METAL)
		if major or library:
			for s in [-1,1]:
				b.box(Vector3(s*w*.32,top+.002,step_z),Vector3(.129,.006,run/steps),"493f3a",false,0,Batch.POLISHED)
	for s in [-1,1]:
		var x:float = (w*.5+.112)*s
		var rail := .91 if library else .25
		var edge := contact + Vector3(x,rail-.08,0)
		b.block(edge,Vector3(.34,.16,length+.13),COPING,false,slope,Batch.GRANITE)
		for i in steps:
			var y := rail+THRESHOLD-rise*(i+.5)/steps-.075
			var d := y+rise+.1
			b.box(Vector3(x,y-d*.5,head+side*run*(i+.5)/steps),Vector3(.31,d,run/steps+.005),"847269",true,0,Batch.CEMENT)
		if library or (not major and rise>.56) or side<0:
			var at := Vector3(s*(w*.5-.11),THRESHOLD,head)
			var end := at + Vector3(0,-rise,side*run)
			b.tube(at+Vector3.UP*1.00,end+Vector3.UP*1.,.055,"bdc0c3")
			var n := maxi(2,ceili(length/1.35))
			for j in n+1:
				var leg := at.lerp(end,float(j)/n)
				b.tube(leg-Vector3.UP*.15,leg+Vector3.UP,.047,"b3b7bc")
