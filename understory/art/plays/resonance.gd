@tool
extends "res://art/performer.gd"
## The Held Note • Sustain a sound to suspend everything tuned to it.

func act():
	match room:
		0: rainhold()
		1: wheel()
		2: sieve()
		3: impact()
		4: choir()

func rainhold():
	ledges()
	water(139)
	var bell := Vector2(63,65)
	chime(bell,u(0.13,0.17)*(1-first*0.35))
	hero = jump(Vector2(24,120),Vector2(69,120),first,33)
	var held := t>0.20 and (not bad or t<0.585)
	for i in 3:
		var step := Vector2(105+i*40,106-i*14)
		var p := step
		if t<0.20:
			p.y -= 300*(0.2-t)
		if bad:
			p.y += 78*pow(u(0.585,0.82),2)
		if p.y<140:
			piece(p+Vector2(0,6),1.45,"drop")
			if held:
				rect(p.x-13,p.y,26,2,MINT)
				rect(p.x-10,p.y+2,20,2,c[5])
				hoop(p,11,Color(MINT,0.40))
	var path := [Vector2(69,120),Vector2(105,106),Vector2(145,92),Vector2(185,78),Vector2(231,65)]
	if t>0.37:
		var f := clampf((t-0.38)/0.53,0,1)*4
		var j := mini(3,int(f))
		hero = jump(path[j],path[j+1],f-j,18)
	if held:
		pulse(hero-Vector2(0,11),clock*0.48)
	if bad and t>0.585:
		hero = jump(Vector2(129,84),Vector2(150,145),u(0.585,0.8),6)
		finish = Vector2(150,126)
	else:
		finish = Vector2(245,51)


func wheel():
	platform(0,82)
	platform(218,301)
	var hub := at(149,108)
	var degree := (t-0.45)*5.8
	if t>0.45 or bad and t>0.31:
		degree = -0.8 if bad else 0
	piece(hub,5.9,"wheel",degree)
	for i in 8:
		var dir := Vector2.from_angle(degree+PI*i/4)
		var end := hub+dir*(70 if i%4==0 else 31)
		line(hub,end,GOLD,4)
		circle(end,5,MINT)
	hero = jump(at(33),at(143,102),minf(first*2,1.0),41)
	hero = jump(hero,at(70),maxf(first*2-1,0),23)
	if t>0.32:
		pulse(hub,clock)
	hero = follow([hero,at(148,100),at(247) if not bad else at(206,147)],third,26)
	finish = hero-Vector2(0,24)

func fork(p: Vector2, high: bool):
	line(p,p+Vector2(0,23),GOLD,3)
	for edge in [-6,6]:
		line(p+Vector2(edge,-14),p,GOLD,2)
	hoop(p,13,MINT)
	if high:
		hoop(p,9,MINT)

func sieve():
	ledges()
	fork(at(52,104),false)
	fork(at(85,77),true)
	hero = jump(at(24),at(78,100) if not bad else at(45),first,29)
	var ice := at(147,39+second*46+(third*56 if bad else 0.0))
	stream(at(168,25),at(169,137 if not bad else 71))
	piece(ice,2,"ice")
	if second>0.25:
		pulse(at(169,71) if bad else ice,clock)
	root_line(at(219,136),at(224,63),0 if bad else second)
	piece(at(223,58),2,"seed" if bad or second<0.7 else "flower")
	hero = follow([hero,ice-at(0,10),at(248,65)],third,25) if not bad else jump(hero,at(161,140),third,29)
	finish = at(164,132) if bad else at(245,44)

func impact():
	runway()
	fork(at(69,91),false)
	hero.x += first*60
	var bell := at(177+49*sin((t-0.78)*9),102)
	var drop := u(0.78,1.0) if bad else u(0.64,0.82)
	var rock := at(177,29+27*second+(67 if bad else 39)*drop)
	stone(rock,2.4)
	if second>0.5 and drop<0.03:
		pulse(rock,clock)
	for i in 3:
		rect(148+20*i,57,9,2,PAPER)
	chime(bell,0.0 if bad else u(0.77,0.88))
	finish = bell if not bad else rock

func choir():
	ledges()
	var water_step := at(120,98+64*third if bad else 98)
	var ice_step := at(172,77)
	hero.x += first*31
	look = -1 if second<0.3 else 1
	piece(at(22,79),2.6,"shell")
	fork(at(75,90),true)
	if first>0.45 and (second<0.7 or not bad):
		pulse(at(22,79),clock)
		trace(at(28,78),water_step,second,23)
	piece(water_step,2,"drop")
	piece(ice_step,2,"ice")
	if second>0.5:
		pulse(ice_step,clock)
	hero = follow([hero,water_step-at(0,9),ice_step-at(0,10),at(243,65)],third,18) if not bad else jump(hero,at(127,149),third,23)
	finish = at(132,130) if bad else at(248,52)

## The return • A silent third voice
func homecoming():
	ledge(0,93,76,15)
	platform(216,301,HIGH)
	water(147)
	chime(at(57,46),r1)
	piece(at(161,81),1.8,"shell")
	var step := at(135,85+r3*(61 if bad else 29))
	var crystal := at(86,50+77*r4)
	piece(at(101,86),1.8,"drop")
	piece(step,2.1,"drop")
	piece(crystal,1.9,"ice")
	slab(at(31,134),56)
	rect(115,114,52,2,PAPER)
	hero = jump(at(29,93),at(101,77),r1,29)
	hero = jump(hero,step-at(0,8),r2,17)
	if r2>0.18:
		pulse(step,clock)
	if r4>0.19:
		pulse(crystal,clock)
	hero = follow([hero,crystal-at(0,10),at(35,134)],r5,15) if not bad else hero
	finish = step if bad else at(28,114)
