@tool
extends "res://art/performer.gd"
## A Coat of Weather • Catch the air, pin a direction, then make the room keep blowing.

func act():
	match room:
		0: sailcloth()
		1: gust_stitch()
		2: mill()
		3: reed()
		4: circuit()

func sailcloth():
	ledges()
	ledge(108,127,83,36)
	rect(118,126,64,5,c[6])
	for j in 8:
		rect(121+j*8,126,3,6,INK)
	for j in 3:
		streaks(Vector2(132+19*j,120),Vector2.UP,87)
	streaks(Vector2(122,99),Vector2.LEFT,48,0.5)
	sail = t>(0.10 if bad else 0.32) and t<0.81
	hero = jump(Vector2(38,120),Vector2(102 if bad else 147,107),first,35)
	if bad:
		hero = jump(hero,Vector2(28,120),second,13)
		finish = Vector2(55,94)
	else:
		hero.y = lerpf(hero.y,52,second)
		hero = jump(hero,Vector2(232,65),third,10)
		finish = Vector2(246,46)

func gust_stitch():
	platform(0,83,HIGH)
	platform(84,303)
	var pin := Vector2(139,91)
	hero = jump(Vector2(32,65),Vector2(126,120),first,12)
	sail = t>0.13 and t<0.63
	tucked = t>0.5 and bad
	line(Vector2(139,120),pin,c[6],2)
	icon("pin",pin,1.7)
	if not bad:
		trace(hero-Vector2(0,15),pin,second)
	if t>0.59:
		piece(pin,2,"flag",PI/2 if bad else 0)
		streaks(pin,Vector2.DOWN if bad else Vector2.RIGHT,23 if bad else 103,third)
	piece(Vector2(248,89),2,"wheel",0 if bad else third*8)
	finish = Vector2(150,116) if bad else Vector2(244,89)

func mill():
	runway()
	var hub := Vector2(151,82)
	var lip := Vector2(118+second*(6 if bad else 65),40)
	var out := Vector2(223,95)
	var turn := 4*t - (0.0 if bad else 8*maxf(0,t-0.47))
	line(Vector2(151,120),hub,c[5],8)
	piece(hub,5.4,"wheel",turn)
	for i in 8:
		var v := Vector2.from_angle(turn+i*PI/4)
		line(hub,hub+31*v,GOLD,2)
		icon("pot",hub+v*33,0.84,Color.WHITE,turn+i*PI/4)
	line(Vector2(22,28),lip,c[4],8)
	stream(Vector2(22,28),lip)
	stream(lip,lip+Vector2(0,39))
	var knot := lip+Vector2(-7,56)
	line(lip,knot,PAPER,2)
	hero = Vector2(39,120).lerp(knot+Vector2(-6,11),first)
	hero = jump(hero,Vector2(184 if not bad else 91,120),third,6)
	reach = t>0.15 and t<0.63
	rect(215,75,7,45,c[4])
	for i in 5:
		rect(215,81+i*7,8,2,MINT)
	var direction := -1.0 if bad else second*2-1
	streaks(out+Vector2(27,0),Vector2.RIGHT*direction,29)
	piece(out+Vector2(18+direction*11,0),1.6,"flag",-direction*0.52)
	finish = out+Vector2(13 if bad else 53,0)

func reed():
	runway()
	var stem := Vector2(152,108)
	var mouth := Vector2(152,58)
	rect(143,47,19,73,c[5])
	rect(145,48,15,71,Color("947340"))
	rect(147,48,3,71,GOLD)
	for i in 3:
		rect(141,48+i*27,23,4,c[7])
	circle(stem,5,INK)
	circle(mouth,5,INK)
	piece(Vector2(140,106),1.6,"leaf",second*1.1)
	streaks(Vector2(37,103),Vector2.RIGHT,76)
	var leak := 1.0 if bad else 1-second
	streaks(stem,Vector2.RIGHT,48,leak)
	hero.x += first*105
	tucked = t>0.31 and t<0.8 and not bad
	reach = t>0.39 and t<0.79
	if bad:
		hero = jump(hero,Vector2(138,71),second,16)
		hero = jump(hero,Vector2(119,120),third,6)
	else:
		if second>0.6:
			pulse(mouth,clock*0.57)
			piece(Vector2(172+third*59,57-third*19),1.6,"note")
		if third>0.2:
			icon("pin",stem,1.3)
		hero.x -= third*32
	finish = mouth if bad else Vector2(242,42)


func circuit():
	runway()
	platform(239,302,53)
	var source := at(66,90)
	var hole := at(145,104)
	var rotor := at(191,63)
	var closure := 0.0 if bad else second
	var pressure := first*(1-third)+closure*third
	var spin := first+second+(third if not bad else 0.0)
	streaks(source,Vector2.RIGHT,76,pressure)
	rect(138,35,13,85,c[5])
	circle(hole,5,INK)
	icon("pin",hole,1.3,Color(Color.WHITE,closure))
	if closure>0:
		streaks(at(147,50),Vector2.RIGHT,48,closure)
		trace(rotor,source,closure,34)
		pulse(hole,clock)
	else:
		streaks(hole,Vector2.RIGHT,33,first)
	piece(rotor,3.8,"wheel",spin*6)
	streaks(at(212,113),Vector2.UP,71,closure)
	hero = jump(at(33),at(69),first,46)
	hero.x += second*62
	hero = jump(hero,at(267,53) if not bad else at(222),third,54 if not bad else 24)
	sail = t<0.24 or t>0.67
	tucked = second>0.51 and t<0.6
	if t>0.22 and third<0.24:
		piece(source,1.9,"flag")
	finish = rotor if bad else at(256,39)

## The return • Down the updraft
func homecoming():
	platform(0,78)
	platform(215,302,HIGH)
	slab(at(247,141),90)
	var rotor := at(99,101)
	piece(rotor,2.4,"wheel",clock*(1-2*r2))
	stream(at(49,50),at(82+34*r2,96),r2)
	var down := r3*(0 if bad else 1)
	if down<0.5:
		streaks(at(147,131),Vector2.UP,85)
	else:
		streaks(at(147,52),Vector2.DOWN,81)
		streaks(at(168,133),Vector2.RIGHT,61)
	piece(at(151,115),1.8,"flag",PI*down)
	if r4>0:
		pulse(at(158,111),clock)
	hero = jump(at(42),at(141,65),r1,34)
	hero = hero.lerp(at(121,87),r2)
	hero = hero.lerp(at(150,109),r3)
	hero = jump(hero,at(147,43) if bad else at(241,141),r5,6)
	sail = (t>0.1 and t<0.26) or r5>0.19
	reach = r2>0.7 and r4<0.25
	finish = hero-at(0,20)
