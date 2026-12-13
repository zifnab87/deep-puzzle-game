@tool
extends "res://art/pixel.gd"
## Fixed scenery is redrawn only when a new page is chosen.
## Back sky, horizon, distance, middle, near, stone, grass, bloom, halo.
const PALETTES := {
	"rain":  ["10112e","355881","223356","172748","0e1831","244061","67ccbc","82f0df","8cc8ef"],
	"grove": ["0d2634","70b6a2","3a756f","1d5254","0c2836","23404a","9fd579","ffe794","f5e493"],
	"coast": ["22427a","eea481","7b6383","3a4b70","16263f","374465","6fdecf","ffad87","ffdfa2"],
	"kiln":  ["2a1036","d95b49","87334d","5e203a","2a1531","542339","ef7749","ffe282","ffaf5d"],
	"cave":  ["0e0a30","484393","383177","262056","121333","3a2a57","9b89ec","5aedd6","80d5f8"],
	"night": ["080f29","5f4b99","383166","231f52","12112f","34365f","7695d9","f7baff","ffa9ee"],
	"frost": ["141944","879bd4","5767a4","2a3e75","13233e","2a4465","a7e7fa","fff1c6","cefff5"],
	"mill":  ["28213c","b88963","79536a","503951","211e35","513549","c19872","ffe7a4","ffc579"],
	"dusk":  ["45224b","faac71","bc5970","783957","321e3e","57314c","d27e62","ffce80","ffdf8d"],
	"ink":   ["181129","71507a","513459","402544","21152d","40263d","ba8754","ffcb73","ffeab2"]
}
var biome := "rain"
var serial := 1
var chapter := 0
var c: Array[Color] = []
var rng := RandomNumberGenerator.new()

func arrange(id: int, step: int, climate: String):
	serial = id
	chapter = step
	biome = climate
	c.clear()
	for html in PALETTES[biome]:
		c.append(Color(html))
	queue_redraw()

func _draw():
	if c.is_empty():
		return
	rng.seed = 1877*serial + (0 if chapter in [0,3] else chapter)*161
	for i in 58:
		rect(0,i*3,W,3,c[0].lerp(c[1],smoothstep(0,49,i)))
	var x := rng.randi_range(38,262)
	var y := rng.randi_range(28,65)
	var sky := Vector2(x,y)
	if biome in ["rain","night","coast","frost","dusk"]:
		for i in 96:
			var p := Vector2(rng.randi_range(0,W),rng.randi_range(1,90))
			if i%23 == 3:
				glint(p,1,Color(c[8],0.7))
			else:
				rect(p.x,p.y,1,1,Color(c[8],rng.randf_range(0.13,0.64)))
		var r := rng.randi_range(10,21)
		glow(sky,77,c[8],0.45)
		hoop(sky,r+4,Color(c[8],0.22))
		circle(sky,r,c[8])
		if biome == "night":
			circle(sky+Vector2(-5,-4),r-2,c[0].lerp(c[1],0.17))
			hoop(sky,r+10,Color(c[8],0.14))
		for i in 28:
			var a := rng.randi_range(-40,W)
			var b := rng.randi_range(28,92)
			rect(a,b,rng.randi_range(17,76),rng.randi_range(1,3),Color(c[1],0.55))
			rect(a+8,b-2,16,2,Color(c[1],0.4))
	match biome:
		"rain","coast","night","dusk","frost":
			ridge(87,c[2],0.9)
			if biome == "frost":
				for i in 23:
					fir(i*16-15,119,rng.randi_range(18,70),c[3])
			elif biome == "dusk":
				for i in 5:
					windmill(i*67+11,rng.randi_range(50,87),c[3])
			else:
				for i in 11:
					tower(i*31-6,rng.randi_range(37,103),rng.randi_range(12,29),c[3])
				if biome == "coast":
					rect(0,93,W,59,c[1].lerp(c[2],0.6))
					for i in 50:
						rect(rng.randi_range(0,W),rng.randi_range(93,138),rng.randi_range(4,40),1,Color(c[8],0.32))
			if biome != "coast":
				ridge(130,c[4].lerp(c[3],0.55),0.7)
		"grove":
			for i in 16:
				trunk(i*22-24,c[2],rng.randi_range(3,10))
			for i in 6:
				trunk(i*57-5,c[3],rng.randi_range(8,16))
		"cave","kiln":
			for i in 38:
				var px := rng.randi_range(-20,W)
				var high := rng.randi_range(12,97)
				var rock := c[2] if i<20 else c[3]
				spire(px,-1,high,rock,1)
				spire(px+8,144,rng.randi_range(20,88),rock,-1)
			if biome=="kiln":
				for i in 6:
					var f := rng.randi_range(0,W)
					rect(f,0,3,155,Color(c[7],0.25))
					glow(Vector2(f,112),34,c[8])
		"ink":
			for i in 8:
				var shelf_x := i*41-10
				rect(shelf_x,0,4,135,c[3])
				for j in 9:
					rect(shelf_x+2,j*16,40,2,c[3])
					for k in 9:
						var size := rng.randi_range(6,14)
						rect(shelf_x+6+4*k,j*16-size,3,size,c[2].lerp(c[3],rng.randf()))
				glow(Vector2(shelf_x,72),56,c[7],0.18)
		"mill":
			for i in 9:
				var size := rng.randi_range(10,34)
				var axle := Vector2(36*i,rng.randi_range(22,102))
				cog(axle,size,c[2] if i%2 else c[3])
				rect(axle.x-2,axle.y,4,150,c[3])
	if biome in ["ink","rain","mill","kiln","night"]:
		arcade()
	for i in 4:
		var ray := rng.randi_range(-20,290)
		draw_colored_polygon(PackedVector2Array([Vector2(ray,0),Vector2(ray+9,0),
			Vector2(ray+80,142),Vector2(ray+26,142)]),Color(c[8],0.044))
	# Frame the action with hanging plants. Keep the centre clear.
	for side in [0,1]:
		var edge := 0 if side==0 else W
		for i in 12:
			var dx := rng.randi_range(0,67)
			var p := Vector2(abs(edge-dx),-rng.randi_range(0,6))
			var col := c[4].lerp(c[3],rng.randf())
			if biome in ["grove","rain","cave"]:
				circle(p,rng.randi_range(6,18),col)
				vine(p,rng.randi_range(12,58)-dx/4,col)
			elif i%3==0:
				vine(p,rng.randi_range(4,35),col)
		trunk(edge,c[4],9)
	rect(0,132,W,28,c[4])
	for i in 64:
		rect(rng.randi_range(0,W),rng.randi_range(132,H),rng.randi_range(3,30),1,Color(c[6],0.11))

func ridge(y: int, tone: Color, strength: float):
	var delta := 0.0
	for i in range(-2,302,2):
		delta = clampf(delta + rng.randf_range(-3,3),-14,10)
		var offset := 11*sin(i*0.072)+9*cos(i*0.044)
		rect(i,y+strength*(delta+offset),2,H,tone)

func tower(x: int, y: int, width: int, tone: Color):
	rect(x,y,width,120,tone)
	for i in width/2:
		rect(x+i,y-i*1.6,width-2*i,2,tone)
	rect(x+width/2,y-width,1,width,tone)
	for i in 5:
		for j in 3:
			if rng.randf()<0.5:
				rect(x+3+j*(width-5)/3,y+i*7+4,2,3,Color(c[8],rng.randf_range(0.15,0.6)))

func windmill(x: int, y: int, tone: Color):
	rect(x-4,y,8,90,tone)
	for i in 4:
		var axis := Vector2.from_angle(0.37+i*PI/2)
		line(Vector2(x,y),Vector2(x,y)+axis*24,tone,2)
		line(Vector2(x,y)+axis*10,Vector2(x,y)+axis*24,tone,5)

func fir(x: int, y: int, h: int, tone: Color):
	rect(x,y-h,2,h,tone)
	for j in 6:
		for i in (j+3):
			rect(x-i,y-h+j*h/8+i,2*i+1,2,tone)

func trunk(x: int, tone: Color, width: int):
	var dx := x
	for j in 33:
		dx += rng.randi_range(-1,1)
		rect(dx-width/2,j*5,width,5,tone)
		if j in [3,6,12,16]:
			var p := Vector2(dx,j*5)
			line(p,p+Vector2(rng.randi_range(-30,30),-21),tone,maxi(2,width/3))
		if biome=="grove" and j<6:
			circle(Vector2(dx,j*4),rng.randi_range(6,19),tone)

func vine(p: Vector2, height: int, color: Color):
	for j in height:
		var x := p.x+sin(0.17*j)
		rect(x,p.y+j,1,1,color)
		if j%6==0:
			rect(x+(1 if j%12==0 else -2),p.y+j,2,3,color.lerp(c[6],0.23))
	if height>29:
		glow(p+Vector2(0,height),9,c[7],0.46)
		rect(p.x,p.y+height,2,3,c[7])

func spire(x: int, y: int, h: int, hue: Color, side: int):
	for j in range(0,h,3):
		var r := maxi(1,(h-j)/6)
		rect(x-r,y+side*j,r*2,4,hue)

func cog(p: Vector2, r: int, hue: Color):
	draw_arc(p,r*0.8,0,TAU,32,hue,r*0.2)
	for i in 12:
		var axis := Vector2.from_angle(i*TAU/12)
		line(p+axis*(0.0 if i%3==0 else r*0.79),p+axis*r,hue,4)

func arcade():
	var tone := c[4].lerp(c[3],0.65)
	var offset := rng.randi_range(-43,0)
	for i in 5:
		var x := offset+i*88
		rect(x,0,7,143,tone)
		rect(x-3,28,13,3,tone)
		rect(x-1,33,10,2,c[3])
		draw_arc(Vector2(x+47,42),43,PI,TAU,29,tone,6)
		if biome=="ink" or i%2==1:
			var p := Vector2(x+46,27+rng.randi_range(0,15))
			rect(p.x,0,1,p.y,tone)
			glow(p,35,c[7],0.44)
			rect(p.x-2,p.y-4,5,7,c[7])
			rect(p.x-3,p.y-5,7,2,c[5])
