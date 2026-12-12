extends "res://rendering/pixel_canvas.gd"

# Tufted silk hare. Each row is a single screen pixel at native resolution.
const HEAD = [
	"  ##      ##   ",
	"  #w#    #w#   ",
	"  #ww#  #pw#   ",
	"  #wpw##wpw#   ",
	"  #wwwwwwww##  ",
	" ##wwwwwwwwww# ",
	" #wwwwmmmmmmm# ",
	"#wwwwmm#####m# ",
	"#pwwwm##t##t## ",
	" #pwwm##t##t## ",
	" #ppwwm######  ",
	"  ##ppwwgww#   ",
	"    #######    "]
const COLORS = {"#":INK, "p":Color("ddb597"), "w":IVORY, "g":GOLD,
	"t":MINT, "m":Color("364463"), "r":CORAL, "s":Color("91294a")}

func _draw() -> void:
	t = game.time
	if game.beetle and (game.side==game.beetle.side or game.aperture>0.45):
		_beetle(game.beetle)
	_hare(game.player)
	if game.side==0 or game.aperture>0.35:
		_moth(game.moth)
	else:
		star(game.moth.pos,2,Color(GOLD,0.64))

func _hare(player) -> void:
	var p: Vector2 = player.feet
	if game.shift > 0:
		p = p.lerp(game.departure, smoothstep(0.03,1.0,game.shift))
	p = p.round()
	var d = player.facing
	var speed = absf(player.velocity.x) / player.SPEED
	var run = sin(player.stride) * speed if player.grounded else 0.0
	var stretch = roundi(3 * player.stretch - 3 * player.squash + absf(run) * 1.4)
	var h = p.y - 7 - stretch
	var x = p.x + roundi(d * speed * 1.8)
	if player.grounded:
		box(p.x-6,p.y,13,2,Color(INK,0.66))
	halo_at(p-Vector2(0,10),21,Color("fff0ba55"))
	var previous = Vector2(p.x,h)
	for i in player.trail.size():
		var a = i / 9.0
		var tip = player.trail[i] + Vector2(-d*(4+9*a)*(1-speed*0.68), 3+sin(t*8-a*4)*a*3)
		dash(previous,tip,INK,4)
		dash(previous,tip,CORAL,2)
		previous = tip
	for s in [-1,1]:
		var kick = roundi(run * 2 * s)
		box(p.x+s*3-2+kick,p.y-3-maxf(0,kick),4,3,INK)
		box(p.x+s*3-1+kick,p.y-3-maxf(0,kick),2,1,GOLD)
	box(p.x-5,h-2,11,8+stretch,INK)
	box(p.x-4,h,9,4+stretch,Color("43728a"))
	box(p.x-2+d,h,5,4+stretch,Color("64aeaf"))
	box(p.x-6,h-2,13,3,INK)
	box(p.x-5,h-2,11,2,CORAL)
	box(p.x+3*d-1,h-2,2,2,GOLD)
	var blink = fmod(t,3.8) < 0.105
	var bob = roundi(sin(t * 3.6) * 0.65) if player.grounded and speed < 0.1 else 0
	for i in HEAD.size():
		var lag = roundi(maxi(0,5-i)*0.54*speed)
		for j in HEAD[i].length():
			var key = HEAD[i][j]
			if key == " ":
				continue
			var color = COLORS[key]
			if blink and key == "t" and i == 8:
				color = INK
			box(x+d*(j-7-lag),h-14+i+bob,1,1,color)
	if game.shift > 0:
		ring(p+player.CHEST, 4+(1-game.shift)*21, Color(IVORY,game.shift),2)

func _beetle(b) -> void:
	var p = b.pos.round()
	var ghost = 0.68 if game.side!=b.side else 1.0
	var h = p.y-6+roundi(b.compression*3)
	var d = b.facing
	for i in 3:
		var step = sin(b.stride+i*PI)
		box(p.x-6+i*5+step,p.y-3,3,3,Color(INK,ghost))
	for row in 8:
		var w = [4,6,7,8,9,9,9,8][row]
		var y = h-5+row
		box(p.x-w,y,w*2+1,1,Color(INK,ghost))
		if row > 0 and row < 7:
			box(p.x-w+2,y,w*2-3,1,Color(Color("246771") if row >= 5 else Color("4cc595"),ghost))
			box(p.x-1,y,2,1,Color(GOLD,ghost))
	box(p.x-5,h-3,3,2,IVORY)
	box(p.x+d*8-2,h,5,5,INK)
	box(p.x+d*9,h+1,1,2,IVORY)
	dash(Vector2(p.x+d*8,h),Vector2(p.x+d*10,h-4),INK)
	diamond(Vector2(p.x+d*10,h-4),1,GOLD)
	if b.chasing:
		halo_at(p+Vector2(0,-7),15,Color(MINT,0.54))
	if game.on_shell():
		arrow(p+Vector2(0,-26),Vector2.UP,MINT)

func _moth(m) -> void:
	var p = m.pos.round()
	for i in m.tail.size():
		diamond(m.tail[i],1,Color(GOLD,0.55-i*0.06))
	halo_at(p,25,Color("ffd365bb"))
	for d in [-1,1]:
		var w = roundi(4 + 2.5 * sin(m.flutter))
		var a = Vector2(d*w,-3+roundf(cos(m.flutter)*2))
		dash(p,p+a,INK,5)
		dash(p,p+a,IVORY,3)
		dash(p+Vector2(0,1),p+Vector2(d*3,3),GOLD,2)
		dash(p+Vector2(d,-2),p+Vector2(d*2,-5),INK)
	box(p.x-1,p.y-2,3,6,INK)
	box(p.x,p.y-2,1,5,GOLD)
	if game.holding:
		ring(m.target,5+sin(t*4),Color(IVORY,0.6))
