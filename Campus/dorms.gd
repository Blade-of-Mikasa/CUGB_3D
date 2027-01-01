extends RefCounted

const Batch = preload("res://batch.gd")
const HALL = 1.72
const LOFT = 0
const BUNK = 1
const TABLE = 2
const OAK = "d7c09c"
const IVORY = "ded9ca"
const FRAME = "e4dfd2"
const STEEL = "888c8a"
const INK = "354249"
const LINEN = ["5b8390","7487a1","7c907d","aa7068","53657a","b38f6d"]
const BOOKS = ["275164","944b38","ebdcb6","6c7a74","bd9556","b3c8cf","443e51"]
static var kits := {}
static var textile:StandardMaterial3D

# Positions are measured from the inner corridor line. Deep wings are divided
# into sleeping bays by storage units, keeping a continuous centre aisle.
static func furnish(b,x:float,w:float,d:float,h:float,s:int,number:int,building_id:int):
	if w<3.3 or d<2.2: return
	var origin := Vector3(x,0,HALL*s)
	if d<3.45:
		_common_room(b,origin,w,d,h,s,number)
		return
	var loft := building_id in [299166889,244249223,1474758829,299166909,658100010]
	var bays := maxi(1,roundi(d/8.2))
	var length := d/bays
	var row := mini(3 if loft and building_id!=244249223 else 2,floori((length-.56)/2.06))
	var spare := length-row*2.06-.56
	for side in [-1,1]:
		var inset:float = side*(w*.5-.62)
		b.box(origin+Vector3(side*(w*.5-.114),.081,s*d*.5),Vector3(.032,.122,d-.27),"655e57")
		for section in bays:
			var offset := section*length+.17
			if section>0:
				var trim := origin+Vector3(side*(w*.25+.42),1.102,s*(offset-.13))
				b.box(trim,Vector3(w*.5-1.05,2.16,.086),"d3c9b3",true)
				b.box(trim+Vector3.UP*1.09,Vector3(w*.5-1.04,.036,.095),OAK,false,0,Batch.WOOD)
			var seed_id:int = (number*7+section*3+side+building_id)%101
			if spare>1.02 and (loft or spare>2.65):
				_cabinet(b,origin+Vector3(inset,0,s*(offset+.47)),side,seed_id)
				offset+=1.0
			var c := origin+Vector3(inset,0,s*(offset+1.03*row))
			_place(b,c,side,LOFT if loft else BUNK,seed_id%4,row)
			offset+=2.06*row
			var tail := length*(section+1)-offset
			if not loft and tail>1.81:
				_place(b,origin+Vector3(inset,0,s*(offset+.70)),side,TABLE,seed_id%4,1)
			elif not loft and tail>1.01 and w>4.35 and section==bays-1:
				_sill_desk(b,origin+Vector3(side*(w*.5-.87),0,s*(d-.545)),side,s,seed_id)
	# In 学17 the north wing opens into a common study area on this line.
	if building_id==299166889 and s<0 and d>29.:
		for side in [-1,1]:
			var jamb := origin+Vector3(side*(w*.25+.452),h*.5,s*d)
			b.box(jamb,Vector3(w*.5-1.,h,.141),"e4dfd4",true)
			b.box(origin+Vector3(side*.951,1.171,s*d),Vector3(.081,2.343,.216),"4e7170")
		b.box(origin+Vector3(0,(h+2.32)*.5,s*d),Vector3(1.94,h-2.32,.141),"e4dfd4",true)
		b.box(origin+Vector3(0,2.35,s*d),Vector3(1.98,.077,.224),"4e7170")
	else:
		_window(b,origin+Vector3(0,0,s*d),w,h,s,number)
	var lights := maxi(1,roundi(d/4.5))
	for j in range(1,lights,2):
		_fan(b,origin+Vector3(0,h-.57,s*j*d/lights))
	if lights==1 and d>4.2: _fan(b,origin+Vector3(0,h-.57,s*1.12))

# Cache the immutable draw batches, not nodes or physics bodies. Repeated
# furniture costs only a transform and a small number of box colliders.
static func _place(b,c:Vector3,side:int,kind:int,n:int,count:int):
	var key := Vector3i(kind,n,count)
	if not kits.has(key): kits[key] = _build_row(kind,n,count)
	for mesh in kits[key]:
		var draw:GeometryInstance3D
		if mesh is MultiMesh:
			draw = MultiMeshInstance3D.new()
			draw.multimesh = mesh
		else:
			draw = MeshInstance3D.new()
			draw.mesh = mesh
		draw.position = c
		if side>0: draw.rotation.y = PI
		draw.visibility_range_end = 19.0
		draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.node.add_child(draw)
	if kind!=TABLE:
		b.box(c+Vector3.UP*1.11,Vector3(1.01,2.20,2.06*count-.02),"",true)
	else:
		b.box(c+Vector3(.13*side,.40,0),Vector3(.72,.78,1.34),"",true)
	if kind!=BUNK:
		for j in count:
			var z := (count-1-2*j)*1.03+(.30 if kind==LOFT else .04)
			b.box(c+Vector3(-side*.43,.46,side*z),Vector3(.48,.90,.44),"",true)

static func _build_row(kind:int,n:int,count:int) -> Array:
	var scratch := Node3D.new()
	var part := Batch.new(scratch,"Furniture")
	var fabric := SurfaceTool.new()
	fabric.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in count:
		var z := (2*j+1-count)*1.03
		var index := part.transforms.size()
		var shade := (j+n)%6
		if kind!=TABLE: _frame(part,kind==BUNK,shade,fabric,z)
		if kind!=BUNK: _workstation(part,kind==LOFT,shade)
		for i in range(index,part.transforms.size()): part.transforms[i].origin.z+=z
	part.flush()
	var pieces := []
	for child in part.node.get_children():
		if child is MultiMeshInstance3D: pieces.append(child.multimesh)
	if kind!=TABLE:
		if not textile:
			textile = StandardMaterial3D.new()
			textile.vertex_color_use_as_albedo = true
			textile.roughness = .94
		fabric.set_material(textile)
		fabric.generate_normals()
		pieces.append(fabric.commit())
	scratch.free()
	return pieces

static func _frame(b,bunk:bool,n:int,fabric:SurfaceTool,dz:float):
	var steel := "999e9d" if bunk else FRAME
	for k in [-1,1]:
		for end in [-1,1]:
			var foot := Vector3(.443*k,.024,.991*end)
			b.tube(foot,foot+Vector3.UP*2.145,.046,steel,0)
			b.box(foot+Vector3.UP*.034,Vector3(.056,.067,.056),"5a5a54")
		b.tube(Vector3(-.443,2.164,k*.991),Vector3(.443,2.164,k*.991),.038,steel,0)
		b.box(Vector3(0,1.994,k*.991),Vector3(.878,.039,.032),steel)
		b.tube(Vector3(.46,.07,-.744+k*.194),Vector3(.46,1.72,-.744+k*.194),.035,steel,0)
	for i in 6:
		b.box(Vector3(.46,.256+.255*i,-.744),Vector3(.071,.038,.388),steel)
		b.box(Vector3(.46,.278+.255*i,-.744),Vector3(.058,.008,.31),"777067")
	b.tube(Vector3(.443,2.158,-.55),Vector3(.443,2.158,.991),.034,steel,0)
	for i in 6:
		var z := -.55+i*.253
		b.box(Vector3(.444,1.94,z),Vector3(.027,.432,.027),steel)
	_bedding(b,1.705,n,steel,fabric,dz)
	if n in [0,3]:
		for k in [-1,1]:
			b.tube(Vector3(.378,2.144,k*.98),Vector3(.378,2.63,k*.98),.02,FRAME)
		b.tube(Vector3(.378,2.62,-.98),Vector3(.378,2.62,.98),.023,STEEL)
		for i in 7+n:
			var fold := Vector3(.378,2.244,.932-i*.063)
			b.box(fold,Vector3(.023,.724,.092),"64908f" if n else "718298",false,.728 if i%2 else -.728)
			b.box(fold-Vector3.UP*.31,Vector3(.027,.032,.092),IVORY,false,.728 if i%2 else -.728)
	if bunk:
		_bedding(b,.396,(n+2)%6,steel,fabric,dz)
		if n%3:
			b.box(Vector3(-.09,.159,.45),Vector3(.58,.278,.74),"67727e")
			b.box(Vector3(-.09,.29,.45),Vector3(.596,.037,.75),"859395")
			b.box(Vector3(.205,.17,.45),Vector3(.024,.05,.17),INK)
		var bin := Vector3(-.394,1.181,.63)
		b.box(bin,Vector3(.036,.48,.675),"bbb6a6")
		b.box(bin+Vector3(.103,-.216,0),Vector3(.243,.023,.676),IVORY)
		b.box(bin+Vector3(.211,-.153,0),Vector3(.017,.105,.673),"bac5c8")
		for f in [-1,1]:
			b.box(bin+Vector3(-.02,.354,.304*f),Vector3(.022,.281,.025),steel)
			b.box(bin+Vector3(.1,-.106,.334*f),Vector3(.242,.241,.019),IVORY)
		_books(b,bin+Vector3(.106,-.204,.241),n)
		var night := bin+Vector3(.101,-.204,-.224)
		b.tube(night,night+Vector3.UP*.153,.102,LINEN[n],0)
		b.box(bin+Vector3(.062,.232,0),Vector3(.134,.039,.44),FRAME)
		b.box(bin+Vector3(.06,.212,0),Vector3(.105,.009,.39),"fff2c9",false,0,Batch.LAMP)
		if n%2:
			b.tube(Vector3(.378,1.625,-.46),Vector3(.378,1.625,.98),.024,STEEL)
			for i in 6:
				b.box(Vector3(.378,1.13,.93-i*.067),Vector3(.035,.98,.094),"57677f" if i%2 else "4f5c72",false,.56 if i%2 else -.56)

static func _bedding(b,y:float,n:int,steel:String,fabric:SurfaceTool,dz:float):
	b.box(Vector3(0,y,0),Vector3(.922,.078,2.),steel)
	b.box(Vector3(0,y+.096,0),Vector3(.897,.115,1.973),"eeeade")
	_cover(fabric,Vector3(0,y+.15,dz-.214),n,false)
	_cover(fabric,Vector3(.045*sin(n),y+.15,dz+.752),n,true)
	if n%3==1:
		b.box(Vector3(-.047,y+.325,-.656),Vector3(.616,.149,.408),"7c9490")
		b.box(Vector3(-.047,y+.36,-.647),Vector3(.623,.018,.412),"aebbb1")

# A soft crown tapering to mattress height, with shallow waves and a folded hem.
static func _cover(st:SurfaceTool,at:Vector3,n:int,pillow:bool):
	var start:int = st.get_meta("vertices",0)
	var color := Color("efeee5" if pillow else LINEN[n]).srgb_to_linear()
	var width := .352 if pillow else .448
	var depth := .191 if pillow else .740
	var rows := 8 if pillow else 18
	st.set_meta("vertices",start+11*(rows+1))
	for row in rows+1:
		var v := row*2./rows-1.
		for col in 11:
			var u := col*.2-1.
			var rise := pow((1.-pow(u,6))*(1.-pow(v,8)),.42)
			var fold := sin(8.*u+4.*v+n)*.011+cos(13.*v+n)*.007
			var y := .136-.037*cos(u*PI)*cos(v*1.3) if pillow else .085+fold
			var tint := color
			if not pillow:
				if row>=rows-2:
					tint = Color("ebe5d6").srgb_to_linear()
					y+=.03
				elif n%2 and (row==3 or row==5):
					tint = color.lightened(.15)
			st.set_color(tint.darkened((1.-rise)*.16))
			st.add_vertex(at+Vector3(u*width,y*rise,v*depth+fold*.63))
			if row>0 and col>0:
				var a := start+(row-1)*11+col-1
				for delta in [0,1,11,1,12,11]: st.add_index(a+delta)

static func _workstation(b,under_bed:bool,n:int):
	var z := -.274 if under_bed else 0.
	var c := Vector3(0,0,z)
	var finish := "e2d6ba" if under_bed else "bf9467"
	b.box(c+Vector3(-.109,.772,0),Vector3(.677,.047,1.32),finish,false,0,Batch.WOOD)
	b.box(c+Vector3(-.422,.427,0),Vector3(.038,.51,1.3),IVORY)
	b.box(c+Vector3(-.098,.395,-.647),Vector3(.659,.745,.031),IVORY)
	b.box(c+Vector3(-.126,.397,.466),Vector3(.611,.74,.369),"b2a182")
	for j in 2:
		var y := .302 if j==0 else .657
		b.box(c+Vector3(.187,y,.466),Vector3(.031,.513 if j==0 else .168,.345),IVORY)
		b.box(c+Vector3(.217,y+.026,.466),Vector3(.036,.023,.135),STEEL,false,0,Batch.METAL)
	if under_bed:
		b.box(Vector3(-.118,.849,.691),Vector3(.662,1.647,.542),"cfbea1")
		b.box(Vector3(.226,.863,.691),Vector3(.035,1.565,.522),IVORY)
		b.box(Vector3(.262,.819,.494),Vector3(.041,.164,.026),STEEL,false,0,Batch.METAL)
		b.box(c+Vector3(-.43,1.228,0),Vector3(.036,.855,1.31),"d8cdb9")
		b.box(c+Vector3(-.123,1.228,-.634),Vector3(.605,.855,.033),IVORY)
		b.box(c+Vector3(-.274,1.266,0),Vector3(.31,.03,1.29),IVORY)
		b.box(c+Vector3(-.183,1.46,.269),Vector3(.469,.37,.026),IVORY)
		for j in 2:
			b.box(c+Vector3(-.092,1.057+.258*j,-.51),Vector3(.55,.026,.24),IVORY)
		_books(b,c+Vector3(-.254,1.281,.19),n)
	else:
		b.box(c+Vector3(-.11,.398,.625),Vector3(.65,.74,.034),IVORY)
	_chair(b,Vector3(.421,0,z-.04))
	var top := c+Vector3(0,.797,0)
	if n%2 or not under_bed:
		b.box(top+Vector3(-.049,.011,.06),Vector3(.263,.022,.387),INK)
		b.box(top+Vector3(-.044,.024,.06),Vector3(.133,.007,.348),"141c26")
		for row in 5:
			b.box(top+Vector3(-.094+.024*row,.028,.06),Vector3(.016,.002,.338),"34404c")
		b.box(top+Vector3(.046,.023,.06),Vector3(.054,.002,.101),"5c656a")
		var screen := Basis(Vector3.BACK,.167)
		var mid := top+Vector3(-.197,.14,.06)
		b.block(mid,Vector3(.014,.248,.382),INK,false,screen)
		b.block(mid+screen.x*.009,Vector3(.006,.216,.352),"31546b" if n%3 else "22394d",false,screen,Batch.LAMP)
		for i in 4:
			b.block(mid+screen*Vector3(.013,.064-i*.039,.076),Vector3(.003,.015,.152+.02*sin(i)), "688da0",false,screen)
		b.block(mid+screen*Vector3(.013,.017,-.086),Vector3(.003,.127,.112),"c6b8a6",false,screen)
		b.box(top+Vector3(.085,.008,-.214),Vector3(.133,.016,.071),"27323c",false,.21)
		b.box(top+Vector3(.085,.018,-.214),Vector3(.117,.004,.062),"426578",false,.21)
	else:
		_books(b,top+Vector3(-.256,0,.312),n)
		b.box(top+Vector3(-.024,.014,-.038),Vector3(.215,.026,.31),"eee5d6",false,.09)
		b.box(top+Vector3(-.021,.032,-.059),Vector3(.161,.009,.012),"28344e",false,.27)
	if under_bed:
		_accessories(b,c,n)
	var flask := top+Vector3(.103,0,.524)
	b.tube(flask,flask+Vector3.UP*.216,.08,LINEN[(n+3)%6],0)
	b.tube(flask+Vector3.UP*.216,flask+Vector3.UP*.249,.078,"d9dcd9")
	var lamp := top+Vector3(.032,0,-.283)
	b.box(lamp+Vector3.UP*.013,Vector3(.138,.026,.113),IVORY)
	b.tube(lamp,lamp+Vector3(-.039,.339,0),.019,STEEL)
	b.box(lamp+Vector3(-.039,.337,.081),Vector3(.062,.029,.196),IVORY)
	b.box(lamp+Vector3(-.039,.321,.081),Vector3(.042,.006,.169),"f8edd4",false,0,Batch.LAMP)

static func _accessories(b,c:Vector3,n:int):
	# Pinboard, loose notes and a few personal belongings on different shelves.
	var pin := c+Vector3(-.404,1.04,.01)
	b.box(pin,Vector3(.026,.29,.63),"a17e59")
	for j in 3:
		var at := pin+Vector3(.018,.041*sin(j*2+n),.196*(j-1))
		var tilt := Basis(Vector3.RIGHT,sin(n*2+j)*.138)
		b.block(at,Vector3(.011,.155,.124),"e8e0c9" if j!=1 else "d2aa68",false,tilt)
		b.box(at+Vector3(.008,.057,0),Vector3(.007,.018,.014),"b15847")
		for line in 3:
			b.block(at+tilt*Vector3(.007,.024-.023*line,.005),Vector3(.004,.005,.082-.011*line),"918771",false,tilt)
	if n%2:
		var pile := c+Vector3(-.079,1.076,-.502)
		for j in 3:
			b.box(pile+Vector3.UP*(.031*j),Vector3(.252,.029,.19),BOOKS[(n+j)%7],false,.043*j)
	else:
		var cup := c+Vector3(-.038,1.068,-.5)
		b.tube(cup,cup+Vector3.UP*.118,.081,LINEN[n],0)
		for i in 3:
			b.tube(cup+Vector3.UP*.062,cup+Vector3(0,.183+i*.014,(i-1)*.038),.009,BOOKS[n+i],0)
	if n%3==0:
		var pot := c+Vector3(-.21,1.28,.465)
		b.tube(pot,pot+Vector3.UP*.105,.133,"ab7152",0)
		b.tube(pot+Vector3.UP*.092,pot+Vector3.UP*.108,.143,"bf865f",0)
		for j in 8:
			var angle := Basis(Vector3.UP,j*2.4)*Basis(Vector3.BACK,.965-.091*j)
			var leaf := pot+Vector3.UP*.096+angle.y*.048
			var green := "648252" if j%2 else "839453"
			b.block(leaf,Vector3(.011,.101,.036),green,false,angle)
			b.block(leaf+angle.y*.066,Vector3(.008,.041,.021),green,false,angle)
	else:
		for i in 2:
			b.box(c+Vector3(-.219,1.349+.14*i,.465),Vector3(.29,.129,.292),"a1937b")
			b.box(c+Vector3(-.071,1.349+.14*i,.465),Vector3(.012,.048,.091),"e5dcc7")

static func _books(b,p:Vector3,n:int):
	for j in 5+n%3:
		var ht := .18+((n+j*5)%7)*.018
		var at := p-Vector3.BACK*(.049*j)
		b.box(at+Vector3.UP*(ht*.5),Vector3(.184,ht,.046),BOOKS[(n+j*3)%7])
		b.box(at+Vector3(.093,ht*.28,0),Vector3(.004,.041,.03),"f4e9d4")

static func _sill_desk(b,c:Vector3,k:int,s:int,n:int):
	b.box(c+Vector3.UP*.409,Vector3(.95,.773,.51),"",true)
	b.box(c+Vector3.UP*.78,Vector3(.99,.055,.52),OAK,false,0,Batch.WOOD)
	for t in [-1,1]:
		b.box(c+Vector3(.411*t,.39,0),Vector3(.044,.751,.474),IVORY)
	for i in 3:
		var yaw := .06*sin(n+i)
		b.box(c+Vector3(.21*k,.825+i*.034,.03*s),Vector3(.25,.031,.326),BOOKS[(n+i)%7],false,yaw)
	b.box(c+Vector3(-k*.146,.818,.031),Vector3(.319,.023,.232),"e4ddcb",false,.12)
	var chair := c+Vector3(.19*k,.46,-s*.246)
	b.box(chair,Vector3(.34,.042,.34),OAK,false,0,Batch.WOOD)
	for t in [-1,1]:
		for i in [-1,1]:
			b.box(chair+Vector3(.134*t,-.218,.134*i),Vector3(.026,.412,.026),STEEL)

static func _chair(b,c:Vector3,back:=1):
	for i in [-1,1]:
		for j in [-1,1]:
			var p := c+Vector3(i*.182,.024,j*.164)
			b.tube(p,p+Vector3.UP*(.835 if i==back else .421),.025,"c6c4b6")
	b.box(c+Vector3.UP*.454,Vector3(.416,.036,.385),OAK,false,0,Batch.WOOD)
	b.box(c+Vector3(.18*back,.786,0),Vector3(.03,.158,.394),OAK,false,0,Batch.WOOD)

static func _cabinet(b,c:Vector3,k:int,n:int):
	c.x+=k*.146
	if n%4:
		b.box(c+Vector3.UP*.978,Vector3(.615,1.91,.917),"a4a098",true)
		for i in [-1,1]:
			b.box(c+Vector3(-k*.313,1.02,i*.228),Vector3(.037,1.78,.437),IVORY)
			b.box(c+Vector3(-k*.35,1.13,i*.074),Vector3(.038,.13,.025),STEEL)
			for j in 3:
				b.box(c+Vector3(-k*.335,.204+j*.04,i*.228),Vector3(.01,.013,.23),"978f80")
	else:
		b.box(c+Vector3.UP*.496,Vector3(.48,.961,.907),"",true)
		for i in [-1,1]:
			b.box(c+Vector3(0,.503,i*.448),Vector3(.47,.961,.026),STEEL)
		for j in 5:
			b.box(c+Vector3.UP*(.103+j*.218),Vector3(.464,.025,.878),"b4b6ad")
			for i in [-1,1]:
				var at := c+Vector3(-k*.043,.168+j*.218,i*.062+.197*signf(j%2-.5))
				var tint:String = LINEN[(j+n)%6]
				b.box(at-Vector3.UP*.037,Vector3(.275,.028,.102),"e3ded3")
				b.box(at+Vector3(k*.069,.018,0),Vector3(.135,.087,.099),tint)
				b.block(at+Vector3(-k*.053,.006,0),Vector3(.151,.061,.097),tint,false,Basis(Vector3.BACK,.162*k))
				b.box(at+Vector3(.078*k,.061,0),Vector3(.078,.01,.073),INK)

static func _fan(b,c:Vector3):
	b.tube(c,c+Vector3.UP*.38,.036,"c3c6bd")
	b.tube(c-Vector3.UP*.071,c+Vector3.UP*.032,.215,"bac2c4",0)
	for i in 3:
		var turn := i*TAU/3.
		b.box(c+Vector3(.364,0,0).rotated(Vector3.UP,turn),Vector3(.563,.021,.123),"d6d4c4",false,turn)

# Short bays in 学10 are too shallow for two longitudinal rows of bunks.
static func _common_room(b,c:Vector3,w:float,d:float,h:float,s:int,n:int):
	_window(b,c+Vector3.BACK*s*d,w,h,s,n)
	for k in [-1,1]:
		var p := c+Vector3(k*(w*.5-.483),0,s*d*.5)
		if d>=2.85:
			b.box(p+Vector3.UP*.776,Vector3(.674,.051,d-.74),OAK,false,0,Batch.WOOD)
			b.box(p+Vector3.UP*.396,Vector3(.66,.746,d-.74),"",true)
			for j in [-1,0,1]:
				var seat := p+Vector3(-k*(.521+.052*sin(n+j)),0,.801*j)
				b.box(p+Vector3(0,.384,j*(d-.94)*.5),Vector3(.564,.721,.028),IVORY)
				_chair(b,seat,-k)
				b.box(seat+Vector3.UP*.447,Vector3(.398,.848,.388),"",true)
				var place := p+Vector3(0,.803,.79*j)
				if (n+j+k)%3==0:
					_books(b,place+Vector3(k*.178,0,.145),n%6)
				else:
					b.box(place+Vector3.UP*.014,Vector3(.252,.026,.367),"eee9e1",false,.177*k)
					b.box(place+Vector3.UP*.03,Vector3(.188,.009,.011),INK,false,.53)
					var bottle := place+Vector3(k*.16,0,-.24)
					b.tube(bottle,bottle+Vector3.UP*.213,.075,LINEN[(n+j+6)%6],0)
					b.tube(bottle+Vector3.UP*.213,bottle+Vector3.UP*.244,.072,STEEL)
			continue
		var span := d-.72
		b.box(p+Vector3.UP*.461,Vector3(.661,.864,span),"",true)
		b.box(p+Vector3.UP*.678,Vector3(.67,.057,span),IVORY)
		b.box(p+Vector3(-k*.305,.794,0),Vector3(.066,.203,span),"eeeae1")
		b.box(p+Vector3(k*.345,1.58,0),Vector3(.045,1.66,span),"dad7cb")
		b.box(p+Vector3(k*.315,1.76,0),Vector3(.024,.895,span-.06),"9cbbc1",false,0,Batch.METAL)
		b.box(p+Vector3(k*.315,2.29,0),Vector3(.024,.139,span),"832d3b")
		for edge in [-1,1]:
			b.box(p+Vector3(k*.293,1.76+.444*edge,0),Vector3(.042,.023,span),STEEL,false,0,Batch.METAL)
			b.box(p+Vector3(k*.293,1.76,(span*.5-.026)*edge),Vector3(.042,.887,.029),STEEL,false,0,Batch.METAL)
		b.box(p+Vector3(-k*.337,.841,0),Vector3(.012,.034,span),"97abb3")
		b.tube(p+Vector3(k*.253,1.14,-span*.5),p+Vector3(k*.253,1.14,span*.5),.035,STEEL)
		for f in [-1,1]:
			var tap := p+Vector3(k*.253,1.14,f*.393)
			b.tube(tap,tap-Vector3.RIGHT*(k*.231),.029,STEEL)
			b.tube(tap-Vector3.RIGHT*(k*.231),tap-Vector3(k*.231,.089,0),.035,STEEL)
			var valve:Vector3 = tap-Vector3.RIGHT*(k*.084)
			b.tube(valve,valve+Vector3.UP*.081,.041,STEEL)
			b.box(valve+Vector3.UP*.086,Vector3(.039,.021,.098),"3d607d",false,.24)
			var waste := p+Vector3(.022*k,.704,.393*f)
			b.tube(waste,waste+Vector3.UP*.009,.1,STEEL)
			b.tube(waste,waste+Vector3.UP*.012,.065,INK)
			b.box(p+Vector3(0,.451,f*(span*.5-.04)),Vector3(.644,.854,.08),"eeeae1")
		var soap := p+Vector3(k*.107,.878,(span*.5-.04)*s)
		b.tube(soap,soap+Vector3.UP*.14,.08,"879d92",0)
		b.tube(soap+Vector3.UP*.14,soap+Vector3.UP*.18,.032,IVORY,0)
		b.box(soap+Vector3(-k*.023,.182,0),Vector3(.084,.016,.02),IVORY)
		b.tube(p+Vector3.UP*.058,p+Vector3.UP*.68,.084,"babfc2",0)

static func _window(b,c:Vector3,w:float,h:float,s:int,n:int):
	var d := Vector3.BACK*(-s)
	var radiator := c+d*.29+Vector3.UP*.514
	b.box(radiator,Vector3(1.31,.607,.14),"d2d2c9",true)
	for j in 15:
		b.box(radiator+d*.073+Vector3.RIGHT*((j-7)*.084),Vector3(.062,.584,.054),"e6e4da")
	b.box(c+d*.261+Vector3.UP*(h-.414),Vector3(.914,.268,.216),"eceae1")
	b.box(c+d*.372+Vector3.UP*(h-.499),Vector3(.811,.043,.012),INK)
	var edge := w/2-.18
	var drape:String=["73818c","928a80","69768a"][n%3]
	b.tube(c+d*.286+Vector3(-edge,h-.574,0),c+d*.286+Vector3(edge,h-.574,0),.025,STEEL)
	for k in [-1,1]:
		for j in 6:
			var at := c+d*.302+Vector3((edge-.07-.082*j)*k,h*.5+.07,0)
			b.box(at,Vector3(.114,h-1.27,.032),drape,false,.71 if j%2 else -.71)

