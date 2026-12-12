extends "res://atelier.gd"

func land(i:int,p:Vector2):
	var x := p.x-76
	var y := p.y
	var stone:bool = i in room.stone
	var root:bool = i in room.roots
	var edge := (GOLD if i==h.feet else JADE) if stone else (LEAF if root else AQUA)
	var low := Color("327866") if stone else (Color("508043") if root else Color("346b99"))
	if not room.floor_at(i,h.line):
		box(x+8,y,136,18,Color(INK,0.44))
		for j in 9: box(x+5+j*16,y,8,3,edge)
		for j in [-1,1]:
			box(p.x+j*7-4,y+9,8,4,edge)
		box(p.x-3,y+5,6,6,edge)
		return
	if stone:
		for j in 12:
			var size:int = 9+((j*13+i*5)%4)*5
			var a := x+7+j*12
			box(a,y+19,11,size,INK)
			box(a+1,y+19,8,size-4,Color("26344c") if j%3 else Color("324457"))
			if (j+i)%7==1:
				box(a+2,y+24,3,size+9,low)
				box(a-2,y+30,5,4,JADE)
		box(x,y,152,23,INK)
		box(x+5,y+5,142,15,Color("35445a"))
		for j in 6:
			var a := x+5+j*24
			box(a,y+7,21,10,Color("506476") if (j+i)%3==0 else Color("3c5664"))
			box(a,y+7,17,3,Color("728181"))
			box(a+10,y+13,9,3,Color("2d394e"))
		for a in [x+4,x+128]:
			box(a,y+4,20,19,INK)
			box(a+3,y+6,14,12,BRASS)
			box(a+4,y+6,12,4,GOLD)
			box(a+9,y+12,4,5,INK)
		if not h.line:
			for j in 10:
				var a := x+4+((i*57+23*j)%139)
				box(a,y-4-j%5,4,9,low)
				box(a+4,y-8+j%4,3,6,edge)
				if (i+j)%7==0:
					box(a,y-13,5,4,PALE)
	else:
		box(x,y,152,16,INK)
		box(x+3,y+3,146,11,low)
		for j in 11:
			var a := x+7+j*13
			if root:
				var length := 9+((i+7*j)%6)*4
				box(a,y+8,4,length,low)
				box(a-5,y+8+length,8,5,LEAF)
				box(a+3,y+4+length,6,4,low.lightened(0.23))
			else:
				box(a,y+8,6,4,AQUA)
				box(a+4,y+11,4,9,low)
				if j%2==0: glint(Vector2(a+2,y+19),4,AQUA)
	box(x,y,152,6,low)
	box(x+2,y,148,3,edge)
	box(p.x-15,y+4,30,22,INK)
	var id:int = room.ranks[h.angle][i]+1
	text(p.x,y+21,"%02d"%id,16,edge,true,mono)

func fox(p:Vector2):
	var dir := h.facing
	var flying := h.feet<0
	var run := not flying and absf(h.vel.x)>10
	var stride := sin(h.anim)
	var hop := -absf(stride)*4 if run else -maxf(0,sin(time*3))*2
	var tuck := 5.0*h.squash/0.13
	var top := p.y-52+hop+tuck
	var x := p.x
	if not flying: box(x-18,p.y-2,36,4,Color(INK,0.68))
	# A pennant follows the courier's momentum.
	for i in range(10,0,-1):
		var tip := x-dir*(7+i*(4 if run or flying else 3))
		var y := top+26+sin(time*8-i*0.68)*3.5+i*(0.0 if run or flying else 1.0)-h.vel.y*0.0025*i
		box(tip-4,y,8,10,INK)
		box(tip-3,y+1,6,7,Color("e64c3c"))
		box(tip-3,y+1,6,2,Color("ff9c52"))
	for s in [-1,1]:
		var foot:float = x+s*(7+stride*4 if run else 7)
		var dy:float = (s*4-7 if flying else (minf(0,stride*s*7) if run else 0))
		box(foot-6,p.y-15+dy,12,15,INK)
		box(foot-4+dir,p.y-8+dy,8,5,Color("b8774b"))
		box(x+s*12-5,top+29,10,11,INK)
		box(x+s*12-3,top+31,6,6,PALE)
	box(x-14,top+20,28,23,INK)
	box(x-11,top+22,22,16,Color("bd4832"))
	box(x-7,top+25,14,14,HONEY)
	box(x-3,top+28,7,7,GOLD)
	for s in [-1,1]:
		box(x+s*13-6,top-9,12,16,INK)
		box(x+s*14-3,top-6,6,11,HONEY)
		box(x+s*14-2,top-6,4,5,GOLD)
	box(x-20,top+3,40,18,INK)
	box(x-16,top-2,32,28,INK)
	box(x-16,top+3,32,17,HONEY)
	box(x-12,top+1,24,8,GOLD)
	box(x-15+3*dir,top+7,30,15,Color("f8ce90"))
	box(x-12+3*dir,top+6,24,16,PALE)
	box(x-9+3*dir,top+9,19,12,DEEP)
	for s in [-1,1]:
		var ey := top+(14 if fmod(time,4.1)<0.14 else 11)
		box(x+dir*4+s*5-2,ey,4,17+top-ey,AQUA)
	box(x-14,top+22,28,7,Color("d13e3e"))
	box(x-12,top+22,24,3,ROSE)
	box(x+dir*10-3,top+24,6,6,GOLD)

func landscape():
	scenery()
	if h.morph>0 and h.previous_angle!=h.angle:
		thread(h.previous_angle,1-mix_amount())
		thread(h.angle,mix_amount())
	else: thread(h.angle,1)
	for i in room.tiles:
		var p := point(i)
		if p.x<-100 or p.x>1380 or p.y<-60 or p.y>835: continue
		if i==room.arch: arch(p,h.bits==room.full)
		if i in room.wheels:
			var base := p+Vector2(42,0)
			rail(base,base-Vector2(0,40),INK,13)
			rail(base,base-Vector2(0,40),BRASS,6)
			dial(base)
		land(i,p)
		var float_y := 5*sin(time*2.7+i)
		if i in room.moths and not h.bits & (1<<room.moths.find(i)):
			bug(p+Vector2(0,-54+float_y))
		if i==room.petal and not h.petal:
			blossom(p+Vector2(0,-48+float_y))
	if h.fell<=0: fox(player_pos())
	for a in dust:
		var ink:Color = a[3]
		ink.a = clampf(a[2]*3,0,1)
		if a[2]>0.54: glint(a[0],4,ink)
		else: box(a[0].x,a[0].y,4,4,ink)
