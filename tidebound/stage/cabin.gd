extends Node3D

# Reuse primitive meshes. All scenery and character parts live in world space.
const TIMBER = preload("res://stage/timber.gdshader")
const SEAS = [preload("res://art/abbot.png"), preload("res://art/siren.png"), preload("res://art/whale.png")]
const EYES = ["ff5523","5cffe3","ffbd44"]
var materials = {}
var ball = SphereMesh.new()
var cube = BoxMesh.new()
var pipe = CylinderMesh.new()
var rim = TorusMesh.new()
var spike = CylinderMesh.new()
var wood = ShaderMaterial.new()
var head: Node3D
var gaze: Node3D
var suit: Node3D
var pupil: Node3D
var fingers = []
var pendants = []
var fires = []
var trims = []
var outside = []
var shadow = []
var current = 0
var eye
var eye_lamp
var clock = 0.0
var recoil = 0.0
var hand_wave = 0.0
var focus = 0.0
var strike = 0.0
var duck = 0.0
var viewing = true

func paint(hex, metal = 0.0, glow = 0.0):
	var key = str(hex,metal,glow)
	if materials.has(key):
		return materials[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = 0.38 if metal else 0.75
	m.metallic = metal
	if glow > 0:
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = glow
	materials[key] = m
	return m

func group(parent, p):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func shape(parent, mesh, point, size, material):
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material
	parent.add_child(n)
	n.position = point
	n.scale = size
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func ring(parent, point, radius, material, front = true, width = 1.0):
	var n = shape(parent,rim,point,Vector3(radius,width * radius,radius),material)
	if front:
		n.rotation.x = PI/2
	return n

func rod(parent, a, b, r, material):
	var dir = b - a
	var n = shape(parent,pipe,(a + b)/2,Vector3(r,dir.length(),r),material)
	n.quaternion = Quaternion(Vector3.UP,dir.normalized())
	return n

func lamp(parent, p, color, strength, reach):
	var l = OmniLight3D.new()
	parent.add_child(l)
	l.position = p
	l.light_color = Color(color)
	l.light_energy = strength
	l.omni_range = reach
	l.omni_attenuation = 1.5
	return l

func _ready():
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 24
	ball.rings = 12
	pipe.top_radius = 1
	pipe.bottom_radius = 1
	pipe.height = 1
	pipe.radial_segments = 20
	spike.top_radius = 0.02
	spike.bottom_radius = 1
	spike.height = 1
	spike.radial_segments = 12
	rim.outer_radius = 1.05
	rim.inner_radius = 0.92
	rim.rings = 36
	rim.ring_segments = 8
	wood.shader = TIMBER
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("06141b")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("96c4d6")
	env.ambient_light_energy = 0.34
	$Camera3D.environment = env
	build_deck()
	build_captain()
	set_form(0)

func build_deck():
	var brass = paint("b57a38",0.48)
	var iron = paint("32454a",0.57)
	for i in 12:
		shape(self,cube,Vector3(0,-0.17,-2.36+i*0.7),Vector3(15,0.32,0.685),wood)
	for i in 15:
		shape(self,cube,Vector3(0,i*0.72-1,-8.5),Vector3(25,0.69,0.3),wood)
	for x in [-9,-7,-2,2,7,9]:
		shape(self,cube,Vector3(x,3,-8.0),Vector3(0.46,10,0.51),wood)
		for y in [1.4,4.0,5.0]:
			shape(self,cube,Vector3(x,y,-7.98),Vector3(0.51,0.12,0.55),iron)
	for side in [-1,1]:
		var window = group(self,Vector3(side*4.3,2.38,-7.71))
		var pane = Sprite3D.new()
		window.add_child(pane)
		pane.pixel_size = 0.005
		pane.region_enabled = true
		pane.region_rect = Rect2(695,80,728,728)
		pane.modulate = Color("8099a7")
		outside.append(pane)
		for i in [-1,0,1]:
			shape(window,cube,Vector3(i*1.68,0,0.08),Vector3(0.14,3.8,0.15),iron)
			shape(window,cube,Vector3(0,i*1.72,0.08),Vector3(3.8,0.14,0.15),iron)
		ring(window,Vector3(0,0,0.18),1.69,brass)
		# Hanging oil lamps.
		var mount = group(self,Vector3(side*4.11,5.3,-1.7))
		pendants.append(mount)
		rod(mount,Vector3.ZERO,Vector3(0,-2.55,0),0.032,brass)
		var cage = group(mount,Vector3(0,-3.04,0))
		shape(cage,spike,Vector3(0,0.41,0),Vector3(0.39,0.32,0.39),brass)
		shape(cage,pipe,Vector3.ZERO,Vector3(0.232,0.6,0.232),paint("ffaf48",0.0,2.7))
		for y in [-0.36,-0.23,0.22,0.31]:
			shape(cage,pipe,Vector3(0,y,0),Vector3(0.34,0.085,0.34),iron)
		for j in 6:
			var v = Vector3(sin(j*TAU/6),0,cos(j*TAU/6))*0.28
			rod(cage,v+Vector3.UP*0.3,v-Vector3.UP*0.33,0.026,brass)
		fires.append(lamp(cage,Vector3.ZERO,"ff9c40",4,6))
		# Newel posts, rail and piles of counters.
		for x in [3.39,5.4]:
			shape(self,pipe,Vector3(x*side,0.47,-2.47),Vector3(0.18,1,0.18),wood)
			shape(self,ball,Vector3(x*side,1,-2.47),Vector3.ONE*0.21,brass)
		rod(self,Vector3(3.4*side,0.81,-2.47),Vector3(7*side,0.81,-2.47),0.09,brass)
		for i in 12:
			var c = Vector3(side*(4.45+0.12*sin(i*7.7)),0.012+0.052*i,-0.98+cos(i*8)*0.07)
			shape(self,pipe,c,Vector3(0.29,0.048,0.29),brass if i%2 else iron)
		for i in 4:
			shape(self,pipe,Vector3((4.1 + 0.5*sin(5*i))*side,0.03,i*0.34),Vector3(0.21,0.05,0.21),brass)
	for r in [2.78,2.93,3.37]:
		ring(self,Vector3(0,-0.004,0.29),r,brass,false,0.08)
	lamp(self,Vector3(1.9,4.9,-5.7),"30dfff",8.0,7.2)
	lamp(self,Vector3(-1.5,4.6,1.3),"ffbb78",3.1,8.0)

func build_captain():
	var coat = paint("103437",0.15)
	var brass = paint("ba7635",0.5)
	var gold = paint("ffd783",0.35)
	var steel = paint("31464a",0.55)
	var black = paint("090e12",0.15)
	suit = group(self,Vector3(0,0,-3.7))
	shape(suit,ball,Vector3(0,0.83,0),Vector3(1.77,1.68,0.86),coat)
	for s in [-1,1]:
		shape(suit,ball,Vector3(s*1.34,1.28,-0.01),Vector3(0.81,0.76,0.76),coat)
		shape(suit,ball,Vector3(s*1.41,1.48,0.04),Vector3(0.81,0.63,0.75),steel)
		ring(suit,Vector3(s*1.38,1.61,0.03),0.78,brass,false)
		rod(suit,Vector3(s*1.38,1.22,0.02),Vector3(s*2.7,0.61,1.1),0.53,coat)
		rod(suit,Vector3(s*2.7,0.61,1.1),Vector3(s*2.87,0.55,2.22),0.48,steel)
		rod(suit,Vector3(s*2.85,0.54,2.1),Vector3(s*2.87,0.55,2.34),0.53,brass)
		var palm = group(suit,Vector3(s*2.86,0.51,2.41))
		fingers.append(palm)
		shape(palm,ball,Vector3.ZERO,Vector3(0.54,0.36,0.52),coat)
		for i in 4:
			var finger = group(palm,Vector3(s*(i-1.6)*0.226,0.06,0.18))
			finger.rotation.y = (i-1.5)*0.14*s
			var tip = Vector3(0,0.04,0.52-0.037*absf(i-1))
			rod(finger,Vector3.ZERO,tip,0.13,brass)
			shape(finger,ball,tip,Vector3.ONE*0.147,steel)
			rod(finger,tip,tip+Vector3(0,-0.29,0.19),0.117,gold)
		rod(palm,Vector3(-0.15*s,0,0),Vector3(-0.64*s,-0.13,0.36),0.164,brass)
		shape(palm,ball,Vector3(-0.64*s,-0.13,0.36),Vector3.ONE*0.163,gold)
	for i in 3:
		ring(suit,Vector3(0,1.56+i*0.113,0),1.11-i*0.06,brass if i%2 == 0 else steel,false,1.55)
	head = group(suit,Vector3(0,2.48,0))
	shape(head,ball,Vector3.ZERO,Vector3(1.20,1.19,1.09),brass)
	ring(head,Vector3(0,0.32,0),1.165,steel,false)
	ring(head,Vector3(0,0.45,0),1.11,gold,false)
	shape(head,pipe,Vector3(0,1.12,0),Vector3(0.46,0.22,0.46),brass)
	for s in [-1,1]:
		rod(head,Vector3(s*1,0,0),Vector3(s*1.34,0,0),0.42,steel)
		rod(head,Vector3(s*1.28,0,0),Vector3(s*1.41,0,0),0.30,gold)
		for j in 14:
			var a = j * 0.20
			var hose = shape(head,pipe,Vector3(s*(1.26+sin(a)*0.44),-0.31-j*0.091,0.15-j*0.044),Vector3(0.19,0.096,0.19),steel if j%3 else brass)
			hose.rotation.z = s*0.58*cos(a)
	gaze = group(head,Vector3(0,0.05,0.82))
	for i in 4:
		ring(gaze,Vector3(0,0,0.085*i),0.92-0.059*i,[steel,brass,gold,steel][i],true,1.4)
	shape(gaze,ball,Vector3(0,0,0.13),Vector3(0.81,0.81,0.23),black)
	for i in 12:
		var a = i*TAU/12
		shape(gaze,ball,Vector3(0.88*cos(a),0.88*sin(a),0.16),Vector3.ONE*0.069,gold)
	eye = StandardMaterial3D.new()
	eye.emission_enabled = true
	eye.emission_energy_multiplier = 1.55
	pupil = group(gaze,Vector3(0,0,0.38))
	shape(pupil,ball,Vector3.ZERO,Vector3(0.53,0.47,0.135),eye)
	ring(pupil,Vector3(0,0,0.03),0.57,brass)
	shape(pupil,ball,Vector3(0,0,0.11),Vector3(0.13,0.43,0.07),black)
	shape(pupil,ball,Vector3(-0.125,0.186,0.173),Vector3.ONE*0.073,paint("fffad6",0,2))
	eye_lamp = lamp(gaze,Vector3(0,0,0.8),"ff6322",1.3,2.25)
	for form in 3:
		var crest = group(head,Vector3.ZERO)
		trims.append(crest)
		if form == 0:
			shape(crest,pipe,Vector3(0,1.04,0),Vector3(0.64,0.18,0.64),steel)
		else:
			for j in 9:
				var a = (j-4)*0.39
				var h = 0.67+0.18*cos(j*PI)
				var fin = shape(crest,spike,Vector3(1.22*sin(a),1.22*cos(a),0),Vector3(0.21,h,0.21),gold if form == 2 else paint("38abaf",0.25,0.4))
				fin.rotation.z = -a
				if form == 1:
					shape(crest,ball,fin.position*1.33,Vector3.ONE*0.09,eye)

func set_form(index):
	current = index
	var color = Color(EYES[index])
	eye.emission = color
	eye.albedo_color = color
	eye_lamp.light_color = color
	for i in 3:
		trims[i].visible = i == index
	for pane in outside:
		pane.texture = SEAS[index]

func _process(dt):
	clock += dt
	recoil = maxf(0,recoil-dt*1.8)
	strike = maxf(0,strike-dt*2.8)
	hand_wave = maxf(0,hand_wave-dt*1.2)
	var breath = sin(clock*1.86)
	var lean = sin(clock*0.93)
	head.position.y = 2.42 + 0.038*breath + 0.21*recoil - duck
	head.rotation = Vector3(-0.23 + 0.032*lean - recoil*0.31,focus*0.11 + 0.047*breath,0.039*lean + recoil*0.11)
	head.position.z = 0.08*lean - recoil*0.71 + strike*0.29
	pupil.position.x = 0.119*focus
	pupil.position.y = -0.02+0.031*sin(clock*1.2)
	pupil.scale.y = maxf(0.05,1.0-pow(maxf(0.0,cos(clock*1.42)),410))
	eye_lamp.light_energy = 1.8+0.4*breath + 6*strike
	for i in 2:
		var sign_x = -1 if i == 0 else 1
		var sway = sin(clock*1.28 + i*2.5)
		pendants[i].rotation.z = 0.063*sway
		fires[i].light_energy = 4.3 + 0.34*sin(9*clock+i) + 0.23*cos(24*clock)
		var gesture = sin(PI*hand_wave)
		var palm = fingers[i]
		palm.position.y = 0.45 + 0.08*sway + 0.54*gesture + 0.25*strike
		palm.position.x = sign_x*(2.86-0.44*gesture)
		palm.rotation.x = -0.13 + sway*0.08 - gesture*0.59
		palm.rotation.y = sign_x*(0.1*sway-gesture*0.4)
		for j in 4:
			palm.get_child(j+1).rotation.x = 0.13 + 0.12*sin(clock*2.8+j*0.45 + i) - 0.33*gesture
