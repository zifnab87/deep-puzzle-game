extends RefCounted

# Room data uses the original (unrotated) Hilbert index as a permanent ID.
# Title, field note, side, nest, arch, stone, leaves, silk, moths, wheels, petal.
const ROOMS = [
	["The missing stair","Jump right to catch the gold moth. Hold a direction and press Space.",4,1,11,[1,14,13,12,11,15],[],[],[14],[],15],
	["Across the seam","Stand on stone and press E. Each gap in the thread is one missing island.",4,0,10,[0,1,2,13,11,10,3],[],[],[13],[],3],
	["The well","Press S or Down on a ledge to drop to the next one below.",4,10,4,[10,9,8,7,3,4,11],[],[],[7,3],[],11],
	["Roots remember","Leaf islands only support you in the grove. Find stone to change shape.",4,0,11,[0,1,3,13,11,4],[2],[],[2,13],[],4],
	["Silk in the air","Blue silk holds your weight only on the straight thread.",4,4,1,[1,3,4,6,9,12,15],[10],[8,0],[8,10],[],3],
	["The long way home","Gold moths stay with you when you change shape. Follow them home.",4,8,11,[2,4,7,8,10,11,15],[3,12],[14,13],[14,3,15],[],10],
	["North moves","Stand at the brass wheel and press W to turn the path a quarter turn.",4,5,12,[0,2,5,7,12,14],[],[],[14],[5],7],
	["Turning leaves","Wheels work in both shapes. Watch the thread change around you.",4,7,2,[1,2,4,7,8,9,10],[11],[13],[13,11],[9],1],
	["A borrowed corner","Both wheels turn the same path. Press Z to undo one turn.",4,2,12,[2,7,8,9,12,13,15],[6,14],[3,4],[3,6,8],[13,8],15],
	["Four small worlds","Four smaller curves make this grove. Tab shows the whole path.",8,7,12,[0,3,5,7,8,9,10,12,13,16,27,29,38,39,44,51,52,53,54,55,57,58],[11],[49],[49,11],[],0],
	["The moon mill","The wheel changes your neighbours on the thread. Check Tab after a turn.",8,24,19,[1,8,10,11,12,15,18,19,22,24,25,27,29,36,38,50,54,59,60,61,63],[37,39,20],[52,42,41],[52,37,15],[29],8],
	["The final nest","Look for the turns where faraway islands meet. Z retraces your steps.",8,30,15,[2,11,15,16,19,22,28,30,33,35,36,39,40,41,48,49,50,53,55,56,60,62],[42,61,1,10],[52,4,23,38],[52,42,50,49],[55,35],19],
	["After the last star","The whole sky is one thread. Take your time.",8,9,60,[3,4,9,10,14,18,26,31,34,35,37,39,40,42,45,48,49,50,53,60,61,62],[25,17,5,51],[58,38,2,6],[58,25,61,26],[42,10],3]
]
const MAIN := 12
const W := 152.0
const DX := 268.0
const DY := 136.0
var id:int
var name:String
var note:String
var n:int
var nest:int
var arch:int
var stone:Array
var roots:Array
var silk:Array
var moths:Array
var wheels:Array
var petal:int
var tiles:Array
var full:int
var coords:Array
var orders := []
var ranks := []

# Integer Hilbert traversal, with y growing up. Each end copy is reflected
# across a diagonal so its endpoints meet the next quadrant edge to edge.
static func hilbert(side:int) -> Array:
	if side==1: return [Vector2i.ZERO]
	var h := side >> 1
	var small := hilbert(h)
	var result := []
	for p in small: result.append(Vector2i(p.y,p.x))
	for p in small: result.append(p+Vector2i(0,h))
	for p in small: result.append(p+Vector2i(h,h))
	for p in small: result.append(Vector2i(side-1-p.y,h-1-p.x))
	return result

func _init(index:int):
	id = index
	var data:Array = ROOMS[index]
	name = data[0]
	note = data[1]
	n = data[2]
	nest = data[3]
	arch = data[4]
	stone = data[5]
	roots = data[6]
	silk = data[7]
	moths = data[8]
	wheels = data[9]
	petal = data[10]
	full = (1<<moths.size())-1
	tiles = stone+roots+silk
	coords = hilbert(n)
	var order := range(coords.size())
	for angle in 4:
		orders.append(order)
		var inverse := []
		var next := []
		for i in order.size():
			inverse.append(order.find(i))
			var p:Vector2i = coords[order[i]]
			next.append(coords.find(Vector2i(p.y,n-1-p.x)))
		ranks.append(inverse)
		order = next

func floor_at(i:int,line:bool) -> bool:
	return i in stone or i in (silk if line else roots)

func pos(i:int,line:bool,angle:int) -> Vector2:
	if line: return Vector2(ranks[angle][i]*W,0)
	var c:Vector2i = coords[i]
	return Vector2(c.x*DX,-c.y*DY)

func take(i:int,bits:int) -> int:
	return bits | (1<<moths.find(i)) if i in moths else bits

# A conservative movement graph for hints. Extra diagonal falls and late
# takeoffs remain possible in the continuous simulation.
func choices(i:int,line:bool,angle:int) -> Array:
	var result := []
	if line:
		for dir in [-1,1]:
			for steps in [1,2]:
				var j:int = ranks[angle][i]+dir*steps
				if j<0 or j>=n*n: break
				var to:int = orders[angle][j]
				if floor_at(to,true):
					result.append([to,line,angle,"walk" if steps==1 else "jump"])
					break
	else:
		for dir in [Vector2i.LEFT,Vector2i.RIGHT]:
			var to := coords.find(coords[i]+dir)
			if floor_at(to,false): result.append([to,line,angle,"jump"])
		for d in range(1,n):
			var to := coords.find(coords[i]+Vector2i(0,-d))
			if floor_at(to,false):
				result.append([to,line,angle,"drop"])
				break
	if i in stone: result.append([i,not line,angle,"fold" if line else "unfold"])
	if i in wheels: result.append([i,line,(angle+1)%4,"turn"])
	return result

func path(start:int,line:bool,angle:int,bits:int,with_petal:=false) -> Array:
	var want := full | (1<<moths.size()) if with_petal else full
	var first := Vector4i(start,int(line),angle,bits)
	var queue := [first]
	var via := {first:[]}
	var cursor := 0
	while cursor<queue.size():
		var state:Vector4i = queue[cursor]
		cursor += 1
		if state.x==arch and state.w==want:
			var route := []
			while state!=first:
				route.push_front(via[state][1])
				state = via[state][0]
			return route
		for move in choices(state.x,state.y==1,state.z):
			var next_bits := take(move[0],state.w)
			if with_petal and move[0]==petal: next_bits |= 1<<moths.size()
			var next := Vector4i(move[0],int(move[1]),move[2],next_bits)
			if via.has(next): continue
			queue.append(next)
			via[next] = [state,move]
	return []
