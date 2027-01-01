extends RefCounted
## Corridor-side woodwork, transoms and recessed noticeboards.
const Batch=preload("res://batch.gd")
const STAINLESS="a7a9a8"
const PORCELAIN="e1ddd5"
const SMOKE="605852"
const WALNUT="96745a"
const SAND="bd9e7b"
const DISPLAY=["b86539","b9693b","c37440","bf6935"]
const HALL=1.72

static func room(b,x:float,w:float,d:float,h:float,s:int,use:String,number:int)->void:
	var wall:=s*HALL
	var dorm:=use=="宿舍"
	var wood:="8e6347" if dorm else "b49b7b"
	var trim:="745745" if dorm else "927965"
	var yaw:=PI if s>0 else 0.
	var door_h:=2.338
	var base:=Vector3(x,0,wall)
	for k in [-1,1]:
		var span:=w*.5-.82
		var rx:float=x+k*(w*.25+.41)
		var px:float=x+k*(w*.5-.047)
		b.box(Vector3(rx,h*.5,wall),Vector3(span,h-.075,.183),PORCELAIN,true,0,0)
		b.box(Vector3(rx,.091,wall),Vector3(span,.139,.237),SMOKE,false,0,Batch.POLISHED)
		b.box(base+Vector3(.82*k,1.204,0),Vector3(.113,2.408,.255),trim,false,0,Batch.WOOD)
		b.box(base+Vector3(.846*k,1.204,-.118*s),Vector3(.077,2.408,.05),wood,false,0,Batch.WOOD)
		b.box(Vector3(px,h*.5,s*(HALL+d*.5)),Vector3(.092,h,d),PORCELAIN,true,0,0)
		b.box(Vector3(px,.088,s*(HALL+d*.5)),Vector3(.124,.142,d),SMOKE,false,0,Batch.POLISHED)
		if not dorm and span>1.01:
			var pos:=Vector3(rx,1.621,wall-s*.119)
			var board:=span-.35
			if k==-s and span>1.477:
				board-=1.
				pos.x+=k*.5
			if board>.46:
				var shade:String=DISPLAY[(number+absi(k))%4]
				b.box(pos,Vector3(board,1.235,.085),shade,false,0,Batch.NOTICE)
				b.box(pos+Vector3.UP*.616,Vector3(board,.024,.108),"b0a598",false,0,Batch.METAL)
				if (number+k)%3!=1 and board>.887:
					_papers(b,pos,board,number,s)
		if k==s:
			var p:=base+Vector3(k*1.038,1.196,-s*.179)
			b.box(p,Vector3(.097,.127,.044),"efede6")
			b.box(p+Vector3(0,0,-s*.029),Vector3(.063,.063,.016),"b9b4a8")
	# The open leaf is set against the jamb, with its glazed upper light.
	var px:=s*.777
	var pos:=base+Vector3(-px,1.164,s*.52)
	b.box(pos,Vector3(.061,2.287,.946),wood,false,0,Batch.WOOD)
	b.box(pos+Vector3(s*.034,.544,0),Vector3(.021,.603,.712),trim,false,0,Batch.WOOD)
	b.box(pos+Vector3(s*.048,.544,0),Vector3(.012,.536,.66),"a2afaa",false,0,Batch.METAL)
	b.box(pos+Vector3(s*.064,.767,0),Vector3(.017,.029,.644),"c1c8bf")
	var handle:=pos+Vector3(s*.107,-.19,s*.342)
	b.tube(handle-Vector3.UP*.211,handle+Vector3.UP*.222,.034,STAINLESS)
	for dy in [-.176,.182]:
		var pt:Vector3=handle+Vector3.UP*dy
		b.tube(pt,pt-Vector3.RIGHT*s*.081,.027,STAINLESS)
	for k in [-1,1]:
		b.box(base+Vector3(k*.76,door_h-.073,.09*s),Vector3(.108,.081,.131),STAINLESS,false,0,Batch.METAL)
	b.box(base+Vector3.UP*((h+door_h)*.5),Vector3(1.651,h-door_h,.181),PORCELAIN,true,0,0)
	b.box(base+Vector3.UP*door_h,Vector3(1.789,.117,.242),wood,false,0,Batch.WOOD)
	b.box(base+Vector3.UP*.024,Vector3(1.603,.015,.212),"756960",false,0,Batch.POLISHED)
	var plaque:=base+Vector3(0,2.54,-s*.127)
	var face:="664939" if dorm else ("365459" if s>0 else "3e4e5d")
	b.box(plaque,Vector3(1.334,.271,.048),face,false,0,Batch.PANEL)
	b.box(plaque+Vector3.UP*.144,Vector3(1.373,.017,.061),STAINLESS,false,0,Batch.METAL)
	var title:=use
	if dorm and d<3.45:title="水房" if d<2.85 else "自习室"
	b.sign3d("%s    %d"%[title,number],plaque+Vector3(0,0,-.033*s),.157,yaw)
	if h>3.5:
		b.box(base+Vector3.UP*2.947,Vector3(1.768,.425,.247),trim,false,0,Batch.WOOD)
		for k in [-1,1]:
			b.box(base+Vector3(k*.426,2.947,0),Vector3(.823,.327,.26),"9eaaa5",false,0,Batch.METAL)
	if dorm or w<5.:
		var no:=base+Vector3(s*1.204,2.174,-s*.12)
		b.box(no,Vector3(.453,.187,.051),"595c58",false,0,Batch.PANEL)
		b.sign3d(str(number),no+Vector3(0,0,-.031*s),.116,yaw)

static func _papers(b,p:Vector3,w:float,n:int,s:int):
	for k in mini(3,floori(w/.364)):
		var page:=p+Vector3(-w*.5+.266+k*.367,.102+.03*sin(k*7+n),-s*.055)
		b.box(page,Vector3(.315,.446,.007),"f0ede2" if k!=2 else "b3c6ce")
		for r in 9:
			var ink:="9e4835" if r==0 else "77736f"
			var offset:=Vector3(.013*sin(n+r*3),.171-.036*r,-s*.006)
			b.box(page+offset,Vector3(.211+.033*sin(r+n),.022 if r==0 else .007,.004),ink)
		b.box(page+Vector3(0,.208,-s*.01),Vector3(.021,.022,.02),"533638")
