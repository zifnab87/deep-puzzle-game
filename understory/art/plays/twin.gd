@tool
extends "res://art/performer.gd"
## The Polite Reflection • A reflected traveller copies only what it can see.

func act():
	platform(0,128)
	platform(172,302)
	water(130)
	var near := at(88)
	var far := at(212)
	var block := false
	var wet := room>=3
	var broken := 0.0
	match room:
		0:
			near.x -= (19*first+35*second)*(-0.49 if bad else 1.0)
			far.x = 300-near.x
			plate(34,third if not bad else 0)
			plate(266,third if not bad else 0)
		1,3:
			near.x -= 21*first+40*second
			far.x += 21*first+40*second*(1 if bad else 0)
			plate(27,third)
			plate(233,third if not bad else 0)
			block = t>0.29 and t<0.7
			if wet and not bad:
				broken = first*(1-third)
		2:
			slab(at(192,67),63)
			near = jump(at(38),at(111),minf(first*0.49+second,1),50)
			if not bad:
				far = jump(at(262),at(192,67),first*0.45+second*0.55,32)
			plate(192,third if not bad else 0,67)
			plate(111,third)
			block = t>0.27 if not bad else t>0.06
		4:
			near.x += -58*first+65*second
			far.x += first*58
			gate(239,1-second)
			gate(105,third if not bad else 0)
			broken = second*(1-third if not bad else 1.0)
			block = second>0.2
			border(at(269,89),52,77,MINT)
			plate(270,third if not bad else 0)
	if room in [1,2,3]:
		for i in 7:
			var blade := at(57+6*i)
			line(blade,blade+at(2,-19-i%3*5),c[6],3)
			icon("leaf",blade-at(0,23),1.2)
	hero = near
	look = -1 if room<=1 else 1
	var eye := near-at(0,12)
	var twin := far-at(0,12)
	if not block:
		line(eye,twin,Color(MINT,0.64))
	elif wet and broken<0.4:
		for p in [eye,twin]:
			line(p,at(150,129),MINT)
			glint(at(150,129),2,GOLD)
	if broken>0.1:
		pulse(at(150,128),clock)
	tucked = third>0.45 and (not bad or room!=4)
	actor(far,-look,Color("98fbe3"))
	glow(far,27,MINT,0.62)
	tucked = tucked or block
	finish = far-at(0,26)

## The return • Bow to nobody
func homecoming():
	platform(0,123)
	platform(177,303)
	water(127)
	slab(at(150,101),32)
	plate(36,r1)
	plate(264,r1)
	var near := at(88-52*r1+39*r2)
	var far := at(212+52*r1)
	hero = jump(near,at(109),r3,24)
	far = jump(far,at(203) if bad else at(150,101),r3,45)
	for j in 6:
		icon("leaf",at(74+6*j,108),1.6)
	tucked = r2>0.3 and r4<0.7 or r5>0.3
	actor(far,-1,Color("98fbe3"))
	icon("mask",at(151,139),1.5)
	if r4>0 and not bad:
		icon("wayfarer",at(150,126+6*r5),1.1,Color(MINT,r4),PI)
		line(hero-at(0,8),far-at(0,8),MINT)
		line(far,at(150,137),MINT)
		if r5>0.45:
			pulse(at(150,139),clock)
	finish = far-at(0,23) if bad else at(150,127)
