extends Node3D

# Physical cards share a single print sheet which only redraws when the hand changes.
const STOCK = Vector2(212,269)
const FOE_SCALE = 0.65
const HAND_SCALE = 0.835
const FOCAL = 869.1169
@onready var cam = $"../Cabin/Camera3D"
@onready var cabin = $"../Cabin"
@onready var ui = $"../Table"
@onready var page = $"../Sheet/Faces"
var actors = []
var bumps = []
var enemies = []
var marks = []
var sparks = []
var deal_time = 0.0
var redeal = true
var particles = 0.0
var burst_origin = Vector3.ZERO
var card_stock = BoxMesh.new()
var clock = 0.0

func _ready():
	var atlas = $"../Sheet".get_texture()
	for i in 8:
		var node = Node3D.new()
		add_child(node)
		actors.append(node)
		bumps.append(0.0)
		var backing = MeshInstance3D.new()
		backing.mesh = card_stock
		backing.scale = Vector3(1.015,1.012,0.022)
		backing.material_override = cabin.paint("b68a50" if i < 5 else "872d1d",0.2)
		node.add_child(backing)
		var face = MeshInstance3D.new()
		face.mesh = QuadMesh.new()
		var mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_texture = atlas
		mat.uv1_scale = Vector3(212.0/1110,269.0/560,1)
		mat.uv1_offset = Vector3((4.0+222*(i%5))/1110,(5.0 if i<5 else 285.0)/560,0)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		face.material_override = mat
		face.position.z = 0.013
		node.add_child(face)
		var back = MeshInstance3D.new()
		back.mesh = QuadMesh.new()
		back.material_override = cabin.paint("0b3436",0.3)
		back.scale = Vector3(0.93,0.95,1)
		back.rotation.y = PI
		back.position.z = -0.013
		node.add_child(back)
		var rune = cabin.ring(node,Vector3(0,0,-0.02),0.32,cabin.paint("e2b562",0.3))
		rune.scale.z *= 0.79
	for i in 32:
		var ember = cabin.shape(self,card_stock,Vector3.ZERO,Vector3.ONE*0.04,cabin.paint("ffc553" if i % 2 else "ff6433",0,2.4))
		ember.visible = false
		sparks.append(ember)

func deal(all_cards: bool):
	deal_time = 0
	redeal = all_cards
	cabin.hand_wave = 1.0

static func enemy_center(i):
	return Vector2(640 + (i-1)*165,307)

static func hand_center(i):
	return Vector2(640+(i-2)*197,517 + 2.8*(i-2)*(i-2))

func seat(node, screen_pos, depth, factor, turn_x, turn_y, turn_z):
	var size = STOCK * factor * depth / FOCAL
	var twist = Basis.from_euler(Vector3(turn_x,turn_y,turn_z))
	node.global_transform = Transform3D(cam.global_basis * twist * Basis.from_scale(Vector3(size.x,size.y,size.x)), cam.project_position(screen_pos,depth))

func impact(slot):
	particles = 1.0
	burst_origin = cam.project_position(enemy_center(slot),8.7)

func _process(dt):
	if ui.g == null:
		return
	clock += dt
	deal_time += dt
	var g = ui.g
	var roll = ui.rolling
	var rolling = not roll.is_empty()
	visible = (g.phase == "battle" or rolling) and ui.view.is_empty()
	if not visible:
		return
	page.refresh(ui)
	var aim = roll.aim if rolling else g.aim
	cabin.focus = lerpf(cabin.focus,(aim-1)*0.82 + (ui.pointer.x-640.0)*0.00027,1-exp(-dt*8))
	var t = ui.age
	for i in 3:
		var pos = enemy_center(i)
		var hot = Rect2(pos-Vector2(71,92),Vector2(142,184)).has_point(ui.pointer)
		var moving = not rolling and i == aim
		var lift = (9.0 if moving else (5.0 if hot else 0.0))
		bumps[5+i] = lerpf(bumps[5+i],lift,1-exp(-dt*17))
		pos.y -= bumps[5+i]
		var depth = 9.55
		var factor = FOE_SCALE
		var flip = 0.0
		var tilt = (1-i)*0.036
		var entrance = clampf((deal_time-0.09*i)/0.42,0.0,1.0)
		if rolling:
			if i == aim and roll.broken:
				var fall = clampf((t-0.45)/0.52,0.0,1.0)
				pos += Vector2((i-0.72)*168*fall,700*fall*fall-108*fall)
				flip = -fall*4.3
				tilt += fall*1.72
			elif roll.life > 0:
				var lunge = sin(PI*clampf((t-0.60-0.037*i)/0.38,0,1))
				pos.y += lunge*119
				depth -= 4.65*lunge
				factor += lunge*0.16
				flip = lunge*0.19
		elif entrance < 1:
			var u = 1.0 - entrance
			pos = pos.lerp(Vector2(630,188),u*u)
			pos.y -= 83*sin(u*PI)
			flip = u*PI
			tilt += u*0.48
			factor *= 1.0 - 0.5*u
		seat(actors[5+i],pos,depth,factor,-0.12,flip,tilt)
	for i in 5:
		var pos = hand_center(i)
		var picked = ui.picks.has(i)
		var hot = ui.hit_card(i)
		var lift = 22.0 if picked else (15.0 if hot else 0.0)
		bumps[i] = lerpf(bumps[i],lift,1-exp(-dt*17))
		pos.y -= bumps[i]
		var depth = 5.85-0.005*bumps[i]
		var factor = HAND_SCALE + 0.0012*bumps[i]
		var spin = (2-i)*0.048
		var flip = 0.0
		if rolling and picked:
			var rises = ui.before[i].id == roll.rise
			if rises:
				var lift_off = clampf((t-0.14)/0.34,0,1)
				var fall = clampf((t-0.5)/0.4,0,1)
				pos = pos.lerp(enemy_center(aim),smoothstep(0,1,lift_off))
				pos.y += 650*fall*fall - 64*sin(lift_off*PI)
				depth += 2.6*lift_off
				spin += 1.1*fall
				factor -= 0.35*lift_off
			else:
				var sink = clampf(t/0.43,0,1)
				pos.y += 490*sink*sink
				flip -= sink*PI
				spin -= sink*0.5
		elif not rolling and (redeal or i >= 3):
			var u = 1.0-clampf((deal_time-0.038*i)/0.37,0,1)
			pos += Vector2(127,419)*u*u
			spin -= 0.35*u
		seat(actors[i],pos,depth,factor,-0.04,flip,spin)
	particles = maxf(0,particles-dt*1.72)
	for i in sparks.size():
		var s = sparks[i]
		s.visible = particles > 0
		if s.visible:
			var f = 1-particles
			var angle = 2.4*i
			s.position = burst_origin + Vector3(cos(angle),sin(angle),0.21+0.07*(i%3))*f*(1.4+i%5*0.45) + Vector3.DOWN*2.7*f*f
			s.scale = Vector3(0.047,0.15,0.042)*particles
			s.rotation = Vector3(i*0.46,f*2,angle+f*3)
