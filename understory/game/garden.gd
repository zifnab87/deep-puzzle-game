extends RefCounted
## Deterministic, untimed steps. No access to solution strings or progress.
## Mutable positions, material changes and the shuttle clock all live in s.
const DIR = {"w":Vector2i.UP,"s":Vector2i.DOWN,"a":Vector2i.LEFT,"d":Vector2i.RIGHT,
	"U":Vector2i.UP,"D":Vector2i.DOWN,"L":Vector2i.LEFT,"R":Vector2i.RIGHT}
const NONE = Vector2i(-99,-99)
const START = Vector2i(1,3)
const PIN = Vector2i(5,3)
const SEAM = Vector2i(6,3)
const NEST = Vector2i(1,2)
const HIDDEN = Vector2i(5,2)
const CUP = Vector2i(7,3)
const ACTIONS = "wasdUDLRpxec"
var cells = {}
var beds = []
var s:Dictionary
var exit:Vector2i
var trial:int
var runes:String
var feedback = ""
var history = []
var h:Vector2i:
	get: return s.h
var m:Vector2i:
	get: return s.m
var bob:Vector2i:
	get: return s.bob

func _init(level):
	trial = level.trial
	runes = level.runes
	exit = Vector2i(5 if trial<3 else 11,3)
	s = {"h":START,"m":START,"bob":NONE,"sewing":false,"path":[],"head":-1,
		"eclipse":false,"entered":false,"awake":false,"song":"","span":false,"turn":0,"mem":[],"facing":1,"marks":[]}
	for i in level.ids.size():
		var bed = {"id":level.ids[i]+1,"left":1+i*6,"marks":{},"slot":i}
		beds.append(bed)
		var rows = level.beds[i].map.split("/")
		for j in rows.size():
			assert(rows[j].length()==5)
			for k in 5:
				var pos = Vector2i(bed.left+k,3+j-rows.size()/2)
				var tile = rows[j][k]
				if tile=="-":
					continue
				cells[pos] = tile
				if tile.to_lower() in "abcdefgh":
					bed.marks[tile.to_lower()] = pos
		s.mem.append({"on":false,"n":0,"obj":mark(bed,"a"),"trace":[],"last":NONE,"load":false,"code":""})
	if trial>=3:
		cells[SEAM] = ":"
	for b in beds:
		react(b,"",START,START)

func mark(b,k="a") -> Vector2i:
	return b.marks.get(k,NONE)

func tile_at(pos) -> String:
	return cells.get(pos,"-")

func inside(pos) -> bool:
	return pos.x>=0 and pos.x<=exit.x+1 and pos.y>=1 and pos.y<=5

func bed_at(pos):
	return beds[1] if pos.x>6 and beds.size()>1 else beds[0]

func won():
	return h==exit or (s.eclipse and h==HIDDEN)

func state(b):
	return s.mem[b.slot]

static func direction(delta:Vector2i) -> Vector2i:
	if delta.x==0 or delta.y==0 or absi(delta.x)==absi(delta.y):
		return delta.sign()
	return Vector2i.ZERO

static func taxi(a:Vector2i,b:Vector2i) -> int:
	return absi(a.x-b.x)+absi(a.y-b.y)

func line_of_light() -> Array:
	var step = direction(m-h)
	var p = h
	var result = [p]
	if step!=Vector2i.ZERO:
		while p!=m:
			p += step
			if tile_at(p)=="#":
				break
			result.append(p)
	return result

func seam_open():
	return bob==PIN if trial==4 else s.span

func lit(b, q:Vector2i):
	var r = state(b)
	var a = mark(b)
	var z = mark(b,"b")
	match b.id:
		1: return r.on or (z==NONE and bob==a)
		2: return taxi(m,q)==1
		3: return m!=h and direction(h-m)!=Vector2i.ZERO and direction(q-h)==direction(h-m)
		6: return r.obj==z
		7: return q in r.trace
		12:
			for p in b.marks.values():
				if p not in [h,m,bob]: return false
			return true
		14: return r.obj==z
		15: return mirror(b)==a and (z==NONE or m==z)
		20:
			for eye in b.marks.values():
				if eye.x==q.x and (m.x!=q.x or (m.y-eye.y)*(m.y-q.y)>=0):
					return false
			return true
		22: return r.obj==z
		23: return taxi(m,a)>=2 and taxi(m,z)>=2 and (mark(b,"c")==NONE or m==mark(b,"c"))
		24: return m==a
		26:
			for cell in cells:
				if bed_at(cell)==b and tile_at(cell)=="a" and cell not in r.trace and cell!=h: return false
			return true
		28: return r.n%3==2
		29: return q in r.trace
		33: return r.n==1
		39: return r.n>0 and (a==NONE or m==a)
		41: return r.obj==z
		42: return bob!=NONE and mirror(b,bob)==a
		46: return r.n==2
	return r.on

func floor_at(q:Vector2i) -> bool:
	var tile = tile_at(q)
	var b = bed_at(q)
	var r = state(b)
	if b.id in [25,30,34,38] and r.obj==q: return true
	if b.id in [25,30,34,38] and tile in ["a","b"]: return false
	if b.id in [32,40,47] and q in r.trace: return true
	if b.id==33 and tile=="~": return r.n==2
	if b.id==26 and q in r.trace: return false
	if tile=="-": return false
	if tile in ["%","&","*"]:
		if not s.eclipse: return false
		return tile=="*" or (m==q if tile=="%" else taxi(m,q)==1)
	if tile==":": return seam_open()
	if tile in ["#","!"]: return false
	if tile=="~": return not lit(bed_at(q),q)
	if tile=="=": return lit(bed_at(q),q)
	return tile.to_lower()==tile

func why(q):
	match tile_at(q):
		"#": return "A rock blocks the way."
		"=","~": return refusal(bed_at(q),q)
		"!": return "A boot catches on the briars. The pollen passes overhead."
		"%","&","*": return "A red seam disappears under the leaf above the start."
		":": return "The middle span is folded. H shows the join."
		"-": return "Open water. Only the moth can fly here."
	return "That is above the path."

func undo():
	if not history.is_empty():
		s = history.pop_back()
		feedback = "One step back."
		return true
	return false

func step(key:String) -> bool:
	feedback = ""
	if won() or key.length()!=1 or key not in ACTIONS:
		return false
	var old = s.duplicate(true)
	var old_h = h
	var old_m = m
	if key in "wasd":
		var next = h+DIR[key]
		var here = bed_at(h)
		if here.id==48 and state(here).load and h!=PIN and h!=SEAM:
			var lane = h
			while tile_at(lane+DIR[key]) not in ["-","#",":"] and bed_at(lane+DIR[key])==here:
				lane += DIR[key]
			if lane!=h: next = lane
		var bed = bed_at(next)
		var mem = state(bed)
		if bed.id==13 and mem.obj==next and not mem.on:
			var pushed = next+DIR[key]
			if tile_at(pushed) not in [".","a","b"] or bed_at(pushed)!=bed:
				feedback = "The chest needs a clear tile beyond it."
				return false
			mem.obj = pushed
			mem.on = pushed==mark(bed,"b")
			feedback = "The chest settles into the square." if mem.on else "Wood scrapes across stone."
		if trial==4 and h==SEAM and next==CUP and not seam_open():
			feedback = "The weight slipped away. Keep it on the pin for a second beat."
			return false
		if not floor_at(next):
			feedback = why(next)
			return false
		s.h = next
	elif key in "UDLR":
		var next = m+DIR[key]
		if not inside(next) or tile_at(next)=="#":
			feedback = "The moth cannot fly through stone." if inside(next) else "Edge of the garden."
			return false
		s.m = next
		s.song = (s.song+key).right(4)
		if trial==5 and s.song==runes and not s.span:
			s.span = true
			feedback = "The two carvings sing together."
	elif key=="c":
		s.m = h
		s.song = ""
		feedback = "The moth returns to your hood."
	elif key=="p":
		if tile_at(HIDDEN)=="*" and m==NEST and bob==m and h!=m and m in line_of_light():
			s.eclipse = true
			feedback = "The brass shadow unfolds a second bank."
		elif trial==3 and PIN in line_of_light() and CUP in line_of_light():
			s.span = true
			feedback = "The cups answer each other."
		elif direction(m-h)==Vector2i.ZERO:
			feedback = "A taut line needs a row, column or diagonal."
		else:
			feedback = "The string hums."
	elif key=="x":
		s.sewing = not s.sewing
		if s.sewing:
			s.bob = NONE
			s.path = [h]
			s.head = -1
			feedback = "Thread pinned. Your steps and waits are recorded."
		else:
			s.head = 0
			s.bob = s.path[0]
			feedback = "A closed seam repeats." if s.path.size()>1 and s.path.back()==s.bob else "The bobbin follows your steps."
	if key!="x" and not s.sewing and s.head>=0:
		s.head += 1
		if s.head>=s.path.size():
			s.head = 0 if s.path.size()>1 and s.path[0]==s.path.back() else -1
		s.bob = s.path[s.head] if s.head>=0 else NONE
	for b in beds:
		# The second clock starts with the first move on its shore. A recall
		# at the landing lets the moth catch up without waking the clock.
		if b.slot==1 and (not s.awake or (old_h==CUP and key=="c" and not s.entered)):
			continue
		if b.slot==1: s.entered = true
		if trial==3 and key=="p" and PIN in line_of_light() and CUP in line_of_light(): continue
		react(b,key,old_h,old_m)
	if h==CUP and not s.awake:
		s.awake = true
	if key!="x" and s.sewing:
		s.path.append(h)
	if h.x!=old_h.x:
		s.facing = signi(h.x-old_h.x)
	elif m.x!=h.x:
		s.facing = signi(m.x-h.x)
	s.turn += 1
	if history.size()>=256:
		history.pop_front()
	history.append(old)
	return true

func react(b,key:String,prev:Vector2i,fly:Vector2i):
	var r = state(b)
	var a = mark(b)
	var z = mark(b,"b")
	var c = mark(b,"c")
	var d = mark(b,"d")
	var arrow = not key.is_empty() and key in "UDLR"
	var walk = not key.is_empty() and key in "wasd"
	var pluck = key=="p"
	var local = bed_at(h)==b and h!=SEAM
	var ray = line_of_light()
	var v = direction(m-h)
	var moved = h!=prev
	var delta = m-fly
	match b.id:
		1:
			if z!=NONE:
				if bob==z: r.n = 1
				if bob==a and r.n==1: r.on = true
		4,10:
			if pluck and local and v!=Vector2i.ZERO:
				var dest = h
				if b.id==4:
					dest -= v
					while inside(dest) and tile_at(dest)=="-":
						dest -= v
				else:
					dest = ray.back()
				if floor_at(dest) and dest.x>=b.left and dest.x<=b.left+4:
					s.h = dest
					feedback = "Wind fills your coat." if b.id==4 else "You ride the line."
				else: feedback = "There is nowhere to land."
		5:
			if pluck:
				for p in ray:
					if p==a: r.n = 1
					if p==z and r.n==1: r.n = 2
				r.on = r.n>0 and (z==NONE or r.n==2)
		6:
			if arrow:
				var diff = m-r.obj
				var step_dir = Vector2i(signi(diff.x),0) if absi(diff.x)>=absi(diff.y) else Vector2i(0,signi(diff.y))
				if tile_at(r.obj+step_dir) in [".","a","b"]:
					r.obj += step_dir
		7:
			if arrow and r.load and tile_at(fly)=="=" and bed_at(fly)==b and fly not in r.trace:
				r.trace.append(fly)
			if m==a: r.load = true
		8:
			if pluck and h in b.marks.values() and m in b.marks.values():
				s.h = m
				feedback = "You surface beneath the moth."
		9:
			if m==a: r.load = true
			if m==c: r.load = false
			if r.load and m==z:
				r.on = true
				r.load = false
		11:
			if m==a or (m in r.trace and fly!=m): r.load = true
			if m==d: r.load = false
			if r.load and m in [z,c] and m not in r.trace:
				r.trace.append(m)
				r.load = false
			r.on = z in r.trace and (c==NONE or c in r.trace)
		14:
			if pluck and local:
				var pull = direction(m-r.obj)
				if tile_at(r.obj+pull)!="#":
					r.obj += pull
		16:
			if (moved and h in [a,z] and h!=NONE) or (bob!=NONE and bob in [a,z] and r.last!=bob):
				r.on = not r.on
			r.last = bob
		17:
			if key=="c":
				var path = [fly]
				var step_dir = direction(h-fly)
				if step_dir!=Vector2i.ZERO:
					while path.back()!=h: path.append(path.back()+step_dir)
				if a in path and (z==NONE or z in path): r.on = true
		18:
			if walk and r.load:
				r.code += "UDLR"["wsad".find(key)]
				if h==z: r.load = false
			elif walk and h==a and r.code.is_empty():
				r.load = true
			if arrow and not r.load and r.code!="" and s.song.ends_with(r.code): r.on = true
		19:
			if pluck and local:
				var inner = Rect2i(h.min(m)+Vector2i.ONE,(h-m).abs()-Vector2i.ONE)
				r.on = inner.size.x>0 and inner.size.y>0 and inner.has_point(a) and not inner.has_point(z)
		21:
			if walk and h==a: r.n = 2
			elif walk and r.n>0:
				if h in [z,c] and h not in r.trace: r.trace.append(h)
				r.n -= 1
			r.on = z in r.trace and (c==NONE or c in r.trace)
		22:
			if walk and local: r.obj = prev
		24:
			if pluck and local and m.x>=b.left and m.x<=b.left+4 and floor_at(m) and tile_at(m)!="=":
				s.m = h
				s.h = fly
				feedback = "The moth is standing in your place."
		25:
			if pluck and h==r.obj and v!=Vector2i.ZERO and tile_at(h+v)=="-" and inside(h+v) and bed_at(h+v)==b:
				r.obj += v
				s.h = r.obj
		26:
			if walk and tile_at(prev)=="a" and bed_at(prev)==b:
				r.trace.append(prev)
			r.on = true
			for p in cells:
				if bed_at(p)==b and tile_at(p)=="a" and p not in r.trace: r.on = false
		27:
			if pluck and a in ray and a!=h:
				r.on = direction(z-a)==Vector2i(-v.y,v.x)
		29:
			if arrow:
				r.trace.append(fly)
				if r.trace.size()>2: r.trace.pop_front()
		30:
			if pluck and local:
				var radius = r.obj-z
				var next = z+Vector2i(-radius.y,radius.x)
				if h==r.obj: s.h = next
				r.obj = next
		31:
			if pluck and v!=Vector2i.ZERO:
				for origin in ray:
					if tile_at(origin).to_lower()!="a" or bed_at(origin)!=b: continue
					var p = origin+v
					while inside(p) and tile_at(p)!="#":
						if p in [z,c] and p not in r.trace: r.trace.append(p)
						p += v
				r.on = z in r.trace and (c==NONE or c in r.trace)
		32:
			if pluck and (h==a or h in r.trace) and v!=Vector2i.ZERO and tile_at(h+v)=="-" and inside(h+v) and bed_at(h+v)==b and h+v!=SEAM:
				r.trace.append(h+v)
		33:
			if m==a: r.n = 1
			if m==z: r.n = 2
		34:
			if key!="":
				var shift = Vector2i.RIGHT if r.n==0 else Vector2i.LEFT
				if a.x>z.x: shift = -shift
				if h==r.obj: s.h = h+shift
				r.obj += shift
				if r.obj in [z,a]: r.n = 1-r.n
		35:
			if m==a and not r.on and r.n==0: r.load = true
			if pluck and m==h and r.load:
				r.load = false
				r.n = 1
			if r.n and h==z: r.on = true
		36:
			if pluck and local:
				var dest = m*2-h
				if dest.x>=b.left and dest.x<=b.left+4 and floor_at(dest): s.h = dest
		37:
			if r.n>0:
				r.n -= 1
				if not r.n and h==z: r.on = true
			if pluck and m==a: r.n = 2
		38:
			if arrow and tile_at(r.obj-delta) in ["-","A"] and inside(r.obj-delta) and bed_at(r.obj-delta)==b and r.obj-delta!=SEAM:
				r.obj -= delta
		39:
			if walk and local: r.n = maxi(0,r.n-1)
			if h==m: r.n = 2
		40:
			if pluck and local and m in b.marks.values() and m in ray:
				r.trace.append_array(ray)
		41:
			if pluck and m==r.obj: r.load = true
			if key=="c" and r.load and local:
				r.obj = h
				r.load = false
		28:
			if key!="": r.n = (r.n+1)%3
		43:
			if key=="e" and r.load: r.n += 1
			if pluck and m in b.marks.values():
				if r.load:
					if r.n==r.trace.size()+1 and m==mark(b,"abc"[r.trace.size()]):
						r.trace.append(m)
						r.on = r.trace.size()==b.marks.size()
					r.load = false
				elif not r.on:
					r.n = 0
					r.load = true
		44,49:
			if key=="x" and not s.sewing:
				r.load = contains(s.path,a) and not contains(s.path,z)
				if b.id==44: r.on = r.load
			if b.id==49 and r.load and pluck and m==a and bob!=NONE: r.on = true
		45:
			var word = ("UD" if a!=NONE else "")+("RL" if z!=NONE else "")
			if arrow and local and s.song.ends_with(word): r.on = true
		46:
			if key!="" and fly!=a: r.n = (r.n+1)%3
		47:
			if m==a: r.load = true
			if r.load and pluck and tile_at(m)=="-" and bed_at(m)==b and m!=SEAM:
				r.trace.append(m)
				r.load = false
		48:
			if pluck and m==a: r.load = true
			if walk: r.load = false
		50:
			if pluck and local and v!=Vector2i.ZERO:
				if a in r.trace and a in ray and r.last!=v and r.last!=-v: r.on = true
				r.trace = ray
				r.last = v
		51:
			if pluck and local and m.x in [b.left-1,b.left+5]:
				for target in b.marks.values():
					if target==Vector2i(b.left+4 if m.x==b.left-1 else b.left,m.y) and target not in r.trace:
						r.trace.append(target)
				r.on = r.trace.size()==b.marks.size()

func mirror(b,p=null):
	return Vector2i(b.left+2,3)*2-(m if p==null else p)

static func contains(route,q):
	if route.size()<5 or route.front()!=route.back() or q in route: return false
	var within = false
	for i in range(1,route.size()):
		var p = route[i]
		var last = route[i-1]
		if (p.y>q.y)!=(last.y>q.y) and p.x>q.x:
			within = not within
	return within
func refusal(b,q):
	var r = state(b)
	match b.id:
		1,42: return "The plate is still raised. Your boots make no dent."
		2: return "The moth is covering this leaf." if m==q else "The green tips are still curled up."
		3: return "Your shadow misses this stone."
		5: return "The second bell is silent." if r.n==1 else "The single-cut bell is silent."
		6,13,14,41: return "The hollow is empty. Follow the scratches."
		7,29: return "Only open water here. Look behind the moth."
		11: return "One of the wicks is still cold."
		12: return "At least one pan is still raised."
		15: return "Check the silver reflection against the eye."
		18: return "The inkpot is dry." if r.load else "The wing marks differ from the footprints."
		20: return "The stripe is still red all the way to your boots."
		21: return "The soil around one seed is dry."
		23: return "Check which petals are folded."
		26: return "Sand still glitters on the path."
		28,46: return "The hand has not reached the marked notch."
		31: return "There is no pollen on one flower."
		33: return "The frog and the stripe are different colours."
		37: return "The bell missed the echo. Listen for two beats."
		39: return "The hood is empty." if not r.n else "The far lamp has gone dark."
		43: return "Count each quiet beat between plucks."
		44,49: return "The loop needs to return to the exact spot where you pinned it."
		45: return "Compare the four most recent strokes with the inscription."
		50: return "The strings need to meet on the crystal."
	return "The crossing is still shut. H points out a clue."
