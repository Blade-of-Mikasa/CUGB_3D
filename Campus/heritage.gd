extends RefCounted
## South wing, test building, survey building, campus history and smaller halls.
## Use the local +Z wall frame so openings line up with the actual circulation axis.
const B=preload("res://batch.gd")
const Entries=preload("res://entries.gd")
const South=437731456
const Testing=338591561
const Survey=1213749876
const History=980542746
const Staff=299166891
const Dining=361378572
const Lecture=299166888
const PORCELAIN="d3d3ce"
const ASH="5f6360"
const IVORY="e0dbca"
const ROSE="a6523e"
const BRONZE="554d42"
const GRAPHITE="484848"
const ALLOY="9f9f99"
const STEEL="657379"

static func wall(parent,a,center:Vector3,width:float,yaw:float,entrance:bool):
	var b:=B.new(parent.node,"窗列",center,yaw)
	var detail:=B.new(b.node,"百叶与格栅")
	var id:int=a.id
	var h:float=a.step
	var full:float=h*a.levels
	var front:=absf(yaw)<.0001
	var axial:=absf(sin(yaw))<.001
	var middle:float=-center.x*cos(yaw)
	var half:=width*.5
	var pitch:float={South:4.42,Testing:3.96,History:3.63,Survey:3.72,Staff:3.81}.get(id,3.65)
	var faces:=[[-half,half]]
	if entrance:
		faces=[[-half,middle-2.41],[middle+2.41,half]]
		_above(b,detail,a,middle,front)
		_entrance(b,detail,id,middle,front,h)
		Entries.approach(parent,a,center.z,1 if front else -1,7.92 if id!=Testing else 9.61,2.67)
	if id==History and front:
		_history(b,detail,width,full)
	for interval in faces:
		var length:float=interval[1]-interval[0]
		var count:=maxi(1,roundi(length/pitch))
		var w:=length/count
		for i in count:
			var x:float=interval[0]+w*(i+.5)
			b.box(Vector3(x,full*.5,0),Vector3(w,full,.33),"",true)
			var jamb:=.95
			var material:=B.BRICK
			var facade:String=a.brick
			if id==South:facade="b0523d"
			if id==Testing:
				material=B.MOSAIC
				facade="d6d5cb"
				jamb=minf(1.89,w*.43)
			if id in [Survey,History]:
				material=B.PANEL
				jamb=1.21 if id==Survey else .44
			if id==Lecture:
				facade="ac7153"
				jamb=1.29
			if id==South and not axial:
				b.box(Vector3(x,full*.5,0),Vector3(w,full,.349),facade,false,0,material)
				continue
			if id==Testing and (not axial and (i==0 or i==count-1) or front and x<middle-2.41 and i==count-1):
				b.box(Vector3(x,full*.5,0),Vector3(w,full,.365),facade,false,0,material)
				if front and i==count-1:
					for j in 4:
						b.sign3d("能源学院"[j],Vector3(x,full-3.17-j*1.97,.204),1.32,0.,"ba2925",true)
					_plate(detail,x,3.08,"教 11")
				continue
			if id==History and front:
				b.box(Vector3(x,1.26,.0),Vector3(w,2.52,.35),"6c6256",false,0,B.PANEL)
				b.box(Vector3(x,3.23,.12),Vector3(w,1.45,.052),"274044",false,0,B.GLASS)
				detail.box(Vector3(x+w*.5,3.22,.163),Vector3(.106,1.5,.19),BRONZE,false,0,B.METAL)
				continue
			_window_strip(b,detail,a,x,w,mini(count-1,i),minf(w*.61,jamb),material,facade,front,axial)
		if id==Survey and axial:
			for j in range(0,count,3):
				var x:float=interval[0]+w*(j+.094)
				_lattice(b,detail,x,h,full)
		if id==South:
			for j in range(0,count+1,2):
				var x:float=interval[0]+w*j
				b.box(Vector3(x,(full+.85)*.5,.19),Vector3(.481,full-.85,.32),IVORY,false,0,B.GRANITE)
				if axial and absf(x-middle)>3.8 and j>0 and j<count:
					preload("res://creeper.gd").place(detail.node,Vector3(x-.349,0,.302),h*2.,absi(roundi(x*77.))+j)
		if id in [Staff,Dining,Lecture]:
			for j in range(0,count+1,2):
				b.box(Vector3(interval[0]+w*j,full*.5,.189),Vector3(.418,full,.214),"beae9c" if id==Lecture else "b18f74",false,0,B.FACE_BRICK)
		var mid:float=(interval[0]+interval[1])*.5
		var bottom:float={South:1.05,Survey:1.28,History:1.24,Testing:.634}.get(id,.672)
		b.box(Vector3(mid,bottom*.5,.157),Vector3(length,bottom,.171),"63585c" if id==South else ASH,false,0,B.PANEL)
		b.box(Vector3(mid,bottom+.013,.195),Vector3(length,.098,.218),"786c66",false,0,B.GRANITE)
		if id==South and not axial:
			for k in range(1,4):
				b.box(Vector3(mid,(full-1.1)*k*.25+1.,.277),Vector3(length,.132,.127),IVORY,false,0,B.PANEL)
	var deep:=id in [South,Testing,Lecture]
	var cornice:=Vector3(0,full+.13,.147)
	b.box(cornice,Vector3(width+.62,.631,.889 if deep else .585),IVORY if id!=History else "afa598",false,0,B.GRANITE)
	detail.box(cornice+Vector3(0,-.348,.039),Vector3(width+.653,.063,.922 if deep else .611),ASH,false,0,B.METAL)
	b.box(cornice+Vector3(0,.326,0),Vector3(width+.67,.098,.978 if deep else .71),"9c978d",false,0,B.PANEL)
	if id in [South,Testing,Staff,Lecture,Dining]:
		for s in [-1,1]:
			b.box(Vector3(s*(half-.129),full*.5,.139),Vector3(.317,full,.274),IVORY,false,0,B.PANEL)
			var x:float=s*(half-.497)
			detail.tube(Vector3(x,.14,.383),Vector3(x,full,.383),.11,"a5977d")
			detail.tube(Vector3(x,.29,.383),Vector3(x,.116,.575),.117,"92846f")
			for k in a.levels:
				detail.box(Vector3(x,k*h+.85,.303),Vector3(.161,.063,.28),STEEL,false,0,B.METAL)
	b.flush(475.)
	detail.flush(112.)

static func _window_strip(b,d,a,x:float,w:float,i:int,jamb:float,material:int,facade:String,front:bool,axial:bool):
	var h:float=a.step
	var id:int=a.id
	var span:=w-jamb
	for k in a.levels:
		var origin:=Vector3(x,k*h,0)
		var low:=1.04 if id!=Survey else 1.268
		var top:=h-.69
		if id==Testing:top=h-.96
		if id==South:
			low=1.14
			top=h-.638
		if id==Survey and k>3:top=h-.819
		if id==Lecture:
			top=h-.581
			low=1.343
		var panel:=origin+Vector3(0,(low+top)*.5,.045)
		var height:=top-low
		var c:=facade
		if k==0 and id==Survey:c="77736e"
		for side in [-1,1]:
			b.box(origin+Vector3(side*(w*.5-jamb*.25),h*.5,0),Vector3(jamb*.5,h,.387),c,false,0,material)
			d.box(panel+Vector3(side*(span*.5-.031),0,.067),Vector3(.065,height,.095),ALLOY,false,0,B.METAL)
		b.box(origin+Vector3(0,low*.5,0),Vector3(span,low,.386),c,false,0,material)
		b.box(origin+Vector3(0,(top+h)*.5,0),Vector3(span,h-top,.386),c,false,0,material)
		var glass:String=["486a78","405f70","516874","759498","4d6b7b"][posmod(i*7+k*3+roundi(x),5)]
		b.box(panel,Vector3(span,height,.048),glass,false,0,B.WINDOW)
		b.box(origin+Vector3(0,low-.011,.146),Vector3(span+.17,.104,.384),IVORY,false,0,B.GRANITE)
		d.box(origin+Vector3(0,top,.087),Vector3(span+.034,.082,.195),ALLOY,false,0,B.METAL)
		d.box(panel+Vector3(0,0,-.029),Vector3(.059,height,.103),ALLOY,false,0,B.METAL)
		d.box(panel+Vector3(0,.236*height,-.021),Vector3(span,.064,.087),ALLOY,false,0,B.METAL)
		if id==Survey and axial and x>2.5 and k in [1,2]:
			for side in [-1,1]:
				b.box(panel+Vector3(side*(w*.5-.146),.07,.26),Vector3(.294,h,.71),PORCELAIN,false,0,B.PANEL)
				d.box(panel+Vector3(0,side*1.623,.257),Vector3(w,.22,.712),PORCELAIN,false,0,B.METAL)
			d.box(panel+Vector3(0,-.719,.611),Vector3(w-.344,.072,.063),ALLOY,false,0,B.METAL)
		if k==0 and id in [South,Survey,Testing]:
			var n:=maxi(4,roundi(span/.184))
			for j in n:
				d.box(panel+Vector3(((j+.5)/n-.5)*span,0,.212),Vector3(.021,height,.029),ALLOY,false,0,B.METAL)
			for side in [-1,1]:d.box(panel+Vector3(0,side*height*.299,.221),Vector3(span,.034,.025),ALLOY,false,0,B.METAL)
		if id in [South,Testing] and k>0 and posmod(i*3+k*5+roundi(x),7) in [1,2,5] and span>1.1:
			preload("res://academic.gd")._ac(b,d,origin+Vector3(-span*.5+.278,low-.422,.233))
		if id==South and k==1 and i%3==1:
			for j in 12:
				d.box(panel+Vector3(0,(j-5.5)*height/12.,.43),Vector3(span,.019,.031),"8b9393",false,0,B.METAL)
			for s in [-1,1]:
				d.box(panel+Vector3(s*span*.49,0,.28),Vector3(.037,height,.351),ASH,false,0,B.METAL)

static func _lattice(b,d,x:float,h:float,top:float):
	var side:=top-h+.15
	var at:=Vector3(x,h+side*.5,.497)
	b.box(at,Vector3(.821,side,.659),"746e64",false,0,B.METAL)
	for i in 6:
		d.box(at+Vector3((i-2.5)*.146,0,.349),Vector3(.052,side,.093),ALLOY,false,0,B.METAL)
	for j in floori(side/.178):
		d.box(at+Vector3(0,-side*.5+j*.178,.379),Vector3(.822,.024,.089),"90867c",false,0,B.METAL)

static func _above(b,d,a,x:float,front:bool):
	var h:float=a.step
	var top:float=h*a.levels
	var id:int=a.id
	var low:=2.87
	b.box(Vector3(x,(low+top)*.5,0),Vector3(4.82,top-low,.327),"",true)
	if id==History and front:
		b.box(Vector3(x,3.46,.035),Vector3(4.823,1.193,.193),"393b37",false,0,B.METAL)
		return
	var c:String=a.brick
	var type:=B.BRICK
	if id==Testing:type=B.MOSAIC
	if id in [Survey,History]:type=B.PANEL
	b.box(Vector3(x,(low+h)*.5,0),Vector3(4.823,h-low,.373),ASH if id==Survey else c,false,0,type)
	if a.levels<=1:return
	for k in range(1,a.levels):
		var mid:=Vector3(x,h*(k+.5),0)
		if id==Survey and k in [1,2,3] and front:
			for j in 5:
				b.box(mid+Vector3((j-2)*.96,0,.164),Vector3(.916,h-.056,.114),"526e7b",false,0,B.GLASS)
				d.box(mid+Vector3((j-2)*.96+.468,0,.201),Vector3(.042,h,.158),STEEL,false,0,B.METAL)
			d.box(mid+Vector3(0,-h*.5,.201),Vector3(4.82,.086,.151),ALLOY,false,0,B.METAL)
			d.box(mid+Vector3(0,h*.238,.201),Vector3(4.82,.061,.15),ALLOY,false,0,B.METAL)
		else:
			b.box(mid+Vector3(0,-h*.365,0),Vector3(4.823,h*.27,.38),c,false,0,type)
			b.box(mid+Vector3(0,h*.396,0),Vector3(4.823,h*.208,.38),c,false,0,type)
			b.box(mid+Vector3(0,h*.031,.05),Vector3(3.498,h*.522,.065),"628390",false,0,B.WINDOW)
			for s in [-1,1]:
				b.box(mid+Vector3(s*2.077,h*.031,0),Vector3(.664,h*.522,.38),c,false,0,type)
			d.box(mid+Vector3(0,-h*.231,.132),Vector3(3.69,.102,.355),IVORY,false,0,B.GRANITE)

static func _entrance(b,d,id:int,x:float,front:bool,h:float):
	var gray:=id in [History,Survey]
	var dark:=id in [Testing,Staff,Dining]
	var depth:=2.641 if front else 1.463
	var height:=minf(h-.417,3.42 if front else 3.16)
	var w:=9.416 if id==Testing else 7.274
	var title:String={South:"南 翼 楼",Testing:"材料科学与工程学院",Survey:"地 调 楼",Staff:"教 工 餐 厅",Dining:"清 真 餐 厅",Lecture:"阶 梯 教 室",History:"校 史 馆"}[id]
	var center:=Vector3(x,height,depth*.5)
	var finish:=GRAPHITE if dark else STEEL
	if gray:
		for i in 9:
			var mid:=center+Vector3((i-4)*w/9,.043,0)
			b.box(mid,Vector3(w/9-.018,.054,depth),"72999f",false,0,B.POLISHED)
			d.box(mid+Vector3(w/18.,-.071,0),Vector3(.055,.138,depth),"434844",false,0,B.METAL)
			if i%2==0:
				d.tube(mid+Vector3(w/18.,.05,depth*.443),Vector3(mid.x+w/18.,height+1.275,.184),.027,STEEL)
		b.box(center+Vector3(0,-.014,depth*.5),Vector3(w+.16,.142,.142),finish,false,0,B.METAL)
	else:
		b.box(center,Vector3(w,.25,depth),finish,false,0,B.PANEL)
		b.box(center+Vector3(0,-.116,0),Vector3(w-.069,.061,depth-.079),"c5bea9",false,0,B.PANEL)
		b.box(center+Vector3(0,.153,0),Vector3(w+.113,.068,depth+.114),ALLOY,false,0,B.METAL)
		for s in [-1,1]:
			var pos:=Vector3(x+s*(w*.5-.489),height*.5,depth-.303)
			var dim:=.689 if id==Testing else .234
			b.box(pos,Vector3(dim,height,dim),finish,true,0,B.POLISHED if id==Testing else B.METAL)
			d.box(pos+Vector3.UP*(.263-height*.5),Vector3(dim+.11,.526,dim+.11),ASH,false,0,B.GRANITE)
		var plate:=center+Vector3(0,-.029,depth*.5+.043)
		b.box(plate,Vector3(w*.83,.519,.123),"493f39" if id!=Testing else "2e3232",false,0,B.POLISHED)
		b.sign3d(title,plate+Vector3(0,0,.083),.342,0.,"f9e9bc",true)
	for s in [-1,1]:
		b.box(Vector3(x+s*2.18,1.444,0),Vector3(.407,2.889,.534),finish,true,0,B.PANEL)
		for j in 3:
			d.box(Vector3(x+s*(2.04+.104*j),1.434,.283),Vector3(.044,2.85,.055),ALLOY,false,0,B.METAL)
		d.box(center+Vector3(s*1.134,-.15,.215),Vector3(.861,.062,.198),"fff4d7",false,0,B.LAMP)
		b.box(Vector3(x+s*1.75,2.744,.079),Vector3(.536,.195,.078),BRONZE,false,0,B.METAL)
	if front:
		if id==Survey:
			_plate(d,x-3.104,2.01,"教 14")
			d.sign3d("地 调 楼",Vector3(x-3.103,1.617,.306),.209,0.,"fcf3de",true)
		elif id==South:_plate(d,x-2.9,1.931,"教 10")
		elif id==Staff:
			var stand:=Vector3(x+1.314,.603,1.163)
			d.box(stand,Vector3(.743,.917,.068),"a87937",false,0,B.METAL)
			d.box(stand+Vector3(0,0,.042),Vector3(.666,.82,.029),"166689")
			d.sign3d("教 工 餐 厅",stand+Vector3(0,.138,.061),.087)
			d.sign3d("入口",stand+Vector3(0,-.115,.061),.162)
			for k in [-1,1]:d.tube(stand+Vector3(.314*k,-.605,.24),stand+Vector3(.314*k,-.203,0),.034,"aa8033")

static func _plate(d,x:float,y:float,t:String):
	d.box(Vector3(x,y,.217),Vector3(.919,.423,.073),"dbddd1")
	d.box(Vector3(x,y,.259),Vector3(.873,.381,.026),"285276")
	d.sign3d(t,Vector3(x,y,.279),.209)

static func _history(b,d,width:float,top:float):
	var height:=top-3.914
	b.box(Vector3(0,3.91+height*.5,.046),Vector3(width,height,.363),"c3baad",false,0,B.PANEL)
	for i in 31:
		var x:float=width*(i-15)/31.0
		d.box(Vector3(x,3.91+height*.5,.222),Vector3(.029,height,.027),"746e64")
	for s in [-1,1]:
		b.box(Vector3(s*(width*.25+1.464),6.98,.237),Vector3(width*.5-2.929,.139,.064),"756e61",false,0,B.METAL)
		d.box(Vector3(0,6.98+s*3.03,.269),Vector3(width,.086,.136),"aaa293",false,0,B.PANEL)
	for i in 3:
		b.sign3d("校史馆"[i],Vector3(0,top-1.73-i*1.479,.276),1.168,0.,"49433a",true)
	for k in [-1,1]:
		for i in 8:
			b.box(Vector3(k*(2.86+i*1.856),2.449,.257),Vector3(1.743,.065,.24),"877f6c",false,0,B.PANEL)

static func roof(b,a,h:float):
	var id:int=a.id
	if id in [Staff,Dining,Lecture]:
		var rise:=1.765 if id==Staff else 1.492
		var run:float=a.d*.5+.592
		var slope:=atan2(rise,run)
		var depth:=Vector2(rise,run).length()
		for s in [-1,1]:
			var angle:=Basis(Vector3.RIGHT,slope*s)
			b.block(Vector3(0,h+.44+rise*.5,run*.5*s),Vector3(a.w+1.39,.144,depth+.19),"5b5e5e",false,angle,B.METAL)
			for j in ceili(a.w/.64):
				var x:float=j*.64-a.w*.5
				b.block(Vector3(x,h+.531+rise*.5,run*.5*s),Vector3(.048,.057,depth+.159),"84827c",false,angle,B.METAL)
			for j in 17:
				var half:=run*(1.-(j+.497)/17.)
				var mid:=Vector3(s*(a.w*.5+.113),h+.39+rise*(j+.5)/17.,0)
				b.box(mid,Vector3(.232,rise/17.+.009,half*2.),"514f48",false,0,B.METAL)
				b.box(mid+Vector3(s*.147,.025,0),Vector3(.104,.031,half*2.),"969083",false,0,B.METAL)
			b.box(Vector3(s*(a.w*.5+.278),h*.5+.928,0),Vector3(.291,h+1.873,.484),IVORY,false,0,B.PANEL)
		b.box(Vector3(0,h+rise+.488,0),Vector3(a.w+1.5,.221,.322),"727372",false,0,B.METAL)
		return
	if id==Survey:
		# Paired north-light studio monitors on the top storey.
		for side in [-1,1]:
			var at:=Vector3(side*a.w*.269,h+1.052,0)
			b.box(at,Vector3(12.86,2.101,7.62),"aaaba9",false,0,B.PANEL)
			b.box(at+Vector3(0,.25,3.851),Vector3(12.37,1.26,.113),"374f61",false,0,B.GLASS)
			for i in 11:
				b.box(at+Vector3((i-5)*1.232,.22,3.921),Vector3(.093,1.41,.127),ALLOY,false,0,B.METAL)
			b.box(at+Vector3(0,1.148,0),Vector3(13.19,.24,7.932),IVORY,false,0,B.PANEL)
	for k in 4:
		var at:=Vector3((k-1.5)*2.633,h+.698,-3.58)
		b.box(at,Vector3(1.97,1.019,1.383),"94948e",false,0,B.PANEL)
		for j in [-1,1]:
			var d:=at+Vector3(.494*j,.521,0)
			b.tube(d,d+Vector3.UP*.067,.753,"393e3e")
			b.tube(d+Vector3.UP*.067,d+Vector3.UP*.105,.369,"606463")
