extends SceneTree
## Exercise the actual player capsule and streamed floors in the complete campus.
const Site = preload("res://site.gd")
const Interiors = preload("res://interiors.gd")
const LANDING = 4.95
var game
var body: CharacterBody3D
var building: Dictionary
var doors := 0
var floors := 0
var errors := 0

func _initialize():
	call_deferred("_run")

func _run():
	game = preload("res://campus.tscn").instantiate()
	root.add_child(game)
	game.lock(true)
	body = game.player
	await physics_frame
	for a in game.data.places:
		building = a
		game.travel(a.door+Vector3(0,0,2.4).rotated(Vector3.UP,a.turn),a.turn)
		await physics_frame
		_walk(0,0,0)
		for f in a.levels:
			var level = game.rooms.active.get(Vector2i(a.id,f))
			if not level:
				push_error("%s missing floor %d" % [a.name,f+1])
				errors += 1
				break
			floors += 1
			var count := 0
			for label in level.get_children():
				if not label is Label3D or not is_equal_approx(label.position.y,2.54): continue
				var x:float = label.position.x
				body.position = level.to_global(Vector3(x,.04,0))
				body.velocity = Vector3.ZERO
				_walk(x,signf(label.position.z)*(Interiors.HALL+1.28),f)
				count += 1
			if count==0:
				push_error("%s has no room doors on floor %d" % [a.name,f+1])
				errors += 1
			doors += count
			body.position = level.to_global(Vector3(0,.04,0))
			if f+1<a.levels:
				_flight(f,1)
				await physics_frame
		for f in range(a.levels-1,0,-1):
			_flight(f,-1)
			await physics_frame
		_walk(0,a.front+2.4,0)
		await physics_frame
	if floors==0 or game.data.places.size()!=Site.PLANS.size(): errors+=1
	print("Buildings %d | floors %d | doors %d | failures %d" % [game.data.places.size(),floors,doors,errors])
	game.queue_free()
	# Drain pending audio and physics callbacks before tearing down SceneTree.
	for tick in 12:
		await process_frame
		OS.delay_msec(8)
	quit(int(errors>0))

func _flight(f:int,dir:int):
	_walk(-LANDING*dir,0,f)
	_walk(-LANDING*dir,Interiors.STAIR_Z,f)
	_walk(LANDING*dir,Interiors.STAIR_Z,f+dir)
	_walk(LANDING*dir,0,f+dir)
	_walk(0,0,f+dir)

func _walk(x:float,z:float,f:int):
	var target:Vector3 = building.pos + Vector3(x,f*building.step+.019,z).rotated(Vector3.UP,building.turn)
	var limit := ceili(body.position.distance_to(target)*20)+45
	for tick in limit:
		var diff := target-body.position
		if diff.length()<.05 and body.is_on_floor(): return
		diff.y = 0.
		var vy := 0. if body.is_on_floor() else body.velocity.y-17.2/60
		body.velocity = (diff*60).limit_length(3.9)
		body.velocity.y = vy
		body.move_and_slide()
		game._physics_process(1./60)
	push_error("%s %dF — expected %s, reached %s" % [building.name,f+1,target,body.position])
	errors += 1
