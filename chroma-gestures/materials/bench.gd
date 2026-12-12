extends RefCounted

# A piece is a set of marked cells relative to a brass stud. Board fixtures
# occupy a separate layer. All rooms use this same transition function.
const BOARD = Rect2i(0,0,8,5)
const FRAME = Rect2i(5,1,3,3)
const TOOLS = ["die","mirror","lens"]
const FIXED = ["anchor","die","mirror"]
const DIRS = [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]

static func piece(kind:String,x:int,y:int,pattern:String,axis:=0) -> Dictionary:
	var cells := {}
	var rows := pattern.split("/")
	for j in rows.size():
		for i in rows[j].length():
			var ch := rows[j][i]
			if ch!=".": cells[Vector2i(i,j)] = int(ch)
	return {"kind":kind,"at":Vector2i(x,y),"cells":cells,"axis":axis,"bond":-1}

static func tools_at(parts:Array) -> Dictionary:
	var bed := {}
	for p in parts:
		if p.kind not in TOOLS: continue
		for off in p.cells: bed[p.at+off] = p
	return bed

static func layers(parts:Array) -> Dictionary:
	var cells := {}
	for j in parts.size():
		var p:Dictionary = parts[j]
		if p.kind in TOOLS: continue
		for off in p.cells:
			var spot:Vector2i = p.at+off
			if not cells.has(spot): cells[spot] = []
			if p.kind=="glass": cells[spot].push_front(j)
			else: cells[spot].append(j)
	return cells

static func note(p:Dictionary,spot:Vector2i) -> int:
	return p.cells[spot-p.at]

static func blocked(parts:Array) -> Dictionary:
	var bed := {}
	for p in parts:
		for off in p.cells:
			var at:Vector2i = p.at+off
			if not BOARD.has_point(at): return {"at":at,"why":"OUTSIDE THE BOARD"}
			if p.kind in TOOLS:
				if bed.has(at): return {"at":at,"why":"TWO TOOLS WOULD OVERLAP"}
				bed[at] = true
	var grid := layers(parts)
	for at in grid:
		var ids:Array = grid[at]
		if ids.size()<2: continue
		var top:Dictionary = parts[ids[0]]
		var base:Dictionary = parts[ids[1]]
		if ids.size()>2 or top.kind!="glass" or base.kind=="glass":
			return {"at":at,"why":"SOLID PIECES WOULD OVERLAP"}
		var a := note(top,at)
		var b := note(base,at)
		if a and b and a!=b: return {"at":at,"why":"THE TWO MARKS CLASH"}
	return {}

static func score(parts:Array) -> Dictionary:
	var out := {}
	for p in parts:
		if p.kind in TOOLS: continue
		for off in p.cells:
			var at:Vector2i = p.at+off
			var n:int = p.cells[off]
			if n==0: continue
			if out.has(at) and out[at]==n: out.erase(at)
			else: out[at] = n
	return out

static func matches(parts:Array,goal:Dictionary) -> bool:
	for p in parts:
		if p.kind in TOOLS: continue
		for off in p.cells:
			if not FRAME.has_point(p.at+off): return false
	return score(parts)==goal

static func transform_offset(v:Vector2i,axis:int) -> Vector2i:
	if axis==0: return Vector2i(-v.x,v.y)
	if axis==1: return Vector2i(v.x,-v.y)
	return Vector2i(-v.y,v.x)

static func turn(p:Dictionary,axis:int):
	var after := {}
	for off in p.cells: after[transform_offset(off,axis)] = p.cells[off]
	p.cells = after

static func movable(p:Dictionary) -> bool:
	return p.kind not in FIXED and (p.kind!="iron" or p.bond>=0)

static func owner(parts:Array,j:int) -> int:
	return parts[j].bond if parts[j].bond>=0 else j

static func group(parts:Array,j:int) -> Array:
	var id := owner(parts,j)
	var out := [id]
	for k in parts.size():
		if k==id: continue
		if parts[k].bond==id or (parts[id].kind=="echo" and parts[k].kind=="echo"): out.append(k)
	return out

static func tilt(parts:Array,id:int,axis:int):
	var center:Vector2i = parts[id].at
	for k in group(parts,id):
		var p:Dictionary = parts[k]
		turn(p,axis)
		if p.bond==id: p.at = center+transform_offset(p.at-center,axis)

# A magnet draws loose iron through one empty square, or catches it on
# direct edge contact. A bond survives all later turns and translations.
static func attract(parts:Array,id:int) -> bool:
	var changed := false
	var magnet:Dictionary = parts[id]
	for j in parts.size():
		var iron:Dictionary = parts[j]
		if iron.kind!="iron" or iron.bond>=0: continue
		for gap in [1,2]:
			for d in DIRS:
				if not iron.cells.has(magnet.at+d*gap-iron.at): continue
				var old:Vector2i = iron.at
				iron.at -= d*(gap-1)
				if blocked(parts):
					iron.at = old
					continue
				iron.bond = id
				changed = true
				break
			if iron.bond>=0: break
	return changed

# An empty return error means the preview is a legal drop. Computing it is
# side-effect free. The same result is used on release and by the tests.
static func act(before:Array,id:int,delta:Vector2i,tap:bool) -> Dictionary:
	var parts := before.duplicate(true)
	var result := {"parts":parts,"why":"","at":Vector2i.ZERO,"effect":"MOVE","id":id}
	var p:Dictionary = parts[id]
	result.at = p.at
	if not movable(p):
		result.why = "BOLTED TO THE BENCH" if p.kind!="iron" else "IRON NEEDS A MAGNET"
		return result
	id = owner(parts,id)
	p = parts[id]
	result.id = id
	var active := group(parts,id)
	if p.kind=="ribbon":
		# The seam is the edge between columns axis-1 and axis.
		var old_side:bool = p.at.x<p.axis
		var new_side:bool = p.at.x+delta.x<p.axis
		if not tap and old_side==new_side:
			result.why = "PULL ACROSS THE STITCHED SEAM"
			return result
		p.at.x = 2*p.axis-1-p.at.x
		turn(p,0)
		result.effect = "FOLD"
	elif tap:
		if p.kind=="lens": p.axis = 1-p.axis
		else: tilt(parts,id,2)
		result.effect = "TURN"
	else:
		for k in active: parts[k].at += delta
	if p.kind=="echo": result.effect = "RESONATE"
	var bed := tools_at(parts)
	for j in parts.size():
		var tile:Dictionary = parts[j]
		if tile.kind in TOOLS or tile.kind in ["anchor","ribbon","iron"]: continue
		var tool:Dictionary = bed.get(tile.at,{})
		# Only new stud contact triggers a mirror. A mirror can itself be
		# moved under a stud. Turning it there changes the axis.
		if tool and tool.kind in ["mirror","lens"]:
			var entering:bool = tile.at!=before[j].at or (p.kind=="lens" and p.at==tile.at)
			if entering:
				turn(tile,tool.axis)
				for k in parts.size():
					if parts[k].bond==j:
						parts[k].at = tile.at+transform_offset(parts[k].at-tile.at,tool.axis)
						turn(parts[k],tool.axis)
				result.effect = "REFLECT"
		if tile.kind=="wax" and j in active:
			for off in tile.cells:
				var pos:Vector2i = tile.at+off
				var die:Dictionary = bed.get(pos,{})
				if die and die.kind=="die":
					tile.cells[off] = note(die,pos)
					result.effect = "IMPRINT"
	var conflict := blocked(parts)
	if conflict:
		result.merge(conflict,true)
		return result
	if p.kind=="magnet" and attract(parts,id): result.effect = "CATCH"
	if p.kind=="glass":
		var grid := layers(parts)
		for at in grid:
			if id in grid[at] and grid[at].size()>1:
				result.effect = "CANCEL" if note(p,at) else "OVERLAY"
				if result.effect=="CANCEL": break
	if parts==before: result.why = "NO CHANGE"
	return result
