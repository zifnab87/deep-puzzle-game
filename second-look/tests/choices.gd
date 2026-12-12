extends SceneTree
const Rules = preload("res://exhibits.gd")
const S = preload("res://shifts.gd")
var failures := 0
var runs := 0

func expect(ok:bool,msg:String):
	if ok: return
	print("FAIL ",msg)
	failures += 1

func visit(i:int,actions:Array,prize:=0):
	var r := Rules.new(i)
	r.winning_door = prize
	for id in actions:
		expect(r.act(id),"room %d rejected %s after %s"%[i+1,id,r.state])
	expect(r.solved and r.success(),"no exit in room %d after %s"%[i+1,actions])
	if r.solved:
		var words := r.words()
		expect(words[5].length()>20,"missing reflection")
		r.undo()
		expect(not r.solved and r.act(actions.back()) and r.solved,"undo/retry")
		expect(r.words()==words,"changed decision on replay")
	runs += 1

func _initialize():
	expect(S.EXTRA.size()+8==Rules.COUNT,"catalog length")
	for i in 2:
		expect(S.COST[i]<S.COST[i+1] and S.ML[i]<S.ML[i+1],"size and price order")
	for a in [3,4,5]:
		for b in [3,4,5]:
			for c in [3,4,5]:
				for buy in [6,7,8]: visit(2,[0,a,1,b,2,c,buy])
	for a in [0,2]:
		for b in 3: visit(4,[a,b,1,1,1,1,3,2,0,2,0])
	for a in 4:
		for b in 4:
			if a==b: continue
			var path := [a,b]
			if not (0 in path and 3 in path): path += [0,3]
			visit(6,path)
	for i in 2:
		visit(8,[i,0,0,0,2,0,2])
		visit(10,[i,1,2,3,4])
		visit(11,[i,1,1,1,0,0,1])
		visit(12,[i,0,0,0,1,0,0,0,1,0,0,0,1])
		visit(13,[i,2,0,1,2])
		visit(16,[i,2,1,0,2])
		visit(17,[i,1,1,1,0,0,0,0,0])
		visit(19,[0,1,2,0,i])
		visit(20,[0,0,i,0,2,3,4])
		visit(25,[i,1,3])
		visit(26,[i,0,0,0,0,0,1,1])
		for j in 3: visit(14,[i,j,0]+([2,1] if i==0 else []))
	visit(9,[0,0,0,1,0,1,1])
	visit(21,[0,0,1,2])
	visit(22,[0,1,3,1,0])
	for i in 3:
		visit(23,[i,0,1,1,1,1])
		visit(24,[i,1,0,2,0,1,2])
		for j in 3:
			visit(15,[i,j,0,1])
			visit(18,[i,j,0,3])
			var reveal := S.new(27,[i],j)
			var remaining := [0,1,2]
			remaining.erase(i)
			for k in 3:
				if reveal.objects[k][4]<0: expect(k!=j and k!=i,"host revealed key or pick")
				else: visit(27,[i,k]+remaining,j)
	print("Second Look | ",runs," alternative paths | failures = ",failures)
	quit(1 if failures>0 else 0)
