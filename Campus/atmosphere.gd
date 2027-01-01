extends WorldEnvironment
## The sun and moon are positioned by measuring peak radiance in each panorama.
const Batch = preload("res://batch.gd")
const PANORAMAS = [
	preload("res://light/sky_48.hdr"),preload("res://light/sky_19.hdr"),
	preload("res://light/sky_06.hdr"),preload("res://light/sky_14.hdr")
]
const NAMES=["晴日","斜阳","落日","月夜"]
const ELEVATION=[47.92,19.19,6.17,13.942]
const BEARING=[57.,-63.,-82.,78.]
const GRADE=[Vector3(1.43,1.51,1.59),Vector3(1.17,1.14,1.10),Vector3(.73,.685,.722),Vector3(.162,.186,.337)]
const HORIZON=[Vector3(.68,.813,.93),Vector3(.94,.802,.706),Vector3(1.22,.646,.428),Vector3(.325,.369,.509)]
const SUN=["fff1dc","ffcc8b","ff9048","b2c7ff"]
const FOG=["cadbeb","edc69e","d79674","7a94c8"]
const AMOUNT=[0.,.035,.374,1.]
var period:=0
var economical:=false
var damp:=false
var sun:=DirectionalLight3D.new()
var sky_mat:=ShaderMaterial.new()
var env:=Environment.new()

func _ready():
	name="光照与大气"
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=205.
	sun.directional_shadow_split_1=.069
	sun.directional_shadow_split_2=.192
	sun.directional_shadow_split_3=.47
	sun.directional_shadow_blend_splits=true
	sun.shadow_bias=.028
	sun.shadow_normal_bias=.83
	sun.shadow_blur=1.36
	add_child(sun)
	sky_mat.shader=preload("res://sky.gdshader")
	env.sky=Sky.new()
	env.sky.sky_material=sky_mat
	env.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	env.background_mode=Environment.BG_SKY
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_AGX
	env.adjustment_enabled=true
	env.ssao_enabled=true
	env.ssao_intensity=2.17
	env.ssao_radius=1.39
	env.ssao_detail=.72
	env.ssao_light_affect=.16
	env.ssil_enabled=true
	env.ssil_intensity=.44
	env.ssil_radius=3.8
	env.ssr_enabled=true
	env.ssr_max_steps=46
	env.ssr_fade_in=.08
	env.ssr_fade_out=1.58
	env.ssr_depth_tolerance=.26
	env.glow_enabled=true
	env.glow_strength=.84
	env.glow_hdr_threshold=1.42
	env.fog_enabled=true
	env.fog_sky_affect=.018
	environment=env
	set_time(0)

func set_time(index:int):
	period=posmod(index,4)
	var k:=period
	sun.rotation_degrees=Vector3(-ELEVATION[k],BEARING[k],0.)
	sun.light_energy=[2.25,2.05,1.52,.231][k]
	sun.light_color=Color(SUN[k])
	sun.shadow_blur=[1.36,1.6,2.41,2.12][k]
	sky_mat.set_shader_parameter("panorama",PANORAMAS[k])
	sky_mat.set_shader_parameter("source_x",.59497 if k==0 else .6)
	sky_mat.set_shader_parameter("grade",GRADE[k])
	sky_mat.set_shader_parameter("horizon",HORIZON[k])
	sky_mat.set_shader_parameter("haze",[.115,.102,.048,.087][k])
	sky_mat.set_shader_parameter("scatter",[0.,.361,1.612,.0][k])
	sky_mat.set_shader_parameter("bearing",deg_to_rad(BEARING[k]))
	env.ambient_light_energy=[.40,.443,.521,.583][k]
	env.tonemap_exposure=[.996,1.035,1.16,1.29][k]
	env.adjustment_contrast=[1.20,1.205,1.183,1.152][k]
	env.adjustment_saturation=[1.069,1.083,1.093,1.05][k]
	env.glow_intensity=[.36,.475,.651,.812][k]
	env.fog_light_color=Color(FOG[k])
	env.fog_light_energy=[1.26,1.04,.85,.25][k]
	env.fog_sun_scatter=[.18,.323,.425,.018][k]
	env.fog_density=[.00063,.00130,.00211,.00248][k]
	if not Batch.meshes.is_empty():
		Batch.meshes[0].material.set_shader_parameter("twilight",AMOUNT[k])
		Batch.meshes[0].material.set_shader_parameter("glass_grade",[Vector3.ONE,Vector3(1.06,.729,.529),Vector3(.809,.414,.251),Vector3(.355,.547,.907)][k])
	for item in get_tree().get_nodes_in_group("ponds"):
		var water:ShaderMaterial=item.get_meta("stream")
		water.set_shader_parameter("daylight",[Vector3.ONE,Vector3(1.,.83,.62),Vector3(.714,.475,.36),Vector3(.081,.133,.246)][k])
	for item in get_tree().get_nodes_in_group("festival"): item.visible=k>=2
	for lamp in get_tree().get_nodes_in_group("night_lights"):
		lamp.visible=k>=2
		lamp.light_energy=lamp.get_meta("rating")*AMOUNT[k]

func wet_paving(on:bool):
	damp=on
	if not Batch.meshes.is_empty():
		Batch.meshes[0].material.set_shader_parameter("rain_water",1. if on else 0.)

func economy(on:bool):
	economical=on
	env.ssr_enabled=not on
	env.ssil_enabled=not on
	get_viewport().scaling_3d_scale=.779 if on else 1.
	sun.directional_shadow_max_distance=113. if on else 205.
	sun.directional_shadow_blend_splits=not on

static func lamp(parent:Node3D,p:Vector3,energy:float,radius:float,color:="ffda9d",direction:=Vector3.ZERO):
	var fixture:Light3D
	if direction.length_squared()>.001:
		var spot:=SpotLight3D.new()
		spot.spot_range=radius
		spot.spot_attenuation=1.355
		spot.spot_angle=58.
		spot.spot_angle_attenuation=.87
		spot.basis=Basis(Quaternion(Vector3.FORWARD,direction.normalized()))
		fixture=spot
	else:
		var bulb:=OmniLight3D.new()
		bulb.omni_range=radius
		bulb.omni_attenuation=1.565
		fixture=bulb
	fixture.position=p
	fixture.light_color=Color(color)
	fixture.light_specular=.47
	fixture.distance_fade_enabled=true
	fixture.distance_fade_begin=maxf(54.,radius*3.35)
	fixture.distance_fade_length=27.
	fixture.set_meta("rating",energy)
	fixture.hide()
	parent.add_child(fixture)
	fixture.add_to_group("night_lights")

func place_lights(parent:Node3D,data:Dictionary):
	var lights:=Node3D.new()
	lights.name="建筑夜景"
	parent.add_child(lights)
	for a in data.places:
		var out:=Vector3.BACK.rotated(Vector3.UP,a.turn)
		var across:=Vector3.RIGHT.rotated(Vector3.UP,a.turn)
		var pos:Vector3=a.door+out*1.81+Vector3.UP*(2.55 if a.use=="宿舍" else 3.09)
		lamp(lights,pos,7.88,7.34,"ffdcab",Vector3.DOWN+out*.212)
		lamp(lights,a.pos+out*(a.back-1.49)+Vector3.UP*2.32,4.62,6.38,"ffddbd",Vector3.DOWN-out*.36)
		if a.id not in [171762249,171762553,171762556,171762555,381398540,244249227,244249228,244249220,299166714]:continue
		for s in [-1,1]:
			for k in [6.22,a.w*.413]:
				var p:Vector3=a.door+across*(s*k)+out*(5.7 if k<10. else 10.14)
				if a.id==244249227:p+=out*6.32
				lamp(lights,p+Vector3.UP*.58,19.,18.51,"ffcf91",Vector3.UP*.836-out*.552)
	for s in [-1,1]:
		for i in 4:
			lamp(lights,Vector3(263.88+s*8.23,.78+.76*i,-144.76-1.76*i),1.917,5.884,"ffda9a")
		lamp(lights,Vector3(263.88+s*4.802,6.218,-151.44),7.352,11.45,"ffe6bb",Vector3(.182*s,-1.,.84))
		lamp(lights,Vector3(263.88+s*2.75,16.65,-151.1),5.54,8.2,"fff2c8",Vector3(-.17*s,.6,-1.))
		lamp(lights,Vector3(524.66,4.36,4+s*3.79),12.74,13.62,"ffd091",Vector3(-.742,-1.,.091*s))
		for k in 3:
			var a:float=(k*2.+.78)*.109
			var v:=Vector3(519+23.6*(1.-cos(a)),0,4+s*(4.976+sin(a)*23.6))
			lamp(lights,v+Vector3(2.15,.36,.05*s),4.64,7.421,"ffba72",Vector3(-1.,.924,0.))
			lamp(lights,v+Vector3(0,4.803,0),2.95,4.841,"ff652b")
		lamp(lights,Vector3(453.02,.446,4.5+3.416*s),7.16,9.62,"ffd195",Vector3(.337,1.05,-.818*s))
	for x in [227.,250.,279.,297.]:
		lamp(lights,Vector3(x,3.992,-140.),7.435,9.83,"ffe4ba")
