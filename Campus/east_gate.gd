extends RefCounted
## 东门。两翼以圆弧放样，文字只朝学院路，校内侧保留伸缩门。
const Batch = preload("res://batch.gd")
const FONT_HEIGHT := 1.19
const RADIUS := 23.6
const ANGLE := .109
const BASE := .232
const IVORY := "c7c7c1"
const STEEL := "383c3c"

static func build(parent: Node3D):
	var b := Batch.new(parent,"东门双翼柱廊",Vector3(519,0,4))
	var detail := Batch.new(b.node,"刻字、石缝与伸缩栅")
	var holiday := Batch.new(b.node,"节日灯笼")
	holiday.node.add_to_group("festival")
	holiday.node.visible = false
	_pavement(b,detail)
	for side in [-1,1]:
		_colonnade(b,detail,holiday,side)
		_retractable(b,detail,side)
	b.flush(500.)
	detail.flush(138.)
	holiday.flush(202.)

static func _arc(t:float,side:int)->Vector3:
	return Vector3(RADIUS*(1.-cos(t)),BASE,side*(4.976+sin(t)*RADIUS))

static func _colonnade(b,d,festive,side:int):
	for i in 7:
		var a := i*ANGLE
		var p := _arc(a,side)
		var yaw := a*side
		var basis := Basis(Vector3.UP,yaw)
		b.box(p+Vector3.UP*2.78,Vector3(1.51,5.56,.781),IVORY,true,yaw,Batch.CEMENT)
		b.box(p+Vector3.UP*.16,Vector3(1.523,.324,.795),"929391",false,yaw,Batch.GRANITE)
		for k in range(1,5):
			d.box(p+Vector3.UP*k*1.106,Vector3(1.536,.019,.793),"737574",false,yaw,Batch.CEMENT)
		for sign_x in [-1,1]:
			d.box(p+basis*Vector3(.759*sign_x,2.85,0),Vector3(.009,5.28,.018),"949593",false,yaw)
			d.box(p+basis*Vector3(0,2.79,.395*sign_x),Vector3(.021,5.54,.011),"a2a3a2",false,yaw)
		if i==6: continue
		var mid := _arc(a+.5*ANGLE,side)
		var bearing := (a+.5*ANGLE)*side
		var direction := Basis(Vector3.UP,bearing)
		var face := mid+direction*Vector3(.344,.89,0)
		b.box(face,Vector3(.376,1.78,1.454),"5d3633",true,bearing,Batch.POLISHED)
		d.box(face+direction*Vector3(.196,0.,0.),Vector3(.024,1.715,1.407),"542d2b",false,bearing,Batch.POLISHED)
		var glyph := "中国地质大学"[5-i] if side>0 else "中国地质大学"[i]
		_inscription(b.node,glyph,face+direction*Vector3(.225,.024,0),PI*.5+bearing)
		# Narrow railings behind each tablet are visible from the inner square.
		for j in 18:
			var post := mid+direction*Vector3(-.5,0,(j-8.5)*.106)
			d.tube(post,post+Vector3.UP*1.983,.023,"606360")
		for h in [.12,1.68,1.9]:
			d.box(mid+direction*Vector3(-.502,h,0),Vector3(.049,.034,1.86),"777875",false,bearing,Batch.METAL)
		d.box(mid+Vector3.UP*5.498,Vector3(.37,.073,.675),"767771",false,bearing,Batch.METAL)
		d.box(mid+Vector3.UP*5.452,Vector3(.32,.037,.58),"e2e2d8",false,bearing,Batch.POLISHED)
		_lantern(festive,mid)
	# Tighter panel spacing than the pillars gives a visibly curved soffit.
	for j in range(-1,37):
		var theta := ANGLE*(j+.5)/6.
		var pos := _arc(theta,side)
		var yaw := theta*side
		var length := (RADIUS+.913)*ANGLE/6.
		for k in 2:
			var c := pos+Vector3.UP*(6.125+k*1.12)
			var paint:String = ["c4c6c2","bec1be","bdbfba","c4c3bf"][posmod(j/2+k*3,4)]
			b.box(c,Vector3(1.63,1.118,length),paint,false,yaw,Batch.CEMENT)
		b.box(pos+Vector3.UP*7.87,Vector3(1.694,.149,length+.002),"a3a6a4",false,yaw,Batch.GRANITE)
		d.box(pos+Vector3.UP*6.685,Vector3(1.643,.023,length),"828581",false,yaw)
		if j%2==0:
			var line_start := _arc(ANGLE*j/6.,side)
			d.box(line_start+Vector3.UP*6.679,Vector3(1.65,2.237,.020),"878c8b",false,ANGLE*j*side/6.)

static func _inscription(parent:Node3D,glyph:String,at:Vector3,yaw:float):
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("e7dfcd")
	metal.metallic = .71
	metal.roughness = .29
	var text := TextMesh.new()
	text.font = Batch.font(true)
	text.font_size = 120
	text.curve_step = 1.95
	text.pixel_size = .012
	text.depth = .087
	text.text = glyph
	text.material = metal
	var bounds := text.get_aabb()
	if bounds.size.y<.1: return
	var scale_factor := FONT_HEIGHT/maxf(bounds.size.x,bounds.size.y)
	var shape := MeshInstance3D.new()
	shape.mesh = text
	shape.basis = Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale_factor)
	shape.position = at-shape.basis*bounds.get_center()
	shape.visibility_range_end = 154.
	parent.add_child(shape)

static func _retractable(b,d,side:int):
	# Folded against the innermost piers, leaving a generous opening to walk through.
	var origin := Vector3(-.55,BASE,side*4.59)
	b.box(origin+Vector3(0,.857,-side*.901),Vector3(.526,1.72,1.854),"",true)
	for i in 15:
		var p := origin-Vector3.BACK*(side*i*.125)
		for s in [-1,1]:
			var top := p+Vector3(s*.201,1.86,0)
			b.tube(p+Vector3(s*.201,.105,0),top,.041,STEEL)
			d.tube(top,p+Vector3(s*.124,1.95,0),.041,STEEL)
			if i<12:
				for edge in [.19,.99]:
					d.beam(p+Vector3(s*.224,edge,0),p+Vector3(s*.224,edge+.731,-side*.375),.029,STEEL)
					d.beam(p+Vector3(s*.232,edge+.731,0),p+Vector3(s*.232,edge,-side*.375),.028,STEEL)
		d.tube(p+Vector3(-.137,1.951,0),p+Vector3(.137,1.951,0),.044,STEEL)
		if i%3==0:
			d.tube(p+Vector3(-.19,.092,0),p+Vector3(.19,.092,0),.181,"262628",0)
	var post := origin-Vector3.BACK*(side*1.946)
	b.box(post+Vector3.UP*.93,Vector3(.56,1.77,.307),"343733",false,0,Batch.METAL)
	d.box(post+Vector3(.283,.93,0),Vector3(.032,1.49,.22),"666b6d",false,0,Batch.METAL)
	for k in 4:
		d.box(post+Vector3(.296,.41+.33*k,0),Vector3(.026,.093,.216),"c99643",false,0,Batch.METAL)

static func _pavement(b,d):
	var top := BASE
	b.box(Vector3(5.32,top*.5,0),Vector3(11.86,top,40.34),"c8c1b0",true,0,Batch.GRANITE)
	for s in [-1,1]:
		var start := 11.25 if s==1 else -.61
		var run := 1.165 if s==1 else 3.51
		var tilt := Basis(Vector3.BACK,-s*atan2(top+.031,run))
		var at := Vector3(start+s*run*.5,(top-.031)*.5,0)
		b.block(at-tilt.y*.069,Vector3(Vector2(run,top+.031).length(),.138,40.34),"",true,tilt)
		if s<0:
			b.block(at-tilt.y*.058,Vector3(Vector2(run,top+.031).length(),.119,40.34),"b6b0a3",false,tilt,Batch.GRANITE)
		else:
			for i in 2:
				var p := Vector3(start+.25+.555*i,.082-i*.055,0)
				b.box(p,Vector3(.57,.139-.067*i,40.35),"89867f",false,0,Batch.GRANITE)
				d.box(Vector3(start+.003+i*.553,.176-.098*i,0),Vector3(.039,.097,40.386),"514f4a",false,0,Batch.CEMENT)
		for z in [8.5,14.5]:
			b.box(Vector3(5.31,top+.0009,s*z),Vector3(11.78,.005,.156),"969285",false,0,Batch.POLISHED)
	# Steel tracks guide the two sliding sections.
	for k in [-1,1]:
		b.box(Vector3(-.431+.181*k,top+.003,0),Vector3(.051,.023,9.2),"606463",false,0,Batch.METAL)
	for z in [-5.4,6.05]:
		d.tube(Vector3(4.2,top-.015,z),Vector3(4.2,top+.009,z),.741,"535550")
		d.tube(Vector3(4.2,top+.007,z),Vector3(4.2,top+.012,z),.66,"757370")
		for j in range(-3,4): d.box(Vector3(4.2+.063*j,top+.015,z),Vector3(.016,.008,.46),"444440")

static func _lantern(b,at:Vector3):
	b.tube(at+Vector3.UP*4.65,at+Vector3.UP*5.53,.02,"69594b")
	b.globe(at+Vector3.UP*4.63,Vector3(1.08,.882,1.08),"af231b",Batch.LAMP)
	for k in [-1,1]:
		b.tube(at+Vector3.UP*(4.63+.425*k),at+Vector3.UP*(4.63+.494*k),.435,"b08a38")
	b.tube(at+Vector3.UP*3.89,at+Vector3.UP*4.13,.061,"e29c38")
	b.tube(at+Vector3.UP*3.62,at+Vector3.UP*3.92,.137,"c24220",0)
