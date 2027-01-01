extends RefCounted
## 教一至教五。每面墙的局部 +Z 指向室外，窗、檐口与门廊共用同一开间轴线。
const Batch = preload("res://batch.gd")
const Entries = preload("res://entries.gd")
const MAIN = 171762249
const PAIRS = [171762553,171762556]
const RED = [171762555,381398540]
const IVORY = "dccfbb"
const CHALK = "e6dfcc"
const BRONZE = "544a42"
const TRIM = "b6b0a5"

static func has(id:int)->bool:
	return id==MAIN or id in PAIRS or id in RED

static func wall(parent,a,center:Vector3,width:float,yaw:float,entrance:bool):
	var wall := Batch.new(parent.node,"外墙",center,yaw)
	var detail := Batch.new(wall.node,"窗套与设备")
	var main:bool = a.id==MAIN
	var pale:bool = a.id in PAIRS
	var side_door := main and width>30. and width<33.
	var entry := entrance or side_door
	var face := absf(yaw)<.001
	var n := maxi(1,roundi(width/(3.4 if pale else 3.79)))
	if main:
		if entrance: n=17
		elif side_door: n=9
		elif width>13.: n=4
		elif width>5.8: n=3
	if a.id in RED and entrance: n=10
	if pale and entrance: n=20
	var central := n/2
	var wide := 6.71 if main and entrance else (4.83 if side_door else 0.)
	var step := (width-wide)/(n-1) if wide>0. else width/n
	var height:float = a.levels*a.step
	var portal := (wide if wide>0. else step*2.) if entry else 0.
	_collision(wall,width,height,portal)
	var left := -width*.5
	for i in n:
		var span := wide if i==central and wide>0. else step
		var axis := left+span*.5
		var triple := wide>0. and i==central
		var door := entry and absf(axis)<portal*.5-.01
		var end_bay := main and entrance and (i<2 or i>=n-2)
		var z := -.16 if end_bay else 0.
		_bay(wall,detail,a,axis,span,door,triple,i,n,z)
		left += span
	_cornice(wall,detail,a,width,height,entry,face)
	if entry: _entrance(wall,detail,a,portal,face,side_door)
	if face and entrance:
		_number(wall,a,minf(width*.5-1.5,12.4 if main else (13.4 if pale else 6.9)))
	wall.flush(515.)
	detail.flush_tiles(25.,93.)

static func _collision(b,w:float,h:float,gap:float):
	if gap==0.:
		b.box(Vector3(0,h*.5,0),Vector3(w,h,.42),"",true)
		return
	for s in [-1,1]:
		b.box(Vector3((w+gap)*.25*s,h*.5,0),Vector3((w-gap)*.5,h,.44),"",true)
	b.box(Vector3(0,(h+2.72)*.5,0),Vector3(gap,h-2.72,.45),"",true)

static func _bay(b,d,a,x:float,w:float,door:bool,triple:bool,i:int,n:int,z:float):
	var main:bool = a.id==MAIN
	var pale:bool = a.id in PAIRS
	var h:float = a.step
	var narrow := w<2.85
	var glazing := w*.54 if main else w*.665
	if triple: glazing=w-.72
	if narrow: glazing=w*.61
	var reveal := (w-glazing)*.5
	var accent := "985943" if main else ("a86951" if pale else "a55042")
	var finish := IVORY if main else "dad2c3"
	var lower := "80443a" if main else accent
	var width := w-.009
	for f in a.levels:
		var ground:bool = f==0
		var y:float = f*h
		var plinth := lower if ground else (finish if pale or main else accent)
		var plaster := Batch.PANEL if main else Batch.PLASTER
		if ground and door:
			b.box(Vector3(x,3.48,z),Vector3(width,1.04,.44),lower,false,0,plaster)
			continue
		var sill := .94 if main else (1.12 if ground else 1.01)
		var cap := h-(.88 if main else .97)
		var top := cap-sill
		var mid := y+(sill+cap)*.5
		var paint := finish if not ground and (pale or main) else plinth
		b.box(Vector3(x,y+sill*.5,z),Vector3(w,sill,.425),paint,false,0,plaster)
		b.box(Vector3(x,y+(h+cap)*.5,z),Vector3(w,h-cap,.425),paint,false,0,plaster)
		for s in [-1,1]:
			b.box(Vector3(x+(w-reveal)*.5*s,mid,z),Vector3(reveal,top,.46),plinth,false,0,plaster)
		if ground:
			b.box(Vector3(x,.28,z),Vector3(w,.56,.486),"743c35" if main else "635c59",false,0,Batch.GRANITE)
		var glass_color:String = ["5f8094","698898","547282","748a8e","58748b"][posmod(i*9+f*7+int(a.id),5)]
		var frame := BRONZE if main else "32383a"
		var pieces := 3 if triple else 1
		for k in pieces:
			var part := glazing/pieces
			var u := x+((k+.5)-pieces*.5)*part
			b.box(Vector3(u,mid,z-.104),Vector3(part,top,.062),glass_color,false,0,Batch.WINDOW)
			if k>0:
				b.box(Vector3(u-part*.5,mid,z+.017),Vector3(.135,top,.27),IVORY)
			for s in [-1,1]:
				d.box(Vector3(u+s*(part*.5-.035),mid,z-.016),Vector3(.07,top,.14),frame,false,0,Batch.METAL)
				d.box(Vector3(u,mid+s*(top*.5-.035),z-.016),Vector3(part,.07,.14),frame,false,0,Batch.METAL)
			var frame_z := z-.027
			d.box(Vector3(u,y+sill+.737*top,frame_z),Vector3(part,.057,.098),frame,false,0,Batch.METAL)
			if part<=2.12:
				d.box(Vector3(u,mid,frame_z),Vector3(.054,top,.098),frame,false,0,Batch.METAL)
			else:
				for s in [-1,1]: d.box(Vector3(u+s*part/6.,mid,frame_z),Vector3(.052,top,.092),frame,false,0,Batch.METAL)
		b.box(Vector3(x,y+sill-.038,z+.078),Vector3(glazing+.175,.09,.486),CHALK,false,0,Batch.GRANITE)
		d.box(Vector3(x,y+cap+.038,z+.196),Vector3(glazing+.19,.081,.18),TRIM,false,0,Batch.PANEL)
		if main and not ground:
			_apron(b,d,x,y,z,glazing,i,f,triple)
		if not main and f>=2:
			_relief(b,d,x,y,z,glazing+.21)
	if main:
		# Cream piers run unbroken between the spandrels.
		b.box(Vector3(x-width*.5+reveal*.25,3.*h,z+.207),Vector3(reveal*.55,h*4.,.094),IVORY,false,0,Batch.PANEL)
		d.box(Vector3(x-width*.5+.012,h*3.,z+.254),Vector3(.026,h*4.,.012),"908579")
	elif pale:
		if i%2==0:
			b.box(Vector3(x-w*.5+w*.039,h*2.52,.22),Vector3(.84,h*2.92,.224),accent,false,0,Batch.PLASTER)
			for s in [-1,1]:
				b.box(Vector3(x-w*.5+w*.039+s*.45,h*2.52,.326),Vector3(.085,h*2.95,.15),CHALK)
	else:
		if i<n-1:
			b.box(Vector3(x+w*.5,h*2.0,.267),Vector3(.28,h*1.93,.16),accent,false,0,Batch.PLASTER)
			d.box(Vector3(x+w*.5,h*2.0,.347),Vector3(.021,h*1.93,.014),"673930")

static func _apron(b,d,x:float,y:float,z:float,w:float,i:int,f:int,triple:bool):
	var bottom := maxf(4.01,y-.70)
	var high := y+.783-bottom
	var mid := bottom+high*.5
	b.box(Vector3(x,mid,z+.209),Vector3(w+.09,high,.081),"945e46",false,0,Batch.FACE_BRICK)
	for s in [-1,1]:
		d.box(Vector3(x+s*(w*.5+.039),mid,z+.25),Vector3(.037,high,.044),"684437")
	d.box(Vector3(x,mid,z+.27),Vector3(w*.79 if triple else .27,.29,.064),"d9cbb0",false,0,Batch.PANEL)
	if w<1.4: return
	if triple:
		for s in [-1,1]:
			if f!=1: _ac(b,d,Vector3(x+s*(w*.5-.22),y+.52,z+.27))
	elif posmod(i*11+f*7,13)<8:
		_ac(b,d,Vector3(x+(.5 if i%2 else -.51),y+.47,z+.265))

static func _ac(b,d,pos:Vector3):
	b.box(pos+Vector3(0,0,.215),Vector3(.84,.555,.36),"c6c4b7")
	d.box(pos+Vector3(0,0,.411),Vector3(.815,.527,.041),"dddace",false,0,Batch.FAN)
	for x in [-.294,.294]:
		d.box(pos+Vector3(x,-.309,.195),Vector3(.042,.064,.462),"6c7779",false,0,Batch.METAL)
		d.beam(pos+Vector3(x,-.551,0),pos+Vector3(x,-.335,.32),.036,"73797e")
	d.tube(pos+Vector3(.41,-.04,.248),pos+Vector3(.58,-.16,.233),.072,"ddd8c4",0)
	d.tube(pos+Vector3(.58,-.16,.233),pos+Vector3(.623,.41,-.118),.072,"ddd8c4",0)

static func _relief(b,d,x:float,y:float,z:float,w:float):
	b.box(Vector3(x,y,z+.215),Vector3(w+.06,1.47,.098),"cfc7b9",false,0,Batch.PLASTER)
	for s in [-1,1]:
		d.box(Vector3(x,y+s*.531,z+.28),Vector3(w-.31,.092,.06),CHALK)
		d.box(Vector3(x+s*(w*.5-.124),y,z+.28),Vector3(.09,.897,.06),CHALK)
		for k in [-1,1]:
			d.beam(Vector3(x+k*(w*.5-.187),y+s*.523,z+.28),Vector3(x+k*(w*.5-.122),y+s*.442,z+.28),.093,CHALK)

static func _cornice(b,d,a,w:float,h:float,entry:bool,face:bool):
	var main:bool = a.id==MAIN
	var deep:bool = a.id in RED
	var base:float = a.step
	var bands := [[base-.18,.31,.64,"733d31" if main else CHALK],
		[base+.063,.15,.80,"7c4f40" if main else IVORY],
		[h-.11,.44,.73,CHALK],[h+.145,.109,.96,"7a6e5f"],
		[h+.29,.19,1.284,IVORY],[h+.579,.43,.598,IVORY],[h+.84,.118,.89,"a9a192"]]
	if deep: bands.append([base+.295,.33,.58,CHALK])
	for band in bands:
		b.box(Vector3(0,band[0],.055),Vector3(w+.22,band[1],band[2]),band[3],false,0,Batch.PANEL)
	if main and entry:
		b.box(Vector3(0,h+.87,.128),Vector3(w*.775,.78,.52),"c3b69e",false,0,Batch.PANEL)
		b.box(Vector3(0,h+1.268,.128),Vector3(w*.775+.21,.12,.69),"978b7a")
	if w<6.:return
	for side in [-1,1]:
		var x:float = side*(w*.5-.39)
		d.tube(Vector3(x,.27,.435),Vector3(x,h,.435),.115,"909495",Batch.METAL)
		d.tube(Vector3(x,.27,.435),Vector3(x,.15,.72),.125,"8d8e87",Batch.METAL)
		for f in a.levels:
			d.box(Vector3(x,.62+f*base,.354),Vector3(.183,.076,.31),"7c7770",false,0,Batch.METAL)
	if face and w>20.:
		for j in int(w/7.):
			var sunshade := Vector3(7.*(j+.5)-w*.5,h-.075,.60)
			d.box(sunshade,Vector3(.38,.18,.29),"484444",false,0,Batch.METAL)
			d.box(sunshade-Vector3.UP*.095,Vector3(.336,.019,.19),"b8b5a9")

static func _number(b,a,x:float):
	b.box(Vector3(x,3.22,.398),Vector3(1.83,.663,.098),"20557b")
	b.box(Vector3(x,3.22,.449),Vector3(1.774,.603,.015),"ebe5d5")
	b.box(Vector3(x,3.22,.464),Vector3(1.72,.564,.019),"235478")
	b.sign3d(a.name,Vector3(x,3.22,.488),.34)

static func _entrance(b,d,a,gap:float,front:bool,side_door:bool):
	var major := front and not side_door
	var main:bool = a.id==MAIN and major
	var pale:bool = a.id in PAIRS and major
	var canopy := 17.65 if main else (21.6 if pale else 7.05)
	var reach := 4.24 if main else (4.55 if pale else 2.43)
	var thick := 3.94 if main or pale else 3.13
	var foot := "773934" if main else "5d5752"
	var pier := IVORY if main else ("aa634e" if pale else "a59582")
	var portal := 2.63 if main or pale else 2.24
	var glass := "486474"
	Entries.approach(b,a,0.,1,canopy-.29,reach)
	# Two sliding door leaves are stacked against the side lights; clear centre lane.
	for s in [-1,1]:
		var width := (gap-portal)*.5
		var axis:float = (gap+portal)*.25*s
		b.box(Vector3(axis,1.43,0),Vector3(width,2.86,.21),"",true)
		b.box(Vector3(axis,1.39,-.094),Vector3(width,2.78,.1),glass,false,0,Batch.GLASS)
		for k in 3:
			b.box(Vector3(axis+width*(k*.5-.5),1.44,.056),Vector3(.087,2.87,.19),"756b60",false,0,Batch.METAL)
		for base in [.18,1.05,2.21,2.77]:
			d.box(Vector3(axis,base,.118),Vector3(width,.065,.105),"727574",false,0,Batch.METAL)
		d.box(Vector3(axis,1.24,.124),Vector3(width,.119,.034),"ad6a52")
		d.tube(Vector3(s*(portal*.5+.15),.76,.264),Vector3(s*(portal*.5+.15),1.54,.264),.047,"b8b8b2")
		d.box(Vector3(s*gap*.5,1.4,.12),Vector3(.19,2.8,.43),BRONZE)
	b.box(Vector3(0,2.785,0),Vector3(gap,.39,.284),"534d4a")
	b.box(Vector3(0,2.764,.159),Vector3(gap-.25,.245,.087),"262829")
	b.box(Vector3(0,.023,1.21),Vector3(gap*.67,.014,1.97),"5e4c45",false,0,Batch.RUBBER)
	if major:
		b.box(Vector3(0,3.22,.286),Vector3(gap-.17,.656,.182),"b7a678",false,0,Batch.METAL)
		b.sign3d("中国地质大学（北京）" if main else a.name,Vector3(0,3.214,.39),.388,0.,"392e24",main)
	var columns := [-7.35,-4.50,4.50,7.35] if main else ([-7.85,7.85] if pale else [-3.11,3.11])
	var w := 1.41 if main else (1.37 if pale else .39)
	for x in columns:
		var col := Vector3(x,0,reach-w*.55-.24)
		b.box(col+Vector3.UP*thick*.5,Vector3(w,thick,w),pier,true,0,Batch.PANEL)
		var plinth := .42 if main else .83
		b.box(col+Vector3.UP*(plinth*.5),Vector3(w+.112,plinth,w+.112),foot,false,0,Batch.POLISHED)
		b.box(col+Vector3.UP*(thick-.33),Vector3(w+.095,.13,w+.095),TRIM,false,0,Batch.PANEL)
		b.box(col+Vector3.UP*(thick-.12),Vector3(w+.235,.29,w+.235),pier,false,0,Batch.PANEL)
		if main:
			d.box(col+Vector3(0,1.98,w*.5+.012),Vector3(w-.24,2.669,.023),"e6ddcb",false,0,Batch.GRANITE)
	var edge := Vector3(0,thick,reach*.5)
	b.box(edge,Vector3(canopy,.42,reach+.21),CHALK,true,0,Batch.PANEL)
	b.box(edge+Vector3.UP*.228,Vector3(canopy+.17,.10,reach+.385),"726c64",false,0,Batch.METAL)
	b.box(edge+Vector3.UP*.416,Vector3(canopy+.082,.326,reach+.275),"c6c4ba",false,0,Batch.PANEL)
	if main:
		b.block(edge+Vector3.UP*.73,Vector3(canopy-.52,.197,reach-.073),"a7aaac",false,Basis(Vector3.RIGHT,.094),Batch.METAL)
		for j in 15:
			d.block(edge+Vector3((j-7)*1.17,.85,.0),Vector3(.048,.075,reach-.13),"888882",false,Basis(Vector3.RIGHT,.094),Batch.METAL)
	for j in int(canopy/2.):
		d.box(edge+Vector3(j*2.+1.35-canopy*.5,-.22,.72),Vector3(.224,.041,.218),"f1e5c6",false,0,Batch.LAMP)

static func roof(b,a,h:float):
	if a.id==MAIN:
		# Recent photos show the roof mast and exposed service pipes.
		b.tube(Vector3(0,h,7.28),Vector3(0,h+7.48,7.28),.089,"9d9b90")
		b.tube(Vector3(0,h,7.28),Vector3(0,h+1.25,7.28),.29,"736956")
		for s in [-1,1]:
			b.beam(Vector3(s*1.86,h+.21,7.71),Vector3(0,h+3.48,7.28),.018,"918b82")
			b.box(Vector3(40.*s,h+.92,.04),Vector3(2.6,1.7,2.66),"829c9f",false,0,Batch.PANEL)
			b.box(Vector3(40.*s,h+1.85,.04),Vector3(2.77,.16,2.82),"818c89",false,0,Batch.METAL)
			for y in [.77,1.20,1.66]:
				b.box(Vector3(40.*s,h+y,.04),Vector3(2.62,.045,2.68),"657475")
			b.tube(Vector3(40.*s,h+.64,.08),Vector3(40.*s,h+.64,5.),.154,"728184")
	b.tube(Vector3(-a.w*.29,h+.357,4.15),Vector3(a.w*.29,h+.357,4.15),.139,"b3aea4")
	for j in int(a.w*.58/2.8):
		b.box(Vector3(-a.w*.29+j*2.8,h+.235,4.15),Vector3(.085,.35,.219),"5c6464")
