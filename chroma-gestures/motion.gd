extends RefCounted

const O = preload("res://operation.gd")

# Follow one physical tile through a function. A copy has two destinations.
static func route(s:Dictionary,rack:Array,j:int,x:int,y:int) -> Array:
	var a:Array = rack[j]
	var dims := O.size_of(a)
	var p := Vector2i(x,y)
	var m:int = s.mode
	var id := Vector3i(j,x,y)
	match s.op:
		"J":
			var dy := maxi(0,rack[1-j].size()-a.size())*m
			return [Vector3i(0,x+(rack[1-j][0].length() if bool(j)!=s.reverse else 0),y+dy)]
		"S":
			var dx := maxi(0,rack[1-j][0].length()-a[0].length())*m
			return [Vector3i(0,x+dx,y+(rack[1-j].size() if bool(j)!=s.reverse else 0))]
		"W": return [Vector3i(1-j,x,y)]
		"P":
			var cut := O.cut_at(s,a)
			if p[m]<cut: return [Vector3i(0,x,y)]
			p[m] -= cut
			return [Vector3i(1,p.x,p.y)]
		"I":
			p[m] = 2*p[m]+j
			return [Vector3i(0,p.x,p.y)]
		"O","K":
			var overlap:bool = rack[1-j][y][x]!="."
			if overlap and (s.op=="K" or j!=m): return []
			return [Vector3i(0,x,y)]
	if j!=s.piece: return [id]
	var r := O.bounds(s,a)
	if not r.has_point(p): return [id]
	var q := p-r.position
	match s.op:
		"R":
			match m:
				0: q = Vector2i(r.size.y-1-q.y,q.x)
				1: q = Vector2i(q.y,r.size.x-1-q.x)
				2: q = r.size-Vector2i.ONE-q
		"F": q[m] = r.size[m]-1-q[m]
		"D":
			p[m] += dims[m]
			return [id,Vector3i(j,p.x,p.y)]
		"X":
			var copies := []
			var sx := 1 if m==2 else 2
			var sy := 1 if m==1 else 2
			for i in sx:
				for k in sy: copies.append(Vector3i(j,x*sx+i,y*sy+k))
			return copies
		"Y":
			return [Vector3i(j,x/(1 if m==2 else 2),y/(1 if m==1 else 2))]
		"G":
			var d:Vector2i = [Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT][m]
			var probe := p+d
			while r.has_point(probe):
				if a[probe.y][probe.x]==".": q += d
				probe += d
	q += r.position
	return [Vector3i(j,q.x,q.y)]

static func point(box:Dictionary,x:int,y:int) -> Vector2:
	return box.rect.position+Vector2(x+0.5,y+0.5)*box.k
