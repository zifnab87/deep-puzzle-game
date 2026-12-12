extends SceneTree
const Factory = preload("res://factory.gd")
const C = preload("res://contracts.gd")
const Fixtures = preload("res://tests/plans.gd")
var failures := 0

func check(ok:bool,what:String):
	if not ok:
		failures += 1
		print("FAIL ",what)

func _initialize():
	for id in C.FREE:
		var mill := Factory.new(id)
		for m in Fixtures.BLUEPRINTS[id][0]:
			check(mill.place(m[0],m[1]),"place")
			for j in m[2]: check(mill.adjust(m[0]),"turn")
		for pair in Fixtures.BLUEPRINTS[id][1]:
			check(mill.connect_cells(pair[0],pair[1]),"connect")
		var replay = mill.forecast()
		while mill.busy: mill.step()
		print(id+1," ",C.LEVELS[id][0],"  ticks ",mill.tick,"  ",mill.shipped if id<11 else [mill.scores,mill.replies])
		check(mill.won and replay.won,"verified recipe %d"%id)
		check(replay.shipped==mill.shipped and replay.rounds==mill.rounds,"replay")
		if id==9: check(absf(mill.shipped[-1]-34.0/21)<0.0000001,"ratio")
		if id==10: check(absf(mill.shipped[-1]-2.976046176)<0.0000001,"pi approximation")
		if id==17: check(mill.scores[0]==59,"tournament")
	for id in [15,16]:
		for p in 7:
			var mill := Factory.new(id)
			mill.restore(Fixtures.BLUEPRINTS[id])
			mill.param[14] = p
			while mill.busy: mill.step()
			check(mill.won==(p==(1 if id==15 else 5)),"maximin")
	var m := Factory.new(6)
	m.restore(Fixtures.BLUEPRINTS[6])
	m.param[26] = 0
	while m.busy: m.step()
	check(not m.won and m.shipped[m.failed]==25,"composite leak")
	m = Factory.new(11)
	m.restore(Fixtures.BLUEPRINTS[11])
	m.param[14] = 0
	while m.busy: m.step()
	check(not m.won and m.rounds[0][4]==1,"deviation test")
	m = Factory.new(18)
	m.place(23,"shift")
	m.place(26,"inverse")
	m.adjust(23)
	m.connect_cells(20,23)
	m.connect_cells(23,26)
	check(not m.connect_cells(20,26),"full port")
	while m.busy: m.step()
	check(m.fault==26 and m.error!="","division guard")
	# Inserting a machine upstream of one Combine pin must keep the A/B order.
	m = Factory.new(18)
	m.place(26,"mix")
	m.place(46,"mine")
	m.connect_cells(20,26)
	m.connect_cells(46,26)
	check(m.place(23,"scale"),"insert scale on A")
	check(m.links[m.incoming[26][0]].a==23 and m.links[m.incoming[26][1]].a==46,"keep pin order")
	var replay = m.forecast()
	check(replay.sample[23]==[2.0,4.0,6.0,8.0,10.0] and replay.sample[26][0]==3.0,"splice preview")
	check(replay.blueprint()==m.blueprint(),"save spliced belt")
	check(not m.connect_cells(20,26,true,true) and m.blueprint()==replay.blueprint(),"protect two inputs")
	m = Factory.new(11)
	m.restore(Fixtures.BLUEPRINTS[11])
	var wired := m.blueprint()
	check(not m.place(17,"plan") and m.blueprint()==wired,"protect policy output")
	print("Simulation checks | failures = ",failures)
	quit(1 if failures>0 else 0)
