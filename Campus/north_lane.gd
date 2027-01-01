extends RefCounted
## Marker stones, paving and the short passage into the residence courtyards.
const Batch=preload("res://batch.gd")
const Props=preload("res://props.gd")
const STEEL="90948e"

static func build(g):
	var b:=Batch.new(g.prop.node,"求真路")
	var d:=Batch.new(b.node,"连廊街具")
	# A clear pedestrian strip between 学2 and 学17.
	b.box(Vector3(91.3,.017,-258.58),Vector3(84.4,.042,7.99),"c2b8aa",false,0,Batch.PAVERS)
	b.box(Vector3(91.3,.033,-258.615),Vector3(84.32,.029,3.73),"b5afa0",false,0,Batch.PANEL)
	for s in [-1,1]:
		b.box(Vector3(91.3,.051,-258.615+s*1.935),Vector3(84.31,.016,.132),"c0a77d",false,0,Batch.GRANITE)
		for i in 9:
			var x:=56.+8.3*i
			var p:=Vector3(x,.056,-258.625+s*1.761)
			d.box(p,Vector3(.51,.016,.25),"4c5050",false,0,Batch.METAL)
			for k in 10: d.box(p+Vector3(-.23+.051*k,.013,0),Vector3(.017,.011,.242),"7a7a75",false,0,Batch.METAL)
	for j in 6:
		var z:float = -269.15+j*2.18
		var p:=Vector3(149.385,.028,z)
		b.tube(p,p+Vector3.UP*.151,.577,"98846d",Batch.GRANITE)
		b.globe(p+Vector3.UP*.37,Vector3(.645,.656,.645),"a39586",Batch.POLISHED)
		b.box(p+Vector3.UP*.264,Vector3(.394,.427,.394),"",true)
	for j in 7:
		var p:=Vector3(139.025,.034,-266.75+j*1.072)
		b.box(p,Vector3(7.847,.007,.517),"dbd8c8",false,0,Batch.RUBBER)
	for side in [-1,1]:
		var x:float = 139.03+4.751*side
		for k in 2:
			var p := Vector3(x,.11,-270.15-k*4.12)
			d.tube(p,p+Vector3.UP*.84,.095,"eeeae1")
			for i in 16:
				var c:=p+Vector3.FORWARD*(.258*i)
				d.tube(c+Vector3.UP*.22,c+Vector3.UP*.772,.029,"dbdfd9")
			for dy in [.195,.744]:
				d.tube(p+Vector3.UP*dy,p+Vector3(0,dy,-4.21),.064,"d4d7d3")
	# The row beside the west face of 学17 is a narrow patch of lawn.
	for z in [-278.3,-303.6]:
		b.box(Vector3(125.4,.063,z),Vector3(7.59,.115,16.47),"678940",false,0,Batch.GRASS)
		b.box(Vector3(129.254,.13,z),Vector3(.157,.242,16.53),"c4b9a4",false,0,Batch.GRANITE)
		g._lawn(Vector3(125.4,.119,z),7.39,16.29)
		for k in 3:
			g._tree(Vector3(124.6,.122,z-5+k*5.21),2 if k==0 else 0,1.34)
		for k in 13:
			g._tree(Vector3(128.56,.12,z-7.58+k*1.277),4)
	# Small covered notice cases stand beside the south wall along the last section.
	for i in 4:
		var c:=Vector3(187.76+i*3.54,0,-257.127)
		for s in [-1,1]:
			var end:=c+Vector3(1.647*s,0,.061)
			d.tube(end,end+Vector3.UP*2.341,.097,"71624b")
		d.box(c+Vector3.UP*1.5,Vector3(3.31,1.423,.107),"7a705f",true,0,Batch.METAL)
		d.box(c+Vector3(0,1.49,-.068),Vector3(3.126,1.25,.024),"496880" if i%2 else "894239")
		d.box(c+Vector3.UP*2.308,Vector3(3.631,.138,.942),"6b6258",false,0,Batch.METAL)
		d.sign3d(["校园文化","地学讲堂","学生社团","生活服务"][i],c+Vector3(0,1.918,-.093),.181,PI)
		for j in 4:
			var paper:=c+Vector3(-1.13+.75*j,1.352,-.092)
			d.box(paper,Vector3(.648,.698,.013),"e2dccb")
			for line in 6:
				d.box(paper+Vector3(0,.248-.075*line,-.01),Vector3(.496,.026,.01),"aaab9b")
	for i in 3:
		var x:=154.52+i*8.62
		var p:=Vector3(x,0,-257.96)
		d.tube(p,p+Vector3.UP*3.59,.07,STEEL)
		d.box(p+Vector3(.321,2.44,0),Vector3(.617,1.914,.046),"31547a",false,.27)
		d.sign3d("求\n真",p+Vector3(.302,2.46,-.116),.291,PI+.27)
	b.flush(324.)
	d.flush_tiles(27.,82.)
