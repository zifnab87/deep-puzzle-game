@tool
extends "res://art/performer.gd"
## The Unattended Body • While you dream, your sleeping body stays in the world.

func act():
	var ferry := room==1 or room==4
	var sound_room := room>=3
	if ferry:
		platform(0,68)
		platform(222,304)
		water(126)
	else:
		runway()
	var start := 73.0
	match room:
		0: start = 46.0 if bad else 93.0
		1: start = 77.0
		2: start = 42.0 if bad else 95.0
		3: start = 161.0 if bad else 47.0
		4: start = 78.0
	var transit := u(0.39,0.81)
	if room==1 and bad:
		transit *= 1-u(0.65,0.92)
	var body := at(start)
	if ferry or (room==2 and not bad):
		body.x += transit*145
	if ferry:
		slab(body,58)
		cord(body-at(0,5),at(263,86))
		piece(at(248,103),1.8,"frog")
	if room==0:
		plate(93,first if not bad else 0)
		gate(167,third if not bad else 0)
		if bad:
			rect(219,45,38,53,INK)
	if room==2 or room==4:
		if room==2:
			gate(168,sin(transit*PI))
		var mouse_x := lerpf(186,86,u(0.33,0.44))+transit*144
		piece(at(mouse_x+16,110),1.7,"mouse")
		icon("leaf",at(94+144*transit,111),2)
		if room==2:
			icon("fruit",at(42,65),1.7)
	var bell := at(231 if room==0 else 179,64)
	if room in [0,3]:
		chime(bell,third if room==0 and not bad else second if room==3 else 0.0)
		glow(bell,23,MINT)
	if sound_room:
		var lift := (second-third if bad else second) if room==4 else 0.0
		rect(116 if room==3 else 214,19,11,101-65*lift,c[4])
		var lock := at(256,86)
		piece(lock,2.1,"shell" if room==4 else "pin")
		gate(279,third if not bad else 0)
		if room==4 and not bad and third>0:
			pulse(body-at(0,10),clock)
			trace(body-at(0,11),lock,third)
	hero.x = lerpf(30,start,first)
	var dream := at(244,81)
	match room:
		0: dream = bell+at(0,19)
		2: dream = at(45,76)
		3: dream = bell.lerp(at(251,96),third)
		4: dream = at(213,52)
	var wake_at := 0.87
	if bad and room in [1,3,4]:
		wake_at = 0.56 if room==3 else 0.65
	var asleep := t>0.23 and t<wake_at
	if t>0.23:
		hero = body
	if asleep:
		tucked = true
		var shade := jump(at(start),dream,second,28)
		trace(hero-at(0,5),shade,1.0,12,MINT)
		actor(shade,1,Color("98f9edaa"))
		hoop(shade-at(0,10),13,MINT)
	finish = hero-at(0,21) if bad or ferry or room==2 else dream

## The return • Your own visitor
func homecoming():
	runway()
	var ride := r2*0.52+r3*0.48
	var body := at(83+143*ride,109)
	slab(body+at(0,5),48)
	plate(body.x,1,113)
	piece(body+at(26,0),1.5,"mouse")
	icon("leaf",body-at(0,7),1.9)
	gate(157,ride)
	var bell := at(238,59)
	chime(bell,r4 if bad else r5)
	rect(212,27,6,56*r3*(1-r5),c[5])
	hero = at(36).lerp(body,r1)
	var dream := jump(at(83,101),at(220,62),r2,24)
	dream.x -= r4*139
	if r1>0.6 and (r4 if bad else r5)<0.3:
		tucked = true
		actor(dream,1,Color("98fbe3c7"))
		trace(body,dream,1,16,MINT)
	if not bad:
		pulse(at(82,80),clock)
	else:
		hero.x -= r4*113
	finish = hero-at(0,21)
