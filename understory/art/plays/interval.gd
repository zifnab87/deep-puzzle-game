@tool
extends "res://art/performer.gd"
## The Room Between Notes • Borrow a sound. Its echo depends on where you stand.

func act():
	match room:
		0: answer()
		1: shutter()
		2: rest()
		3: quiet()
		4: long_echo()

func answer():
	runway()
	var source := Vector2(62,67)
	var hand := Vector2(144,105)
	chime(source,1-second)
	for i in 3:
		rect(79+i*22,64,2,7,PAPER)
	hero.x += first*102
	if second<1:
		hoop(source,8+second*58,GOLD)
	if not bad and t>0.62 or bad and t>0.19:
		pulse(hand,clock*0.49,CORAL if bad else MINT)
		piece(hand-Vector2(0,10+(13 if bad else third*44)),1.6,"note")
	reach = third>0.1
	var p := Vector2(239,58)
	moth(jump(p,Vector2(274,43) if bad else hand,third,19))
	finish = p if bad else hand-Vector2(0,12)

func shutter():
	runway()
	var hook := Vector2(202,48)
	var swing := sin((t-0.46)*TAU/0.32)*19*u(0.1,0.37)
	var ring := u(0.45,0.49)
	var flash := u(0.52,0.61) if bad else u(0.76,0.83)
	var glass := Vector2(201+swing*(1-flash),88-35*flash*(0 if bad else 1))
	chime(Vector2(56,58))
	hero.x += first*79
	piece(Vector2(251,75),3,"sun")
	rect(182,29,39,92,c[4])
	rect(186,65,31,34,INK)
	line(hook,glass,GOLD,2)
	line(Vector2(201,51),Vector2(201,117),PAPER,2)
	piece(glass,3,"crystal")
	if first>0.28:
		pulse(hero-Vector2(0,12),clock*0.4)
	if ring>0:
		pulse(glass,clock*0.83)
		trace(hero-Vector2(0,12),glass,ring)
	if flash>0 and not bad:
		beam(Vector2(251,75),Vector2(46,75),flash)
		icon("pin",hook,1.4)
	finish = glass if bad else Vector2(50,74)


func rest():
	runway()
	rect(237,29,14,92,c[5])
	for i in 3:
		rect(90+i*44,117,6,5,PAPER)
	hero.x += first*(174 if bad else 61)
	var origin := hero-at(0,14)
	piece(at(93,78),2.1,"shell")
	var d := minf(1,u(0.39,0.84)*(2.6 if bad else 1.0))
	if t>0.38:
		var note := follow([origin,at(237,77),at(93,78)],d,12)
		piece(note,1.3,"note")
		hoop(origin,origin.distance_to(note),MINT)
		if d==1:
			pulse(at(93,78),clock,CORAL if bad else GOLD)
	gate(276,0 if bad else third)
	finish = at(93,65) if bad else at(270,71)

func quiet():
	runway()
	hero.x += first*74+third*(52 if bad else 142)
	var bell := at(hero.x+14,105)
	piece(bell,1.5,"bell",sin(clock*6)*0.27)
	if bad or second<0.7:
		pulse(bell,clock)
	for i in 100:
		var wave := sin(i*0.19-clock*4)*10
		var answer_wave := wave*second*(1 if bad else -1)
		rect(49+i*2,53+wave,2,2,GOLD)
		rect(49+i*2,53+answer_wave,2,2,MINT)
		rect(49+i*2,74+(wave+answer_wave)*0.5,2,2,PAPER)
	piece(at(190,97),2.5,"eye" if bad and third>0 else "moon")
	finish = at(194,90) if bad else at(261,100)

func long_echo():
	runway()
	hero.x += first*194-second*81
	for i in 3:
		var x := 63+i*82
		var depth := 67 if i==1 else 34
		var p := at(x,111)
		border(at(x,79),58,78,c[6])
		var amount := clampf((t-0.045-i*0.09)/0.31*67/depth,0,1)
		if amount>0:
			var q := p-at(0,depth*4*amount*(1-amount))
			trace(p,q,1)
			piece(q,1.3,"note")
			for j in 1+i%2:
				glint(at(x,83-29*j),2,MINT)
	if t>0.64:
		pulse(at(63 if bad else 145,77),clock)
	gate(265,0 if bad else third)
	finish = at(63 if bad else 265,72)

## The return • Listen to the nest
func homecoming():
	runway()
	chime(at(62,67),r1)
	hero.x += 47*r1+53*r2
	for j in 3:
		rect(90+j*42,118,6,2,PAPER)
	var nest := at(230,82-r5*(0 if bad else 31))
	piece(nest,2.4,"nest")
	piece(at(265,70),1.9,"shell")
	var bug := nest-at(0,14)
	moth(bug.lerp(hero-at(0,10),r3 if bad else 0.0))
	if r1>0:
		hoop(at(62,67),55*r2,GOLD)
	if r3>0:
		trace(hero-at(0,14),at(262,68),r3,36)
	if not bad and r4>0.3:
		pulse(at(265,68),clock)
		for j in 4:
			glow(at(207+18*j,97),17,MINT,r5)
			glint(at(207+18*j,97),2*r5,MINT)
	finish = bug if bad else at(249,87)
