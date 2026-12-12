extends "res://rendering/pixel_canvas.gd"

const Actors = preload("res://rendering/actors.gd")
var actors = Actors.new()

func _ready() -> void:
	super()
	actors.game = game
	add_child(actors)

func _draw() -> void:
	t = game.time
	actors.queue_redraw()
	actors.visible = game.pan<=0
	var z = game.side
	var body = game.body
	var origin = body.origin(game.id)
	var camera = origin.lerp(game.previous,smoothstep(0,1,game.pan)).round()
	draw_texture(body.films[z],-camera)
	if game.pan>0:
		return
	if game.shift>0:
		draw_texture(body.films[1-z],-camera,Color(1,1,1,game.shift))
	if game.aperture>0:
		_window(body.films[1-z],origin)
	if game.pulse>0:
		var r = 5+(1-game.pulse)*56
		ring(game.moth.target,r,Color(IVORY,game.pulse*0.87))
		ring(game.moth.target,r*0.64,Color(GOLD,game.pulse))
	if not game.progress.low_fx:
		_plankton()
	_exits()
	var o = game.organs
	match game.id:
		0:
			_bud(o.BUD,o.first or o.complete)
			var eye = o.EYE
			if game.progress.secret:
				ring(eye,7+sin(t*3),GOLD)
				star(eye,3,IVORY)
			elif fmod(t,5)<1.3:
				ring(eye,4+fmod(t,5)*11,Color(CORAL,0.65-fmod(t,5)*0.45))
		1:
			_bells(o)
		2:
			_pad(o.left,o.first,MINT)
			_pad(o.right,o.second,MINT)
			_nerve(o.left,Vector2(103,99),o.first)
			_nerve(o.right,Vector2(103,99),o.second)
			for i in 3:
				var phase = fposmod(t*0.64+i/3.0,1.0)
				ring(Vector2(102,99),phase*34,Color(MINT,(1-phase)*0.56))
		3:
			_sleeper(o)
	if game.celebration>0:
		_burst([o.BUD,o.BELL,Vector2(103,99),o.HEART][game.id],game.celebration)

func _window(texture: Texture2D, origin: Vector2) -> void:
	var p = game.cursor
	var r = 48*smoothstep(0,1,game.aperture)
	if r<1:
		return
	var points = PackedVector2Array()
	var uv = PackedVector2Array()
	for i in 48:
		var vertex = p+Vector2.from_angle(i*TAU/48)*r
		points.append(vertex)
		uv.append((origin+vertex)/Vector2(768,432))
	draw_polygon(points,PackedColorArray([Color.WHITE]),uv,texture)
	ring(p,r,INK,3)
	ring(p,r,IVORY)
	for d in 8:
		diamond(p+Vector2.from_angle(t*0.36+d*TAU/8)*r,1,MINT)

func _bud(p: Vector2, lit: bool) -> void:
	var c = MINT if lit else GOLD
	halo_at(p,29,Color(c,0.65))
	for i in 5:
		var a = Vector2.from_angle(i*TAU/5-PI/2+sin(t*2)*0.13)
		var petal = p+a*(10.0 if lit else 5+sin(t*3))
		dash(p,petal,INK,6)
		dash(p,petal,c,3)
		diamond(petal,1,IVORY)
	diamond(p,4,INK)
	diamond(p,2,IVORY if lit else CORAL)
	if not lit:
		ring(p,14+sin(t*3)*2,Color(GOLD,0.47))

func _bells(o) -> void:
	for i in 3:
		var tip = [Vector2(84,84),o.BELL,Vector2(313,117)][i]
		tip.x += sin(t*(1.9+i*0.2)+i)*3
		var head = tip-Vector2(0,31)
		dash(head,tip,IVORY)
		halo_at(tip,23,Color(GOLD,0.55))
		if i!=1:
			diamond(tip,3,IVORY)
			continue
		for s in [-1,1]:
			var p = tip+Vector2(9*s,0)
			var awake = o.complete or (o.first if s<0 else o.second)
			var c = GOLD if s<0 else IRIS
			ring(p,7,INK,4)
			ring(p,7,c,2)
			diamond(p,4,IVORY if awake else INK)
		if o.first and not o.second and not o.complete:
			ring(tip,20+sin(t*4)*4,IRIS)

func _pad(p: Vector2, down: bool, c: Color) -> void:
	var y = p.y if down else p.y-4
	box(p.x-15,y,30,6,INK)
	box(p.x-13,y,26,2,c)
	for i in [-1,0,1]:
		diamond(p+Vector2(10*i,3),2,IVORY if down else c)
	if down:
		halo_at(p,26,Color(c,0.68))
	else:
		arrow(p-Vector2(0,14+sin(t*3)),Vector2.DOWN,c)

func _nerve(p: Vector2, q: Vector2, live: bool) -> void:
	var bend = p.lerp(q,0.45)+Vector2(0,16)
	var c = MINT if live else IRIS
	for i in 21:
		var a = i/20.0
		var point = p.lerp(bend,a).lerp(bend.lerp(q,a),a)
		box(point.x,point.y,1,1,Color(c,0.75))
		if live and i%7==int(t*12)%7:
			diamond(point,2,IVORY)

func _sleeper(o) -> void:
	var p = Vector2(50,91)
	var open_eye = o.complete or o.first
	var c = MINT if open_eye else CORAL
	var h = 9 if open_eye else 2
	halo_at(p,36,Color(c,0.68))
	for i in range(-19,20):
		var r = roundi(cos(i/19.0*PI/2)*h)
		box(p.x+i,p.y-i*0.42-r,1,2*r+1,INK)
		box(p.x+i,p.y-i*0.42-r,1,2,c)
		box(p.x+i,p.y-i*0.42+r,1,2,c)
	if open_eye:
		diamond(p,5,IVORY)
		diamond(p,3,INK)
	if o.glare:
		ring(o.left,18+sin(t*7)*2,CORAL,2)
	_pad(o.left,o.first or o.complete,IRIS)
	_pad(o.right,o.second or o.complete,MINT)
	_nerve(o.left,p,o.first)
	_nerve(o.right,o.HEART,o.second)
	if o.complete:
		_bud(o.HEART,true)

func _exits() -> void:
	var id = game.id
	var shaft = game.body.THROATS[id%2]
	for vertical in [true,false]:
		var delta = 2 if vertical else 1
		var dest = id ^ delta
		var direction = Vector2.DOWN if vertical else Vector2.RIGHT
		if dest<id:
			direction *= -1
		var x = shaft if vertical else (375 if dest>id else 9)
		var p = game.body.floor_at(id,game.side,x)-Vector2(0,15)
		if game.passage(dest):
			var c = MINT if vertical else IVORY
			halo_at(p,18,Color(c,0.48))
			arrow(p+direction*(1+sin(t*4)),direction,c)
			if vertical:
				for i in 9:
					diamond(p+direction*(i*7+fmod(t*18,7)),1,Color(MINT,0.54))
		else:
			var c = CORAL if game.blink>0 else Color("944364")
			for i in range(-2,3):
				var root = p+direction.orthogonal()*i*4
				dash(root+direction*5,root-direction*(6+sin(t*3+i)*3),c,2)

func _plankton() -> void:
	for i in 24:
		var p = Vector2(fposmod(i*43.2+t*4,384),fposmod(i*77-t*3+sin(t+i)*4,216))
		var c = Color(IVORY if i%4==0 else MINT,0.47+sin(t*2+i)*0.36)
		box(p.x,p.y,1,1,c)
		if i%4==0:
			halo_at(p,6,c)

func _burst(p: Vector2, life: float) -> void:
	var a = 1.0-life
	halo_at(p,115,Color(IVORY,life*0.68))
	ring(p,5+88*a,Color(IVORY,life*0.86))
	for i in 28:
		var q = p+Vector2.from_angle(i*2.39)*(a*(40+(i%6)*16))
		q.y += 35*a*a
		star(q,1+(i%2),Color(MINT if i%2 else IVORY,life))
