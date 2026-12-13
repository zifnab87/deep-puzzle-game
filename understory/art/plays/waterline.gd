@tool
extends "res://art/performer.gd"
## One Sea • Every striped pool shares a single supply of water.

func act():
	match room:
		0: overflow()
		1: siphon()
		2: keel()
		3: lens()
		4: diver()

func overflow():
	platform(0,124)
	ledge(124,121,45,40)
	rect(124,120,45,3,PAPER)
	rect(224,111,12,48,c[5])
	rect(228,109,10,3,GOLD)
	var fill := first*2 + (3*second if bad else second*5+third*6)
	var rock := Vector2(84+55*first,104).lerp(Vector2(183,125 if bad else 141),second)
	stone(rock,3.5)
	water(123-fill)
	if not bad:
		stream(Vector2(227,110),Vector2(293,123),third)
	hero.x = rock.x-26
	hero.y = 120
	tucked = t>0.31 and t<0.63 and not bad
	reach = t>0.1 and third<0.17
	hero.x -= third*40
	finish = Vector2(216,112) if bad else Vector2(276,115)

func siphon():
	platform(0,102,HIGH)
	platform(169,300)
	rect(16,54,76,11,c[3])
	rect(18,55,72,9,Color("45b4b6"))
	var inlet := Vector2(73,39+(0 if bad else first*22))
	var elbow := Vector2(73,29)
	var top := Vector2(165,29)
	var end := Vector2(165,45+second*56)
	for pair in [[inlet,elbow],[elbow,top],[top,end]]:
		line(pair[0],pair[1],c[5],9)
		line(pair[0],pair[1],INK,5)
	if not bad:
		stream(inlet,elbow,first)
		stream(elbow,top,second)
		stream(top,end,second)
		stream(end,Vector2(248,119),third)
	else:
		for i in 3:
			hoop(end+Vector2(0,5+i*4),1+i,MINT)
	hero = Vector2(33+26*first,65)
	tucked = t>0.1 and t<0.28 and not bad
	reach = t>0.39 and t<0.7
	hero = jump(hero,end+Vector2(-6,13),second,36)
	hero = jump(hero,Vector2(219,120),third,20)
	finish = inlet if bad else Vector2(252,103)

func lens():
	platform(0,86)
	var sun := Vector2(48,38)
	var bounce := Vector2(157,143-22*first-(20*second if bad else 0))
	var spot := Vector2(258,bounce.y*1.9-155 + (sin(clock*6)*10*(1 if bad else 1-third)))
	water(bounce.y)
	rect(242,30,30,120,c[4])
	rect(238,69,32,12,INK)
	rect(238,119,30,2,PAPER)
	icon("prism",Vector2(251,75),1.3)
	piece(sun,2.4,"sun")
	beam(sun,bounce)
	beam(bounce,spot)
	if not bad and third>0.7:
		beam(spot,Vector2(298,59),third)
	var tap := Vector2(79,98)
	piece(tap,1.6,"wheel",first*PI-second*(0 if bad else PI))
	if bad or second<0.8:
		stream(tap,bounce,first)
	hero.x += first*35
	reach = first>0.46 and (bad or second<0.8)
	finish = spot


func keel():
	platform(0,84)
	platform(238,305,62)
	ledge(144,54,10,75)
	var fill := first*0.42+second*(0.58 if not bad else -0.42)
	var level := 130-45*fill
	var box := at(63+first*51,108+fill*24)
	piece(box,3.2,"box")
	water(level)
	for j in 2:
		rect(107+61*j,84,24,2,PAPER)
		rect(107+61*j,88,24,2,MINT)
	slab(at(192,level-4),65)
	trace(at(118,140),at(181,140),first,4)
	hero.x += first*52
	reach = t>0.15 and second<0.44
	hero = follow([hero,at(145,54),at(195,level-4),at(260,62) if not bad else at(223,130)],third,32)
	finish = hero-at(0,19)

func diver():
	platform(0,72,83)
	platform(176,302,83)
	var level := 138-first*31+third*(13 if bad else 0)
	var bounce := at(126,level)
	var suit := at(186-36*second,72+third*56 if not bad else 72)
	piece(at(29,35),2.3,"sun")
	beam(at(29,35),bounce)
	beam(bounce,at(257,level*1.72-132))
	icon("wayfarer",suit,1.3,Color("bdd9ee"))
	gate(265,third if not bad else 0,83)
	icon("prism",at(252,52),1.6)
	hero = jump(at(44,83),at(109,131),first,27)
	hero.x += 30*second
	reach = t>0.34 and third<0.7
	hero = jump(hero,at(213,83),third,29)
	water(level)
	rect(160,105,14,2,MINT)
	finish = at(249,65 if bad else 49)

## The return • What the sea remembers
func homecoming():
	platform(0,91,105)
	ledge(215,97,88,66)
	var surface := 111-8*r1+(21 if bad else 0)*r3
	stone(at(189,137),2.5)
	var rock := at(126-46*r3-41*r5,131-41*r3)
	stone(rock,2.6)
	water(surface)
	var gauge := at(206,65)
	border(gauge,58,31)
	rect(186,65,40,1,PAPER)
	beam(at(181,67),at(233,67+(surface-103)*0.45),r2)
	stream(at(17,44),at(85,62),r4)
	stream(at(85,62),at(87,surface),0 if bad else r4)
	hero = at(39+47*r1+60*r2-34*r3-54*r5,105+15*r3-15*r5)
	reach = r2>0 and r5<0.7
	plate(36,r5,105)
	gate(263,r5 if not bad else 0,97)
	finish = gauge if bad else at(262,64)
