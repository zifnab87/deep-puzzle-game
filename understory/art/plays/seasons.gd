@tool
extends "res://art/performer.gd"
## An Orchard of Hours • Take a season from one object and give it to another.

func plant(x: float, growth: float, bloom := false):
	var bud := at(x,109-52*growth)
	root_line(at(x),bud)
	piece(bud,1.3+growth*1.6,"flower" if bloom else "tree")
	hoop(at(x,111),7,GOLD)

func act():
	runway()
	var occupied := 0.0
	match room:
		0:
			platform(224,301,59)
			var life := 0.0 if bad else first
			plant(70,1-life)
			plant(166,0 if bad else second)
			hero.x += first*28+second*86
			hero = follow([hero,at(166,104 if bad else 60),at(211,120) if bad else at(248,59)],third,25)
			occupied = life*(1-second)
		1:
			var growth := 1.0 if bad else 1-second
			plant(63,0.2 if bad else first*0.65)
			for i in 4:
				root_line(at(146+i*9,26),at(156+i*6,91+28*growth))
			hero.x += first*42+second*61+third*(2 if bad else 109)
			tucked = third>0
			occupied = first if bad else 1-first+second
		2:
			var reset := second if bad else u(0.61,0.72)
			var age := first*(1-reset)
			plant(93,age)
			var apple := at(118,97-37*first)
			if not bad:
				apple = jump(apple,at(139,109),second,7)
				apple.x += 99*third
			if not bad or second<0.44:
				piece(apple,2,"fruit")
			plate(238,0 if bad else third)
			ledge(165,53,32,31)
			hero.x += 53*first+second*20+third*(0 if bad else 108)
			occupied = 1-first+reset
		3:
			water(126)
			var insect := jump(at(98,96),at(148,52),second,18)
			piece(insect,2.4-second+(third if bad else 0.0),"moth")
			var boat := at(97+133*third,111+19*third if bad else 111)
			piece(boat,1.8 if bad else 1.8+third*2.7,"shell")
			hero.x += 44*first
			hero = jump(hero,at(135),second,43)
			hero = jump(hero,boat-at(0,14),third,29)
			occupied = 1-first+second-third
		4:
			plant(67,first*(1-second),true)
			plant(227,third,true)
			var centre := at(147,50)
			piece(centre,2.3,"clock")
			for i in 2:
				var p := at(113+70*i,84)
				var value := (0.0 if bad else second) if i==0 else third
				piece(p,1.7,"mirror",value*0.78)
				trace(at(67+160*i,59),p,first if i==0 else third,16)
				beam(p,centre,value)
			hero.x += first*19+third*154
			occupied = 1-first+second-third
	reach = t<0.65
	if occupied>0.33:
		icon("clock",hero+at(9,-21),1.2)
		glow(hero,20,GOLD)
	finish = hero-at(0,26) if room<4 else at(147,48)

## The return • The parent of the tree
func homecoming():
	runway()
	platform(226,302,59)
	var parent := r1-r2+(r3 if bad else 0.0)
	plant(70,parent,true)
	plant(166,0.12)
	var seed := at(88,65).lerp(at(103,112),r2)
	if r3<0.7:
		icon("fruit",seed,1.5)
	if not bad and r3>0:
		plant(102,0.53*(r3-r4+r5),true)
		piece(at(129,89+20*r4),1.2,"leaf")
	root_line(at(151,57),at(151,120),1 if bad else 1-r5)
	hero.x += 32*r1+30*r3+59*r5
	reach = r1>0.1
	glow(hero-at(0,22),20,GOLD,1-parent)
	if not bad:
		gate(185,r5)
	finish = at(88,91) if bad else at(184,71)
