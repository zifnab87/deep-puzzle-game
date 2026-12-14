extends SceneTree
const Data = preload("res://fieldbook/catalogue.gd")
const Garden = preload("res://game/garden.gd")

func _initialize():
	var items = Data.read()
	var failures = 0
	var count = 0
	var steps = 0
	if items.size()!=51:
		quit(1)
		return
	failures += counterexamples(items)
	for id in items.size():
		for trial in 6:
			var level = Data.build(items,id,trial)
			var g = Garden.new(level)
			var initial = g.s.duplicate(true)
			if trial>=3 and level.ids[0]==level.ids[1]: failures += 1
			var failed = false
			var played = ""
			for k in level.route:
				played += k
				if not g.step(k):
					failed = true
					break
				steps += 1
				if not g.inside(g.h):
					failed = true
					break
			if not g.won() or failed:
				print("FAIL ",id+1,".",trial+1," ",level.title," ",played," H",g.h," M",g.m," ",g.feedback," ",g.s.mem)
				failures += 1
			while g.undo(): pass
			if initial!=g.s:
				print("BAD undo ",id+1,".",trial+1)
				failures += 1
			count += 1
	print(count," routes, ",steps," moves, ",failures," failures")
	quit(1 if failures or count!=306 else 0)

# These are experiments, deliberately separate from the demonstration tapes.
func counterexamples(items):
	var bad = 0
	var cases = [
		[2,1,"dRRd",Vector2i(2,3)], # The moth itself casts a shadow.
		[2,1,"dd",Vector2i(2,3)], # Closed leaves block a walker.
		[2,1,"RRRRdddd",Vector2i(2,3)],
		[2,1,"URRddRdd",Vector2i(5,3)], # valid alternate route
		[2,1,"wxsUxpRwddRRdd",Vector2i(5,2)],
		[1,1,"dddd",Vector2i(3,3)],
		[3,1,"dRRd",Vector2i(2,3)], # Wrong side of the light.
		[4,1,"dRRp",Vector2i(1,3)], # A headwind pushes back.
		[5,3,"ddRRUUpDDDDpdd",Vector2i(3,3)], # Wrong bell first.
		[12,2,"dRRUddd",Vector2i(2,3)], # Missing a third weight.
		[24,3,"URRRDpdd",Vector2i(4,3)], # Left moth on the wrong square.
		[28,1,"dddd",Vector2i(2,3)],
		[37,1,"Rpeedd",Vector2i(3,3)],
		[44,1,"xwwddssxdd",Vector2i(3,3)],
		[45,3,"RLUDdddd",Vector2i(3,3)]
	]
	for rule in cases:
		var g = Garden.new(Data.build(items,rule[0]-1,rule[1]-1))
		for k in rule[2]: g.step(k)
		if g.h!=rule[3]:
			printerr("Unexpected result ",rule," got ",g.h)
			bad += 1
	var room = Garden.new(Data.build(items,1,0))
	for k in "wxsUp": room.step(k)
	if room.s.eclipse: bad += 1
	room.step("x")
	room.step("p")
	if not room.s.eclipse: bad += 1
	room.undo()
	if room.s.eclipse: bad += 1
	print("Alternative routes, boundary conditions and wrong attempts checked.")
	return bad
