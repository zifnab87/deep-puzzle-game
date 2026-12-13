@tool
extends "res://art/performer.gd"
## The Red Thread • Draw a path that works while you move.

# Routes are sampled by distance, not time. Changing a jump's height
# changes how long it takes the shuttle to reach a physical contact.
func path() -> Curve2D:
	var route := Curve2D.new()
	route.bake_interval = 1.0
	var p := at(32,114)
	route.add_point(p)
	var segments: Array = []
	match room:
		0: segments = [[90,0 if bad else 66],[157,0]]
		1: segments = [[178,0 if bad else 74]]
		2: segments = [[110,0 if bad else 44],[189,0]]
		3: segments = [[166,0 if bad else 65],[62,0],[181,50]]
		4: segments = [[132,0]] if bad else [[132,0],[32,56]]
	for part in segments:
		var q := at(part[0],114)
		for j in range(1,41):
			route.add_point(jump(p,q,j/40.0,part[1]))
		p = q
	return route

func act():
	runway()
	var route := path()
	var length := route.get_baked_length()
	var draw_to := length*(0.5*first+0.5*second)
	if room==0:
		# First land the jump, then walk the flat stretch past the switch.
		draw_to = (length-67.0)*first+67*second
	if room==2:
		draw_to = (length-79.0)*first+79*second
	if room==4:
		draw_to = 100*first+(length-100)*second
	if room==3:
		draw_to = route.get_closest_offset(at(166,114))*first
		draw_to += (length-route.get_closest_offset(at(166,114)))*second
	var shuttle_time := clampf((t-0.62)/0.31,0,1)
	var distance := shuttle_time*length
	if room==0:
		distance = shuttle_time*243.0
	if room==4:
		distance = shuttle_time*2.0*(257.0 if bad else length)
	var endless := room==4 and not bad
	var offset := fposmod(distance,length) if endless else minf(length,distance)
	var brass := route.sample_baked(offset)
	var last := route.sample_baked(length)
	var tip := route.sample_baked(draw_to)
	var p := route.sample_baked(0)
	for i in range(1,ceili(draw_to)+1,2):
		var q := route.sample_baked(minf(i+1,draw_to))
		cord(p,q)
		p = q
	icon("pin",at(32,116),1.2)
	glint(at(32,111),2,PAPER)
	icon("pin",last,1.3)
	hero = tip+Vector2(0,6)
	look = -1 if route.sample_baked(maxf(draw_to-4,0)).x>tip.x else 1
	var opened := 0.0
	var stop := 211.0
	var arrival := 0.69
	match room:
		0:
			opened = 1-smoothstep(15,24,absf(brass.x-114))
			plate(114,opened)
			arrival = 0.714
			line(at(114,127),at(226,127),c[5],3)
			if opened>0.1:
				line(at(114,127),at(226,127),MINT,2)
				glow(at(226,116),26,MINT,opened)
			circle(at(114,127),3,GOLD)
		1:
			for i in 2:
				var pos := [at(58,71),at(138,55)][i] as Vector2
				var lit := offset>=route.get_closest_offset(pos) and not bad
				beam(pos-Vector2(14,0),pos+Vector2(14,0),0.14 if lit else 1.0)
				icon("eye" if not lit else "moon",pos+Vector2(23,0),1.5)
				if lit and i==1:
					opened = 1
			arrival = 0.81
		2:
			var loaded := brass.x>=75 if bad else brass.x>=137
			if not bad or not loaded:
				icon("stone",at(75,113),1.45)
			if bad or not loaded:
				icon("seed",at(137,113),1.35)
			if loaded:
				piece(brass-Vector2(0,13),1.5,"stone" if bad else "seed")
			icon("pot",at(189,113),1.7)
			opened = 0.0 if bad else smoothstep(171,189,brass.x)
			root_line(at(189,115),at(204,73),opened)
			arrival = 0.96
		3:
			var early := at(112,51)
			var late := at(87,110)
			chime(early,1.0 if not bad and distance>=route.get_closest_offset(early) else 0.0)
			chime(late,1.0 if distance>=route.get_closest_offset(late) else 0.0)
			opened = 1.0 if not bad and distance>=route.get_closest_offset(late) else 0.0
			arrival = 0.67
		4:
			opened = (1-smoothstep(17,26,absf(brass.x-85))) if brass.y>100 else 0.0
			plate(85,opened)
			gate(159,opened)
			if bad:
				stop = 207
	if t>=0.62:
		look = 1
		var progress := smoothstep(0,arrival,shuttle_time)
		hero.x = lerpf(last.x,stop,progress)
		if not bad:
			hero.x += 59*smoothstep(arrival-0.05,arrival+0.13,(t-0.62)/0.31)
		if room==0:
			# The runner's timing is identical in both takes. Only the path
			# length changes. At the crossing, 173 pixels of thread have run.
			var x := last.x + 98.0*shuttle_time
			hero.x = minf(stop,x) if bad else x
		if room==4:
			# Both weights actuate on the outward leg. The return arc
			# goes high over the plate so the next pulse is one lap later.
			hero.x = 32+156*smoothstep(0,0.14,shuttle_time)+82*smoothstep(0.545,0.68,shuttle_time)
			if bad:
				hero.x = 132+51*smoothstep(0,0.2,shuttle_time)+24*shuttle_time
	gate(226,opened)
	if t>0.62 and (endless or distance<=length or room in [1,2,3]):
		glow(brass,23,GOLD)
		circle(brass,7,INK)
		circle(brass,5,GOLD)
		glint(brass,2,PAPER)
		if endless:
			pulse(brass,clock)
	finish = at(224,90) if bad else at(269,89)

## The return • The night shift
func homecoming():
	runway()
	var start := at(32,114)
	var end := at(196,114)
	var bell := at(114,47)
	var back := 0.0 if bad else 29.0
	var time := maxf(0,(t-0.605)*5.5)
	var f := fposmod(time,1)
	var point := start
	icon("pin",start,1.3)
	glint(start-at(0,6),2,PAPER)
	if r1>0:
		hoop(start,7.0*r1,MINT)
	var hits := clampi(int(time+0.69),0,2)
	if bad:
		hits = 1 if f>0.31 and f<0.76 else 0
	var lower := r5 if not bad and hits==2 else 0.0
	var contact := 1.0 if bad and absf(f-0.8)<0.05 else 0.0
	plate(114,contact,120+roundi(lower*30))
	gate(226,contact)
	for i in 81:
		var ratio := i/80.0
		if ratio*2>r2+r3:
			break
		var p := jump(start,end,ratio*2,67) if ratio<=0.5 else jump(end,start,ratio*2-1,back)
		cord(point,p)
		point = p
	hero = point+at(0,6)
	if t>0.59:
		hero = at(32+82*r4,120+lower*27)
		var shuttle := jump(start,end,f/0.61,67) if f<0.61 else jump(end,start,(f-0.61)/0.39,back)
		piece(shuttle,1.4,"coin")
	chime(bell,1 if hits>0 else 0)
	for j in 2:
		circle(at(132+9*j,43),3,MINT if hits>j else INK)
	rect(93,120,43,33*lower,INK)
	slab(at(114,120+lower*28),39)
	tucked = r5>0
	finish = at(114,102 if bad else 136)
