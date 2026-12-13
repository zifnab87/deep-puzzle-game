@tool
extends "res://art/performer.gd"
## The Brass Viewfinder • Pick something up at one depth and put it down at another.

func act():
	runway()
	ledge(25,65,251,8)
	for j in 3:
		line(at(41+j*97,74),at(16+j*116,119),c[5],2)
	var kind: String = ["stone","feather","key","coin","wayfarer"][room]
	var start := at(118,54) if room in [0,2,4] else at(93,103)
	var destination := at(200,108) if room==0 else at(209,51)
	var factor := 1.4
	hero.x += first*41
	reach = t>0.14 and third<0.44
	match room:
		0:
			piece(at(202,109),2,"pot")
			factor = 1.1+second*2.7 if bad else 1.1
		1:
			factor = 2.4-second*1.7 if bad else 2.4
			plate(209,third if not bad else 0,65)
			slab(at(267,110-47*third if not bad else 110),54)
		2:
			rect(170,69,11,27,c[5])
			rect(170,109,11,13,c[5])
			piece(at(253,53),2.1,"door")
			destination = at(212,103-52*third if not bad else 103)
			factor = 1.0+third*1.4 if not bad else 1.0
		3:
			destination = at(175,76)
			factor = 1.0+second*(5.2 if bad else 1.4)
			for j in 3:
				var p := at(70,50+j*26)
				beam(p,p+at(105,0))
				if j!=1 and not bad or second<0.4:
					beam(p+at(105,0),p+at(178,0))
				icon("eye",p+at(190,0),1.6)
		4:
			piece(at(113,44),3,"mirror")
			piece(at(189,111),3 if bad else 1.4,"door")
			piece(at(255,66),2,"mirror")
			if bad:
				kind = "door"
			destination = at(216,113)
			hero.x += second*(87 if bad else 145)+third*(0 if bad else 32)
			if not bad and second>0.32:
				icon("wayfarer",hero-at(0,6),0.53+third*0.47)
				hero.y = 185
	var item := start.lerp(destination,second)
	if room==2:
		item = start.lerp(at(130,103),first).lerp(destination,second)
	if room!=4 or second<0.36 or bad:
		icon(kind,item,factor)
	if first>0.05 and third<0.6:
		border(item,16+factor*9,13+factor*9)
		glint(item+at(10,-11),2,PAPER)
	finish = item if room!=4 else at(188 if bad else 252,91)

## The return • An eye in the cup
func homecoming():
	runway()
	ledge(25,65,251,8)
	var cup := at(192,104)
	piece(cup,3,"pot")
	icon("mirror",at(190,101),1.2)
	var rock := at(118,54).lerp(at(163,95),r1)
	rock.x += r2*(30 if bad else 10)
	stone(rock,1.2)
	border(rock,24,24)
	hero.x += 85*r1+51*r3
	var reflection := at(186,102)
	icon("wayfarer",reflection,0.55)
	if bad:
		glow(cup,42,GOLD)
	elif r3>0.6:
		beam(at(180,95),at(251,48),r4)
		icon("door",at(252,52),1.6)
		var little := reflection.lerp(at(251,55),r5)
		if r4>0.15:
			icon("wayfarer",little,0.47+0.53*r5)
			hero.y = 185
	finish = cup if bad else at(249,45)
