@tool
extends "res://art/performer.gd"
## A Crease in the World • Fold the far bank toward you. Only matching surfaces touch.

func act():
	var pivot := 132.0 if room==1 and bad else 150.0
	var turn := second if room in [0,1,2,4] else first
	if room==2 and bad:
		turn *= 1-u(0.39,0.5)
	var unfold := u(0.74,0.94)
	var fold := turn*(1-unfold)
	var side := 1-2*fold
	var dest := pivot+(235-pivot)*side
	var point := at(dest,94)
	platform(0,157)
	platform(274,302,94)
	water(145)
	for i in 12:
		rect(pivot-1,31+i*9,2,5,PAPER)
	if room==1:
		icon("pin",at(132,114),1.2)
	icon("pin",at(pivot,115),1.3)
	line(at(pivot,102),point,c[5],4)
	var offset := 0.0
	if room==3:
		offset = (23 if not bad else -23)*second+14*third*(1 if not bad else -1)
		point.x += offset*side
	slab(at(dest,94),54+25*absf(side))
	icon("book",at(pivot,60),2.1,Color.WHITE,side*0.36)
	hero.x = lerpf(39,pivot-7,first)
	reach = fold>0
	match room:
		0,4:
			if room==4:
				rect(28,114,41,6,Color("824b85"))
				border(at(65,84),33,26)
				if not bad and t>0.63:
					icon("boot",at(65,84),1.6,Color.WHITE,0,-1)
				gate(281,third if not bad else 0.0,94)
			var hop := u(0.47,0.71) if room==4 else u(0.61,0.75)
			hero = jump(hero,at(dest,94) if not bad else at(77),hop,28 if not bad else 0)
			if room==4 and not bad:
				tucked = hop==1 and unfold<0.7
				hero = jump(hero,at(281,94),u(0.93,1),16)
			finish = at(75,73) if bad else at(250,79)
		1:
			icon("rune",at(65,75),2.1)
			border(point-Vector2(0,19),27,28)
			if third>0:
				icon("rune",point-Vector2(-36 if bad else 0,19),2)
			finish = point-Vector2(0,19)
		2:
			stream(at(65,31),at(65,111))
			piece(point-Vector2(0,12),2,"pot")
			for i in 3:
				circle(point+Vector2(-9+i*9,-10),3,MINT if (t>0.47+i*0.065 and not bad or bad and i==0) else INK)
			if not bad:
				slab(at(192,139-third*27),63)
			finish = point-Vector2(0,27)
		3:
			hero = jump(hero,at(95,94),u(0.28,0.4),20)
			look = -1 if not bad else 1
			var rock := point-at(0,14)
			if bad:
				rock.y += 67*settled
			stone(rock,2.4)
			chime(at(274,74),0 if bad else settled)
			finish = rock

## The return • The reverse of home
func homecoming():
	ledge(0,98,112,14)
	platform(265,304,87)
	var side := 1-2*r2*(1-r4)
	var tip := at(150+side*84,87)
	var copy := at(66,136)
	for i in 11:
		rect(149,24+i*10,2,6,GOLD)
	line(at(150,101),tip,INK,5)
	slab(tip,66)
	border(copy,71,12,MINT)
	stream(at(76,38),at(76,94),r2-r4)
	if not bad and r3>0.2:
		trace(at(76,92),copy,r3,0)
		slab(copy,68)
		icon("boot",copy-at(0,13),1.25)
	hero.x += 72*r1
	hero = jump(hero,tip if not bad else at(74,98),r3,24)
	hero = jump(hero,at(139,109),r4,17)
	hero = jump(hero,at(69,137 if not bad else 158),r5,6)
	finish = copy
