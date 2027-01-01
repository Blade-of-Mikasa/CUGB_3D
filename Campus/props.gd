extends RefCounted

const IRON := "32434a"
const Batch = preload("res://batch.gd")


static func bench(b, pos: Vector3, yaw: float) -> void:
	var at := Transform3D(Basis(Vector3.UP, yaw), pos)
	b.box(at * Vector3(0,0.35,0), Vector3(1.88,0.70,0.58), "", true, yaw)
	for i in 5:
		b.box(at * Vector3(0,0.455,i*0.113-0.22), Vector3(1.9,0.050,0.10), "ad693a", false, yaw, Batch.WOOD)
	for i in 3:
		b.box(at * Vector3(0,0.60+0.124*i,-0.266-0.023*i), Vector3(1.9,0.10,0.055), "ae693b", false, yaw, Batch.WOOD)
	for s in [-0.77,0.77]:
		for z in [-0.2,0.2]:
			b.box(at * Vector3(s,0.22,z), Vector3(0.066,0.44,0.066), IRON, false, yaw)
		b.box(at * Vector3(s,0.405,0), Vector3(0.080,0.06,0.55), IRON, false, yaw)
		b.beam(at * Vector3(s,0.39,-0.254), at * Vector3(s,0.89,-0.366), 0.06, IRON)
		b.beam(at * Vector3(s,0.45,0.17), at * Vector3(s,0.66,0.17), 0.044, IRON)
		b.beam(at * Vector3(s,0.65,-0.27), at * Vector3(s,0.65,0.20), 0.06, IRON)


static func lamp(b,pos:Vector3) -> void:
	preload("res://atmosphere.gd").lamp(b.node,pos+Vector3.UP*3.923,7.6,11.83,"ffdc9e")
	var pole := "575e5e"
	b.box(pos+Vector3.UP*1.83,Vector3(.22,3.66,.22),"",true)
	for row in [[0.,.109,.46],[.109,.21,.38],[.21,.55,.285],[.55,.69,.25],[.69,.78,.19],[.78,4.42,.135],[4.42,4.61,.21],[4.61,4.92,.25],[4.92,5.34,.18],[5.34,5.48,.28]]:
		b.tube(pos+Vector3.UP*row[0],pos+Vector3.UP*row[1],row[2],pole if row[0]<.77 or row[0]>4 else "c1c3c1")
	for y in [.74,1.,4.1,4.4,4.58,4.94,5.31]:
		b.tube(pos+Vector3.UP*y,pos+Vector3.UP*(y+.045),.255 if y>4. else .197,"847351")
	for i in 6:
		var out := Vector3.RIGHT.rotated(Vector3.UP,i*PI/3.+.25)
		var tip := pos+out*(.715+(i%2)*.265)+Vector3.UP*(5.56-(i%2)*.48)
		var bend := pos+out*.445+Vector3.UP*4.68
		b.tube(pos+Vector3.UP*4.65,bend,.059,pole)
		b.tube(bend,tip,.059,pole)
		var join := tip.lerp(bend,.47)
		b.tube(pos+Vector3.UP*4.95,join,.047,pole)
		b.tube(join,bend-Vector3.UP*.25,.04,pole)
		b.tube(bend-Vector3.UP*.25,pos+Vector3.UP*4.66,.039,pole)
		b.tube(tip-Vector3.UP*.05,tip+Vector3.UP*.08,.157,"9e8251")
		b.globe(tip+Vector3.UP*.242,Vector3(.388,.427,.388),"e0daca",22)
	b.globe(pos+Vector3.UP*5.57,Vector3(.285,.27,.285),pole,15)

# Profiles use local x/y/z centres and two horizontal radii. Join faceted
# rings to keep the stone figure and the wind-blown coat in a single surface.
static func _carve(st: SurfaceTool, profile: Array, side := 1.0) -> void:
	var prev := PackedVector3Array()
	for p in profile:
		var center := Vector3(p[0],p[1],p[2]*side)
		var ring := PackedVector3Array()
		for i in 28:
			var a := TAU * i / 28.
			var flare := 1.0 + .052*sin(a*8.+center.y*.37) * clampf(p[3]-.6,0.,.5)*2.
			ring.append(center + Vector3(p[3]*cos(a)*flare,0,p[4]*sin(a)*flare))
		for i in 28:
			if prev.is_empty():
				st.add_vertex(center)
				st.add_vertex(ring[i])
				st.add_vertex(ring[i-1])
			else:
				for v in [prev[i-1],prev[i],ring[i-1],prev[i],ring[i],ring[i-1]]:
					st.add_vertex(v)
			if p == profile.back():
				st.add_vertex(center)
				st.add_vertex(ring[i-1])
				st.add_vertex(ring[i])
		prev = ring


static func statue(b, pos: Vector3) -> void:
	var tier := pos
	for i in 4:
		var span := Vector3(9.73-i*.60,.094,12.14-i*.60)
		b.box(tier+Vector3.UP*(.089*i+.044),span,"a9a89e",true,0,Batch.GRANITE)
		b.box(tier+Vector3.UP*(.089*i+.065),span+Vector3(.024,-.077,.024),"736d66")
	pos += Vector3.UP*.355
	b.box(pos+Vector3.UP*.087, Vector3(3.97,.174,4.02),"3c3737",true,0,Batch.POLISHED)
	b.box(pos+Vector3.UP*1.712, Vector3(3.55,3.21,3.60),"512e2d",true)
	for s in [-1,1]:
		for j in 5:
			for k in 5:
				var offset := Vector3((j-2)*.704,.51+.624*k,1.807*s)
				var shade:String = ["683938","733f39","613434","673734"][posmod(3*j+5*k+s,4)]
				b.box(pos+offset,Vector3(.696,.614,.042),shade,false,0,Batch.POLISHED)
				b.box(pos+Vector3(offset.z-.009*s,offset.y,offset.x),Vector3(.052,.614,.704),shade,false,0,Batch.POLISHED)
	b.box(pos+Vector3.UP*3.312,Vector3(3.63,.14,3.65),"663634",false,0,Batch.POLISHED)
	b.box(pos+Vector3.UP*3.464,Vector3(2.23,.17,2.26),"d8d6c8",false,0,Batch.GRANITE)
	var garden := Batch.new(b.node,"花坛")
	var rng := RandomNumberGenerator.new()
	rng.seed = 851
	for s in [-1,1]:
		for row in 2:
			var middle := pos+Vector3(0,.105,s*(2.3+.51*row))
			garden.box(middle,Vector3(4.13,.192,.514),"634435",false,0,Batch.EARTH)
			for j in 46:
				var stem := middle+Vector3(rng.randf_range(-2.,2.),rng.randf_range(.205,.34),rng.randf_range(-.23,.23))
				garden.globe(stem-Vector3.UP*.13,Vector3(.23,.324,.242),"58752f")
				garden.globe(stem,Vector3(.149,.126,.133),"a53521" if row==0 else "f3ba38")
		for j in 52:
			var stem := pos+Vector3(s*rng.randf_range(1.85,2.31),rng.randf_range(.21,.415),rng.randf_range(-1.98,1.98))
			garden.globe(stem-Vector3.UP*.132,Vector3(.27,.348,.24),"4a682b")
			garden.globe(stem,Vector3(.148,.125,.135),"f0b839" if j%3 else "cd4226")
	garden.flush(69.,false)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for s in [-1.0,1.0]:
		_carve(st, [[0.20,3.95,0.40,0.63,0.33],[0.20,4.15,0.40,0.61,0.33],
			[0,4.32,0.40,0.36,0.28],[0,5.96,0.36,0.40,0.36]], s)
		_carve(st, [[-0.64,6.44,0.14,0.22,0.25],[-0.69,6.92,0.32,0.26,0.34],
			[-0.54,7.53,0.84,0.33,0.32],[-0.19,8.40,0.97,0.35,0.34],
			[0,9.01,0.95,0.34,0.33],[0,9.32,0.84,0.22,0.24]],s)
		_carve(st, [[0,10.03,0.43,0.08,0.04],[0,10.25,0.47,0.11,0.09],
			[0,10.36,0.45,0.063,0.04]],s)
	_carve(st,[[-0.71,6.35,0,0.16,0.17],[-0.78,6.56,0,0.26,0.44],[-0.73,6.76,0,0.22,0.28]])
	# Coat, flared hem, lapel, neck and head.
	_carve(st, [[-0.14,5.27,0,0.88,1.18],[-0.20,5.78,0,1.01,1.18],
		[-0.03,7.02,0,0.70,0.95],[0,8.12,0,0.65,0.98],[0,9.03,0,0.58,1.18],
		[0,9.36,0,0.48,0.93],[0,9.58,0,0.39,0.51]])
	_carve(st, [[-1.62,5.29,0.47,0.14,0.17],[-1.12,5.68,0.39,0.70,0.58],
		[-0.72,6.06,0.29,0.63,0.63],[-0.40,7.44,0,0.25,0.41]])
	_carve(st, [[0.68,5.27,-0.31,0.12,0.075],[0.79,5.78,-0.26,0.10,0.093],
		[0.62,7.13,0.14,0.10,0.13],[0.51,8.86,0.31,0.12,0.22],[0.31,9.49,0.23,0.18,0.20]])
	_carve(st, [[0,9.26,0,0.43,0.45],[0.04,9.79,0,0.36,0.39],[0.20,9.84,0,0.43,0.37],
		[0.09,10.32,0,0.55,0.51],[0.07,10.69,0,0.52,0.47],[0.04,10.92,0,0.33,0.33]])
	_carve(st, [[0.56,10.12,0,0.13,0.11],[0.64,10.17,0,0.12,0.095],[0.58,10.4,0,0.07,0.025]])
	st.index()
	st.generate_normals()
	var marble := StandardMaterial3D.new()
	marble.albedo_color = Color("ecece7")
	marble.roughness = 0.87
	st.set_material(marble)
	var figure := MeshInstance3D.new()
	figure.mesh = st.commit()
	figure.position = pos
	figure.scale = Vector3(.88,.903,.88)
	b.node.add_child(figure)
