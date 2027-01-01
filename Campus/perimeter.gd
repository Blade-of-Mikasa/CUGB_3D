extends RefCounted
## Street context beyond the campus survey. The station is a closed exterior.
const Batch=preload("res://batch.gd")
const ROAD=565.5
const PAINT="e5e0d4"
const STONE="a9a69f"
const METAL="868988"
const DISTRICT=["8c928b","9d998a","927e74","8d9395","877974","6d7880","aea699","ab9584","aea393"]
static func build(g):
	var p=g.paving
	var b=g.prop
	var district=Batch.new(p.node,"海淀街景")
	var rnd=RandomNumberGenerator.new()
	rnd.seed=319529
	# Service lanes, paired centre lines and a pedestrian opening along the east gate axis.
	p.box(Vector3(ROAD,.008,0),Vector3(29,.028,1460),"747473",false,0,Batch.PAVEMENT)
	for s in [-1,1]:
		var x:float=ROAD+14.5*s
		p.box(Vector3(x+.15*s,.059,0),Vector3(.3,.125,970),STONE,false,0,Batch.GRANITE)
		p.box(Vector3(x+3.23*s,.047,0),Vector3(6.1,.098,960),"a89d90",false,0,Batch.PAVERS)
		p.box(Vector3(x+6.465*s,.015,0),Vector3(.274,.045,950),STONE,false,0,Batch.GRANITE)
		p.box(Vector3(x+7.49*s,.019,0),Vector3(1.83,.064,950),"698344",false,0,Batch.GRASS)
		p.box(Vector3(x+s*2.89,.096,0),Vector3(.334,.009,860),"bc995c",false,0,Batch.TILE)
		# Break the planting strip at the entrance.
		p.box(Vector3(x+7.6*s,.055,4),Vector3(3.1,.034,9.42),STONE,false,0,Batch.TILE)
		p.box(Vector3(x+11.513*s,.014,0),Vector3(6.42,.028,950),"a99e90",false,0,Batch.TILE)
		for k in [-1,1]:
			var z:float=4+k*224.5
			p.box(Vector3(ROAD+.18*s,.025,z),Vector3(.141,.006,441),"edb231",false,0,Batch.RUBBER)
			p.box(Vector3(ROAD+10.94*s,.025,z),Vector3(.14,.006,441),PAINT,false,0,Batch.RUBBER)
			for j in 55:
				for line in [3.82,7.39]:
					p.box(Vector3(ROAD+line*s,.025,4+k*(8.65+j*8)),Vector3(.139,.006,3),PAINT,false,0,Batch.RUBBER)
			for j in 44:
				g._tree(Vector3(x+s*7.465,0,4+k*(9.+j*8.733)),0,1.257)
				if j%4==1:_streetlight(b,Vector3(x+s*.679,0,4+k*(10.13+j*8.733)),s)
				if j%4!=0:g._tree(Vector3(x+s*7.486,0,4+k*(12.316+j*8.733)),4,1.133)
			for j in 16:
				var post:=Vector3(x+s*.72,.05,4+k*(5.3+j*1.66))
				b.tube(post,post+Vector3.UP*.787,.116,METAL)
				b.tube(post+Vector3.UP*.59,post+Vector3.UP*.669,.125,"b74837",Batch.RUBBER)
		p.box(Vector3(ROAD+5.68*s,.025,4+5.74*s),Vector3(10.51,.006,.38),PAINT,false,0,Batch.RUBBER)
		var z:float=4+s*22.811
		for xoffset in [2.07,5.61,9.11]:
			var mark:=Vector3(ROAD+s*xoffset,.027,z)
			p.box(mark,Vector3(.23,.008,4.25),PAINT,false,0,Batch.RUBBER)
			for direction in [-1,1]:
				p.box(mark+Vector3(direction*.32,.0005,-s*1.379),Vector3(.229,.009,1.56),PAINT,false,-s*direction*.441,Batch.RUBBER)
		var arm:=Vector3(x+s*.761,0,4+s*4.51)
		_signal(b,arm,s)
	for i in 32:
		p.box(Vector3(551.48+i*.904,.026,4),Vector3(.476,.008,6.24),PAINT,false,0,Batch.RUBBER)
	_station(b)
	p.box(Vector3(598.18,.013,0),Vector3(5.47,.061,873),"637742",false,0,Batch.GRASS)
	for i in 101:
		var z:float=i*8.06-403.
		if absf(z-4.)<5.87:continue
		g._tree(Vector3(597.9,.04,z),0,1.349)
		g._tree(Vector3(596.48,.04,z+2.99),4,1.382)
	# Additional street fronts at the north and west edges.
	for i in [-1,1]:
		p.box(Vector3(0,.009,353.2*i),Vector3(1102,.022,17.1),"747574",false,0,Batch.PAVEMENT)
		for s in [-1,1]:
			p.box(Vector3(0,.021,353.2*i+.17*s),Vector3(1098,.007,.112),"d8ad53",false,0,Batch.RUBBER)
			p.box(Vector3(0,.021,353.2*i+9.93*s),Vector3(1098,.045,2.66),STONE,false,0,Batch.PAVERS)
			for j in 109:
				p.box(Vector3(-537.+j*10,.022,353.2*i+4.11*s),Vector3(4.,.006,.143),PAINT,false,0,Batch.RUBBER)
		for j in 120:
			g._tree(Vector3(-540.+j*9.,0,366.*i),3,1.258)
	for j in 87:
		g._tree(Vector3(-558,0,-355.+j*8.55),0,1.238)
	for n in 3:
		for s in [-1,1]:
			for i in 24:
				var z:float=s*(393.+98*n+rnd.randf_range(0.,29.))
				var center:=Vector3(-748.+65*i,0,z)
				_block(district,center,n,rnd,false)
			for i in 14:
				var x:float=s*(616.+103*n+rnd.randf_range(0.,16.))
				var center:=Vector3(x,0,-349.+55*i)
				_block(district,center,n,rnd,true)
	district.flush_tiles(152.,1218.,false)

static func _block(b,center:Vector3,layer:int,r:RandomNumberGenerator,rotate:bool):
	var w:=r.randf_range(24.,47.)
	var d:=r.randf_range(14.,25.)
	var floors:=r.randi_range(4,10)+layer*2
	if r.randf()<.09:floors+=5
	var h:=floors*3.5+.8
	var face:String=DISTRICT[r.randi()%DISTRICT.size()]
	var along:=Vector3.BACK if rotate else Vector3.RIGHT
	var out:Vector3=Vector3.LEFT*signf(center.x) if rotate else Vector3.FORWARD*signf(center.z)
	var yaw:=PI*.5 if rotate else 0.
	b.box(center+Vector3.UP*(h*.5),Vector3(w,h,d),face,false,yaw,Batch.SKYLINE)
	b.box(center+Vector3.UP*h,Vector3(w+.61,.67,d+.61),"756c64",false,yaw)
	b.box(center+Vector3.UP*(h+1.6)+along*(w*.19),Vector3(w*.239,3.04,d*.413),"8f8982",false,yaw)
	var bays:=r.randi_range(1,4)
	for j in bays:
		var pos:Vector3=center+out*(d*.5)+along*(w*((.5+j)/bays-.5))
		b.box(pos+Vector3.UP*(h*.5),Vector3(4.75,h+.677,2.8),face,false,yaw,Batch.SKYLINE)
		if layer==0:
			b.box(pos+Vector3.UP*(h+1.95)-out*3.7,Vector3(4.29,2.649,2.93),"636669",false,yaw)
			b.box(pos+Vector3.UP*(h*.5)+along*2.14,Vector3(.518,h+.58,3.05),"6b6660",false,yaw)
	if layer>0:return
	b.box(center+Vector3.UP*2.061,Vector3(w+2.7,4.13,d+3.041),"5d5854",false,yaw,Batch.SKYLINE)
	b.box(center+Vector3.UP*4.263,Vector3(w+3.4,.305,d+4.08),face,false,yaw)
	for j in 3:
		b.box(center+Vector3.UP*(h+.963)+along*(j*3.6-w*.325),Vector3(2.05,1.277,3.92),"646464",false,yaw)
	if r.randf()>.38:
		b.box(center+out*(d*.5+1.964)+Vector3.UP*3.5,Vector3(w*.723,1.091,.366),"874536" if bays%2 else "364957",false,yaw)

static func _streetlight(b,at:Vector3,s:int):
	var arm:=Vector3(-s*3.141,10.6,0)
	b.tube(at,at+Vector3.UP*9.273,.175,"787b7d")
	b.tube(at,at+Vector3.UP*1.52,.255,"505653")
	b.tube(at+Vector3.UP*9.04,at+arm,.119,"888985")
	b.tube(at+Vector3.UP*7.974,at+arm*.67+Vector3.UP*2.814,.073,"878983")
	b.box(at+arm,Vector3(1.24,.169,.407),"6f716f")
	b.box(at+arm-Vector3.UP*.091,Vector3(1,.044,.359),"ffe4c6",false,0,Batch.LANTERN)

static func _signal(b,at:Vector3,s:int):
	var top:=at+Vector3.UP*6.13
	b.tube(at,top,.239,"6f7476")
	b.tube(top,top+Vector3.LEFT*s*9.35,.169,METAL)
	for i in [3.,7.577]:
		var c:Vector3=top+Vector3(-s*i,-.438,s*.187)
		b.box(c,Vector3(1.47,.53,.261),"2c3335")
		for k in [-1,0,1]:
			var q:=c+Vector3(.464*k,0,s*.13)
			b.tube(q,q+Vector3.BACK*.117*s,.328,"d9412e" if k==1 else "404140",Batch.LAMP if k==1 else 0)
	var foot:=at+Vector3(0,2.522,0)
	b.box(foot,Vector3(.286,.961,.446),"232932")
	for i in [0,1]:
		var q:=foot+Vector3(-s*.146,.212-.431*i,0)
		b.tube(q,q+Vector3.LEFT*.082*s,.297,"3fb371" if i==1 else "43413e",Batch.LAMP if i==1 else 0)

static func _station(b):
	var at:=Vector3(539.27,0,72.)
	b.box(at+Vector3.UP*.348,Vector3(5.28,.627,14.2),"978d83",true,0,Batch.GRANITE)
	b.box(at+Vector3.UP*3.3,Vector3(5.65,.529,14.76),"727475",false,0,Batch.METAL)
	b.box(at+Vector3.UP*1.883,Vector3(5.07,2.65,13.894),"434d4f",true)
	for s in [-1,1]:
		for j in 9:
			var center:=at+Vector3(s*2.554,1.883,-6.213+j*1.55)
			b.box(center,Vector3(1.51,2.38,.037),"487889",false,s*PI*.5,Batch.GLASS)
			b.box(center+Vector3(0,0,.772),Vector3(.131,2.5,.078),"747a7b",false,0,Batch.METAL)
	var fascia:=at+Vector3(0,3.157,-7.359)
	b.box(fascia,Vector3(5.669,.814,.249),"254464")
	b.box(fascia+Vector3(0,-.368,-.134),Vector3(5.65,.076,.026),"cc749f")
	b.sign3d("A    学 院 桥    Xueyuan Qiao",fascia+Vector3(0,.025,-.148),.302,PI)
	b.box(at+Vector3(0,1.551,-7.032),Vector3(4.627,2.948,.091),"27343d",false,PI,Batch.GLASS)
	for s in [-1,1]:
		b.box(at+Vector3(s*2.46,1.555,-7.062),Vector3(.378,3.11,.482),"b5b5ad",false,0,Batch.METAL)
	b.box(at+Vector3(0,.207,-7.461),Vector3(4.58,.381,.819),"a29b91",true,0,Batch.GRANITE)
