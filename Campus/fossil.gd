extends RefCounted
## Two mounted fossils. The library animal follows the filmed silhouette.
## The museum pose follows the long skull-to-shoulder span, low neck and
## approximately 12 m cervical series of the exhibited 中加马门溪龙.
static var models := {}
var sauropod := false

# Surface centre under the complete silhouette, head toward local +X.
# Body and toes are posed as exhibits, with no physics on individual bones.
static func mount(parent:Node3D, center:Vector3, yaw:=0., length_m:=5.7, long_neck:=false) -> MeshInstance3D:
	if not models.has(long_neck):
		var builder = new()
		builder.sauropod = long_neck
		models[long_neck] = builder._build()
	var stand := MeshInstance3D.new()
	stand.name = "中加马门溪龙" if long_neck else "恐龙骨架"
	stand.mesh = models[long_neck]
	var bounds := stand.get_aabb()
	var middle := bounds.get_center()
	middle.y = bounds.position.y
	stand.basis = Basis(Vector3.UP,yaw).scaled(Vector3.ONE*(length_m/bounds.size.x))
	stand.position = center-stand.basis*middle
	stand.visibility_range_end = 49. if long_neck else 37.
	parent.add_child(stand)
	return stand

const SIDES = 8
var points := PackedVector3Array()
var normals := PackedVector3Array()
var tones := PackedColorArray()
var triangles := PackedInt32Array()

func _build() -> ArrayMesh:
	_column()
	for side in [-1.,1.]:
		_ribs(side)
		_limbs(side)
		_skull(side)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = tones
	arrays[Mesh.ARRAY_INDEX] = triangles
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .65
	mat.albedo_texture = preload("res://geology/rock_07_rock_07_diff.jpg")
	mat.albedo_color = Color(1.725,1.92,2.27) if sauropod else Color(1.36,1.461,1.615)
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE*(3.8 if sauropod else 1.766)
	mat.normal_enabled = true
	mat.normal_scale = .47
	mat.normal_texture = preload("res://geology/rock_07_rock_07_nor_gl.jpg")
	mesh.surface_set_material(0,mat)
	return mesh

# Sweep a changing, slightly irregular cross-section along the centreline.
# Transport the normal so that bending a rib does not twist its surface.
func _shape(path:Array, radii:Array, flat:=1.0, tint:="855942"):
	var brown := Color(tint).srgb_to_linear()
	if sauropod: brown = brown.lerp(Color("c3b6a5").srgb_to_linear(),.83)
	var seed := float(points.size()%799)*.091
	var base := brown*(.99+.14*cos(seed))
	var basis := Vector3.ZERO
	for i in path.size():
		var p:Vector3 = path[i]
		var near := maxi(i-1,0)
		var far := mini(i+1,path.size()-1)
		var advance:Vector3 = path[far]-path[near]
		var axis := advance.normalized()
		var slope:float = (radii[far]-radii[near])/maxf(.0001,advance.length())
		if i==0: basis = Vector3.UP if absf(axis.y)<.84 else Vector3.RIGHT
		var across := axis.cross(basis).normalized()
		basis = across.cross(axis)
		var start := points.size()
		for j in SIDES:
			var angle := TAU*j/SIDES
			var radial := basis*cos(angle)+across*sin(angle)*flat
			var grit := sin(3.*angle+seed+i*2.7)*.061+.052*cos(i*1.81+seed)
			points.append(p+radial*radii[i]*(1.+grit))
			normals.append((basis*cos(angle)+across*sin(angle)/flat-axis*slope).normalized())
			var shade := base*(.96+1.58*grit+.07*cos(seed+i*4.1))
			shade.a = 1.
			tones.append(shade)
			if i>0:
				var a := start-SIDES+j
				var b := start-SIDES+(j+1)%SIDES
				triangles.append_array(PackedInt32Array([a,a+SIDES,b,a+SIDES,b+SIDES,b]))
			if j>=2 and radii[i]>0. and (i==0 or i==path.size()-1):
				var prev := start+j-1
				var cap := [start,prev,prev+1] if i==0 else [start,prev+1,prev]
				triangles.append_array(PackedInt32Array(cap))

func _shaft(a:Vector3,b:Vector3,r:float,bend:=Vector3.ZERO,flat:=1.):
	var d := b-a
	var cap := d.normalized()*r*.37
	_shape([a-cap,a,a+d*.12,a+d*.36+bend,a+d*.70+bend,a+d*.91,b,b+cap],
		[0.,r,r*.93,r*.61,r*.54,r*.91,r*1.07,0.],flat)

func _spine(x:float) -> Vector3:
	if x<-.56:
		var t := clampf((-.56-x)/(2.675 if sauropod else 3.01),0.,1.)
		return Vector3(x,1.41-1.047*smoothstep(0.,1.,t),.175*sin(t*TAU)-.04*t)
	if x>.93:
		if sauropod:
			var u := clampf((x-.93)/3.98,0.,1.)
			return Vector3(x,1.391-.834*smoothstep(-.035,.933,u)+.082*pow(u,5),.127*sin(PI*u))
		var t := clampf((x-.93)/.762,0.,1.)
		return Vector3(x,1.391+.12*t-.063*sin(PI*t),.069*t*t)
	var t := (x+.56)/1.49
	return Vector3(x,1.41+.069*sin(t*PI)-.019*t,.021*sin(TAU*t))

func _column():
	var lines := [[-3.235,-.56,48],[-.56,.93,15],[.93,4.91,19]] if sauropod else [[-3.57,-.56,33],[-.56,.93,17],[.93,1.69,10]]
	for line in lines:
		var n:int = line[2]
		var dx:float = (line[1]-line[0])/n
		for j in n:
			var x:float = line[0]+(j+.5)*dx
			var at := _spine(x)
			var left := _spine(x-dx*.5)
			var right := _spine(x+dx*.5)
			var scale := clampf((x+3.395)/2.835,.06,1.) if sauropod else clampf((x+3.8)/3.24,.08,1.)
			var girth := .091*scale*(1.-.54*smoothstep(.3,1.65,x))
			if sauropod: girth = .112*scale*(1.-.716*smoothstep(.34,4.89,x))
			_shape([left,left.lerp(at,.24),at,right.lerp(at,.24),right],
				[girth*.72,girth,girth*.83,girth,girth*.72],.86,"674633")
			var peak := at+Vector3(-.048*scale,2.21*girth,0)
			_shape([at,at.lerp(peak,.56),peak,peak+Vector3.UP*.012],
				[girth*.68,girth*.41,girth*.38,0.],.55)
			for side in [-1.,1.]:
				var wing := Vector3(-girth*.69,girth*.58,side*girth*1.49)
				_shape([at,at+wing*.76,at+wing],[girth*.67,girth*.35,0.])
			if sauropod and x>1.:
				# Long rib processes run back under neighbouring cervical vertebrae.
				for side in [-1.,1.]:
					var start := right+Vector3(0,-girth*.57,side*girth*.65)
					var end := _spine(x-.444)+Vector3(0,-girth*1.62,side*girth)
					_shape([start,start.lerp(end,.3),end],[.019,.011,0.])
					var hook := Vector3(-.047,girth*(1.331+.11*cos(x*6.)),side*girth*.61)
					_shape([right,at+hook,at+hook*1.402,left+hook*.754,left],
						[girth*.471,girth*.56,girth*.529,girth*.346,girth*.404],.65)
			if x<-.75:
				var spur := at-Vector3(girth,girth*2.34,0)
				_shape([at,at.lerp(spur,.7),spur],[girth*.51,girth*.31,0.],.5)

func _ribs(s:float):
	for j in 13:
		var f := j/12.
		var root := _spine(-.259+j*.092)
		var arch := sin(f*PI)
		var width := (.238+.186*arch)*s*(1.118 if sauropod else 1.)
		var drop := .405+.297*arch+.142*f
		var sweep := .118+.135*(1.-f)
		_shape([root,root+Vector3(0,-.016,width*.39),
			root+Vector3(-sweep*.23,-drop*.146,width*.76),
			root+Vector3(-sweep*.56,-drop*.365,width),
			root+Vector3(-sweep*.82,-drop*.641,width*.975),
			root+Vector3(-sweep,-drop*.87,width*.755),
			root+Vector3(-sweep,-drop,width*.412),
			root+Vector3(-sweep*.944,-drop*1.04,width*.26)],
			[.041,.038,.029,.026,.020,.018,.014,0.],.74,"9a7054")
	_shaft(Vector3(-.415,.896,.157*s),Vector3(.691,.771,.113*s),.034,Vector3(.0,-.093,.023*s))
	# Scapula, breast and hip girdles leave the major openings visible.
	_shape([Vector3(.17,1.396,.275*s),Vector3(.391,1.278,.393*s),
		Vector3(.683,1.143,.411*s),Vector3(.855,.961,.337*s),Vector3(.792,.846,.271*s)],
		[.013,.095,.072,.097,.0],.315)
	var socket := Vector3(-.509,1.229,.263*s)
	_shape([Vector3(-.947,1.396,.114*s),Vector3(-.783,1.352,.218*s),socket,
		Vector3(-.335,1.374,.197*s),Vector3(-.134,1.438,.087*s)],
		[.0,.116,.125,.135,.0],.62,"72523b")
	var pubis := Vector3(-.252,.762,.106*s)
	_shaft(socket,pubis,.066,Vector3(.096,0,.019*s))
	_shaft(Vector3(-.771,1.343,.149*s),pubis,.061,Vector3(-.059,-.029,-.055*s))
	_shaft(_spine(-.46),socket,.071)

func _limbs(s:float):
	for hind in [true,false]:
		var joint := Vector3(-.51,1.224,.277*s) if hind else Vector3(.862,.971,.309*s)
		var knee := Vector3(-.271+.101*s,.69,.383*s) if hind else Vector3(.712-.078*s,.554,.349*s)
		var heel := Vector3(-.518+.178*s,.301,.33*s) if hind else Vector3(.846-.129*s,.176,.337*s)
		var foot := heel+Vector3(.09,.099-heel.y,0)
		var r := .104 if hind else .079
		if sauropod:
			r = .123 if hind else .09
			knee.x = -.442+.04*s if hind else .798-.035*s
			heel.x = -.573+.116*s if hind else .891-.085*s
			foot = heel+Vector3(.054,.118-heel.y,.0)
		_shaft(joint,knee,r,Vector3(.029,0,.027*s))
		_shaft(knee,heel,r*.76,Vector3(-.017,0,-.028*s))
		_shaft(knee+Vector3(0,0,.024*s),heel+Vector3(-.023,0,.044*s),r*.38,Vector3(-.028,0,.065*s))
		_shaft(heel,foot,r*.66)
		for j in [-1.,0.,1.]:
			var knuckle := foot+Vector3(.088,-.041,j*.067)
			var tip := knuckle+Vector3(.118-absf(j)*.038,-.012,j*.039)
			_shaft(foot,knuckle,.041)
			_shaft(knuckle,tip,.032)
			_shape([tip-Vector3.RIGHT*.013,tip,tip+Vector3(.082,-.032,j*.018)],
				[0.,.031,0.],.81,"623c2e")

func _skull(s:float):
	if sauropod:
		_sauropod_head(s)
		return
	var head := Vector3(1.638,1.49,.056)
	var pivot := Basis(Vector3.UP,-.258)
	var orbit := head+pivot*Vector3(.13,.025,.114*s)
	var hinge := head+pivot*Vector3(.033,-.091,.103*s)
	var nose := head+pivot*Vector3(.45,-.044,.065*s)
	var cheek := head+pivot*Vector3(.216,-.051,.101*s)
	var brow := head+pivot*Vector3(.148,.133,.095*s)
	var crown := head+pivot*Vector3(.004,.102,.076*s)
	var top := head+pivot*Vector3(.314,.041,.057*s)
	var jaw := head+pivot*Vector3(.419,-.187,.059*s)
	_shape([head-Vector3.RIGHT*.037,crown,brow,top,nose,nose-pivot.z*s*.064],
		[.04,.048,.052,.041,.043,.027],.85,"91684c")
	_shaft(crown,hinge,.049)
	_shaft(hinge,cheek,.038)
	_shaft(cheek,brow,.031,Vector3(.026,0,0))
	_shaft(cheek,nose,.036,pivot*Vector3(.02,-.011,0))
	_shaft(cheek,top,.035)
	_shaft(brow,brow-pivot.z*.096*s,.044)
	_shaft(crown,crown-pivot.z*.077*s,.058)
	_shaft(hinge,orbit-pivot.x*.072,.033)
	_shaft(orbit-pivot.x*.072,brow,.027)
	_shape([hinge,hinge-Vector3.UP*.049,hinge.lerp(jaw,.43)-Vector3.UP*.037,jaw,jaw-pivot.z*.061*s],
		[.051,.066,.042,.031,.027],.8)
	for j in 8:
		var t := (j+.5)/8.
		var tooth := cheek.lerp(nose,t)
		_shape([tooth,tooth-Vector3.UP*.028,tooth-Vector3.UP*(.063+.009*sin(j))],
			[.014,.012,0.],.89,"c6a37c")
		var lower := hinge.lerp(jaw,.49+t*.484)-Vector3.UP*(.031*(1.-t))
		_shape([lower,lower+Vector3.UP*.023,lower+Vector3.UP*(.052+.008*cos(j))],
			[.013,.012,0.],.89,"c6a37c")

func _sauropod_head(s:float):
	var base := _spine(4.878)
	var side := Vector3.BACK*s
	var cheek := base+Vector3(.128,-.032,.084*s)
	var hinge := base+Vector3(.014,-.045,.092*s)
	var crest := base+Vector3(.048,.086,.074*s)
	var brow := base+Vector3(.137,.069,.081*s)
	var nasal := base+Vector3(.238,.018,.067*s)
	var nose := base+Vector3(.307,-.034,.062*s)
	var jaw := base+Vector3(.301,-.118,.058*s)
	# Paired arches leave the eye and nasal openings unobstructed.
	_shape([base-Vector3.RIGHT*.014,crest,brow,nasal,nose],
		[.038,.034,.027,.019,.024],.85,"946c4f")
	_shape([hinge,cheek,cheek.lerp(nose,.5),nose,nose-side*.063],
		[.032,.019,.017,.023,.018],.922)
	_shaft(crest,hinge,.023)
	_shaft(crest,crest-side*.077,.027)
	_shaft(brow,brow-side*.084,.021)
	_shaft(brow,cheek,.019,Vector3(.017,0,.005*s))
	_shaft(cheek,nasal,.018)
	_shaft(hinge,base,.026)
	_shaft(hinge.lerp(cheek,.247),crest+Vector3(.012,-.021,.014*s),.014)
	var back := hinge-Vector3.UP*.039
	var middle := back.lerp(jaw,.543)-Vector3.UP*.012
	_shape([hinge,back,middle,jaw,jaw-side*.059],[.024,.031,.017,.015,.012],.86)
	_shaft(cheek-Vector3.UP*.036,back,.016)
	_shaft(cheek-Vector3.UP*.036,middle,.018)
	# Teeth curve along each half of the jaw, including the front of the snout.
	for j in 15:
		var t := minf(j/10.,1.)
		var front := maxf(0.,(j-10)/5.)
		var top := cheek.lerp(nose,.296+.671*t)-side*(front*.068)
		var bottom := middle.lerp(jaw,.029+.949*t)-side*(front*.061)
		if j>10:
			top.x=nose.x+.007*sin(front*PI)
			bottom.x=jaw.x+.007*sin(front*PI)
		var tip := top-Vector3.UP*(.041+.003*sin(j))
		_shape([top,top-Vector3.UP*.021,tip,tip-side*.006-Vector3.UP*.004],
			[.005,.008,.005,0.],.721,"bfa181")
		tip=bottom+Vector3.UP*(.033+.003*cos(j))
		_shape([bottom,bottom+Vector3.UP*.016,tip,tip-side*.003+Vector3.UP*.003],
			[.005,.007,.004,0.],.752,"c6a789")

