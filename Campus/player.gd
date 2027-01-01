extends CharacterBody3D
const Avatar = preload("res://avatar.gd")
var avatar := Avatar.new()
var camera := Camera3D.new()
var yaw := PI/2
var pitch := -.08
var first := false
var locked := false
var zoom := 3.45
var distance := 3.45
var jump := false
var foot := AudioStreamPlayer.new()
var ambience := AudioStreamPlayer.new()
var muted := false
var indoors := false

func _ready():
	var shape := CapsuleShape3D.new()
	shape.height = 1.74
	shape.radius = .32
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = .87
	add_child(collider)
	floor_snap_length = .36
	floor_constant_speed = true
	add_child(avatar)
	add_child(camera)
	camera.current = true
	camera.near = .075
	camera.far = 900
	camera.fov = 66
	add_child(foot)
	foot.stream = preload("res://step.wav")
	foot.max_polyphony = 2
	avatar.footfall.connect(_step)
	add_child(ambience)
	ambience.stream = preload("res://ambience.wav")
	ambience.volume_db = -50.
	ambience.play()

func _exit_tree():
	foot.stop()
	ambience.stop()

func _step():
	if muted or locked: return
	foot.volume_db = -7 if indoors else -5
	foot.pitch_scale = randf_range(.94,1.08) + (.13 if velocity.length()>4 else 0.)
	foot.play()

func _process(delta:float):
	var goal := -80. if muted or locked else (-26. if indoors else -8.)
	ambience.volume_db = move_toward(ambience.volume_db,goal,delta*63.)

func warp(to:Vector3,heading:float):
	position = to + Vector3.UP*.12
	yaw = heading
	pitch = -.082
	avatar.rotation.y = yaw
	velocity = Vector3.ZERO
	distance = zoom
	jump = false
	_aim(0.)

func _unhandled_input(event):
	if locked: return
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		yaw -= event.screen_relative.x*.00235
		pitch = clampf(pitch-event.screen_relative.y*.00235,-1.22,1.13)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP: zoom = maxf(2.3,zoom-.32)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(6.,zoom+.32)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_V: first = not first
		if event.keycode == KEY_SPACE: jump = true

func _physics_process(delta:float):
	if locked: return
	yaw += (float(Input.is_key_pressed(KEY_LEFT))-float(Input.is_key_pressed(KEY_RIGHT)))*2.*delta
	pitch = clampf(pitch+(float(Input.is_key_pressed(KEY_UP))-float(Input.is_key_pressed(KEY_DOWN)))*delta,-1.22,1.13)
	var dir := Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0,
		float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	dir = dir.normalized().rotated(Vector3.UP,yaw)
	var target := dir*(6.8 if Input.is_key_pressed(KEY_SHIFT) else 2.6)
	velocity.x = move_toward(velocity.x,target.x,26*delta)
	velocity.z = move_toward(velocity.z,target.z,26*delta)
	if is_on_floor(): velocity.y = 5.0 if jump else 0.
	else: velocity.y -= 17.2*delta
	jump = false
	move_and_slide()
	if dir.length_squared()>.01:
		avatar.rotation.y = lerp_angle(avatar.rotation.y,atan2(-dir.x,-dir.z),1.-exp(-16.*delta))
	avatar.animate(delta,Vector2(velocity.x,velocity.z).length(),is_on_floor())
	_aim(delta)

func _aim(delta:float):
	camera.rotation = Vector3(pitch,yaw,0)
	var pivot := Vector3.UP*(1.59 if first else 1.44)
	var back := camera.basis.z
	if not first:
		var ray := PhysicsRayQueryParameters3D.create(global_position+pivot,global_position+pivot+back*zoom,1,[get_rid()])
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		var limit:float = maxf(.02,(global_position+pivot).distance_to(hit.position)-.22) if hit else zoom
		distance = minf(limit,lerpf(distance,limit,1.-exp(-12.*delta)))
	avatar.visible = not first and distance>.74
	camera.position = pivot if first else pivot+back*distance
