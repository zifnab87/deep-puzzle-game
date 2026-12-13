@tool
extends "res://art/performer.gd"
## The Black Stair • A shadow is a platform until something lights it.

func act():
	match room:
		0: shadow_stair()
		1: tailor()
		2: weight()
		3: overlap()
		4: ride()

func shadow_stair():
	ledges()
	var path := [Vector2(70,120),Vector2(106,104),Vector2(146,89),Vector2(186,75),Vector2(230,65)]
	hero.x += first*38
	masked = not bad and t>0.15 and t<0.86
	if t>0.3:
		var f := clampf((t-0.31)/0.38,0,1)*3
		var j := mini(2,int(f))
		hero = jump(path[j],path[j+1],f-j,19)
		hero = jump(hero,path.back(),u(0.7,0.87),17)
	if bad:
		hero = jump(path[0],Vector2(130,142),second,33)
	for i in range(1,4):
		var p: Vector2 = path[i]
		var alpha := 1.0 if masked else smoothstep(13,50,p.distance_to(hero))
		rect(p.x-18,p.y,36,9,Color(INK,alpha))
		rect(p.x-18,p.y,36,1,Color(MINT,alpha))
	if not masked:
		glow(hero,52,GOLD,0.91)
		icon("lamp",hero+Vector2(8,-7),1.2)
	ledge(90,142,119,20)
	finish = hero+Vector2(9,-24)

func tailor():
	runway()
	var lamp := Vector2(54,85)
	var target := Vector2(243,82)
	var point := Vector2(212-129*second*(0 if bad else 1),93)
	piece(lamp,2.4,"lamp")
	rect(214,40,58,80,c[6])
	rect(217,43,52,77,GOLD)
	for i in 7:
		beam(lamp,target+Vector2(0,-36+i*12))
	var radius := first*13 + (0 if bad else 26)*second
	rect(217,82-radius,52,radius*2,INK)
	if radius<36:
		icon("eye",target,2.6)
	else:
		icon("moon",target,2.0)
	hero.x += (point.x-37)*first
	sail = t>0.33 and t<0.73
	look = -1 if second>0 and third<0.5 else 1
	if third>0.4:
		icon("flag",point,2.7)
		icon("pin",point-Vector2(5,16),1.5)
		hero.x += 52*third if not bad else -39*third
	finish = target


func dark_edge(p: Vector2, width: float):
	rect(p.x-width/2,p.y,width,9,INK)
	rect(p.x-width/2,p.y,width,1,MINT)

func weight():
	platform(0,71,84)
	platform(72,301)
	var erase := second if not bad else 0.0
	hero = jump(at(34,84),at(122,69),first,31)
	hero.y += 51*erase
	hero = jump(hero,at(245) if not bad else at(176),third,29)
	masked = bad or second<0.24
	dark_edge(at(139,69),98-96*erase)
	plate(147,erase)
	stone(at(147,54+48*erase))
	if not masked:
		icon("lamp",hero+Vector2(7,-8),1.4)
		glow(hero,64,GOLD)
	gate(209,erase)
	finish = at(148,68) if bad else at(244,102)

func overlap():
	runway()
	platform(0,82,69)
	dark_edge(at(144,69),120)
	var slide := 243-second*(25 if bad else 92)
	var seam := minf(204,slide-18)
	dark_edge(at(slide,69),44)
	if slide<225:
		rect(seam,68,mini(205-seam,37),11,PAPER)
	piece(at(246,48),2.3,"lamp")
	piece(at(slide,52),1.7,"flag")
	masked = true
	hero = jump(at(24,69),at(134,69),first,19)
	hero.x += second*16
	reach = t>0.3 and t<0.62
	if not bad:
		hero.y += 51*third
		hero.x += 47*settled
	finish = at(seam,81) if bad else at(201,105)

func ride():
	platform(0,71)
	platform(232,303,83)
	water(142)
	var shift := 100+second*56
	var cover := 1.0-third if bad else 1.0
	piece(at(49,54),2.1,"lamp")
	dark_edge(at(shift,90),62*cover)
	dark_edge(at(204,63),45-44*second)
	icon("wayfarer",at(shift+44,55),1.6,INK)
	var bell := at(204+third*33,44+u(0.55,0.83)*48)
	chime(bell,third)
	hero = jump(at(42),at(shift,90),first,38)
	hero = jump(hero,at(176,143) if bad else bell-at(0,13),third,0 if bad else 24)
	masked = cover>0.4
	finish = at(178,126) if bad else at(251,65)

## The return • The stair that isn’t
func homecoming():
	ledges()
	piece(at(118,135),1.8,"lamp")
	water(142)
	for i in 3:
		var step := at(106+40*i,104-i*15)
		var exist := 1-r4 if bad else 1-r5
		dark_edge(step,37*exist)
		var lower := at(step.x,77+15*i)
		dark_edge(lower,r2*35*exist)
		if r2>0.9 and i==1:
			rect(133,88,24,9,PAPER)
	if r2>0:
		icon("flag",at(120,125),1.6)
		beam(at(118,135),at(184,75),r2)
	var inset := at(184,83)
	slab(inset,20)
	hero = jump(at(41),at(105,104),r1,23)
	hero = jump(hero,at(145,90),r2,19)
	hero = hero.lerp(at(171,108),r3)
	hero = jump(hero,at(184,150) if bad else inset,r4,32)
	masked = r1>0 and (r4 if bad else r5)<0.3
	if not masked:
		glow(hero,43,GOLD)
		icon("lamp",hero+at(10,-11),1.3)
	finish = hero-at(0,23)
