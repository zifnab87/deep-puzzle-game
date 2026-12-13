@tool
extends "res://art/performer.gd"
## The Last Landing • Guide one moth. Whatever it lands on changes what it carries.

func act():
	match room:
		0: night_watch()
		1: beacon()
		2: pollen()
		3: keeper()
		4: handprint()

func night_watch():
	runway()
	rect(67,35,194,85,Color(INK,0.77))
	piece(Vector2(214,83),2.6,"nest")
	for i in 12:
		var p := Vector2(158+i*7,119)
		line(p,p+Vector2(-6+i%4,-4-i%5),GOLD)
	hero.x += first*(154 if bad else 93)
	tucked = not bad and first>0.7
	reach = not bad and third>0.23
	var count := 1 if bad else int(second*2.99)+1
	for j in 3:
		circle(Vector2(202+12*j,51),4,MINT if j<count else c[4])
	if bad and first>0.61:
		pulse(hero,clock,CORAL)
		icon("moth",Vector2(214,76),0.9)
	else:
		moth(jump(Vector2(214,73),Vector2(135,104),third,29))
	finish = Vector2(216,67) if bad else Vector2(149,99)

func beacon():
	runway()
	var lamp := Vector2(53,76)
	var hand := Vector2(146,106)
	var blink := (t>0.34 and t<0.4 or t>0.49 and t<0.55) and not bad
	var rest := Vector2(242,51)+Vector2(cos(clock*2)*18,sin(clock*2)*10)
	piece(lamp,2.6,"lamp")
	line(Vector2(145,0),hand,PAPER)
	hero.x += first*104
	reach = first>0.7
	beam(lamp,Vector2(145,76))
	if blink:
		piece(Vector2(145,78),2.6,"flag")
	else:
		beam(Vector2(145,76),Vector2(278,76))
	var p := jump(rest,hand,0 if bad else third,13)
	if not bad and (t>0.57 and t<0.62 or t>0.66 and t<0.71):
		glow(p,35,GOLD)
		glint(p,6,GOLD)
	moth(p)
	finish = Vector2(210,79) if bad else hand-Vector2(0,13)

func pollen():
	platform(0,99)
	platform(193,300)
	water(141)
	var donor := Vector2(56,91)
	var host := Vector2(240,93)
	for p in [donor,host]:
		line(p,Vector2(p.x,120),MINT,3)
		icon("flower",p,2)
	for j in 3:
		rect(46+j*7,85,3,13,GOLD)
	hero = Vector2(85-16*first,120)
	look = -1 if second==0 else 1
	reach = t>0.1 and t<0.72
	hero = jump(hero,Vector2(218,120),second,54)
	var insect := Vector2(136,58).lerp(donor-Vector2(0,9),first if not bad else 0.0)
	insect = jump(insect,host-Vector2(0,19),second,27)
	insect.y += 14*third
	moth(insect,t>0.19 and t<0.79 and not bad)
	if third>0.25 and not bad:
		root_line(host,Vector2(271,35),third)
	finish = host if bad else Vector2(273,32)

func keeper():
	platform(0,106)
	platform(194,302)
	water(142)
	var spark := Vector2(79,106)
	var wick := Vector2(232,85)
	var jet := Vector2(156,69)
	hero.x += first*34
	reach = t>0.18 and t<0.72
	hero = jump(hero,Vector2(211,120),second,34 if bad else 83)
	stream(Vector2(154,142),jet)
	for i in 8:
		var f := fposmod(clock+i*0.13,1.0)
		var spray := jump(jet,Vector2(126 if i%2 else 183,142),f,8)
		icon("drop",spray,0.75)
	piece(spark,1.6,"fire")
	piece(wick,2.4,"lamp",PI/2)
	var insect := Vector2(29,69).lerp(spark-Vector2(0,12),first)
	insect = jump(insect,wick-Vector2(0,31),second,64 if not bad else 0)
	insect.y += third*20
	moth(insect,t>0.19 and (not bad or second<0.48))
	if bad and second>0.47:
		burst(jet,third)
	elif not bad:
		beam(wick,Vector2(299,54),third)
	finish = jet if bad else wick


func handprint():
	runway()
	rect(152,55,11,65,Color(MINT,0.5))
	for j in 4:
		line(at(152,70+j*12),at(163,64+j*12),PAPER)
	var ink := at(63,103)
	var sign := at(169,94)
	piece(ink,2.1,"jar")
	icon("rune",sign,2.1,Color(INK,0.7))
	hero.x += first*48+second*60
	look = -1 if second==0 else 1
	reach = t>0.22 and (bad or third>0)
	var insect := jump(at(98,56),ink-at(0,11),first,10)
	insect = jump(insect,at(137,103) if bad else at(206,65),second,57)
	insect = jump(insect,sign,third,65 if bad else 6)
	moth(insect,t>0.19 and (not bad or second<0.7))
	if not bad and third>0.7:
		icon("rune",sign,2)
		trace(sign,at(257,76),third,29)
	if bad and second>0.8:
		icon("rune",at(141,105),1.2)
	gate(260,third if not bad else 0)
	finish = sign

## The return • The unread letter
func homecoming():
	runway()
	rect(75,38,151,82,Color(INK,0.6))
	rect(192,55,7,65,Color(MINT,0.53))
	piece(at(221,99),2.1,"nest")
	piece(at(111,108),1.6,"fire")
	piece(at(57,107),1.9,"flower")
	var paper := at(207,66)
	piece(paper,2.1,"book")
	stream(at(153,120),at(153,81),r3)
	var insect := jump(at(221,88),at(111,94),r2,62)
	insect = jump(insect,paper,r3,51)
	if not bad:
		insect = jump(insect,at(57,99),r4,53)
		insect = jump(insect,paper,r5,58)
	moth(insect,t>0.34 and t<0.58 or r4>0.9 and not bad)
	if r3>0.6:
		glow(paper,34,CORAL)
	if not bad and r5>0.8:
		arrows(at(246,41),3,2)
	hero.x += 60*r1+88*r3
	reach = r3>0
	tucked = r1>0.35 and r2<0.14
	finish = paper
