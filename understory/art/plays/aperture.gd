@tool
extends "res://art/performer.gd"
## The Stolen Hole • Lift an opening from one surface and press it into another.

func hole(p: Vector2, upright: bool, scale_by: float):
	if scale_by<0.03:
		return
	var w := 19.0 if upright else 44.0
	var h := 44.0 if upright else 15.0
	rect(p.x-w/2,p.y-h*scale_by/2,w,h*scale_by,INK)
	border(p,w,h*scale_by,GOLD)
	glow(p,18,MINT,0.3)

func act():
	runway()
	var gate_x := 200
	rect(gate_x-8,20,16,101,c[4])
	for i in 12:
		rect(gate_x-7,24+8*i,14,7,c[5])
	var cut := 0.0
	var level := 101.0
	var carry := first
	var dry := 0.0
	var start := at(74,121)
	hero.x += first*42
	reach = t>0.14 and t<0.86
	tucked = t>0.15 and t<0.27
	match room:
		0:
			hero.x += second*108+third*(6 if bad else 78)
			hero.y -= 27*4*second*(1-second) if bad else 0
			cut = 0.0 if bad else u(0.5,0.58)
			carry -= cut
		1:
			dry = second if bad else 0.0
			var rise := 48*second*(0.2 if bad else 1.0)
			stream(at(30,26),at(47,126-rise))
			water(127-rise)
			slab(at(100,120-rise),87)
			slab(at(252,71),72)
			level = 57
			hero.x += 64*second+(26 if bad else 108)*third
			hero.y -= rise
			cut = 0.0 if bad else u(0.62,0.74)
			carry -= cut+dry
			hole(at(140,121),false,dry)
		2:
			start = at(39,70) if bad else start
			hero.x -= first*25 if bad else 0
			piece(at(17,70),1.9,"sun")
			rect(31,35,16,85,c[4])
			if not bad:
				hole(at(39,70),true,1)
			if not bad or first<0.6:
				beam(at(18,70),at(195,70))
				beam(at(202,70),at(258,70),third)
			level = 70
			cut = third
			carry -= cut
			hero.x = lerpf(hero.x,183,second)
			hero.y -= second*38*(1-third)
			piece(at(260,97 if bad else 97-25*third),2.3,"seed" if bad or third<0.7 else "flower")
		3:
			ledge(49,77,137,9)
			var reclaim := u(0.38,0.47) if bad else u(0.51,0.61)
			var insert := u(0.15,0.3)
			hole(at(111,80),false,insert-reclaim)
			cut = u(0.75,0.83)
			carry = first-insert+reclaim-cut
			hero.x += 37*insert+73*u(0.62,0.78)+70*u(0.8,0.95)
			var k := at(111,61+44*u(0.3,0.52))
			if bad:
				k.y = minf(k.y,71)
			else:
				k.x = hero.x if t>0.51 else 111.0
			icon("key",k,2)
			if t>0.5 and not bad:
				glint(k,3,GOLD)
		4:
			start = at(34,97)
			rect(26,35,16,86,c[4])
			rect(0,55,26,65,Color("4798ae"))
			if bad:
				stream(start,at(145,119),first)
			var sink := u(0.41,0.59) if not bad else 0.0
			var opening := second-u(0.61,0.74)
			hole(at(138,119),false,opening)
			cut = u(0.76,0.86) if not bad else 0
			hero.x += second*64+third*(39 if bad else 116)
			var image_pos := at(138+third*115,98+sink*39)
			icon("wayfarer",image_pos,1,Color(MINT,1-first if bad else 0.75),PI*sink)
			carry = first-opening-cut if not bad else 0
	hole(start,room==4 or (room==2 and bad),1 if room==4 and bad else 1-first)
	hole(at(gate_x,level),true,cut)
	if carry>0.15:
		icon("portal",hero+Vector2(12,-14),1.6)
	finish = at(111,63) if room==3 and bad else at(176 if bad else 258,level-12)

## The return • The bottomless door
func homecoming():
	runway()
	ledge(44,59,101,9)
	rect(193,22,17,99,c[4])
	var opening := 1-r1+(0.0 if bad else r5)
	var hole2 := r2-r3
	var level := r5*27
	hole(at(74,120),false,opening)
	hole(at(74,62),false,hole2)
	hole(at(201,82),true,r3)
	beam(at(21,82),at(267,82),r3)
	hole(at(255,87),true,r3-r4)
	rect(51,125,133,26,Color(INK,0.84))
	var key_pos := at(74,44+66*r2)
	if not bad:
		key_pos = key_pos.lerp(at(167,139),r5)
	icon("key",key_pos,1.6)
	icon("door",at(170,139),1.2)
	hero = at(30+44*r1+166*r3+41*r4-167*r5,120+level)
	if bad:
		hero.y += 24*r4*(1-r5)
	elif r5>0.5:
		trace(at(78,130),key_pos,r5)
	reach = r1>0.2
	if t<0.8:
		icon("portal",hero+at(11,-15),1.2)
	finish = key_pos
