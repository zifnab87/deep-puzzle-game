@tool
extends "res://art/performer.gd"
## A Pocket of Down • Exchange your gravity with anything that has a white arrow.

func mark(p: Vector2, d: Vector2):
	var q := p+d*8
	circle(p,11,Color(INK,0.82))
	line(p-d*6,q,PAPER,2)
	line(q,q-5*d+4*d.orthogonal(),PAPER,2)
	line(q,q-5*d-4*d.orthogonal(),PAPER,2)

func act():
	runway()
	ledge(0,0,300,35)
	var x := 97 if room==0 else 158
	var fruit := at(x,48)
	var block := at(115,49)
	var exchange := first if room==0 else second
	if room<2:
		var turn := 0.0 if bad and room==0 else exchange
		var duck := room==1 and not bad
		block.y += turn*55 if duck else 0
		fruit.y += turn*60 if not duck else 0
		if room==1:
			plate(115,turn if duck else 0.0)
			gate(206,turn if duck else 0.0)
			rect(199,35,15,34*(1-turn if duck else 1),c[5])
			stone(block)
			mark(block+Vector2(-24,0),Vector2.DOWN if duck and turn>0.24 else Vector2.UP)
		piece(fruit,1.9,"fruit")
		mark(fruit+Vector2(22,0),Vector2.DOWN if not duck and turn>0.24 else Vector2.UP)
		hero.x += first*28+second*32+third*(92 if bad else 158)
		hero.y -= 85*turn
		if bad and room==0:
			hero.y -= 36*4*first*(1-first)
		tilt = PI*turn
		if exchange>0 and exchange<1 and turn>0:
			trace(hero-Vector2(0,8),block if duck else fruit,exchange,8)
		icon("door",at(256,47),1.9,Color.WHITE,PI)
		finish = at(199,50) if bad else at(255,47)
		return
	var cart := at(72,73+34*first)
	piece(cart,2,"box")
	mark(cart-Vector2(23,0),Vector2.RIGHT if t<0.14 or (bad and room==2) else Vector2.DOWN)
	if room==2:
		var bend := 0.0 if bad else third
		stream(at(171,36),at(171,78))
		stream(at(171,78),at(171+100*bend,120-42*bend))
		mark(at(190,55),Vector2.RIGHT if bend>0.3 else Vector2.DOWN)
		piece(at(277,78),2.6,"pot",PI/2)
		hero.x += 78*first+second*(63 if not bad else 0)
		tilt = -PI/2*second*(1-third) if not bad else 0
		hero.y -= 14*second*(1-third)
		finish = at(171,110) if bad else at(271,78)
		return
	var last := room==4
	var launch := u(0.13,0.43)
	var fail_turn := bad and not last
	var climb := u(0.35,0.64)
	var drop := u(0.67,0.81)
	ledge(0,62,129,10)
	slab(at(206,84 if not last else 117),63)
	fruit = at(140+120*climb,46)
	piece(fruit,1.7,"fruit")
	mark(fruit+Vector2(21,0),Vector2.UP if climb<0.2 else Vector2.RIGHT)
	hero.x = 37+(48 if fail_turn else 119)*launch+climb*(0 if fail_turn else 47)
	hero.y = 120-(46 if fail_turn else 84)*climb+drop*(0 if fail_turn else 79 if last and not bad else 48)
	tilt = -PI/2*(launch+climb)*(1-drop)
	if last:
		for pos in [at(136,102),at(185,49),at(204,93)]:
			hoop(pos,13,MINT)
		hero.x += (drop if bad else u(0.81,0.95))*61
		tilt -= PI/2*(drop if bad else u(0.81,0.95))
		piece(at(267,101),2.3,"rune")
	else:
		glint(at(203,73),3,GOLD)
	if not fail_turn:
		trace(at(38,113),at(204,49),climb,0)
	finish = hero+Vector2(0,-16)

## The return • The fourth fruit
func homecoming():
	runway()
	ledge(0,0,300,35)
	var right := r1 if not bad else 0.0
	var pear := at(92+145*right*r3,48)
	piece(at(29,91),2,"box")
	border(at(46,76),66,77)
	stone(at(203,103-r4*58),2.6)
	mark(at(30,64),Vector2.DOWN if right>0 else Vector2.RIGHT)
	piece(pear,2.1,"fruit")
	mark(pear+at(0,22),Vector2.UP if r3<0.5 or bad else Vector2.RIGHT)
	hero = at(24+40*r1+53*r2+35*r3,120-75*r3+74*r5)
	tilt = -PI/2*(right+r3)*(1-r4)
	if r2>0.1 and r3<0.3:
		mark(hero-at(0,26),Vector2.RIGHT if not bad else Vector2.DOWN)
	plate(152,r5)
	rect(250,35,6,40,c[5])
	if not bad and r5>0.1:
		piece(at(263,88),2.8,"wheel",r5*3)
		glow(pear,26,GOLD)
	finish = pear
