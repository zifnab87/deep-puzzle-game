@tool
extends "res://art/performer.gd"
## The Office of Names • Trade two labels. The world obeys the labels, even on you.

func tag(p: Vector2, symbol: String):
	var q := p-at(0,29)
	line(p,q,PAPER)
	rect(q.x-11,q.y-10,23,20,INK)
	border(q,23,20,GOLD)
	icon(symbol,q,1.26)

func act():
	runway()
	var objects := [["key","fruit"],["fruit","stone"],["box","wayfarer"],["box","crow"],["door","rune"]]
	var pair: Array = objects[room]
	var a := at(74,103)
	var b := at(149,103)
	var change := second
	var success := 0.0 if bad else third
	hero.x += first*29+second*60
	reach = t>0.1 and t<0.7
	match room:
		0:
			rect(57,78,33,42,Color(MINT,0.24))
			border(a,37,44,MINT)
			change = 0.0 if bad else second
			hero.x += 88*third
			b.x += third*78
			gate(252,success)
		1:
			var mouse := at(237,106).lerp(hero if bad else b,second)
			mouse.x += 73*success
			piece(mouse,2,"mouse")
			hero.x -= third*56
			icon("portal",b,2.1)
			b.x += 91*success
		2:
			for i in 12:
				icon("wheel",at(113+i*14,123),1.2,Color.WHITE,third*6)
			gate(206,success)
			hero.x += success*139
			b = hero-at(0,9)
			if bad:
				b = at(206,81)
				pair[1] = "door"
		3:
			change = first
			b.x += 104*success
			gate(192,success)
			icon("nest",at(253,112),1.9)
			icon("door",at(210,59),1.6)
			tag(at(210,59).lerp(at(253,105),second if not bad else 0.0),"nest")
		4:
			rect(43,38,227,75,Color(INK,0.73))
			a = at(71,86)
			b = at(238,86)
			for i in 3:
				border(at(71+i*83,86),42,32,MINT)
			trace(a,b,second,11)
			change = third
			hero = jump(at(65),at(238),success,14)
			if bad:
				b = hero-at(0,11)
				pair[1] = "wayfarer"
	piece(a,2,pair[0])
	if pair[1]!="wayfarer":
		piece(b,2,pair[1])
	var recipient := b
	if bad and room==1:
		recipient = hero-at(0,11)
	tag(jump(a,recipient,change,21),pair[0])
	tag(jump(recipient,a,change,-12),"wayfarer" if bad and room==1 else pair[1])
	if first>0.2 and change<0.3:
		pulse(a,clock)
	finish = hero-at(0,18) if bad else b-at(0,13)

## The return • Who owns the key?
func homecoming():
	runway()
	var key_pos := at(78,100)
	var fruit := at(159,101)
	border(key_pos,64,43,MINT)
	piece(key_pos,1.6,"key")
	piece(fruit,1.7,"fruit")
	tag(key_pos.lerp(fruit,r1),"key")
	tag(fruit.lerp(key_pos,r1),"fruit")
	gate(244,r1)
	piece(at(206-84*r2,110),1.8,"mouse")
	if r3>0:
		icon("door",at(92,54),1.6)
		trace(at(247,68),at(89,52),r3,24)
	hero.x += 95*r1+86*r3
	hero.x -= r5*(0 if bad else 156)
	reach = t<0.77
	if r4>0:
		tag(hero-at(0,7),"key" if bad else "box")
	if not bad and r5>0.8:
		glow(key_pos,37,GOLD)
	finish = hero-at(0,17)
