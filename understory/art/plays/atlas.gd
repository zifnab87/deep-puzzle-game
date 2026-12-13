@tool
extends "res://art/performer.gd"
## The Sky Is a Map • Mark two places on the map. A real line joins their stars.

func sky_line(a: Vector2, b: Vector2, f:=1.0):
	if f<=0.01:
		return
	var end := a.lerp(b,f)
	line(a,end,Color(MINT,0.3),7)
	line(a,end,MINT,2)
	trace(a,b,f,0,PAPER)

func act():
	platform(0,81)
	platform(223,303,95)
	var west := at(58,88)
	var east := at(243,68)
	var top := at(102,37)
	var deep := at(241,137)
	var active := second
	var change := u(0.39,0.59)
	if room==0:
		west.x = 93
		east.x = 211
		if bad:
			active = 0
	if room==1:
		east.x = 189
		top.x = 117
		west.x = 69
		slab(at(104,48),54)
	if room>=3:
		water(126)
		top = at(241,34)
	for p in [west,east,top,deep]:
		if p==deep and room<3:
			continue
		piece(p,1.43,"star")
	if t<0.46 or room in [0,2] and t<0.63:
		rect(103,83,92,55,Color(INK,0.93))
		border(at(149,110),92,55,GOLD)
		for p in [west,east,top,deep]:
			if p!=deep or room>=3:
				glint(at(107,86)+p*0.28,2,MINT)
		icon("pin",at(107,86)+west*0.28,1)
	match room:
		0:
			sky_line(west,east,active)
			hero = follow([at(56),west,east,at(244,95)],third,17) if not bad else jump(at(54),at(149,157),first,39)
		1:
			if t<0.46:
				sky_line(west,east,first)
			else:
				sky_line(west if bad else east,top,change)
			hero = jump(at(51),east,first,36)
			hero = jump(hero,at(186,159) if bad else top,third,13)
		2,4:
			var prior := room==2 or change<0.6
			if prior:
				var f := second if room==2 else first
				sky_line(west,at(0,78),f)
				sky_line(at(300,78),east,f)
			else:
				sky_line(east,deep,change)
			hero = jump(at(36),west,first,27)
			if room==2:
				hero.x = fposmod(west.x-115*third,300)
				hero.y = 88-third*20
				if bad:
					hero = jump(west,at(159,157),third,16)
			else:
				hero.x = fposmod(59-101*first,300)
				hero.y = 120-44*first
				hero = jump(hero,at(248,156) if bad else at(241,99),second,0 if bad else 31)
				if not bad and third>0.1:
					slab(at(241,99),59*third)
					sparkle(at(219,78),"star")
					pulse(at(237,79),clock)
		3:
			if bad:
				sky_line(west,east,first)
			else:
				sky_line(deep,at(241,160),second)
				sky_line(at(241,0),top,second)
			hero = jump(at(68),deep if not bad else west,first,26)
			if not bad:
				hero.y = fposmod(137+110*third,160)
				hero.x += 26*settled
			var falling := top+at(0,96*third)
			piece(falling,1.35,"crystal")
			if not bad and third>0.49:
				trace(falling,hero,third)
	tucked = room==4 and third>0.18
	finish = hero-at(0,18)

## The return • The first blank page
func homecoming():
	ledge(0,120,88,9)
	platform(219,303,95)
	var a := at(80,90)
	var b := at(224,66)
	var north := at(260,33)
	var deep := at(260,137)
	var target := at(45,138)
	for p in [a,b,north,deep,target]:
		piece(p,1.42,"star")
	if t<0.4:
		sky_line(a,b,r1)
	if r2>0 and r3<0.78:
		sky_line(b,north,r2)
	if r3>0 and (t<0.65 or bad):
		sky_line(north,at(260,0),r3)
		sky_line(at(260,160),deep,r3)
	if not bad and r4>0:
		sky_line(deep,at(300,138),r4)
		sky_line(at(0,138),target,r4)
	hero = jump(a,b,r1,12)
	hero = hero.lerp(north,r2)
	hero.y = fposmod(hero.y-56*r3,160)
	hero.x = fposmod(hero.x+85*r4,300)
	if bad:
		hero.y += 39*r4
	if r5>0 and not bad:
		tucked = true
		for i in 6:
			var dir := Vector2.from_angle(i*PI/3)
			var point := at(143,76)+45*dir
			sky_line(point,at(143,76)+45*dir.rotated(PI/3),r5)
			icon("star",point,1.6)
	finish = target
