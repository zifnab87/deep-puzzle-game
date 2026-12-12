extends RefCounted

const C = preload("res://contracts.gd")
const W := 10
const H := 6
const LIMIT := W*H
const CAP := 64
const DOCK = ["north","south","rival","ship"]
var level:int
var kind := {}
var param := {}
var fixed := []
var links := []
var inbox := {}
var incoming := {}
var outgoing := {}
var memory := {}
var hits := {}
var rejects := {}
var recent := {}
var sample := {}
var moving := []
var pending := [[],[]]
var tick := 0
var shipped := []
var correct := 0
var failed := -1
var won := false
var rounds := []
var scores := [0,0]
var bad_switch := false
var replies := []
var message := ""
var error := ""
var fault := -1
var busy := false

func _init(id:int):
	level = id
	if C.strategic(id):
		anchor(10,"mine")
		anchor(19,"north")
		if id not in C.RIVAL:
			anchor(40,"mine")
			anchor(49,"south")
		else: anchor(49,"rival")
	else:
		if id not in [8,9]: anchor(20,"mine",1 if id in [6,7] else 0)
		anchor(29,"ship")
	restart()

func anchor(cell:int,k:String,p:=0):
	kind[cell] = k
	param[cell] = p
	fixed.append(cell)

func blueprint() -> Array:
	var machines := []
	for cell in kind:
		if not cell in fixed: machines.append([cell,kind[cell],param[cell]])
	var belts := []
	for link in links: belts.append([link.a,link.b])
	return [machines,belts]

func restore(data:Array):
	if data.size()!=2: return
	for cell in kind.keys():
		if not cell in fixed:
			kind.erase(cell)
			param.erase(cell)
	links.clear()
	for m in data[0]:
		if m.size()!=3: continue
		var cell := int(m[0])
		if cell<0 or cell>=LIMIT or kind.has(cell) or not m[1] in C.LEVELS[level][3]: continue
		kind[cell] = m[1]
		param[cell] = clampi(int(m[2]),0,maxi(C.PARTS[m[1]][2].size()-1,0))
	for ends in data[1]:
		if ends.size()==2: connect_cells(int(ends[0]),int(ends[1]),false)
	restart()

# The top belt at a crossing is the one the player sees under the tool.
func insertion_index(cell:int,k:String) -> int:
	if k in DOCK or k=="mine": return -1
	for i in range(links.size()-1,-1,-1):
		if cell in links[i].route: return i
	return -1

func place(cell:int,k:String) -> bool:
	if cell<0 or cell>=LIMIT or k not in C.LEVELS[level][3]: return false
	if cell in kind:
		message = "That pad already has a machine."
		return false
	if kind.size()>=24:
		message = "24 machine limit reached."
		return false
	if k=="ship" and kind.values().count("ship")>=2:
		message = "Two dispatch docks are enough for this island."
		return false
	var idx := insertion_index(cell,k)
	var old := blueprint()
	kind[cell] = k
	param[cell] = 0
	if idx>=0:
		var original:Dictionary = links[idx]
		if kind[original.a]=="plan" or (k=="plan" and not kind[original.b] in ["north","south"]):
			kind.erase(cell)
			param.erase(cell)
			message = "Policies go directly into mills."
			return false
		# Keep the original position in the receiver's A/B input order.
		links[idx] = {"a":cell,"b":original.b,"route":[]}
		links.insert(idx,{"a":original.a,"b":cell,"route":[]})
	restart()
	for link in links:
		if link.route.is_empty():
			restore(old)
			message = "Leave room for the belt underneath."
			return false
	return true

func adjust(cell:int,direction:=1) -> bool:
	if cell not in kind or cell in fixed: return false
	var count:int = C.PARTS[kind[cell]][2].size()
	if count<2: return false
	param[cell] = posmod(param[cell]+direction,count)
	restart()
	return true

func remove(cell:int) -> bool:
	if cell not in kind or cell in fixed: return false
	kind.erase(cell)
	param.erase(cell)
	for i in range(links.size()-1,-1,-1):
		if links[i].a==cell or links[i].b==cell: links.remove_at(i)
	restart()
	return true

func cut(i:int) -> bool:
	if i<0 or i>=links.size(): return false
	links.remove_at(i)
	restart()
	return true

func capacity(cell:int) -> int:
	match kind.get(cell,""):
		"mine","rival","": return 0
		"mix": return 2
	return 1

func validate(a:int,b:int,replace_input:=false) -> String:
	if not a in kind or a==b or not b in kind: return "Finish on a different machine."
	if kind[a] in DOCK: return "A dock is the end of a line."
	if capacity(b)==0: return "Counters and rivals do not need an input."
	if kind[a]=="plan" and not kind[b] in ["north","south"]: return "Run policies straight into a mill."
	var count := 0
	for link in links:
		if kind[a]=="plan" and link.a==a: return "Build one policy per mill."
		if link.a==a and link.b==b: return "Those machines are already connected."
		if link.b==b: count += 1
	if count>=capacity(b) and not (replace_input and capacity(b)==1): return "Input full. Right-click a belt to cut it."
	return ""

# Route in build order so a saved or previewed layout gets the same paths.
# Crossings are bridges. Sharing a whole segment obscures direction and is
# heavily penalized, especially when wiring a return path for a memory.
func route(a:int,b:int,prior:=-1) -> Array:
	if b<0 or b>=LIMIT or a<0: return []
	var occupied := {}
	var rails := {}
	for i in (links.size() if prior<0 else prior):
		var path:Array = links[i].route
		for j in range(1,path.size()):
			if j<path.size()-1: occupied[path[j]] = true
			rails[Vector2i(path[j-1],path[j])] = true
			rails[Vector2i(path[j],path[j-1])] = true
	var source := {a:-1}
	var dist := {a:0}
	var todo := [a]
	while not todo.is_empty():
		var p:int = todo[0]
		for v in todo:
			if dist[v]<dist[p]: p = v
		todo.erase(p)
		if p==b: break
		for d in [1,W,-W,-1]:
			var q:int = p+d
			if q<0 or q>=LIMIT or (q!=b and q in kind) or absi(q%W-p%W)>1: continue
			var cost:int = dist[p]+10
			if q in occupied: cost += 14
			if Vector2i(p,q) in rails: cost += 130
			if p!=a and p-source[p]!=d: cost += 2
			if cost>=dist.get(q,1000000): continue
			source[q] = p
			dist[q] = cost
			if not q in todo: todo.append(q)
	if b not in source: return []
	var result := [b]
	while result[0]!=a: result.push_front(source[result[0]])
	return result

func connect_cells(a:int,b:int,refresh:=true,replace_input:=false) -> bool:
	message = validate(a,b,replace_input)
	if message!="": return false
	var cells := route(a,b)
	if cells.is_empty():
		message = "No route. Leave an open tile beside each machine."
		return false
	if replace_input and capacity(b)==1:
		for i in links.size():
			if links[i].b==b:
				links.remove_at(i)
				break
	links.append({"a":a,"b":b,"route":cells})
	if refresh: restart()
	return true

func restart():
	tick = 0
	won = false
	correct = 0
	failed = -1
	error = ""
	fault = -1
	message = ""
	rounds.clear()
	scores = [0,0]
	replies.clear()
	bad_switch = false
	pending = [[],[]]
	shipped.clear()
	recent.clear()
	sample.clear()
	hits.clear()
	rejects.clear()
	inbox.clear()
	moving.clear()
	memory.clear()
	incoming.clear()
	outgoing.clear()
	for cell in kind:
		incoming[cell] = []
		outgoing[cell] = []
		recent[cell] = []
		sample[cell] = []
		memory[cell] = {"n":0,"total":0.0,"last":0.0,"packed":[]}
	for i in links.size():
		var edge:Dictionary = links[i]
		edge.route = route(edge.a,edge.b,i)
		incoming[edge.b].append(i)
		outgoing[edge.a].append(i)
		inbox[i] = []
	busy = true

func jam(cell:int,reason:String):
	if error=="":
		error = reason
		fault = cell

func emit(cell:int,v:float):
	if not is_finite(v) or absf(v)>999999999:
		jam(cell,"Value too large. Reduce the factor.")
		return
	hits[cell] = tick
	if sample[cell].size()<5: sample[cell].append(v)
	recent[cell].append(v)
	if recent[cell].size()>8: recent[cell].pop_front()
	for i in outgoing[cell]:
		var duration := ceili((links[i].route.size()-1)*0.5)
		moving.append([i,v,tick,tick+duration])

func process_machine(cell:int):
	var k:String = kind[cell]
	var values:Array = C.PARTS[k][2]
	var p:int = param[cell]
	var mem:Dictionary = memory[cell]
	var count:int = mem.n
	if k=="mine":
		if count<CAP and outgoing[cell].size()>0:
			emit(cell,values[p]+count)
			mem.n += 1
		return
	if k=="delay" and count==0:
		mem.n = 1
		emit(cell,values[p])
		return
	if k=="rival" or incoming[cell].size()!=capacity(cell): return
	for i in incoming[cell]:
		if inbox[i].is_empty(): return
	if k=="plan" and count>rounds.size(): return
	var v:float = inbox[incoming[cell][0]].pop_front()
	mem.n += 1
	mem.input = v
	match k:
		"ship":
			mem.packed.append(v)
			if cell==29:
				shipped.append(v)
				var target:Array = C.LEVELS[level][2]
				var j := shipped.size()-1
				if j<target.size() and failed==-1:
					if absf(v-target[j])<0.000001: correct += 1
					else: failed = j
					if correct==target.size(): won = true
		"north","south":
			pending[0 if k=="north" else 1].append(v)
		"scale": v *= values[p]
		"shift": v += values[p]
		"sum":
			mem.total += v
			v = mem.total
		"mix":
			var b:float = inbox[incoming[cell][1]].pop_front()
			match p:
				0: v += b
				1: v *= b
				2:
					if b==0:
						jam(cell,"Division by zero on input B.")
						return
					v /= b
				3: v -= b
		"gap":
			var before:float = mem.last
			mem.last = v
			if count==0: return
			v -= before
		"strike":
			if v!=roundf(v) or v<2:
				jam(cell,"Sieve needs integers from 2 up.")
				return
			if int(v)!=values[p] and int(v)%int(values[p])==0:
				rejects[cell] = tick
				return
		"inverse":
			if v==0:
				jam(cell,"Zero has no reciprocal.")
				return
			v = 1/v
		"wave":
			if count%2==1: v = -v
		"plan":
			if outgoing[cell].size()!=1 or kind[links[outgoing[cell][0]].b] not in ["north","south"]:
				jam(cell,"Each policy needs one mill.")
				return
			var side := 0 if links[outgoing[cell][0]].b==19 else 1
			v = decide(p,count,side)
		"odds": v = values[p]
	emit(cell,v)

func decide(p:int,n:int,side:int) -> int:
	var past := n%6
	match p:
		0,1: return p
		2: return past%2
		3: return 1-past%2
		4: return 0 if past==0 else rounds[n-1][1-side]
		5:
			for j in past:
				if rounds[n-j-1][1-side]==1: return 1
	return 0

func settle():
	var n := rounds.size()
	if pending[0].is_empty(): return
	if not level in C.RIVAL and pending[1].is_empty(): return
	var x:float = pending[0].pop_front()
	var m := C.matrix(level)
	if level in C.MIXED:
		if x<0 or x>1:
			jam(19,"Send a probability between 0 and 1.")
			return
		for column in 2:
			replies.append(x*m[column][0]+(1-x)*m[2+column][0])
		won = minf(replies[0],replies[1])+0.000001>=(0.0 if level==15 else 2.0/3.0)
		busy = false
		return
	var a := posmod(roundi(x),2)
	var b:int
	if level==12: b = decide(4,n,1)
	elif level==17: b = decide([0,1,4,5][floori(n/6.0)],n,1)
	else: b = posmod(roundi(pending[1].pop_front()),2)
	var reward:Array = m[2*a+b]
	var gain_a:int = m[(1-a)*2+b][0]-reward[0]
	var gain_b:int = m[a*2+(1-b)][1]-reward[1]
	bad_switch = bad_switch or maxi(gain_a,gain_b)>0
	rounds.append([a,b,reward[0],reward[1],gain_a,gain_b])
	scores[0] += reward[0]
	scores[1] += reward[1]
	if n+1<round_limit(): return
	busy = false
	match level:
		11: won = not bad_switch
		12: won = mini(scores[0],scores[1])>=18
		13: won = scores==[12,12]
		14: won = not bad_switch and scores[0]>12 and scores[0]<24
		17: won = scores[0]>=59

func round_limit() -> int:
	if level==11 or level in C.MIXED: return 1
	return 24 if level==17 else 6

func step():
	if not busy: return
	tick += 1
	var travelling := []
	for payload in moving:
		if payload[3]<=tick: inbox[payload[0]].append(payload[1])
		else: travelling.append(payload)
	moving = travelling
	for cell in kind: process_machine(cell)
	if C.strategic(level): settle()
	if won or error!="" or tick>=512:
		busy = false
	elif moving.is_empty():
		# A decision can release another item already queued at the policy.
		# No active belt is needed while the opponent's last move settles.
		busy = false
		for cell in kind:
			if kind[cell]=="plan" and not incoming[cell].is_empty() and not inbox[incoming[cell][0]].is_empty() and memory[cell].n<=rounds.size():
				busy = true
		if not pending[0].is_empty() and (level in C.RIVAL or not pending[1].is_empty()): busy = true

func forecast() -> RefCounted:
	var preview = get_script().new(level)
	preview.restore(blueprint())
	for i in 513:
		preview.step()
		if not preview.busy: break
	return preview
