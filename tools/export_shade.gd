extends SceneTree
## Export analytic silhouettes in metres. Ignore the transient set of streamed rooms.
const Grounds = preload("res://grounds.gd")
const Site = preload("res://site.gd")

func _initialize():
	call_deferred("export_shapes")

func export_shapes():
	var target := OS.get_cmdline_user_args()
	if target.size() != 1:
		push_error("Pass a destination JSON after --")
		quit(2)
		return
	var model := Node3D.new()
	root.add_child(model)
	var campus := Site.load_site()
	var g := Grounds.new()
	g.build(model,campus)
	var blocks := []
	var foliage := []
	var posts := []
	for a in campus.buildings:
		if a.kind == "grandstand":continue
		var points: Array = a.points
		if a.open:
			points = Site._outline(a)
		var h: float = a.levels*(a.step if a.open else 3.25)
		blocks.append([h,points])
	for kind in g.grove:
		if kind == 5:continue
		for t:Transform3D in g.grove[kind]:
			var r:float = [3.37,3.12,2.78,3.14,.78][kind]*t.basis.x.length()
			foliage.append([t.origin.x,t.origin.z,r,kind])
	# Include only ground contacts, not the large walking surfaces.
	for item in model.find_children("*","StaticBody3D",true,false):
		for owner in item.get_shape_owners():
			var shape=item.shape_owner_get_shape(owner,0)
			if not shape is BoxShape3D:continue
			var tr:Transform3D=item.global_transform*item.shape_owner_get_transform(owner)
			var sz:Vector3 = shape.size
			if tr.origin.y-sz.y*.5>.24 or sz.y<.34 or sz.x*sz.z>24.:continue
			posts.append([tr.origin.x,tr.origin.z,sz.x,sz.z,tr.basis.get_euler().y])
	var out:=FileAccess.open(target[0],FileAccess.WRITE)
	out.store_string(JSON.stringify([blocks,foliage,posts]))
	out.close()
	print("Shade sources ",blocks.size()," buildings / ",foliage.size()," vegetation / ",posts.size()," contacts")
	model.queue_free()
	await process_frame
	quit()
