extends RefCounted
const Batch = preload("res://batch.gd")
# Scanned stand-ins, independent of the museum's collection. The catalogue
# labels are examples of provenance, not IDs for the scanned rock meshes.
const MODELS = [
	preload("res://geology/rock_07.glb"),
	preload("res://geology/stone_01.glb"),
	preload("res://geology/rock_09.glb"),
	preload("res://geology/boulder_01.glb"),
	preload("res://geology/namaqualand_boulder_03.glb"),
	preload("res://geology/moon_rock_04.glb")
]
const ORES = [
	"胶东 · 金矿石","小秦岭 · 金矿石","驱龙 · 铜矿石","甲玛 · 铜矿石",
	"知不拉 · 铜矿石","金川 · 铜镍矿石","凹山 · 铁矿石","栾川 · 钼矿石",
	"栾川 · 铅锌矿石","北衙 · 金多金属矿石","金厂河 · 铜铅锌矿石","扎西康 · 锑铅锌矿石",
	"拉拉 · 铜金矿石","金石坪 · 大型标本"
]

static func build(g):
	var b := Batch.new(g.prop.node,"摇篮路 · 金石坪")
	var mesh := QuadMesh.new()
	var net := ShaderMaterial.new()
	net.shader = preload("res://geology/wire.gdshader")
	mesh.material = net
	for section in [[157.,173.],[180.,225.],[233.,275.],[283.,306.],[313.,339.],[345.,374.]]:
		var length:float = section[1]-section[0]
		var x:float = (section[0]+section[1])*.5
		var north := -107.3-(x-175.)*.012
		var depth := -101.4-north
		var center := Vector3(x,.064,north+depth*.5)
		b.box(center-Vector3.UP*.034,Vector3(length,.068,depth),"6b9049",false,0,Batch.GRASS)
		g._lawn(center,length,depth)
		for side in [-1,1]:
			b.box(center+Vector3(0,.01,side*depth*.5),Vector3(length,.096,.15),"a7a79a",false,0,Batch.GRANITE)
		for j in int(length):
			g._tree(Vector3(section[0]+j+.5,.03,-101.92),4,.72)
		for j in int(length/8.1):
			g._tree(Vector3(section[0]+j*8.1+3.87,.04,-102.78),0,1.05)
		_rail(b,mesh,section[0],section[1],-101.16)
	var xs := [165.,186.,199.,212.,239.,252.,267.,290.,302.,319.,332.,351.,360.,370.]
	for i in xs.size():
		var x:float = xs[i]
		var z := -107.26-(x-175.)*.012
		_sample(b,Vector3(x,0,z+1.58),i,PI)
	b.flush_tiles(46.,280.)

static func _rail(b,mesh:QuadMesh,x0:float,x1:float,z:float):
	var count := ceili((x1-x0)/3.)
	if count<=0:return
	var spacing := (x1-x0)/count
	var middle := Vector3((x1+x0)*.5,2.24,z)
	b.box(middle,Vector3(x1-x0,4.48,.082),"",true)
	for i in count+1:
		var p := Vector3(x0+spacing*i,.00,z)
		b.tube(p,p+Vector3.UP*4.51,.087,"25594c")
	for y in [.155,1.21,3.55,4.42]:
		b.box(Vector3(middle.x,y,z),Vector3(x1-x0,.053,.063),"245448",false,0,Batch.METAL)
	var wire := MeshInstance3D.new()
	wire.mesh = mesh
	wire.position = middle
	wire.scale = Vector3(x1-x0,4.35,1.)
	wire.visibility_range_end = 100.
	wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.node.add_child(wire)

static func _sample(b,p:Vector3,i:int,yaw:float):
	var base := Basis(Vector3.UP,yaw)
	b.box(p+Vector3.UP*.057,Vector3(2.62,.134,2.80),"bdb4a9",false,yaw,Batch.GRANITE)
	b.box(p+Vector3.UP*.239,Vector3(1.90,.283,1.68),"933b28",true,yaw,Batch.POLISHED)
	b.box(p+Vector3.UP*.388,Vector3(1.98,.065,1.74),"a04936",false,yaw,Batch.POLISHED)
	var sample: Node3D = MODELS[(i*5+3)%MODELS.size()].instantiate()
	var rock: MeshInstance3D = sample.get_child(0)
	var rot := Basis(Vector3.RIGHT,PI*.5 if i%4!=1 else 0.)
	if i%3==2: rot=Basis(Vector3.BACK,PI*.5)*rot
	var bounds := Transform3D(rot,Vector3.ZERO)*rock.get_aabb()
	var size := Vector3(1.23+.23*cos(i*.79),1.52+.555*sin(i*1.98+1.),.93+.23*cos(i*1.22))
	var stretch := size/bounds.size
	var spin := Basis(Vector3.UP,.251*sin(i*2.17)+i*PI)
	sample.basis = spin*Basis.from_scale(stretch)*rot
	sample.position = p+Vector3.UP*(.332+size.y*.5)-spin*(stretch*bounds.get_center())
	rock.visibility_range_end = 108.
	rock.lod_bias = .65
	var material:StandardMaterial3D = rock.get_active_material(0).duplicate()
	material.albedo_color = Color(["efe4dc","d6c8a9","c7c9b9","edd5c2","d4ddde","f8f3e8"][i%6])
	rock.material_override = material
	b.node.add_child(sample)
	var board := p+base*Vector3(1.13,.805,1.05)
	b.box(board-Vector3.UP*.353,Vector3(.1,.798,.14),"655d58",true,yaw,Batch.METAL)
	b.box(board,Vector3(.741,.482,.06),"5c5650",false,yaw,Batch.METAL)
	b.box(board+base.z*.035,Vector3(.688,.421,.012),"dbd5c2",false,yaw)
	b.sign3d(ORES[i],board+base*Vector3(0,.080,.052),.056,yaw,"372c29")
	b.sign3d("金石坪   /   示意标本   %02d" % (i+1),board+base*Vector3(0,-.09,.053),.046,yaw,"8a4937")
