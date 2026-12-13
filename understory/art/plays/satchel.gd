@tool
extends "res://art/performer.gd"
## The House in Your Bag • Your inventory is a room. Its contents keep interacting.

func act():
	runway()
	var deep := room>=3
	var move := 97*third if room<3 else 122*third if room==4 and not bad else 0.0
	var left := (60.0 if room<3 else 74.0)+move
	var base := 72.0 if not deep else 116.0
	rect(left-20,base-43,115,46,INK)
	border(at(left+37,base-21),115,46,GOLD)
	for i in 2:
		var close := second if room==0 else (1-second)
		if room==1:
			close = 1.0 if bad else 1-sin(second*PI)
		if room==4:
			close = second
		rect(left+17+39*i,base-42,3,7+34*close,c[6])
	var p := at(left,base-17)
	hero.x += first*58+move
	if room<3:
		line(hero-at(0,19),p+at(35,0),GOLD)
		var dest := at(249,103)
		if room<2:
			icon("fire",p,2)
			var store := p+at(38 if room==1 or bad else 75,0)
			var ice := at(124,105).lerp(store,first).lerp(dest,settled)
			var thaw := (bad if room==0 else not bad) and second>0.38
			piece(ice,1.8,"drop" if thaw else "ice")
			if room==0:
				icon("snow",dest,2)
			else:
				root_line(dest,at(256,48),settled if not bad else 0)
				icon("seed",dest,1.5)
		else:
			var distance := 37 if bad else 75
			icon("lamp",p+at(distance,0),1.6)
			icon("flower",p+at(112-distance,0),1.6)
			icon("flower",dest,2)
			var insect := p+at(second*distance,-7)
			moth(insect.lerp(dest,settled),second>0.4 and not bad)
			if not bad:
				root_line(dest,at(271,57),settled)
		finish = dest-at(0,12)
	elif room==3:
		platform(206,303,49)
		for j in 3:
			var cube := p+at(38*j,5)
			if not bad:
				cube = cube.lerp(at(149,103-22*j),second)
			piece(cube,2.1,"box")
		hero = follow([hero,at(143,94 if bad else 48),at(188,119) if bad else at(238,49)],third,27)
		finish = hero-at(0,19)
	else:
		gate(200,sin(third*PI))
		chime(at(261,54),third)
		icon("lamp",p+at(74,0),2)
		hero = jump(hero,p+at(34,8),second,35)
		tucked = second>0.64 and settled<0.24
		hero = jump(hero,at(158 if bad else 269),third if bad else settled,33)
		finish = hero-at(0,19)

## The return • Inside the lining
func homecoming():
	runway()
	rect(50,34,168,84,INK)
	border(at(134,76),168,84,GOLD)
	for i in 2:
		rect(107+i*57,36,3,13+(r4*67 if i==0 and not bad else 0.0),c[6])
	piece(at(78,101),2.1,"fire")
	piece(at(121+15*r1,107),1.6,"ice" if r1<0.62 else "drop")
	piece(at(187,84),1.7,"lamp")
	moth(jump(at(98,69),at(181,66),r2,17),r2>0.5)
	var rise := 54*r3*(1-r4 if bad else 1.0)
	root_line(at(139,113),at(139,110-rise))
	var latch := at(139,47)
	icon("pin",latch,1.7)
	hero.x += 22*r1+43*r2+40*r4
	hero.y -= rise*r5
	reach = r5>0.4
	if bad:
		glow(at(114,79),65,CORAL,r4)
	else:
		gate(255,r5)
	finish = latch
