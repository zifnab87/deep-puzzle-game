extends RefCounted

const P = preload("res://press.gd")
const ORDER = "JSWRDFPXGIOKY"
const MODES = {
	"J":["HIGH","LOW"],"S":["LEFT","RIGHT"],
	"W":["SWAP PIECES"],"R":["90 RIGHT","90 LEFT","180"],
	"D":["SIDE BY SIDE","VERTICAL"],"F":["LEFT / RIGHT","UP / DOWN"],
	"P":["VERTICAL","HORIZONTAL"],"X":["BOTH AXES","WIDER","TALLER"],
	"G":["DOWN","LEFT","UP","RIGHT"],"I":["COLUMNS","ROWS"],
	"O":["A ON TOP","B ON TOP"],"K":["CANCEL BOTH"],"Y":["BOTH AXES","NARROWER","SHORTER"]
}
static func step(op:String) -> Dictionary:
	return {"op":op,"piece":0,"mode":0,"cut":0,"area":Rect2i(),"reverse":false}

static func title(op:String) -> String:
	if op=="Y": return "SHRINK"
	return {"R":"ROTATE","S":"JOIN"}.get(op,P.INFO[op][0])

# These two lines stay visible in the plan. Use the pieces entering this
# step, since a later split, swap or join can change their identities.
static func plan_label(s:Dictionary,rack:Array) -> Array:
	var name := title(s.op)
	if s.op in "RFGDXY" and (rack.size()!=1 or s.piece==1):
		name += "(A)" if s.piece==0 else "(B)"
	if s.area.has_area(): name += "*"
	var detail:String = MODES[s.op][s.mode]
	match s.op:
		"F": detail = "LEFT/RIGHT" if s.mode==0 else "UP/DOWN"
		"D": detail = "RIGHT" if s.mode==0 else "BELOW"
		"P":
			var cut:int = cut_at(s,rack[s.piece]) if rack else s.cut
			detail = ("COLUMN " if s.mode==0 else "ROW ")+(str(cut) if cut else "MID")
		"J","S":
			name = "JOIN(A+B)"
			var side := ("LEFT" if s.reverse else "RIGHT") if s.op=="J" else ("ABOVE" if s.reverse else "BELOW")
			detail = "B "+side
			var axis := 1 if s.op=="J" else 0
			if rack.size()==2 and size_of(rack[0])[axis]!=size_of(rack[1])[axis]:
				detail = side+" "+(detail if s.op=="J" else detail.left(1))
		"W": detail = "A <> B"
		"K": detail = "OVERLAPS"
	return [name,detail]

static func size_of(a:Array) -> Vector2i:
	return Vector2i(a[0].length(),a.size())

static func bounds(s:Dictionary,a:Array) -> Rect2i:
	return s.area if s.area.has_area() else Rect2i(Vector2i.ZERO,size_of(a))

static func turns(a:Array,n:int) -> Array:
	for j in posmod(n,4):
		a = P.run([a],"R")[0]
	return a

static func cut_at(s:Dictionary,a:Array) -> int:
	return s.cut if s.cut else maxi(1,size_of(a)[s.mode]/2)

static func split_plate(a:Array,s:Dictionary) -> Array:
	var k := cut_at(s,a)
	if k<1 or k>=size_of(a)[s.mode]: return []
	if s.mode==1: return [a.slice(0,k),a.slice(k)]
	var left := []
	var right := []
	for row in a:
		left.append(row.left(k))
		right.append(row.substr(k))
	return [left,right]

static func apply(rack:Array,s:Dictionary) -> Array:
	if rack.is_empty() or s.piece<0 or s.piece>=rack.size() or s.op not in MODES: return []
	if s.op=="P":
		var halves := split_plate(rack[s.piece],s)
		if not halves: return []
		return rack.slice(0,s.piece)+halves+rack.slice(s.piece+1)
	if rack.size()>2 and s.op in "JSWIOK":
		var ids:Array = s.get("pair",[0,1])
		var first:int = ids[0]
		var second:int = ids[1]
		if first<0 or second>=rack.size() or second<=first: return []
		var pair := apply([rack[first],rack[second]],s)
		if not pair: return []
		var rest := rack.duplicate()
		rest[first] = pair[0]
		if pair.size()==2: rest[second] = pair[1]
		else: rest.remove_at(second)
		return rest
	if s.reverse and rack.size()==2: rack = [rack[1],rack[0]]
	var op:String = s.op
	var m:int = s.mode
	var a:Array = rack[s.piece]
	var result:Array = []
	if op in "JSWIOK":
		if rack.size()!=2: return []
		if not m: return P.run(rack,op)
		var b:Array = rack[1]
		if op=="O": return P.run([b,a],op)
		if op=="I":
			var weave := P.run([turns(a,1),turns(b,1)],"I")
			if weave.is_empty(): return []
			# After rotating back, the first column becomes the bottom row.
			weave = P.run([turns(b,1),turns(a,1)],"I")
			return [turns(weave[0],3)]
		var flipped := []
		for plate in rack:
			var rev:Array = plate.duplicate()
			if op=="J": rev.reverse()
			else: rev = P.run([rev],"F")[0]
			flipped.append(rev)
		var merged := P.run(flipped,op)
		if merged.is_empty(): return []
		if op=="J": merged[0].reverse()
		else: merged = P.run(merged,"F")
		return merged
	var region := bounds(s,a)
	if not Rect2i(Vector2i.ZERO,size_of(a)).encloses(region): return []
	var clipped := []
	for y in range(region.position.y,region.end.y):
		clipped.append(a[y].substr(region.position.x,region.size.x))
	match op:
		"R": result = turns(clipped,[1,3,2][m])
		"F":
			if m==0: result = P.run([clipped],"F")[0]
			else:
				result = clipped.duplicate()
				result.reverse()
		"G": result = turns(P.run([turns(clipped,-m)],"G")[0],m)
		"D":
			if m==1: result = a+a
			else:
				for row in a: result.append(row+row)
		"X":
			for row in a:
				var text := ""
				for v in row: text += v if m==2 else v+v
				result.append(text)
				if m!=1: result.append(text)
		"Y":
			var dx := 1 if m==2 else 2
			var dy := 1 if m==1 else 2
			if a.size()%dy or a[0].length()%dx: return []
			for y in range(0,a.size(),dy):
				var row := ""
				for x in range(0,a[0].length(),dx):
					for j in dy:
						for i in dx:
							if a[y+j][x+i]!=a[y][x]: return []
					row += a[y][x]
				result.append(row)
	if result.is_empty() or result.size()>8 or result[0].length()>8: return []
	if region.size!=size_of(a):
		if size_of(result)!=region.size: return []
		var pasted := a.duplicate()
		for y in result.size():
			var line:String = a[y+region.position.y]
			pasted[y+region.position.y] = line.left(region.position.x)+result[y]+line.substr(region.end.x)
		result = pasted
	var next := rack.duplicate()
	next[s.piece] = result
	return next

static func process_steps(rack:Array,plan:Array,count:int) -> Array:
	for i in mini(count,plan.size()):
		rack = apply(rack,plan[i])
		if rack.is_empty(): break
	return rack
