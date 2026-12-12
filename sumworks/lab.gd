extends "res://workshop_art.gd"

# These instruments run separately from the player's build. Changing a lab
# control never changes the graph, its clock, its locked inputs or progress.
var lab := false
var index_n := 5
var test_a := 0
var test_b := 0
var divisors := []

func lab_command(id:String):
	match id:
		"lab": lab = not lab
		"less": index_n = maxi(1,index_n-1)
		"more": index_n += 1
		"choice_a": test_a = 1-test_a
		"choice_b": test_b = 1-test_b
		"third": index_n = 20
		"half": index_n = 30
		"pi10": index_n = 10
		"pi100": index_n = 100
		"pi1000": index_n = 1000
	if id.begins_with("sieve"):
		var p := int(id.substr(5))
		if divisors.has(p): divisors.erase(p)
		else: divisors.append(p)
	elif id.begins_with("game"):
		var j := int(id.substr(4))
		test_a = j/2
		test_b = j%2
	elif id.begins_with("round"):
		index_n = int(id.substr(5))

func draw_lab(level:int,plant:F):
	buttons.clear()
	draw_rect(Rect2(0,0,1280,720),Color("061422ee"))
	frame(67,38,1146,647,BASE,BORDER)
	label(104,81,"SUMWORKS   /   LABORATORY",17,MINT,mono)
	label(104,121,C.LEVELS[level][0],29)
	btn("lab",1000,72,172,42,"Back to factory",HONEY)
	box(104,144,1066,2,BORDER)
	frame(103,173,602,455,BLACK,BORDER)
	if level in C.MIXED:
		mix_lab(level)
	elif C.strategic(level): strategy_lab(level,plant)
	elif level in [6,7]: sieve_lab()
	elif level in [8,9]: ratio_lab()
	elif level==10: pi_lab()
	else: area_lab(level)

func control_n(limit:int,tag:="n"):
	index_n = clampi(index_n,1,limit)
	if index_n>1: btn("less",743,527,64,43,"−",TEXT)
	label(890,555,tag+" = "+str(index_n),21,HONEY,mono,true)
	if index_n<limit: btn("more",975,527,64,43,"+",TEXT)
	label(742,607,"This experiment leaves your factory unchanged.",15,MUTED,regular)

func area_lab(level:int):
	control_n(12)
	var n := index_n
	var total := 0
	var form := ""
	var head := ""
	var note := ""
	var cols := n
	var rows := n
	match level:
		0:
			head = "Scale a whole row"
			form = "2 × n"
			rows = 2
			note = "Each new column needs two blocks. Increase n by one. The total is always divisible by two."
		1,4:
			head = "A staircase and its twin"
			form = "n × (n + 1) / 2"
			cols = n+1
			note = "Each mint row is one block longer than the previous row. The copper half is a rotated copy. Together they fill a rectangle."
		2:
			head = "Grow a square"
			form = "n × n"
			note = "The new gold border has n blocks along the bottom and n − 1 up the side. The difference between squares is always odd."
		3:
			head = "Multiply two streams"
			form = "n × (n + 1)"
			cols = n+1
			note = "Rows count n and columns count n + 1. Multiply width by height. Cutting the rectangle along its stairs makes two triangular numbers."
		5:
			head = "Two roots"
			form = "(n − 1) × (n − 2)"
			rows = n-1
			cols = maxi(0,n-2)
			note = "At n = 1 or n = 2 a factor vanishes. After those two roots the rectangle grows. Try the expanded form n² − 3n + 2."
		_:
			head = "Build a square"
			form = "n × n"
			note = "A square can be made from repeated addition or by adding odd numbers. Can your two docks agree using different machines?"
	var step := mini(45,floori(337.0/n))
	var left := 404-cols*step*0.5
	var top := 386-rows*step*0.5
	for y in rows:
		for x in cols:
			var shade := MINT
			if level in [1,4] and x>y: shade = PEACH
			elif x==cols-1 or (y==rows-1 and level!=0 and not level in [1,4]): shade = HONEY
			if not level in [1,4] or x<=y: total+=1
			box(left+x*step,top+y*step,step-3,step-3,shade.darkened(0.35))
			box(left+x*step,top+y*step,step-3,step-7,shade)
	if not cols: label(405,390,"One factor is zero",23,MUTED,heavy,true)
	label(404,596,("%d blocks per staircase"%total if level in [1,4] else "%d blocks"%total),21,TEXT,mono,true)
	label(743,218,head,25,TEXT)
	label(743,275,form+" = "+str(total),21,HONEY,mono)
	para(743,333,note,409,19,MUTED,7)

func sieve_lab():
	var kept := []
	for i in range(2,51):
		var x := 150+74*((i-2)%7)
		var y := 205+53*floori((i-2)/7.0)
		var keep := true
		for prime in divisors:
			if i!=prime and i%prime==0: keep = false
		if keep: kept.append(i)
		frame(x,y,63,43,PANEL if keep else BASE,MINT if i in divisors else BORDER)
		label(x+31,y+29,str(i),21,TEXT if keep else STEEL,mono,true)
		if not keep: pix_line(Vector2(x+10,y+34),Vector2(x+53,y+8),2,ROSE)
	label(404,603,"%d survivors"%kept.size(),19,MINT,mono,true)
	label(742,216,"Cross out multiples",25)
	para(742,267,"Switch each sieve on or off. Keep the divisor itself. Watch what happens to 25 and 49 when only the first two sieves run.",402,18,MUTED,6)
	for i in 4:
		var prime:int = [2,3,5,7][i]
		btn("sieve"+str(prime),743+100*i,386,87,43,"÷ "+str(prime),TEXT,prime in divisors)
	para(742,478,"Every composite through 50 has a prime divisor at most 7. When all four run, the survivors are exactly the primes in this range.",403,18,TEXT,6)

func ratio_lab():
	control_n(12)
	var a := 1
	var b := 1
	var vals := []
	for i in 12:
		vals.append(float(b)/a)
		if i<index_n-1:
			var next := a+b
			a = b
			b = next
	plot(vals,index_n,1.618034,0.9,2.1,"Golden ratio")
	label(743,218,"Remember two values",25)
	label(743,265,"%d + %d = %d"%[a,b,a+b],22,MINT,mono)
	label(743,313,"%d / %d = %.6f"%[b,a,float(b)/a],21,HONEY,mono)
	para(743,370,"Push the pair forward one step. The previous second value becomes the new first. The ratio swings around 1.618034 and closes in.",398,18,MUTED,6)

func plot(values:Array,num:int,guide:float,low:float,high:float,legend:String):
	var prev := Vector2.ZERO
	var step := 498.0/(values.size()-1)
	for i in 7: box(152,231+i*49,504,1,PANEL)
	var guide_y := 532-300*(guide-low)/(high-low)
	for i in 32: box(152+16*i,guide_y,9,2,PEACH)
	for i in values.size():
		var p := Vector2(155+i*step,532-300*(values[i]-low)/(high-low))
		if i>0: pix_line(prev,p,3,MINT if i<num else BORDER)
		box(p.x-4,p.y-4,9,9,HONEY if i==num-1 else MINT if i<num else BORDER)
		prev = p
	label(405,589,legend+"   =   %.6f"%guide,18,PEACH,mono,true)

func pi_lab():
	index_n = clampi(index_n,1,1000)
	var vals := []
	var total := 0.0
	var selected := 0.0
	for i in maxi(index_n,20):
		total += (4.0 if i%2==0 else -4.0)/(2*i+1)
		if i<20: vals.append(total)
		if i==index_n-1: selected = total
	plot(vals,mini(index_n,20),PI,2.52,4.1,"First 20 terms    /    pi")
	label(743,211,"Approach a circle",25)
	label(743,260,"4 − 4/3 + 4/5 − 4/7 + …",22,MINT,mono)
	label(743,310,"%.8f"%selected,25,TEXT,mono)
	label(743,343,"Error   %.8f"%absf(selected-PI),18,HONEY,mono)
	para(743,387,"The estimates alternate around pi. Try a thousand terms. Even then a small error remains.",407,17,MUTED,5)
	for j in 3:
		var count:int = [10,100,1000][j]
		btn("pi"+str(count),744+j*124,461,110,38,str(count),MINT)
	control_n(1000,"Terms")

func mix_lab(level:int):
	index_n = clampi(index_n,0,60)
	var p := index_n/60.0
	var factor := 2.0 if level==16 else 1.0
	var m := C.matrix(level)
	var lines := [[],[]]
	for j in 2:
		for i in 61:
			var q := i/60.0
			lines[j].append(q*m[j][0]+(1-q)*m[2+j][0])
	for j in 7: box(144,229+49*j,516,1,PANEL)
	for j in 2:
		var col := MINT if j==0 else ROSE
		var prev := Vector2.ZERO
		for i in 61:
			var spot := Vector2(157+i*8,528-294*(lines[j][i]+1)/(factor+1))
			if i>0: pix_line(prev,spot,3,col)
			if i==index_n:
				box(spot.x-6,spot.y-6,12,12,HONEY)
			prev = spot
	box(157+index_n*8,223,2,312,HONEY)
	label(151,562,"0%",16,MUTED,mono)
	label(628,562,"100%",16,MUTED,mono)
	label(404,599,"Probability of Left",18,TEXT,heavy,true)
	label(742,213,"Raise the lower payoff",25)
	label(742,260,"vs Left    %+.4f"%lines[0][index_n],20,MINT,mono)
	label(742,291,"vs Right   %+.4f"%lines[1][index_n],20,ROSE,mono)
	label(742,333,"Guarantee  %+.4f"%minf(lines[0][index_n],lines[1][index_n]),22,HONEY,mono)
	para(742,389,"Your rival can choose the worse line for you. Move the gold cursor to maximize the lower line.",412,18,MUTED)
	btn("third",743,470,113,41,"One third")
	btn("half",870,470,105,41,"Half")
	if index_n>0: btn("less",743,548,62,43,"−")
	if index_n<60: btn("more",1026,548,62,43,"+")
	label(915,576,"p = %.2f%%"%(100*p),20,HONEY,mono,true)

func strategy_lab(level:int,plant:F):
	var m := C.matrix(level)
	var names := C.choices(level)
	var pair:Array = m[2*test_a+test_b]
	var gain_a:int = m[(1-test_a)*2+test_b][0]-pair[0]
	var gain_b:int = m[2*test_a+1-test_b][1]-pair[1]
	label(394,226,"Select an outcome",21,TEXT,heavy,true)
	for j in 2:
		label(359+j*181,272,names[j],18,ROSE,heavy,true)
		label(144,349+118*j,names[j],19,MINT)
		for k in 2:
			var id := 2*j+k
			var x := 274+181*k
			var y := 288+j*118
			var r := Rect2(x,y,166,103)
			buttons["game"+str(id)] = r
			var hot := r.has_point(pointer) or (test_a==j and test_b==k)
			frame(x,y,166,103,PANEL,HONEY if hot else BORDER)
			label(x+46,y+62,str(m[id][0]),29,MINT,mono,true)
			label(x+83,y+62,"/",22,MUTED,mono,true)
			label(x+120,y+62,str(m[id][1]),29,ROSE,mono,true)
	label(404,583,"Mill A picks a row. Mill B picks a column.",17,TEXT,regular,true)
	label(742,218,"Switch one mill",25)
	label(742,267,"A alone would gain   %+d"%gain_a,20,MINT,mono)
	label(742,299,"B alone would gain   %+d"%gain_b,20,ROSE,mono)
	btn("choice_a",742,333,178,42,"Switch A")
	btn("choice_b",937,333,178,42,"Switch B")
	var stable := maxi(gain_a,gain_b)<=0
	para(742,419,"Neither player gains by switching alone. This is a pure Nash equilibrium." if stable else "A profitable switch exists. This pair is not a one-round Nash equilibrium.",403,18,HONEY)
	if plant.rounds.is_empty():
		para(742,533,"Once your mills run, replay their actual round decisions here.",404,17,MUTED)
		return
	index_n = clampi(index_n,1,plant.rounds.size())
	var r:Array = plant.rounds[index_n-1]
	label(742,522,"Your round %d   /   %s + %s"%[index_n,names[r[0]],names[r[1]]],17,TEXT,heavy,false,420)
	if index_n>1: btn("round"+str(index_n-1),742,556,95,41,"Earlier")
	btn("game"+str(2*r[0]+r[1]),851,556,147,41,"Load round")
	if index_n<plant.rounds.size(): btn("round"+str(index_n+1),1011,556,98,41,"Later")
