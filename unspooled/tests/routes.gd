extends SceneTree
const World = preload("res://world.gd")
const Walker = preload("res://walker.gd")
var errors := 0

func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		errors += 1

func _initialize():
	for side in [2,4,8,16]:
		var points := World.hilbert(side)
		var unique := {}
		for j in points.size():
			var p:Vector2i = points[j]
			check(Rect2i(0,0,side,side).has_point(p),"bounds")
			unique[p] = true
			if j: check((p-points[j-1]).length_squared()==1,"adjacent")
		check(unique.size()==side*side,"coverage")
	for id in World.ROOMS.size():
		var w := World.new(id)
		for ang in 4:
			for j in w.n*w.n:
				check(w.ranks[ang][w.orders[ang][j]]==j,"inverse")
		for bonus in [false,true]:
			var route := w.path(w.nest,false,0,0,bonus)
			var hero := Walker.new(id)
			check(not route.is_empty(),"no path %d"%id)
			for move in route:
				var previous := hero.tile
				execute(hero,move)
				if hero.tile!=move[0] or not hero.grounded() or hero.angle!=move[2] or hero.line!=move[1]:
					check(false,"%s %s at %s to %s got %s %s"%[w.name,move[3],previous,move[0],hero.tile,hero.pos])
					break
			check(hero.tile==w.arch and hero.bits==w.full and (not bonus or hero.petal),w.name+" completion")
			print("%02d "%(id+1), w.name,"   ",route.size()," moves   petal=",hero.petal)
			while not hero.memory.is_empty(): hero.rewind()
			check(hero.tile==w.nest and hero.bits==0 and not hero.line and hero.angle==0 and not hero.petal,"undo")
	var h := Walker.new(0)
	h.drop()
	for j in 145: h.step(Walker.STEP,0,false)
	check(h.grounded() and h.tile==h.room.nest,"fall recovery")
	print("Hilbert traversal, physics and both routes per room | failures = ",errors)
	quit(1 if errors>0 else 0)

func steer(h:Walker,x:float) -> float:
	var brake := h.vel.x*absf(h.vel.x)/6500.0
	var d := x-h.pos.x-brake
	return signf(d) if absf(d)>1.3 else 0.0

func approach(h:Walker,x:float):
	for j in 125:
		var axis := steer(h,x)
		h.step(Walker.STEP,axis,false)
		if absf(x-h.pos.x)<3 and absf(h.vel.x)<10: break

func execute(h:Walker,move:Array):
	var here := h.location(h.tile)
	var there := h.room.pos(move[0],move[1],move[2])
	match move[3]:
		"turn","fold","unfold":
			h.reshape(move[3]=="turn")
			for j in 80: h.step(Walker.STEP,0,false)
		"drop":
			h.drop()
			for j in 240:
				h.step(Walker.STEP,0,false)
				if h.grounded(): break
		"walk": approach(h,there.x)
		"jump":
			var dx := signf(there.x-here.x)
			for j in 55:
				if absf(h.pos.x-here.x)>54: break
				h.step(Walker.STEP,dx,false)
			for j in 130:
				h.step(Walker.STEP,steer(h,there.x),j==0)
				if h.grounded(): break
			if h.grounded(): approach(h,there.x)
