extends RefCounted
## Smaller landmarks from the northbound walk, and the west garden behind 教五.
const B=preload("res://batch.gd")
const Props=preload("res://props.gd")
const STEEL="838884"
const BRONZE="534b42"
const FRAME="474b49"
const HONEY="dfceaa"
const TAN="9f9583"
const WHITE="ddddd9"
const LOW="5d635d"

static func build(g):
	var b:=B.new(g.prop.node,"沿街门楼")
	var d:=B.new(b.node,"近景")
	_north(b,d)
	_east_annex(b,d)
	_jing(g,b,d)
	_clinic(b,d)
	b.flush_tiles(104.,412.)
	d.flush_tiles(104.,121.)

static func _north(b,d):
	var p:=Vector3(140.48,0,-329.63)
	for s in [-1,1]:
		var corner:=p+Vector3(s*7.91,0,0)
		b.box(corner+Vector3.UP*4.231,Vector3(2.445,8.46,3.491),"766f65",true,0,B.PANEL)
		for step in 4:
			b.box(corner+Vector3.UP*(8.296+.199*step),Vector3(2.967-step*.302,.221,3.917-step*.23),"827b70",false,0,B.GRANITE)
		b.box(corner+Vector3.UP*7.91,Vector3(2.762,.214,3.62),"5e584f",false,0,B.GRANITE)
		b.box(corner+Vector3.UP*.23,Vector3(2.556,.463,3.582),"57534f",false,0,B.GRANITE)
		for j in [-1,1]:
			var plaque:Vector3=corner+Vector3(0,3.244,j*1.77)
			d.box(plaque,Vector3(1.799,1.281,.111),LOW,false,0,B.METAL)
			d.box(plaque+Vector3(0,0,j*.072),Vector3(1.703,1.206,.044),"242625")
			d.sign3d("中 北 门",plaque+Vector3(0,0,j*.105),.296,0. if j>0 else PI,"d3bd86")
		for j in [-1,1]:
			var col:=p+Vector3(s*4.571,0,j*.551)
			b.tube(col,col+Vector3.UP*5.213,.589,"858179",B.GRANITE)
			b.tube(col,col+Vector3.UP*.432,.713,LOW,B.GRANITE)
			b.tube(col+Vector3.UP*4.93,col+Vector3.UP*5.23,.721,LOW,B.GRANITE)
			b.box(col+Vector3.UP*1.613,Vector3(.487,3.26,.498),"",true)
		b.box(p+Vector3(s*8.05,.031,5.42),Vector3(4.,.098,12.51),"a89e90",false,0,B.PAVERS)
		for j in 4:
			var bar:=p+Vector3(s*6.413,0,1.557+j*1.631)
			d.tube(bar,bar+Vector3.UP*.816,.142,STEEL)
			d.tube(bar+Vector3.UP*.63,bar+Vector3.UP*.711,.15,"c44839")
		var column:=p+Vector3(5.96*s,0,3.91)
		d.box(column+Vector3.UP*.482,Vector3(.198,.947,.394),STEEL,false,0,B.METAL)
		d.box(column+Vector3.UP*.949,Vector3(.237,.059,.411),FRAME)
		d.box(column+Vector3.UP*.961+Vector3(0,0,.179),Vector3(.158,.066,.093),"338c63",false,0,B.LAMP)
	b.box(p+Vector3.UP*5.732,Vector3(13.612,1.44,1.694),"94877a",false,0,B.GRANITE)
	b.box(p+Vector3.UP*6.535,Vector3(13.752,.235,2.038),"67665f",false,0,B.GRANITE)
	for s in [-1,1]:
		d.box(p+Vector3(0,5.089,s*.864),Vector3(13.42,.133,.194),BRONZE,false,0,B.METAL)
		b.sign3d("中  国  地  质  大  学",p+Vector3(0,5.803,s*.896),.784,0. if s>0 else PI,"322e29",true)
		for j in 2:
			d.box(p+Vector3(s*(3.6+.322*j),4.986,0),Vector3(.197,.056,1.043),"f9e4c1",false,0,B.LANTERN)
	# Keep the central walking path aligned with 中北路.
	_kiosk(b,d,p+Vector3(-2.687,0,4.63),0.)
	for j in 14:
		b.box(p+Vector3(-6.16+j*.891,.046,15.65),Vector3(.464,.012,4.024),"dedbd0",false,0,B.RUBBER)
	for s in [-1,1]:
		for j in 6:
			var post:=p+Vector3(6.382*s,0,20.63+j*2.432)
			b.tube(post,post+Vector3.UP*.529,.307,"878079",B.GRANITE)
			d.globe(post+Vector3.UP*.58,Vector3(.315,.257,.315),"9a948b",B.GRANITE)
			if j==5:continue
			d.beam(post+Vector3.UP*.471,post+Vector3(0,.223,1.22),.022,FRAME)
			d.beam(post+Vector3(0,.223,1.22),post+Vector3(0,.471,2.432),.022,FRAME)
		for j in 3:
			Props.lamp(d,p+Vector3(s*6.502,0,11.39+j*12.283))
	b.box(p+Vector3(0,.016,-8.621),Vector3(14.728,.047,18.85),"7d7973",false,0,B.PAVEMENT)

static func _kiosk(b,d,at:Vector3,yaw:float):
	var orient:=Basis(Vector3.UP,yaw)
	b.box(at+Vector3.UP*1.301,Vector3(1.781,2.6,2.437),"354149",true,yaw,B.PANEL)
	b.box(at+Vector3.UP*2.745,Vector3(2.189,.319,2.859),FRAME,false,yaw,B.METAL)
	d.box(at+Vector3.UP*2.923,Vector3(2.241,.058,2.899),STEEL,false,yaw,B.METAL)
	for i in 4:
		var a:=yaw+PI*.5*i
		var dist:=1.24 if i%2==0 else .913
		var w:=1.58 if i%2==0 else 2.213
		var q:=at+Vector3(0,1.818,dist).rotated(Vector3.UP,a)
		b.box(q,Vector3(w,1.24,.04),"46616a",false,a,B.GLASS)
		d.box(q+Vector3(0,-.663,0),Vector3(w+.199,.081,.18),STEEL,false,a,B.METAL)
		d.box(q+Vector3(0,.321,0),Vector3(w,.058,.115),STEEL,false,a,B.METAL)
		d.box(q,Vector3(.059,1.25,.118),STEEL,false,a,B.METAL)
		for j in 5:
			d.box(q+Vector3(0,-1.493+.135*j,0),Vector3(w,.043,.029),"6f7779",false,a,B.METAL)
	d.sign3d("校园服务",at+orient*Vector3(0,2.749,1.447),.149,yaw)

static func _east_annex(b,d):
	_kiosk(b,d,Vector3(516.15,.0,10.672),PI*.5)
	# Loose blue and white cones along the two shoulders, as seen looking out.
	for j in [-4,-3,-2,-1,1,2,3,4]:
		var p:=Vector3(510.25,.027,4.118+j*2.026)
		d.box(p+Vector3.UP*.034,Vector3(.355,.063,.372),"2d393e",false,0,B.RUBBER)
		for k in 7:
			d.tube(p+Vector3.UP*(.062+k*.084),p+Vector3.UP*(.151+k*.084),.266-k*.031,WHITE if k in [2,5] else "2c5c89",B.RUBBER)
	# Opposite sidewalk on 学院路. The north and south portions are just street frontage.
	for s in [-1,1]:
		for j in 13:
			var at:=Vector3(600.15,0,4+s*(10.78+j*4.07))
			b.box(at+Vector3.UP*1.49,Vector3(.918,2.98,1.041),"b3aba0",false,0,B.PANEL)
			b.box(at+Vector3.UP*3.011,Vector3(1.121,.176,1.149),"d1c8b4",false,0,B.GRANITE)
			b.box(at+Vector3(0,.295,s*1.877),Vector3(.421,.593,3.766),TAN,false,0,B.PANEL)
			for k in 14:
				d.box(at+Vector3(0,1.445,s*(.58+.223*k)),Vector3(.043,1.747,.039),FRAME,false,0,B.METAL)
		b.box(Vector3(600.,1.85,4.+s*8.),Vector3(1.79,3.693,3.036),"c8c4b2",false,0,B.PANEL)
		b.box(Vector3(600.,3.771,4.+s*8.),Vector3(2.12,.238,3.42),"ded7bd",false,0,B.GRANITE)

static func _clinic(b,d):
	# Eastern side of the campus clinic, exterior reference only.
	var at:=Vector3(-111.108,0,-245.793)
	b.box(at+Vector3(.23,1.982,0),Vector3(.729,3.89,11.271),"914636",true,0,B.BRICK)
	b.box(at+Vector3(.607,2.01,0),Vector3(5.22,3.153,.081),"233c44",false,PI*.5,B.GLASS)
	for i in [-2,-1,0,1,2]:
		d.box(at+Vector3(.696,2.038,i*1.292),Vector3(.109,3.168,.09),FRAME,false,0,B.METAL)
	d.box(at+Vector3(.709,2.881,0),Vector3(.161,.091,5.319),FRAME,false,0,B.METAL)
	for s in [-1,1]:
		b.box(at+Vector3(1.093,2.238,5.558*s),Vector3(2.29,4.42,.688),"bcad97",true,0,B.PANEL)
		d.box(at+Vector3(.742,1.779,.156*s),Vector3(.083,.748,.039),ALLOY_COLOR,false,0,B.METAL)
	b.box(at+Vector3(1.361,4.38,0),Vector3(2.761,.786,12.),"c9c0a9",false,0,B.PANEL)
	b.sign3d("校  医  院",at+Vector3(2.766,4.385,0),.541,PI*.5,"8a3028",true)
	var notice:=at+Vector3(.661,2.181,-3.929)
	b.box(notice,Vector3(.092,1.193,2.23),"dad4c9",false,0,B.PANEL)
	b.sign3d("校医院公告栏",notice+Vector3(.062,.372,0),.16,PI*.5,"972a29")
	for i in 6:d.box(notice+Vector3(.064,.151-i*.102,0),Vector3(.025,.018,1.744-.18*(i%3)),BRONZE)
	for i in 3:
		b.box(at+Vector3(1.263+i*.382,.223-.074*i,0),Vector3(2.121,.447-.148*i,11.253-.011*i),"b6ab99",true,0,B.GRANITE)
	d.block(at+Vector3(2.559,.236,0),Vector3(1.431,.073,1.393),ASH,false,Basis(Vector3.BACK,-.363),B.METAL)
const ALLOY_COLOR="929491"
const ASH="636363"

static func _jing(g,b,d):
	# The hard court ends at x=382.57. Keep the west stairs and their path clear.
	for s in [-1,1]:
		var z:float=4.+s*24.5
		b.box(Vector3(389.22,.014,z),Vector3(12.289,.044,39.445),"72904c",false,0,B.GRASS)
		b.box(Vector3(399.05,.014,4.+12.*s),Vector3(6.28,.047,14.88),"788a49",false,0,B.GRASS)
		b.box(Vector3(389.15,.038,4.+4.745*s),Vector3(12.529,.069,.187),"a4a094",false,0,B.GRANITE)
		for i in 7:
			g._tree(Vector3(384.13,.041,4.+s*(7.214+i*5.82)),2 if i%2 else 0,1.234)
			g._tree(Vector3(393.979,.037,4.+s*(7.956+i*5.264)),2 if i%3 else 0,1.014)
		for i in 40:
			g._tree(Vector3(383.637,.028,4.+s*(5.78+.968*i)),4,1.116)
			if i<14:g._tree(Vector3(399.2,.022,4.+s*(5.89+.974*i)),4,.919)
		for i in 38:
			var q:=Vector3(389.014+.517*sin(i*.157),.058,4.+s*(5.218+.991*i))
			for k in [-1,1]:
				d.box(q+Vector3(.419*k,0,0),Vector3(.764,.053,.784),"bfb79f" if (i+k)%4 else "a6a191",false,0,B.GRANITE)
		for i in 10:
			var q:=Vector3(389.18+i*.631,.062,4.+s*(13.+i*.685))
			for k in [-1,1]:
				d.box(q+Vector3(k*.317,0,-k*.289*s),Vector3(.73,.052,.736),"aba795",false,.698*s,B.GRANITE)
		for i in 3:
			g._lawn(Vector3(386.31,.038,4.+s*(11.56+i*13.566)),2.6,11.99)
			g._lawn(Vector3(392.17,.039,4.+s*(11.56+i*13.566)),2.47,11.99)
		for i in 3:
			Props.bench(b,Vector3(391.18,.042,4.+s*(8.889+i*13.51)),-PI*.5)
	var anchor:=Vector3(391.474,.05,9.35)
	for side in [-1,1]:
		d.tube(anchor+Vector3(side*.678,0,0),anchor+Vector3(side*.678,1.36,0),.084,STEEL)
	b.box(anchor+Vector3.UP*.933,Vector3(1.892,1.084,.101),"23628d",true,0,B.METAL)
	b.box(anchor+Vector3(0,.465,-.065),Vector3(1.887,.121,.066),"d7e1d9")
	b.sign3d("晶 园",anchor+Vector3(0,.951,-.066),.384,PI)
	b.sign3d("中国地质大学（北京）",anchor+Vector3(0,1.329,-.069),.087,PI)
