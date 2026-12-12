extends "res://rendering/pixel_canvas.gd"

func _draw() -> void:
	t = game.time
	if game.ending>0:
		_ending()
	elif game.chart:
		_map()
	elif game.menu:
		_controls()
	elif game.pan<=0:
		_field()
		if game.hint_time>0:
			_reflection()

func _field() -> void:
	var c = IRIS if game.side else MINT
	var title = game.body.TITLES[game.id]
	if game.age<3.8:
		box(6,6,title.length()*4+24,14,Color(INK,0.87))
		_label(title,23+title.length()*2,11,IVORY)
	diamond(Vector2(14,13),5,INK)
	diamond(Vector2(14,13),3,c)
	if not game.progress.lit(game.id):
		diamond(Vector2(14,13),1,INK)
	if game.organs.charge>0 and not game.organs.complete:
		draw_arc(game.player.feet+Vector2(0,-11),15,0,TAU*game.organs.charge,28,MINT,2)
	if Input.is_key_pressed(KEY_SHIFT):
		ring(game.cursor,6,GOLD)
	if game.hint_time>0:
		return
	var near_exit = absf(game.player.feet.x-game.body.THROATS[game.id%2])<19
	if near_exit and game.passage(game.id^2):
		_key(game.player.feet-Vector2(0,32),"W")
	if game.id==3 and game.progress.lit(3):
		_key(game.organs.HEART-Vector2(0,20),"W")
	if game.id==0 and not game.progress.lit(0):
		_strip("A D  MOVE     SPACE  JUMP     CLICK  KNOCK     H  REFLECTION     ESC  MENU")
	elif game.age<9 or game.blink>0:
		var prompts = ["E  CHANGE DEPTH     W  SHAFT     TAB  MAP","HOLD CLICK  LISTEN     E  CHANGE DEPTH     H  REFLECTION","CLICK  KNOCK     SPACE  JUMP     H  REFLECTION","E  CHANGE DEPTH     H  REFLECTION"]
		_strip(prompts[game.id])
	elif game.id==0 and game.progress.lit(0) and game.age<32:
		_strip("E  CHANGE DEPTH     W  SHAFT     TAB  MAP")

func _map() -> void:
	var depth = game.side
	if Input.is_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		depth = 1-depth
	draw_texture_rect(game.body.films[depth],Rect2(0,0,384,216),false)
	for i in 4:
		var at = game.body.origin(i)*0.5
		if not game.progress.visited & (3 << (2*i)):
			box(at.x,at.y,192,108,Color(INK,0.64))
		if game.progress.lit(i):
			var p = at+Vector2(92,54)
			halo_at(p,20,Color(GOLD,0.8))
			star(p,4,IVORY)
	var dot = game.player.position*0.5
	ring(dot,6+sin(t*4),INK,3)
	ring(dot,6+sin(t*4),IVORY)
	diamond(dot,2,CORAL)
	_strip("TAB  RETURN     HOLD E  OTHER DEPTH")

func _controls() -> void:
	box(0,0,384,216,Color(INK,0.95))
	_label("HUSHSHELL",192,16,IVORY,2)
	_label("A D   MOVE      SPACE   JUMP      S + SPACE   DROP",192,41)
	_label("W   SHAFT      E / WHEEL   CHANGE DEPTH",192,55)
	_label("CLICK   KNOCK      HOLD CLICK   LISTEN THROUGH",192,69)
	_label("SHIFT + ARROWS   AIM      X   KNOCK / HOLD",192,83)
	_label("H / RIGHT CLICK   REFLECTION     TAB   MAP",192,97)
	_label("R   RESET CHAMBER      F11   FULL SCREEN",192,111)
	_label("M   MUTED" if game.progress.muted else "M   SOUND ON",192,128,MINT)
	_label("F2   LOW EFFECTS" if game.progress.low_fx else "F2   FULL EFFECTS",192,142,MINT)
	_label("HOLD N   CLEAR PROGRESS",192,161,GOLD)
	box(152,172,roundi(40*game.erase_time),1,GOLD)
	_label("ESC   CONTINUE",192,189,IVORY)

# A wordless four-second memory in the water. It demonstrates one cause per room.
func _reflection() -> void:
	var u = fmod(game.hint_time,4.0)
	var reach = smoothstep(0.55,2.1,u)
	var anchor = Vector2(192,45)
	for i in range(-27,28):
		var w = floori(sqrt(1-pow(i/28.0,2))*79)
		box(anchor.x-w,anchor.y+i,w*2,1,Color("080b20f8"))
		if i%6==0:
			box(anchor.x-w,anchor.y+i,w*2,1,Color("23365c80"))
		diamond(anchor+Vector2(w,i),0,MINT)
		diamond(anchor+Vector2(-w,i),0,MINT)
	var tip = anchor+Vector2(31,2)
	var lamp = anchor+Vector2(-42+73*reach,-10+12*reach-5*sin(reach*PI))
	var high = game.id==3 and u>2.65
	var bright = not high
	if game.id in [1,3]:
		ring(tip,17,IRIS)
		if u>1 and not high:
			ring(tip,14,IVORY)
	if u<1:
		ring(tip,2+12*u,GOLD)
	if bright:
		halo_at(lamp,19,Color(GOLD,0.9))
		for s in [-1,1]:
			dash(lamp,lamp+Vector2(s*(4+sin(t*20)),-3),IVORY,2)
		diamond(lamp,2,GOLD)
	if game.id<2:
		var open = reach>0.94
		for i in (2 if game.id==1 else 1):
			var q = tip+Vector2(0,11-i*21)
			diamond(q,5,MINT if open else IRIS)
			if not open:
				diamond(q,4,INK)
			else:
				star(q,7,IVORY)
	else:
		var b = anchor+Vector2(-35+66*smoothstep(0.9,2.6,u),12)
		box(tip.x-10,tip.y+14,21,2,MINT if u>2.5 else IRIS)
		draw_arc(b,7,PI,TAU,12,MINT,4)
		diamond(b+Vector2(5,-2),1,IVORY)
		if game.id==3:
			dash(anchor-Vector2(23,0),anchor-Vector2(7,0),CORAL,2)
			if high:
				ring(anchor-Vector2(15,0),6,IVORY)
				diamond(anchor-Vector2(15,0),2,MINT)

func _strip(msg: String) -> void:
	var w = msg.length()*4+14
	box(192-w*0.5,194,w,14,Color(INK,0.92))
	_label(msg,192,199)

func _key(p: Vector2, symbol: String) -> void:
	p.y = maxf(10,p.y)
	box(p.x-6,p.y-6,13,13,INK)
	box(p.x-5,p.y-5,11,10,IVORY)
	_label(symbol,p.x,p.y-3,INK)

func _ending() -> void:
	var age = game.ending
	var true_end = game.progress.secret and game.progress.awake==15
	box(0,0,384,216,Color(INK,smoothstep(0.0,1.8,age)*0.92))
	var center = Vector2(192,82)
	halo_at(center,108,Color(MINT if true_end else GOLD,0.65))
	for i in (38 if true_end else 8):
		var radius = (20 + 4*i)*smoothstep(0,2,age)
		var p = center+Vector2.from_angle(i*2.39+age*0.26)*Vector2(radius*1.3,radius*0.74)
		for d in [-1,1]:
			dash(p,p+Vector2(d*(3+sin(i+age*11)*2),-3),IVORY,2)
	for d in [-1,1]:
		var flap = 1.0+sin(age*4)*0.13
		for i in 12:
			var a = (i-5)*0.18
			var w = (24+sin(i*0.73)*13)*flap
			var tip = center+Vector2(cos(a)*d,sin(a))*w
			dash(center,tip,Color(MINT if true_end else GOLD,0.85),2)
			diamond(tip,2,IVORY)
	diamond(center,5,IVORY)
	if age > 2.5:
		_label("THE LISTENING SEA" if true_end else "FIRST BREATH",192,145,IVORY,2)
		_label("SPACE   RETURN",192,181,MINT)

# Three by five pixel alphabet. Used only for navigation and settings.
const LETTERS = {
	"A":"25755","B":"65656","C":"34443","D":"65556","E":"74647","F":"74644",
	"G":"34553","H":"55755","I":"72227","J":"11152","K":"55655","L":"44447",
	"M":"57755","N":"57775","O":"25552","P":"65644","Q":"75573","R":"65655",
	"S":"34216","T":"72222","U":"55557","V":"55552","W":"55775","X":"55255",
	"Y":"55222","Z":"71247","0":"75557","1":"26227","2":"71747","3":"71717",
	"4":"55711","5":"74717","6":"64757","7":"71122","8":"75757","9":"75711",
	"+":"02720","-":"00700",".":"00002","/":"11244","<":"12421",">":"42124"
}

func _label(words: String,x: float,y: float,ink := IVORY,scale_px := 1) -> void:
	var left = roundi(x-(words.length()*4-1)*scale_px*0.5)
	for ch in words.to_upper():
		if LETTERS.has(ch):
			for row in 5:
				var bits = int(LETTERS[ch][row])
				for j in 3:
					if bits & (4 >> j):
						box(left+j*scale_px,y+row*scale_px,scale_px,scale_px,ink)
		left += 4*scale_px
