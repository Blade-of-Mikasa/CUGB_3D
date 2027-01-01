extends RefCounted

const GOLD := "edaa39"
const WHITE := "f7f4e5"

static func build(b) -> void:
	_construction(b)
	_school(b)
	_parking(b)

# 西区更新工地。仅地块范围取自 OSM，塔吊与在建楼体为施工阶段示意。
static func _construction(b) -> void:
	b.box(Vector3(-405,0,-224),Vector3(216,0.028,180),"b59673")
	for ix in [-1,1]:
		b.box(Vector3(-405+ix*108,1.4,-224),Vector3(0.28,2.8,180),"347987",true)
		b.box(Vector3(-405,1.4,-224+ix*90),Vector3(216,2.8,0.28),"347987",true)
		b.box(Vector3(-405+ix*108,2.8,-224),Vector3(0.38,0.22,180),WHITE)
		b.box(Vector3(-405,2.8,-224+ix*90),Vector3(216,0.22,0.38),WHITE)
		for i in 37:
			b.box(Vector3(-513+i*6,1.4,-224+ix*90),Vector3(0.18,2.8,0.34),"255664")
		for i in 30:
			b.box(Vector3(-405+ix*108,1.4,-311+i*6),Vector3(0.34,2.8,0.18),"255664")
		b.sign3d("西 区 生 活 区 改 造 工 程",Vector3(-405+ix*48,1.56,-133.8),1.1)
		b.sign3d("西 区 生 活 区 改 造 工 程",Vector3(-296.8,1.56,-224+ix*42),1.1,PI/2)
	for i in 3:
		for j in 3:
			var p := Vector3(-470+65*i,0,-280+57*j)
			var floors: int = [3,6,0,0,4,2,1,0,5][i*3+j]
			b.box(p+Vector3.UP*0.32,Vector3(53,0.64,28),"bab6a9",true)
			b.box(p+Vector3.UP*0.68,Vector3(50,0.15,25),"8c857b")
			var h := floors*3.2
			for x in range(-24,25,6):
				for z in [-11,0,11]:
					b.box(p+Vector3(x,1.5+h/2,z),Vector3(0.66,h+1.6,0.66),"c7c2b5")
			if not floors: continue
			b.box(p+Vector3.UP*(h/2+0.7),Vector3(50,h,24),"478974",true)
			for k in range(1,floors+1):
				b.box(p+Vector3.UP*(k*3.2+0.7),Vector3(50.6,0.27,24.6),"c8c3b6")
			for side in [-1,1]:
				for k in range(-25,26,5):
					b.box(p+Vector3(k,h/2+0.86,side*12.3),Vector3(0.16,h+1.6,0.16),"829699")
	_crane(b,Vector3(-460,0,-251),48,1)
	_crane(b,Vector3(-350,0,-194),39,-1)

static func _crane(b, p:Vector3, h:int, direction:int) -> void:
	b.box(p+Vector3.UP,Vector3(6,2,6),"8e8a82",true)
	for i in [-1,1]:
		for j in [-1,1]:
			var foot := p+Vector3(i,0,j)
			b.box(foot+Vector3.UP*h/2,Vector3(0.24,h,0.24),GOLD)
			for k in range(0,h,3):
				var end := p+Vector3(-i,k+3,j) if i==j else p+Vector3(i,k+3,-j)
				b.beam(foot+Vector3.UP*k,end,0.15,GOLD)
	var hub := p+Vector3.UP*h
	var top := hub+Vector3.UP*8
	var arm := Vector3.RIGHT*direction
	b.box(hub+Vector3(0,-1.2,1.35),Vector3(2,2.4,2),"35546a")
	b.box(hub+arm*18,Vector3(66,0.34,1.5),GOLD)
	b.box(hub+arm*18+Vector3.UP*1.8,Vector3(66,0.21,0.21),GOLD)
	b.box(hub-arm*12-Vector3.UP*1.5,Vector3(5,3,2.6),"838a8c")
	for i in range(-15,51,3):
		var start := hub+arm*i
		b.beam(start,start+arm*1.5+Vector3.UP*1.8,0.14,GOLD)
		b.beam(start+arm*1.5+Vector3.UP*1.8,start+arm*3,0.14,GOLD)
	for side in [-1,1]:
		b.beam(hub+arm*side*1.8,top,0.35,GOLD)
	for d in [-13,21,49]:
		b.beam(top,hub+arm*d+Vector3.UP*1.8,0.095,"51575a")
	b.beam(hub+arm*34,hub+arm*34-Vector3.UP*15,0.07,"51575a")
	b.box(hub+arm*34-Vector3.UP*15,Vector3(0.75,1.1,0.75),GOLD)

static func _school(b) -> void:
	var p := Vector3(-237,0,-147)
	b.box(p+Vector3.UP*0.002,Vector3(27,0.015,32),"bb624e")
	b.box(p+Vector3.UP*0.003,Vector3(27,0.026,23),"67a16a")
	for side in [-1,1]:
		var end: Vector3 = p+Vector3.RIGHT*side*13.5
		for i in 23:
			var depth := sqrt(132.25-pow(maxf(0,absf(i-11)-0.5),2)) + 0.15
			b.box(end+Vector3(side*depth/2,0.003,i-11),Vector3(depth,0.026,1),"67a16a")
		for i in 24:
			var a := (i+0.5)*PI/24
			var dir := Vector3(side*sin(a),0,cos(a))
			b.box(end+dir*13.75+Vector3.UP*0.011,Vector3(2.13,0.025,4.7),"bb624e",false,side*a)
			for r in [11.5,13,14.5,16]:
				b.box(end+dir*r+Vector3.UP*0.035,Vector3(0.132*r,0.012,0.09),WHITE,false,side*a)
		for r in [11.5,13,14.5,16]:
			b.box(p+Vector3(0,0.035,side*r),Vector3(27,0.012,0.09),WHITE)
		b.box(p+Vector3(0,0.035,side*7),Vector3(40,0.012,0.11),WHITE)
		b.box(p+Vector3(side*20,0.035,0),Vector3(0.11,0.012,14),WHITE)
		for sign_z in [-1,1]:
			b.box(p+Vector3(side*20,1,sign_z*1.5),Vector3(0.09,2,0.09),WHITE,true)
		b.box(p+Vector3(side*20,2,0),Vector3(0.09,0.09,3.1),WHITE)
	b.box(p+Vector3.UP*0.035,Vector3(0.11,0.012,14),WHITE)
	for i in 24:
		var a := i*TAU/24
		b.box(p+Vector3(3*sin(a),0.035,3*cos(a)),Vector3(0.8,0.012,0.1),WHITE,false,a)
	b.box(Vector3(-269,1,-156),Vector3(0.58,2,11),"85523e",true)
	b.sign3d("海淀区第三实验小学",Vector3(-269.32,1.15,-156),0.83,-PI/2)

static func _parking(b) -> void:
	const Traffic=preload("res://traffic.gd")
	b.box(Vector3(-434,0,-51),Vector3(60,.033,50),"878782",false,0,preload("res://batch.gd").PAVEMENT)
	b.box(Vector3(-441.1,1.3,-74),Vector3(.12,2.6,.12),"56636d",true)
	b.box(Vector3(-441.1,2.4,-74),Vector3(1.2,1.2,.12),"2c68a3")
	for side in [-1,1]:
		b.sign3d("P",Vector3(-441.1,2.4,-74+side*.07),.94,.0 if side>0 else PI)
	# 沿用原有通道和车位线。点位是车位中心，空一部分方便横穿停车场。
	var lots := []
	var slots := [[1,3,6,9],[0,4,5,10],[1,2,6,9],[3,7,8],[2,3],[0,4],[2]]
	var i := 0
	for row in [[-461,-72,11],[-461,-59,11],[-461,-53,11],[-461,-41,11],[-423,-63,6],[-423,-47,6],[-423,-34,6]]:
		var lot := [.017]
		for j in range(row[2]+1):
			var x:float = row[0]+j*2.65
			b.box(Vector3(x,.024,row[1]),Vector3(.087,.012,5),WHITE)
			if j not in slots[i]: continue
			var kind:int = [Traffic.SALOON,Traffic.SUV,Traffic.EV,Traffic.SALOON][(j+i*3)%4]
			var yaw := 0. if (j+i)%3 else PI
			lot.append([kind,x+1.325,row[1],yaw,(i*4+j*5)%11])
		b.box(Vector3(row[0]+row[2]*1.325,.024,row[1]-2.51),Vector3(row[2]*2.65,.012,.085),WHITE)
		lots.append(lot)
		i+=1
	# 1A 楼西侧停车带，南端让开门廊及南北向步道。
	b.box(Vector3(-502.56,.001,-74.68),Vector3(5.92,.028,20.11),"97928b",false,0,preload("res://batch.gd").PAVERS)
	for j in 6:
		b.box(Vector3(-502.56,.02,-84.2+j*2.66),Vector3(5.32,.011,.084),WHITE)
	lots.append([.016,[Traffic.SUV,-502.51,-82.87,PI*.5,3],[Traffic.EV,-502.51,-77.55,-PI*.5,1],[Traffic.SALOON,-502.51,-74.89,PI*.5,6]])
	var cars := Traffic.build(b.node,lots)
	for child in cars.get_children():
		if not child is MultiMeshInstance3D: continue
		if child.visibility_range_end==Traffic.NEAR:
			child.visibility_range_end=19.
		elif child.visibility_range_begin==Traffic.NEAR:
			child.visibility_range_begin=19.
			child.visibility_range_end=114.
