@tool
extends "res://art/performer.gd"
## The Walking Alphabet • A direction can be read in ink, performed or grown.

func act():
	match room:
		0: afterwriting()
		1: score()
		2: roller()
		3: growing_word()
		4: itinerary()

func afterwriting():
	runway()
	var tablet := Vector2(152,63)
	hero.x += first*105
	masked = first>0.12 and (not bad or second<0.4)
	reach = third>0.01 and not bad
	rect(95,38,116,82,Color(INK,0.85))
	var hot := mini(2,int(3*second)) if third<=0 else mini(2,int(third*3))
	if not masked:
		glow(tablet,47,GOLD)
		icon("lamp",hero+Vector2(9,-7),1.45)
	else:
		arrows(tablet,3,hot)
		if third==0:
			rect(120,51,19*hot,24,INK)
		else:
			arrows(Vector2(202,102),int(third*3),hot)
			trace(hero+Vector2(7,-13),Vector2(182+hot*19,102),1)
	finish = tablet if bad else Vector2(248,102)

func score():
	runway()
	var pads := [Vector2(82,104),Vector2(149,77),Vector2(219,104)]
	hero = Vector2(45+first*104,120)
	var n := clampi(int((t-0.26)/0.12),0,4)
	var j := n/2
	var wrong: bool = bad and t>0.36 and (keys[0]!=0 or t>0.59)
	arrows(Vector2(149,41),0 if wrong else 3,j)
	rect(137,118,25,4,PAPER)
	for i in 3:
		var point: Vector2 = pads[i]
		point.y += 6*settled if i==keys[2] and not bad else 0.0
		slab(point,31)
		var direction := Vector2.from_angle(PI+i*PI/2)
		line(point-Vector2(0,5),point-Vector2(0,5)+direction*5,GOLD,2)
		if i==(j if bad else keys[j]) and n%2==0 and t>0.31:
			pulse(point,clock,CORAL if wrong else GOLD)
	if t>=0.26:
		hero = keyboard_path(pads)
		hero.y += 6*settled if not bad else 0.0
	chime(Vector2(262,62),0.0 if bad else settled)
	finish = Vector2(153,52) if bad else Vector2(260,61)

func roller():
	runway()
	rect(50,114,52,6,Color("483267"))
	rect(109,115,98,5,PAPER)
	var centre := Vector2(105-34*first*(0 if bad else 1)+116*second,97)
	var turn := TAU*second
	stone(centre,4.0)
	icon("rune",centre,1.4,Color.WHITE,turn)
	circle(centre+Vector2.from_angle(turn+PI/2)*18,3,GOLD)
	hero.x = centre.x-31
	look = 1
	reach = true
	if not bad:
		rect(109,115,98*second,4,INK)
		if second>0.01:
			arrows(Vector2(158,98-41*third),int(second*3),-1,third<0.6)
	else:
		for i in int(second*3):
			rect(120+i*29,115,6,2,c[4])
	finish = Vector2(154,109) if bad else Vector2(198,53)

func growing_word():
	runway()
	var count := clampi(int((t-0.29)*9.4),0,3)
	arrows(Vector2(149,42),3,mini(2,count))
	var target: int = 1 if bad else keys[mini(count,2)]
	hero.x += first*69
	hero.x = lerpf(hero.x,119+30*target,u(0.28,0.32))
	tucked = t>0.17 and t<0.7
	reach = second>0 and third<0.25
	for j in 3:
		var start := Vector2(160+30*(j-1),119)
		var end := start+Vector2((j-1)*15,-32+abs(j-1)*7)
		if bad:
			end.x += third*(j-1)*18
		elif j in keys.slice(0,count):
			end = end.lerp(Vector2(160,94),1.0-third)
		line(start,end,MINT,3)
		piece(end,1.45,"flower" if bad and j==1 else "leaf")
	if not bad:
		root_line(Vector2(160,100),Vector2(236,44),third)
	finish = Vector2(161,82) if bad else Vector2(238,42)


func itinerary():
	runway()
	rect(51,26,202,94,Color(INK,0.82))
	var start := at(149,90)
	var destinations := [at(73,90),at(149,42),at(227,90)]
	hero = jump(at(33),start,first,19)
	for j in 3:
		var q: Vector2 = destinations[j]
		line(start,q,c[5],4)
		border(q,38,30)
		icon(["wheel","leaf","bell"][j],q,1.8)
		if second>j*0.49 and not bad:
			pulse(destinations[keys[j]],clock)
	var left: Vector2 = destinations[0]
	var right: Vector2 = destinations[2]
	if t>0.31:
		hero = follow([start,left,start,right,start] if bad else [start,right,start,left,start],second)
		hero = hero.lerp(destinations[1],third)
	if settled>0 and not bad:
		gate(264,settled)
		trace(destinations[1],at(261,73),settled,9)
	finish = left if bad else at(262,81)

## The return • The word for silence
func homecoming():
	runway()
	var y := 62-27*r4*(0 if bad else 1)
	rect(96,y-18,109,66,c[4])
	arrows(at(150,y),3,mini(2,int(3*r1)),r2>0.53)
	if r2>0:
		icon("wheel",at(108,y),1.2)
	hero.x += r1*116
	if r3>0:
		var path := [at(148),at(74),at(148),at(219),at(148),at(148,95)]
		if bad:
			path = [at(148),at(148,95),at(148),at(74),at(148),at(219)]
		hero = follow(path,r3,14)
	for i in 3:
		root_line(at(83+i*67,119),at(149,79),r4)
	if not bad:
		hero.x += r5*96
		border(at(245,73),53,45,MINT)
		icon("book",at(245,72),1.8)
	masked = r1>0 and r2<0.7
	finish = at(146,78) if bad else at(243,68)
