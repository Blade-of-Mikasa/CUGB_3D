extends Node3D
const Site = preload("res://site.gd")
const Grounds = preload("res://grounds.gd")
const Facades = preload("res://facades.gd")
const Interiors = preload("res://interiors.gd")
const Player = preload("res://player.gd")
const Atmosphere = preload("res://atmosphere.gd")
const START = Vector3(540,0,4)
var daylight := Atmosphere.new()
var data := Site.load_site()
var player := Player.new()
var rooms
var survey:=preload("res://survey_camera.gd").new()
var doors:=preload("res://sliding_doors.gd").new()
var last := Vector3.INF
var hud := preload("res://guide.gd").new()

func _ready():
	Grounds.new().build(self,data)
	for a in data.buildings:
		Facades.build(self,a)
	preload("res://parked.gd").build(self)
	preload("res://traffic.gd").build(self)
	preload("res://crowd.gd").spawn(self)
	daylight.place_lights(self,data)
	add_child(daylight)
	rooms = Interiors.new(self,data.places)
	add_child(player)
	add_child(survey)
	add_child(doors)
	doors.install(player,data.places)
	add_child(preload("res://lighting.gd").new())
	travel(START,PI/2)
	add_child(hud)
	lock(false)

func lock(frozen:bool):
	player.locked = frozen
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if frozen else Input.MOUSE_MODE_CAPTURED
	hud.queue_redraw()

func set_map(on:bool):
	hud.map_open = on
	hud.measure.clear()
	hud.hovered = -1
	lock(on)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(hud) and hud.is_inside_tree():
		lock(true)

func travel(where:Vector3, heading:float):
	rooms.update(where)
	player.warp(where,heading)
	doors.update(where,1.0)
	last = where

func _physics_process(_delta):
	if player.position.distance_squared_to(last)>.49:
		last = player.position
		rooms.update(last)
	if player.position.y < -5 or absf(player.position.x)>582 or absf(player.position.z)>380:
		travel(START,PI/2)
