extends RefCounted
## 学17公共水房。房间原点在北侧开口，-Z 指向天井。按实拍复原通槽、红色砖带和窗下暖气。
const B=preload("res://batch.gd")
const Light=preload("res://lighting.gd")
const HALL=1.72
const TILE="edeae0"
const MILK="faf9ef"
const CHROME="a3a7a6"
const SLATE="606462"
const BLUE="255779"
const RED="9c2336"
static var silver:QuadMesh

static func furnish(b,x:float,w:float,d:float,h:float,number:int):
	var origin:=Vector3(x,0,-HALL)
	var room:=B.new(b.node,"公共水房",origin)
	var detail:=B.new(room.node,"洁具与管线")
	_shell(room,w,d,h)
	# Keep the room number on the floor, at the same datum as other corridor signs.
	b.sign3d("公共水房    %d"%number,origin+Vector3(0,2.54,.158),.153)
	_window(room,detail,d,h)
	_cooler(room,detail,Vector3(1.95,0,.457))
	for side in [-1,1]:
		_trough(room,detail,side)
	for z in [-1.35,-3.04,-4.88]:
		var at:=Vector3(0,h-.383,z)
		room.tube(at,at+Vector3.UP*.067,.368,CHROME)
		room.tube(at-Vector3.UP*.026,at,.325,"fdf7eb",B.LAMP)
		Light.record(b,origin+at,.69)
	room.flush(32.)
	detail.flush(17.,false)

static func _shell(b,w:float,d:float,h:float):
	# 保留与宿舍相同的走廊红线、踢脚、过门石和号牌高度，水房门洞保持常开。
	var span:=w*.5-.91
	for s in [-1.,1.]:
		var p:=Vector3(s*(.91+span*.5),0,0)
		b.box(p+Vector3.UP*h*.5,Vector3(span,h-.075,.183),"e1ddd5",true)
		b.box(p+Vector3.UP*.091,Vector3(span,.139,.237),"605852",false,0,B.POLISHED)
		b.box(Vector3(s*.917,1.218,0),Vector3(.089,2.436,.243),"f0ede4",false,0,B.PORCELAIN)
		var edge:=Vector3(s*(w*.5-.047),h*.5,-d*.5)
		b.box(edge,Vector3(.092,h,d),"e1ddd5",true)
		b.box(edge+Vector3(0,.088-h*.5,0),Vector3(.124,.142,d),"605852",false,0,B.POLISHED)
		var inside:=w*.5-.096-2.287
		b.box(Vector3(s*(2.287+inside*.5),h*.5,-d*.5),Vector3(inside,h-.057,d-.174),TILE,true,0,B.PORCELAIN)
	b.box(Vector3(0,(h+2.415)*.5,0),Vector3(1.82,h-2.415,.183),"e1ddd5",true)
	b.box(Vector3(0,2.414,0),Vector3(1.94,.091,.244),"f2ede4")
	b.box(Vector3(0,.025,0),Vector3(1.83,.012,.237),"756960",false,0,B.POLISHED)
	var plate:=Vector3(0,2.54,.126)
	b.box(plate,Vector3(1.674,.292,.046),"664939",false,0,B.PANEL)
	b.box(plate+Vector3.UP*.15,Vector3(1.71,.017,.062),CHROME,false,0,B.METAL)
	b.box(Vector3(-1.18,1.198,.146),Vector3(.109,.138,.055),MILK)
	b.box(Vector3(-1.18,1.194,.18),Vector3(.072,.079,.019),"bdb7ab")
	b.box(Vector3(0,h-.246,-d*.5),Vector3(w-.19,.14,d-.191),TILE,false,0,B.ACOUSTIC)
	b.box(Vector3(0,.02,-d*.5),Vector3(4.59,.011,d-.189),"ded9cc",false,0,B.PORCELAIN)
	for s in [-1.,1.]:
		var drain:=Vector3(1.161*s,.027,-4.414)
		b.box(drain,Vector3(.171,.006,.171),SLATE,false,0,B.METAL)
		for k in 9:
			b.box(drain+Vector3((k-4)*.018,.004,0),Vector3(.011,.004,.157),CHROME,false,0,B.METAL)

static func _window(b,t,d:float,h:float):
	# 窗洞对准宿舍外墙的东侧最后一跨，窗上部和天井视线沿用现有外立面。
	var p:=Vector3(.488,0,.351-d)
	var bottom:=.883
	var top:=2.641
	for side in [-1.,1.]:
		var width:float=2.291-1.428-p.x*side
		b.box(p+Vector3(side*(1.428+width*.5),h*.5,0),Vector3(width,h,.122),TILE,false,0,B.PORCELAIN)
		b.box(p+Vector3(side*1.428,(top+bottom)*.5,0),Vector3(.056,top-bottom,.133),"464a48",false,0,B.METAL)
	b.box(p+Vector3.UP*bottom*.5,Vector3(2.865,bottom,.128),TILE,false,0,B.PORCELAIN)
	b.box(p+Vector3.UP*(h+top)*.5,Vector3(2.865,h-top,.128),TILE,false,0,B.PORCELAIN)
	b.box(p+Vector3(0,bottom+.021,.078),Vector3(3.08,.082,.357),MILK,false,0,B.PORCELAIN)
	b.box(p+Vector3(0,top,-.012),Vector3(2.91,.069,.119),"4d5352",false,0,B.METAL)
	var radiator:=p+Vector3(-.14,.463,.173)
	b.box(radiator,Vector3(1.82,.582,.152),"c5c5b9",true,0,B.METAL)
	for k in 21:
		t.box(radiator+Vector3((k-10)*.086,0,.082),Vector3(.062,.585,.058),TILE,false,0,B.METAL)
	for y in [.249,.689]:
		t.tube(p+Vector3(.79,y,.159),p+Vector3(1.592,y,.159),.045,CHROME)
	t.tube(p+Vector3(1.592,.028,.159),p+Vector3(1.592,h-.31,.159),.056,CHROME)
	# 分类桶与挂具在窗下并列，留出靠窗站位。
	for j in 3:
		var q:=Vector3(-1.062+j*.533,.026,p.z+.517)
		var col:String=["2d6083","3e914c","47995b"][j]
		var height:=.821 if j==0 else .593
		b.box(q+Vector3.UP*height*.5,Vector3(.461,height,.411),col,true,0,B.PANEL)
		t.box(q+Vector3(.0,height-.029,0),Vector3(.492,.094,.441),col,false,0,B.PANEL)
		t.box(q+Vector3(0,height+.021,0),Vector3(.422,.023,.391),"333b35")
		t.box(q+Vector3(0,height+.065,-.212),Vector3(.49,.141,.037),col)
		t.box(q+Vector3(0,height*.563,.211),Vector3(.184,.133,.012),MILK)
		t.box(q+Vector3(0,height*.602,.219),Vector3(.154,.035,.012),col)
		t.box(q+Vector3(0,.047,.219),Vector3(.122,.024,.087),SLATE,false,0,B.METAL)
		t.box(q+Vector3(0,.044,0),Vector3(.403,.071,.365),"313431")
		for k in [-1.,1.]:
			t.tube(q+Vector3(.229*k,.055,-.146),q+Vector3(.251*k,.055,-.146),.102,"30392f")
			t.box(q+Vector3(.234*k,height-.071,0),Vector3(.043,.034,.205),col)
		for k in 3:
			t.box(q+Vector3(.0,height*.566-.017*k,.219),Vector3(.114-.014*k,.008,.011),SLATE)
		# 压圈下的袋口。
		for k in 7:
			var offset:=.013*sin(k*4.19+j*1.71)
			t.box(q+Vector3((k-3)*.062,height+.006+offset,.227),Vector3(.07,.057,.017),"486b83" if j==0 else "476d4e",false,offset*9.)
	_rail(t,p)
	for k in 3:
		var base:=Vector3(-1.741+.167*k,.076,-5.61)
		t.tube(base,base+Vector3(.066,.93+.18*k,0),.032,["375674","81847f","c07161"][k])
		t.box(base,Vector3(.207,.095,.263),SLATE)

static func _rail(b,p:Vector3):
	var wall:=p+Vector3(-2.126,.0,.125)
	b.tube(wall+Vector3(-.494,1.93,0),wall+Vector3(.493,1.93,0),.03,CHROME)
	for s in [-1.,1.]:
		var plug:=wall+Vector3(s*.391,1.932,0)
		b.tube(plug,plug-Vector3.BACK*.104,.022,CHROME)
		b.tube(plug-Vector3.UP*.091,plug,.034,CHROME)
	# 毛巾架与清洁用品管理卡，颜色参考窗边挂具。
	for j in 2:
		var dye:="3d6186" if j==0 else "263347"
		var y:=.691 if j==0 else .547
		var hook:=wall+Vector3(.179*(2*j-1),1.903,.024)
		b.box(hook,Vector3(.31,.063,.084),dye,false,0,B.LINEN)
		for i in 7:
			var at:=wall+Vector3(.179*(2*j-1)+(i-3)*.041,1.878-y*.5,.052+.019*cos(i*2.43))
			b.box(at,Vector3(.066,y+.021*sin(i*1.84),.04),dye,false,.518*cos(i*2.43),B.LINEN)
			b.box(at+Vector3(0,-y*.5+.064,.022),Vector3(.057,.015,.011),"9eaeb1")
	var sign:=wall+Vector3(0,2.277,-.048)
	b.box(sign,Vector3(.702,.452,.021),"f6f4e6")
	b.box(sign+Vector3(0,.161,.012),Vector3(.678,.099,.011),"4d8d6c")
	b.sign3d("用水须知",sign+Vector3(0,.157,.022),.065)
	for s in [-1.,1.]:
		for i in 7:
			b.box(sign+Vector3(.161*s,.071-i*.042,.015),Vector3(.246-.079*sin(i*s),.012,.014),"82948a")

static func _trough(b,t,side:int):
	var inward:=Vector3(-side,0,0)
	var c:=Vector3(2.287*side,0,-2.664)
	var center:=c+inward*.399
	var length:=4.009
	b.box(center+Vector3.UP*.443,Vector3(.789,.846,length),"",true)
	b.box(center+Vector3.UP*.621,Vector3(.814,.152,length),TILE,false,0,B.MOSAIC)
	b.box(c+inward*.743+Vector3.UP*.748,Vector3(.139,.249,length),MILK,false,0,B.MOSAIC)
	b.box(c+inward*.746+Vector3.UP*.875,Vector3(.145,.033,length+.014),MILK,false,0,B.MOSAIC)
	b.box(c+inward*.048+Vector3.UP*.987,Vector3(.092,.648,length),MILK,false,0,B.PORCELAIN)
	b.box(c+inward*.109+Vector3.UP*1.314,Vector3(.226,.052,length+.061),MILK,false,0,B.MOSAIC)
	b.box(c+inward*.035+Vector3.UP*2.691,Vector3(.067,.366,length+.104),RED,false,0,B.MOSAIC)
	b.box(c+inward*.031+Vector3.UP*1.922,Vector3(.057,1.187,length+.061),CHROME,false,0,B.METAL)
	_mirror(t,c+inward*.069+Vector3.UP*1.922,side)
	for k in [-1.,0.,1.]:
		var q:=center+Vector3(0,0,k*1.937)
		b.box(q+Vector3.UP*.315,Vector3(.722,.581,.131),"e6e3da",false,0,B.PORCELAIN)
		if k!=0.:
			b.box(q+Vector3.UP*.765,Vector3(.8,.237,.131),MILK,false,0,B.MOSAIC)
	# 水管明装，卡箍和弯头独立，里侧留出排水存水弯。
	var line:=c+inward*.172+Vector3.UP*1.081
	t.tube(line+Vector3.FORWARD*1.926,line+Vector3.BACK*1.926,.055,"969995")
	t.tube(c+inward*.156+Vector3(0,.218,-1.81),c+inward*.156+Vector3(0,.218,1.81),.063,CHROME)
	for k in [-1.,1.]:
		var q:Vector3=line+Vector3.BACK*k*1.912
		t.tube(q,q-inward*.173,.064,CHROME)
		var drain:=center+Vector3(0,.705,k*.931)
		t.tube(drain-Vector3.UP*.021,drain,.099,SLATE)
		t.tube(drain,drain+Vector3.UP*.008,.081,CHROME)
		for j in 4:
			t.box(drain+Vector3((j-1.5)*.014,.009,0),Vector3(.006,.004,.052),"545852")
		t.tube(drain-Vector3.UP*.13,drain-Vector3.UP*.486,.071,CHROME)
		t.tube(drain-Vector3.UP*.486,drain-inward*.25-Vector3.UP*.486,.071,CHROME)
	for i in 5:
		var p:=line+Vector3.BACK*(i-2)*.794
		_tap(t,p,inward)
		var clamp:=p+Vector3.BACK*.246
		t.tube(clamp-Vector3.BACK*.019,clamp+Vector3.BACK*.019,.069,"686f73")
		t.box(clamp-inward*.051,Vector3(.088,.021,.025),SLATE)
	# 皂液瓶、杯刷和下方节水标牌。
	var soap:=c+inward*.137+Vector3(0,1.341,side*1.433)
	t.tube(soap,soap+Vector3.UP*.14,.09,"90b248",B.PANEL)
	t.tube(soap+Vector3.UP*.137,soap+Vector3.UP*.194,.033,MILK)
	t.tube(soap+Vector3.UP*.19,soap+Vector3.UP*.19+inward*.066,.021,MILK)
	var cup:=c+inward*.118+Vector3(0,1.34,-side*1.146)
	t.tube(cup,cup+Vector3.UP*.137,.083,"66a1aa",B.PANEL)
	t.tube(cup+Vector3.UP*.076,cup+Vector3(.016,.232,.042),.012,MILK)
	var note:=center+Vector3(0,.335,2.011)
	t.box(note,Vector3(.421,.353,.017),BLUE)
	t.sign3d("节约用水",note+Vector3(0,-.061,.014),.067)
	t.globe(note+Vector3(0,.044,.016),Vector3(.063,.069,.008),MILK)
	t.tube(note+Vector3(0,.053,.016),note+Vector3(0,.091,.016),.024,MILK)

static func _tap(b,p:Vector3,n:Vector3):
	b.tube(p-Vector3.BACK*.042,p+Vector3.BACK*.042,.079,"666c6e")
	b.tube(p,p+n*.137,.04,"9c9e9b")
	var axis:=p+n*.106
	b.tube(axis-Vector3.UP*.028,axis+Vector3.UP*.055,.049,SLATE)
	b.tube(axis+Vector3.UP*.051,axis+Vector3.UP*.092,.019,CHROME)
	var lever:=axis+Vector3.UP*.092
	b.tube(lever-Vector3.BACK*.051,lever+Vector3.BACK*.051,.018,CHROME)
	b.globe(lever,Vector3(.033,.024,.033),SLATE,B.METAL)
	b.tube(lever,lever+Vector3.UP*.009,.032,"517498")
	var tip:=p+n*.232-Vector3.UP*.047
	b.tube(axis,tip,.039,"aaada9")
	b.tube(tip+Vector3.UP*.008,tip-Vector3.UP*.046,.043,CHROME)
	b.tube(tip-Vector3.UP*.042,tip-Vector3.UP*.058,.049,SLATE)

static func _cooler(b,t,p:Vector3):
	# 饮水机嵌在门右侧的走廊边缘。
	b.box(p+Vector3.UP*.873,Vector3(.917,1.67,.504),"a2a5a1",true,0,B.METAL)
	b.box(p+Vector3(0,.858,.387),Vector3(.932,.098,.335),"",true)
	b.box(p+Vector3.UP*.096,Vector3(.879,.164,.48),SLATE)
	b.box(p+Vector3(0,1.159,.258),Vector3(.828,.581,.022),"6b716e",false,0,B.METAL)
	b.box(p+Vector3(0,1.558,.28),Vector3(.916,.252,.096),"adb0af",false,0,B.METAL)
	b.box(p+Vector3(0,.859,.372),Vector3(.927,.098,.352),"b7bab8",false,0,B.METAL)
	b.box(p+Vector3(0,1.56,.337),Vector3(.72,.125,.025),"264551")
	t.sign3d("直饮水",p+Vector3(0,1.562,.354),.079)
	t.tube(p+Vector3(.345,1.711,0),p+Vector3(.345,1.784,0),.089,"938255")
	t.tube(p+Vector3(.427,1.479,-.142),p+Vector3(.51,1.621,-.178),.029,SLATE)
	t.tube(p+Vector3(.51,1.621,-.178),p+Vector3(.51,2.092,-.353),.022,SLATE)
	t.box(p+Vector3(.51,2.097,-.331),Vector3(.101,.142,.054),MILK)
	t.box(p+Vector3(0,1.719,.038),Vector3(.827,.04,.481),"c1c1b7",false,0,B.METAL)
	for k in 6:
		t.box(p+Vector3(-.454,1.277+k*.048,.041),Vector3(.018,.021,.242),SLATE)
	for i in 16:
		t.box(p+Vector3((i-7.5)*.05,.911,.405),Vector3(.019,.008,.218),SLATE)
	for k in [-1.,1.]:
		var faucet:=p+Vector3(k*.237,1.273,.273)
		t.tube(faucet,faucet+Vector3.BACK*.126,.045,CHROME)
		t.tube(faucet+Vector3.BACK*.126,faucet+Vector3(0,-.073,.126),.041,SLATE)
		t.box(faucet+Vector3(0,.044,.101),Vector3(.041,.066,.132),RED if k==1 else BLUE)
		for j in 6:
			t.box(p+Vector3(k*.209,.326+j*.037,.254),Vector3(.272,.015,.011),SLATE)

# 用镜面局部坐标投影对面静态陈设。随观察点移动的透视，不为每层再渲染一次校园。
static func _mirror(b,p:Vector3,side:int):
	if silver==null:
		silver=QuadMesh.new()
		silver.size=Vector2(3.994,1.142)
		var shader:=Shader.new()
		shader.code=MIRROR
		var mat:=ShaderMaterial.new()
		mat.shader=shader
		silver.material=mat
	var pane:=MeshInstance3D.new()
	pane.mesh=silver
	pane.position=p
	pane.rotation.y=-side*PI*.5
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pane.visibility_range_end=14.
	b.node.add_child(pane)

const MIRROR="""
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
varying vec3 room;
varying vec3 eye;
void vertex() {
	vec3 local=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz;
	vec3 dir=vec3(MODEL_MATRIX[0].z,1.0,1.0);
	room=VERTEX*dir;
	eye=local*dir;
}
float grid(vec2 uv){
	vec2 f=abs(fract(uv)-.5);
	return smoothstep(.478,.499,max(f.x,f.y));
}
vec3 glass_view(vec2 uv){
	vec2 j=vec2(fract(uv.x*1.429),fract(uv.y*.757));
	vec3 brick=vec3(.384,.178,.113)*(1.-.168*grid(uv*vec2(16.,28.)));
	vec3 pane=mix(vec3(.236,.318,.384),vec3(.096,.14,.151),.39+.22*cos(uv.y*4.));
	if(j.x<.027 || j.x>.97 || j.y<.038)pane=vec3(.557,.535,.512);
	if(j.y>.76 || fract(uv.x*.427)<.136)pane=brick;
	return mix(pane,vec3(.639,.651,.65),.32);
}
void fragment(){
	vec3 d=normalize(vec3(room.xy-eye.xy,abs(eye.z)));
	vec3 hit=vec3((d.x<0. ? -3.206:2.562)-room.x,(d.y<0. ? -1.9:1.079)-room.y,4.436)/d;
	float t=min(min(hit.x,hit.y),hit.z);
	vec3 q=room+d*t;
	float y=q.y+1.922;
	vec3 c=vec3(.576,.571,.533);
	if(t==hit.y){
		c*=.917-.13*grid(q.xz/.6);
		if(d.y>0. && length(vec2(mod(q.x+.388,1.735)-.868,q.z-2.218))<.166)c=vec3(1.6);
	}else if(t==hit.x){
		float u=q.z-2.218;
		c*=.911-.087*grid(vec2(y,q.z)/.56);
		if(d.x<0.){
			float win=u+.488*MODEL_MATRIX[0].z;
			if(abs(win)<1.429 && y>.918 && y<2.64){
				c=glass_view(vec2(win,y)*.736+vec2(-d.z,d.y)*2.81);
				if(abs(fract(win/.713)-.5)>.466 || abs(y-2.215)<.026)c=vec3(.076,.086,.076);
			}
			if(abs(win)<1.59 && abs(y-.913)<.058)c=vec3(.768);
			if(abs(win)<.895 && abs(y-.45)<.288)c=vec3(.46)*(.71+.22*cos(win*70.));
			if(abs(u)<.78 && y<.685)c=vec3(.078,.258,.111);
			if(abs(win+2.116)<.38){
				if(y>1.29 && y<1.91)c=vec3(.063,.131,.22)*(.72+.18*sin(win*47.));
				if(abs(y-2.285)<.24)c=y>2.39 ? vec3(.138,.361,.221) : vec3(.681,.703,.625);
			}
		}else if(abs(u)<.86 && y<2.411){
			c=vec3(.457,.438,.392);
			if(abs(u)<.646 && y<2.18)c=vec3(.221,.132,.093);
			if(abs(u)<.594 && y<2.135)c=vec3(.396,.403,.392);
			if(y>2.185 && abs(u)<.541)c=vec3(.174,.104,.077);
		}
	}else{
		c*=.91-.076*grid(vec2(q.x,y)/.608);
		if(abs(q.x)<2.04){
			if(y>2.501 && y<2.879)c=vec3(.293,.032,.041)*(1.-.44*grid(vec2(q.x,y)/.062));
			if(y>1.347 && y<2.49){
				vec2 r=q.xy+4.4*d.xy/d.z;
				c=vec3(.491,.481,.428);
				if(abs(r.x)<2.0 && abs(r.y)<.571){
					c*=.844;
					vec2 second=r+4.4*d.xy/d.z;
					if(abs(second.x)<2.0 && abs(second.y)<.571)c*=.676;
					if(abs(second.x)<2.0 && abs(second.y-.786)<.149)c=vec3(.238,.07,.083);
				}
				if(abs(r.x)<2.0 && abs(r.y+.871)<.039)c=vec3(.252,.236,.219);
				if(abs(r.x)<2.0 && abs(r.y-.807)<.194)c=vec3(.265,.038,.049);
				if(abs(r.x)>2.15 && r.x<0.)c=vec3(.67,.562,.52);
				if(abs(r.x)>2.15 && r.x>0.)c=vec3(.34,.298,.253);
			}
			if(abs(y-1.081)<.036)c=vec3(.173,.169,.154);
			float tap=abs(fract((q.x-.219*d.x/d.z)/.794+.5)-.5);
			if(tap<.058 && abs(y-1.079)<.081)c=vec3(.117,.116,.108);
			if(tap<.056 && abs(y-1.187)<.017)c=vec3(.153,.157,.145);
			if(abs(q.x)<1.997 && abs(y-1.314)<.034)c=vec3(.767,.748,.696);
			if(abs(q.x-1.43*MODEL_MATRIX[0].z)<.05 && abs(y-1.411)<.082)c=vec3(.191,.315,.068);
			if(abs(q.x+1.138*MODEL_MATRIX[0].z)<.046 && abs(y-1.4)<.068)c=vec3(.181,.338,.381);
			if(y<.89)c=vec3(.594,.561,.522)*(1.-.21*grid(vec2(q.x,y)/.105));
			if(y<.54)c*=.66;
		}
	}
	float edge=min(.571-abs(room.y),1.997-abs(room.x));
	float shade=.813+.124*d.z-.052*abs(q.y)-.107*max(0.,abs(q.x)-2.68);
	float distance_to_edge=smoothstep(.0,.127,edge);
	vec3 glass=c*vec3(.779,.862,.899)*shade*(.89+.11*distance_to_edge)+.018;
	ALBEDO=mix(vec3(.154,.166,.169),glass,smoothstep(0.,.016,edge));
}
"""
