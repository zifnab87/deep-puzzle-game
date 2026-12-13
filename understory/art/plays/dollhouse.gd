@tool
extends "res://art/performer.gd"
## A Smaller Inside • Anything that enters the model appears inside the real house.

func house(p: Vector2, scale_by: float, stripes: int):
	var width := 44*scale_by
	var height := 49*scale_by
	rect(p.x-width/2,p.y-height,width,height,c[5])
	for i in 7:
		rect(p.x-(width/2+6)*(1-i/7.0),p.y-height-i*3*scale_by,(width+12)*(1-i/7.0),4*scale_by,Color("be6459"))
	for j in stripes:
		rect(p.x-width/2,p.y-height+j*5*scale_by,width,2,GOLD)
	icon("door",p-at(0,18*scale_by),3.7*scale_by)
	glow(p-at(0,16*scale_by),28*scale_by,MINT)

func act():
	platform(0,126)
	platform(186,304)
	water(139)
	var small := at(88)
	var big := at(236)
	hero.x += first*28
	reach = t>0.15 and t<0.82
	if room<3:
		house(small,0.5,1)
		house(big,1.1,1)
		if room==0:
			var parcel := at(57,114).lerp(at(88,114),second)
			if bad:
				parcel = jump(at(54,107),at(161,145),second,33)
			if t>0.58 and not bad:
				parcel = jump(at(238,99),at(202,107),third,14)
			piece(parcel,0.94 if t<0.58 or bad else 2.7,"box")
			plate(204,0 if bad else third)
			slab(at(156,149-29*third if not bad else 149),63)
		if room==1:
			slab(at(156),63)
			hero.x += first*147
			hero.x -= 164*third
			icon("nest",at(42,112),1.6)
			var mouse := at(281,100).lerp(at(235,101),second)
			if t>0.56 and not bad:
				mouse = at(88-41*third,110)
			piece(mouse,1.3 if third>0 or t>0.56 else 3.5,"mouse")
			piece(at(241,100) if not bad else at(93,107),1.6,"fruit")
		if room==2:
			piece(at(26,107),2,"lamp")
			beam(at(28,108),at(88,108),second)
			if not bad:
				beam(at(241,96),at(287,96),second)
				house(at(195,120),0.44*third+0.03,2)
			piece(at(283,95),1.6,"prism")
	elif room==3:
		house(at(71),0.4,1)
		house(at(140),1.1,1)
		var little := at(181-40*second if not bad else 101,120)
		house(little,0.48,2)
		house(at(258),1.35,2)
		var f := clampf((t-0.64)/0.28,0,1)
		var block := at(56,112)
		if f>0.25:
			block = at(147,103)
		if f>0.56 and not bad:
			block = at(203,97)
		piece(block,0.84 if f<0.25 else 2.5 if bad or f<=0.56 else 5.0,"box")
	else:
		house(at(87+first*34,127),0.43,1)
		house(at(212,117),0.84,1)
		house(at(279-second*21,117),0.84,2)
		house(at(120,49),0.4,2)
		piece(at(121,79),3.4,"wheel",third*6+settled*3 if not bad else third*2)
		var f := (t-0.61)*8.0
		if f>0 and (not bad or f<1.0):
			var phase := fposmod(f,1)
			var bead := at(121,41+135*phase) if phase<0.56 else at(212+116*(phase-0.56),96)
			piece(bead,1 if phase<0.56 else 2.3,"drop")
			trace(at(224,98),at(256,98),phase)
	finish = at(104 if bad else 217,71)

## The return • The house nobody built
func homecoming():
	platform(0,122)
	platform(182,301)
	water(143)
	house(at(89),0.49,1)
	house(at(235),1.1,1)
	piece(at(72+137*r1,103),1.2+r1,"box")
	var mirror := at(221-121*r2,88+44*r2)
	piece(mirror,2.3-r2,"mirror",0.6)
	piece(at(17,66),1.7,"sun")
	beam(at(17,66),at(89,112),r3)
	beam(at(233,94),mirror,r3)
	house(at(144,133),0.46,2)
	beam(mirror,at(157 if bad else 99,122),r4)
	if not bad and r5>0:
		pulse(mirror,clock)
		icon("door",at(97,134),1.8)
	hero.x += 38*r1+31*r3
	hero.y += r5*(0 if bad else 23)
	reach = r3>0
	finish = mirror
