@tool
extends "res://art/performer.gd"
## The Quiet Boot • Catch an impact in one boot. Give it to the next thing you kick.

func act():
	match room:
		0: heel_chime()
		1: silent()
		2: cart()
		3: mill_stop()
		4: rebound()

func heel_chime():
	platform(0,95,HIGH)
	platform(200,302)
	var drum := Vector2(140,113)
	var lift := (3.0 if bad else 12.0)*u(0.49,0.58)*(1-u(0.61,0.71))
	rect(107,116,66,32,c[4])
	rect(109,120,62,18,c[5])
	rect(114,122,52,15,INK)
	rect(137,113,6,11+lift,GOLD)
	rect(104,111+lift,72,5,c[6])
	glint(Vector2(140,134),2,GOLD)
	if not bad:
		hero = jump(Vector2(32,65),Vector2(124,49),first,21)
		hero = hero.lerp(drum+Vector2(0,lift),second*second)
		tucked = t>0.31 and t<0.64
		hero = jump(hero,Vector2(221,120),third,29)
	else:
		hero.x = lerpf(32,139,u(0,0.55))
		hero.y = 65+48*pow(u(0.32,0.54),2)
	if t>0.6:
		trace(Vector2(140,135),Vector2(235,77),third*(0.1 if bad else 1.0),24)
	chime(Vector2(235,77),0 if bad else third)
	finish = Vector2(140,112) if bad else Vector2(235,76)


func charged(level: float):
	if level>0.1:
		glow(hero,28,GOLD,level*0.9)
		icon("boot",hero-at(0,27),1.2)
		for j in 3:
			glint(hero+at(j*4-4,-1),1,GOLD)

func silent():
	platform(0,80,54)
	platform(81,302)
	hero = jump(at(34,54),at(126),first*0.83+second*0.17,29)
	tucked = second>0 and not bad and third<0.24
	hero.x += third*57
	piece(at(129,131),2.3,"drum")
	piece(at(192,53),2.5,"nest")
	for i in 3:
		icon("crow",at(180+i*12,43+sin(i)*28*third if bad else 44),1.3)
	if bad and second>0.3:
		pulse(at(126,120),clock,CORAL)
	if not bad:
		charged(second*(1-third))
		trace(at(135,116),at(225,95),third,20)
	gate(232,0.0 if bad else third)
	finish = at(199,55) if bad else at(228,87)

func cart():
	platform(0,72,56)
	platform(72,301)
	hero = jump(at(42,56),at(124),first,14)
	charged(first*(1-third))
	for j in 2:
		var frame := at(156+third*(31 if j==1 else 0) if bad else 156+third*(86 if j==0 else 0),77+35*j)
		slab(frame,42)
		if j==1:
			for i in 2:
				icon("box",frame+at(17*i-8,-10),1.6)
		for side in [-12,12]:
			icon("wheel",frame+Vector2(side,5),1)
	if third>0:
		trace(hero-at(0,7),at(167,112 if bad else 77),third)
	chime(at(256,72),0 if bad else third)
	finish = at(181,88) if bad else at(255,73)

func mill_stop():
	runway()
	hero = jump(at(28),at(106),first,25 if bad else 0)
	var spin := clock*2 if bad else minf(clock*2,5.4)
	piece(at(148,85),6,"wheel",spin)
	icon("boot",at(148,85)+Vector2.from_angle(spin)*29,1.3)
	hero.x += -second*52 if bad else 6*second
	charged(first if bad else second*(1-third))
	if not bad:
		trace(at(123,115),at(115,43),third,8)
	chime(at(115,43),0 if bad else third)
	finish = at(73,98) if bad else at(115,47)

func rebound():
	platform(0,65)
	platform(82,114,124)
	platform(210,247,87)
	slab(at(132,49),76)
	piece(at(98,130),2,"spring")
	hero = jump(at(37),at(97,124),first,20)
	hero = jump(hero,at(217,87),second,55)
	hero = jump(hero,at(186,159) if bad else at(141,49),third,6 if bad else 33)
	if not bad:
		charged(first*(1-second)+second*(1-third))
		if t>0.53:
			pulse(at(216,86),clock)
	finish = at(195,124) if bad else at(130,37)

## The return • Strike from below
func homecoming():
	platform(0,89,HIGH)
	platform(204,303)
	ledge(104,95,89,10)
	piece(at(166,123),2.6,"wheel",(1-r3)*clock*2)
	icon("boot",at(123,115-12*r5),1.2,Color.WHITE,PI)
	hero = jump(at(33,65),at(114,95),r1,21)
	hero = jump(hero,at(97,143),r2,5)
	hero.x += r3*38
	if r2>0.1:
		slab(at(123,143),72)
	charged(r1*(1-r2)+r3*(1-r5))
	trace(hero,at(166 if bad else 123,103),r4,5)
	chime(at(142,62),0 if bad else r5)
	if not bad and r5>0.42:
		pulse(at(142,103),clock)
		slab(at(132,144),77)
	finish = at(131,105)
