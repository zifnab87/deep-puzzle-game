extends SceneTree
const B = preload("res://materials/bench.gd")
const R = preload("res://materials/rooms.gd")
# [piece, destination stud x, y]. A lone piece index is a tap.
const PLAYS = [
	[[0,5,1]],
	[[0],[0,6,1]],
	[[0,5,1],[1],[1,7,1]],
	[[0,5,1]],
	[[0,6,1],[1],[1,7,1]],
	[[0,5,1],[2,6,3]],
	[[0,3,2],[0,6,1]],
	[[0,3,2],[0,5,2]],
	[[0,3,2],[0,7,1],[3,7,3]],
	[[0,2,1],[0,5,2]],
	[[0,1,0],[0,2,3],[0,5,2]],
	[[0,2,0],[0,3,3],[0,6,1]],
	[[0,5,1]],
	[[1,6,1]],
	[[0,2,0],[0,5,1],[2,5,1]],
	[[0,5,1]],
	[[1],[1,7,1]],
	[[0,3,1],[0,6,1]],
	[[0,2,2],[0,6,2]],
	[[1,2,1],[0,6,1]],
	[[0,2,1],[2,2,1],[0,7,2]],
	[[3,6,3],[0,2,0],[0,3,2],[0,6,1]],
	[[0,5,1],[2,5,1]],
	[[0,1,2],[0,3,4],[0,7,1],[3,5,1],[4,6,3]]
]

func _initialize():
	var errors := 0
	for i in R.DATA.size():
		var parts := R.start(i)
		var goal := R.target(i)
		if B.blocked(parts) or B.matches(parts,goal):
			print("FAIL initial ",i+1,B.blocked(parts))
			errors += 1
		for action in PLAYS[i]:
			var id:int = action[0]
			var delta:Vector2i = Vector2i.ZERO if action.size()==1 else Vector2i(action[1],action[2])-parts[id].at
			var copy := parts.duplicate(true)
			var change := B.act(parts,id,delta,action.size()==1)
			if change.why or parts!=copy:
				print("FAIL transition ",i+1," ",action," ",change.why)
				errors += 1
			parts = change.parts
		if not B.matches(parts,goal):
			errors += 1
			print("FAIL final ",i+1," ",B.score(parts)," expected ",goal)
	print("24 material boards, failures = ",errors)
	quit(errors)
