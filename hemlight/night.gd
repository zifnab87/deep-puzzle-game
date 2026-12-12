extends "res://landscape.gd"

const SAVE_PATH = "user://night.cfg"
const WORLD = preload("res://islands.gd")
var music = preload("res://music.gd").new()
var room := 0
var island:Dictionary
var stones:Array[Rect2] = []
var foot := Vector2.ZERO
var spawn := Vector2.ZERO
var speed := Vector2.ZERO
var face := 1
var grounded := false
var on_silk := false
var coyote := 0.0
var buffer := 0.0
var slipping := 0.0
var silk := 0
var ready_silk := true
var spindle := false
var lens := false
var lit := 0
var moons := 0
var visited := 0
var ending := 0
var sky_song := false
var carry := false
var arrival_silk := 0
var song := ""
var page := ""
var message := ""
var expires := 0.0
var folded := 0.0
var previous := Vector2.ZERO
var testing := false
var axis := 0.0
var holding := false
var footprints := []
var landing := 0.0

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	make_letters()
	add_child(music)
	var cfg := ConfigFile.new()
	if not testing and cfg.load(SAVE_PATH)==OK:
		for key in ["spindle","lens","lit","moons","visited","ending","sky_song"]:
			set(key,cfg.get_value("night",key,get(key)))
		music.quiet = cfg.get_value("night","quiet",false)
	travel(0,-1)

func store_progress():
	if testing: return
	var cfg := ConfigFile.new()
	for key in ["spindle","lens","lit","moons","visited","ending","sky_song"]:
		cfg.set_value("night",key,get(key))
	cfg.set_value("night","quiet",music.quiet)
	if cfg.save(SAVE_PATH)!=OK: say("SAVE FAILED")

func travel(id:int,source:int):
	arrival_silk = silk if source>=0 and carry and silk else int(WORLD.ROOMS[id].fixed)
	room = id
	island = WORLD.ROOMS[id]
	visited |= 1<<id
	stones.clear()
	for r in island.stone:
		stones.append(Rect2(r[0],r[1],r[2],r[3]))
	spawn = Vector2(192,184)
	for door in island.doors:
		if door[2]==source: spawn = Vector2(door[0],door[1])
	face = 1 if spawn.x<240 else -1
	reset()
	build_scenery(island,id)
	store_progress()

func reset():
	foot = spawn
	speed = Vector2.ZERO
	silk = arrival_silk
	ready_silk = true
	grounded = true
	on_silk = false
	slipping = 0
	coyote = 0.09
	buffer = 0
	folded = 0
	footprints.clear()
	expires = 0
	page = ""

func say(words:String):
	message = words
	expires = clock+2.2

func near(x:float,y:float) -> bool:
	return absf(foot.x-x)<19 and absf(foot.y-y)<17

func tune() -> int:
	if island.has("flame"): return island.flame[2]
	for d in island.doors:
		if d.size()>3: return d[3]
	return 0

func cast():
	if not spindle:
		say("THE SPINDLE SLEEPS IN THE WEST")
		return
	if not ready_silk:
		say("TOUCH STONE TO REFILL")
		return
	var target := tune()
	silk = clampi(roundi(foot.y/8)*8,24,248)
	if target and absf(foot.y-target)<9: silk = target
	# A falling cast catches the player instead of snapping above their feet.
	if speed.y>=0 and silk<foot.y and foot.y-silk<=9 and not blocked(Vector2(foot.x,silk)):
		foot.y = silk
	ready_silk = grounded and not on_silk
	slipping = 0
	music.note(28 if silk==target else 19)

func mirror() -> Vector2:
	return Vector2(foot.x,2*silk-foot.y+14)

func blocked(p:Vector2) -> bool:
	if p.y<15 or p.y>264: return true
	for rect in stones:
		if rect.intersects(Rect2(p.x-5,p.y-14,10,14)): return true
	return false

func fold():
	if not silk:
		say("FIRST SPIN A THREAD")
		return
	if blocked(mirror()):
		say("THE OTHER SIDE IS BLOCKED")
		music.note(2)
		return
	previous = foot
	foot = mirror()
	speed.y = -speed.y
	on_silk = false
	grounded = false
	coyote = 0
	slipping = 0.1
	folded = 0.32
	music.note(24)
	music.note(16)

func _unhandled_key_input(e:InputEvent):
	if not e is InputEventKey or not e.pressed or e.echo: return
	action(e.keycode)

func action(k:int):
	if k==KEY_F11:
		var full := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if k==KEY_M:
		music.quiet = not music.quiet
		store_progress()
		return
	if page:
		if k in [KEY_ENTER,KEY_SPACE,KEY_TAB,KEY_ESCAPE,KEY_H,KEY_UP,KEY_W]:
			page = ""
		return
	match k:
		KEY_SPACE,KEY_Z: buffer = 0.13
		KEY_X: cast()
		KEY_C: fold()
		KEY_DOWN,KEY_S:
			if on_silk:
				slipping = 0.18
				grounded = false
				on_silk = false
				speed.y = 34
		KEY_UP,KEY_W,KEY_ENTER,KEY_E:
			if not testing: carry = Input.is_key_pressed(KEY_SHIFT)
			use()
		KEY_R: reset()
		KEY_B: travel(0,-1)
		KEY_TAB: page = "map"
		KEY_H,KEY_ESCAPE: page = "notes"

func use():
	if room==0:
		if near(240,184):
			if silk==24:
				sky_song = true
				page = "sky"
				music.flourish(true)
				store_progress()
			elif lit!=7: say("THREE LANTERNS WILL WAKE THE BELL")
			elif ending==0:
				ending = 1
				page = "credits"
				music.flourish(true)
				store_progress()
			elif song=="LRLLRL": travel(9,0)
			else: page = "credits"
			return
		for x in [103,377]:
			if near(x,224):
				song = (song+("L" if x==103 else "R")).right(6)
				music.note(12 if x==103 else 21)
				if song=="LRLLRL": music.flourish(true)
				return
	if island.has("flame") and near(island.flame[0],island.flame[1]):
		if silk!=tune():
			say("RUN YOUR SILK THROUGH THE GOLD RING")
		elif room==9:
			ending = 2
			page = "dawn"
			store_progress()
			music.flourish(true)
		else:
			lit |= 1<<WORLD.ALTARS.find(room)
			store_progress()
			say("LANTERN LIT    B  RETURN TO HARBOR")
			music.flourish(false)
		return
	for door in island.doors:
		if near(door[0],door[1]):
			if door.size()>3 and door[3]!=silk:
				say("POWER THE RING WITH SILK")
			else:
				music.note(7)
				travel(door[2],room)
			return

func _physics_process(dt):
	if testing or page: return
	axis = float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
	holding = Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_Z)
	tick(dt)

func tick(dt:float):
	if axis: face = int(axis)
	speed.x = move_toward(speed.x,axis*146,dt*(1450 if grounded else 930))
	if buffer>0 and coyote>0:
		speed.y = -288
		buffer = 0
		coyote = 0
		grounded = false
		music.note(19,-16)
	buffer -= dt
	slipping -= dt
	coyote -= dt
	if not holding and speed.y < -122 and folded<=0: speed.y = -122
	speed.y = minf(405,speed.y+752*dt)
	foot.x = clampf(foot.x+speed.x*dt,5,475)
	for r in stones:
		if r.intersects(Rect2(foot.x-5,foot.y-14,10,14)):
			foot.x = r.position.x-5 if speed.x>0 else r.end.x+5
			speed.x = 0
	var old := foot.y
	var impact := speed.y
	foot.y += speed.y*dt
	var was := grounded
	grounded = false
	on_silk = false
	if foot.y<15:
		foot.y = 15
		speed.y = 0
	if silk and slipping<=0 and speed.y>=0 and old<=silk and foot.y>=silk:
		foot.y = silk
		grounded = true
		on_silk = true
		speed.y = 0
	for r in stones:
		if foot.x+5<=r.position.x or foot.x-5>=r.end.x: continue
		if old<=r.position.y and foot.y>=r.position.y:
			foot.y = r.position.y
			grounded = true
			on_silk = false
			ready_silk = true
			speed.y = 0
		elif old-14>=r.end.y and foot.y-14<r.end.y:
			foot.y = r.end.y+14
			speed.y = 0
	if grounded:
		coyote = 0.092
		if not was and impact>65:
			landing = clock
			music.note(26 if on_silk else 7,-18)
	if foot.y>280:
		reset()
		music.note(0)
		return
	if island.has("item") and near(island.item[0],island.item[1]):
		if room==2 and not spindle:
			spindle = true
			page = "spindle"
		elif room==5 and not lens:
			lens = true
			page = "lens"
		if page:
			music.flourish(true)
			store_progress()
	if island.has("moon") and near(island.moon[0],island.moon[1]):
		var bit := 1<<WORLD.ALTARS.find(room)
		if not moons&bit:
			moons |= bit
			page = "moon"
			store_progress()
			music.flourish(true)

func _process(delta):
	clock += delta
	folded = maxf(0,folded-delta)
	queue_redraw()


func caption(p:Vector2,s:String,c:=IVORY):
	var x := clampi(roundi(p.x),s.length()*5/2+6,474-s.length()*5/2)
	box(x-s.length()*5/2-4,p.y-3,s.length()*5+8,12,Color(INK,0.94))
	label(x,p.y,s,c,1,true)

func _draw():
	landscape(room)
	if sky_song or page=="sky":
		sky_swimmer(Vector2(fposmod(clock*17,650)-80,60+sin(clock)*9))
	var hint := ""
	for d in island.doors:
		arch(d[0],d[1],d.size()==3 or d[3]==silk)
		if near(d[0],d[1]):
			hint = "UP   "+WORLD.ROOMS[d[2]].name
			if d.size()>3 and d[3]!=silk: hint = "NEEDS SILK THROUGH THE RING"
	if room==0:
		for x in [17,462]:
			jewel(Vector2(x,24),5,TEAL if silk==24 else DIM)
			jewel(Vector2(x,24),3,INK)
			box(x,24,1,1,IVORY)
		for x in [103,377]:
			bell(Vector2(x,224),false)
			if near(x,224): hint = "UP   CHIME "+("LEFT" if x==103 else "RIGHT")
		bell(Vector2(240,184),true)
		if near(240,184): hint = "UP   RING THE GREAT BELL"
		if song: caption(Vector2(240,197),song,TEAL)
	if island.has("item") and ((room==2 and not spindle) or (room==5 and not lens)):
		var p := Vector2(island.item[0],island.item[1]-16+round(sin(clock*3)*2))
		glow(p,GOLD,24)
		jewel(p,8,INK)
		if room==2:
			for j in [-1,1]: box(p.x-6,p.y+j*5-1,13,3,BRASS)
			for j in 4: box(p.x-4,p.y-4+j*2,9,2,IVORY if j%2 else GOLD)
		else:
			jewel(p,7,TEAL)
			jewel(p,5,INK)
			jewel(p,3,IVORY)
	if island.has("flame"):
		var f:Array = island.flame
		var active := ending==2 if room==9 else bool(lit&(1<<WORLD.ALTARS.find(room)))
		fire(Vector2(f[0],f[1]),active)
		if near(f[0],f[1]): hint = "UP   LIGHT THE LANTERN" if not active else "B   RETURN TO HARBOR"
	if island.has("moon") and not moons&(1<<WORLD.ALTARS.find(room)):
		var p := Vector2(island.moon[0],island.moon[1]-14+round(sin(clock*3)))
		glow(p,TEAL,20)
		draw_circle(p,7,TEAL)
		draw_circle(p+Vector2(3,-2),6,INK)
	if silk:
		for x in range(0,480,3):
			var alive := 0.6+0.27*sin(x*0.06-clock*6)
			box(x,silk-1,3,3,Color(GOLD,alive*0.36))
			box(x,silk,3,1,Color(IVORY,alive+0.15))
		for j in 8: jewel(Vector2(fposmod(clock*32+j*60,480),silk),1,GOLD)
		if lens or room==5:
			var dest := mirror().round()
			if not blocked(dest):
				glow(dest-Vector2(0,7),TEAL,11)
				jewel(dest-Vector2(0,7),5,TEAL)
				jewel(dest-Vector2(0,7),3,INK)
				box(dest.x-4,dest.y,9,1,TEAL)
			elif dest.y>12 and dest.y<258:
				jewel(dest-Vector2(0,7),3,RED)
	if tune():
		var y := tune()
		for x in [17,462]:
			glow(Vector2(x,y),GOLD,12)
			jewel(Vector2(x,y),7,INK)
			jewel(Vector2(x,y),6,TEAL if silk==y else GOLD)
			jewel(Vector2(x,y),3,INK)
		if silk!=y:
			for x in range(24,458,12): box(x,y,3,1,Color(GOLD,0.52))
	if folded>0:
		for j in 11:
			var p := previous.lerp(foot,j/10.0)
			jewel(p-Vector2(0,7),3,Color(TEAL,folded*2))
	var walk := grounded and absf(speed.x)>4
	var bounce := int(walk and sin(clock*22)>0)
	var pos := foot.round()-Vector2(0,bounce)
	for i in 12:
		box(pos.x-face*(4+i),pos.y-7+round(sin(i*0.52-clock*9)*i/6.0),2,2,RED)
	draw_set_transform(pos,0,Vector2(face,1))
	tailor(Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)
	if walk:
		box(pos.x-5+bounce*7,foot.y-1,4,2,IVORY)
	if clock-landing<0.24:
		for j in [-1,1]:
			box(foot.x+j*(clock-landing)*55,foot.y-3,3,1,LILAC)
	box(0,0,480,15,Color(INK,0.86))
	label(8,5,island.name,IVORY)
	for j in 3:
		jewel(Vector2(219+12*j,7),4,GOLD if lit&(1<<j) else DIM)
		if not lit&(1<<j): jewel(Vector2(219+12*j,7),2,INK)
	if spindle: label(291,5,"X SILK",GOLD if ready_silk else DIM)
	if lens: label(336,5,"C FOLD",TEAL)
	label(398,5,"TAB MAP  H HELP",LILAC)
	if expires>clock: hint = message
	elif not hint:
		hint = island.note
		if room==0:
			if ending==2 and not sky_song: hint = "SHIFT + UP   BRING SILK TO THE SKY RINGS"
			elif ending: hint = "THE THREE MOONS REMEMBER A SONG"
			elif lit==7: hint = "THE GREAT BELL IS READY"
			elif lens: hint = "THREE LANTERNS   WEST / EAST / HIGH"
			elif spindle: hint = "CROSS THE RAIN TO THE EAST"
			else: hint = "MOVE  A D    JUMP  SPACE    UP  ENTER    WEST FOR SILK"
		if room==2 and spindle: hint = "B   RETURN TO HARBOR"
		if room==5 and lens: hint = "STAND ABOVE THE LOWER ROOM AND PRESS C"
		if room==1 and spindle: hint = "JUMP THEN X TO REACH THE HIGH ARCH"
	caption(Vector2(240,258),hint,GOLD if expires>clock else IVORY)
	if page: show_panel()

func show_panel():
	box(0,0,480,270,Color(INK,0.78))
	box(83,31,314,210,BRASS)
	box(85,33,310,206,INK)
	if page=="map":
		label(240,46,"BELL HARBOR",GOLD,2,true)
		var points := [Vector2(240,146),Vector2(180,146),Vector2(120,146),Vector2(180,91),Vector2(300,146),Vector2(360,146),Vector2(360,91),Vector2(240,117),Vector2(240,77),Vector2(240,180)]
		for i in 10:
			if i==9 and not visited&512: continue
			for d in WORLD.ROOMS[i].doors:
				bar(points[i],points[d[2]],1,DIM)
		for j in 10:
			if j==9 and not visited&512: continue
			var p:Vector2 = points[j]
			jewel(p,8,IVORY if j==room else DIM)
			jewel(p,6,Color(WORLD.ROOMS[j].sky) if visited&(1<<j) else INK)
			if j==room: jewel(p,3,GOLD)
			if j in WORLD.ALTARS:
				var n := WORLD.ALTARS.find(j)
				jewel(p,2,GOLD if lit&(1<<n) else RED)
				if moons&(1<<n): label(p.x,p.y-16,WORLD.SONG[n],TEAL,1,true)
		label(240,197,island.name,IVORY,1,true)
		label(240,211,"B  HARBOR     R  RETRY     TAB  CLOSE",LILAC,1,true)
		return
	var lines:Array = {
	"notes":["HEMLIGHT","A D OR ARROWS   MOVE      SPACE OR Z   JUMP","UP OR E   DOOR / BELL / LANTERN","DOWN   DROP THROUGH SILK","R   RETRY ROOM     B   BACK TO HARBOR","M   SOUND    F11   FULL SCREEN","","X   WEAVE AT YOUR FEET" if spindle else "THE WEST HOLDS A GOLDEN SPINDLE.","C   REFLECT THROUGH SILK" if lens else "THE EAST KNOWS A SECRET.","LIGHT THREE LANTERNS. RING THE GREAT BELL."],
	"spindle":["GOLD SPINDLE","PRESS X TO SPIN A FLOOR AT YOUR FEET.","TRY IT AT THE PEAK OF A JUMP.","LAND ON STONE TO REFILL.","","DOWN DROPS THROUGH YOUR THREAD.","A GOLD RING CARRIES POWER ALONG SILK.","","B TAKES YOU HOME."],
	"lens":["TIDE GLASS","THE BLUE SPARK SHOWS YOUR OTHER SELF.","C FOLDS YOU ACROSS THE THREAD.","A RED SPARK MEANS STONE IS IN THE WAY.","","THE GLASS ONLY SHOWS THE WAY.","THE FOLD WAS ALWAYS YOURS."],
	"moon":["MOON LETTER","A MOON IS CAUGHT IN THE LINING.","IT SINGS TWO NOTES.","",WORLD.SONG[maxi(0,WORLD.ALTARS.find(room))],"","TAB REMEMBERS. B RETURNS HOME."],
	"credits":["HEMLIGHT","THE LANTERNS LIFT THE NIGHT.","THE HARBOR RINGS AGAIN.","","ART / MUSIC / CODE     CODEX","THE LAST TAILOR     YOU","","BELOW THREE LANTERNS SLEEP THREE MOONS.","WEST THEN EAST THEN HIGH.","PLAY THEIR LETTERS ON THE LITTLE BELLS."],
	"dawn":["FIRST MORNING","A NOTE HID INSIDE THE GREAT BELL.","YOU GAVE IT A WAY OUT.","","THE SEA HAS A SKY OF ITS OWN NOW.","","HOLD SHIFT THROUGH AN ARCH TO CARRY SILK.","THE TWO HIGHEST RINGS ARE BACK HOME.","RING THE GREAT BELL BENEATH THEM."],
	"sky":["THE SKY WHALE","THE LAST THREAD IS A TIDE.","SOMETHING VAST COMES UP FOR AIR.","","LOOK UP AS YOU TRAVEL.","","THANK YOU FOR PLAYING."]
	}[page]
	label(240,50,lines[0],GOLD,2,true)
	for j in range(1,lines.size()):
		label(240,65+14*j,lines[j],TEAL if j==5 else IVORY,1,true)
	label(240,217,"SPACE   CONTINUE",GOLD,1,true)

