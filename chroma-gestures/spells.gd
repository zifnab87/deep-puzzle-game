extends RefCounted

const Op = preload("res://operation.gd")
const SAMPLES = 25
const TOPIC = {
	"Y":"WIND INWARD TO FOLD MATCHING TILES.",
	"J":"DRAW FROM ONE PIECE TO THE OTHER.",
	"S":"DIP BELOW BOTH PIECES OR REACH ABOVE.",
	"W":"CROSS THE GAP AND COME BACK.",
	"P":"CUT ALL THE WAY THROUGH A SEAM.",
	"R":"SWEEP A QUARTER OR HALF CIRCLE.",
	"F":"SLICE THROUGH THE MIDDLE OF A ROW OR COLUMN.",
	"G":"FLICK OUT FROM THE CENTER.",
	"X":"PULL A CORNER OR STRETCH ALONG AN EDGE.",
	"D":"GO OUT AND BACK ALONG ONE AXIS.",
	"I":"WEAVE A WAVE FROM SIDE TO SIDE.",
	"K":"DRAW A Z ACROSS BOTH PIECES.",
	"O":"DRAW A V. THE FIRST PIECE GOES ON TOP."
}

static func layout(rack:Array) -> Array:
	if rack.size()>2:
		# Use the largest common tile scale that fits every piece. No
		# off-board slots: the same hit boxes draw, select and cut pieces.
		var best := -1.0
		var grid := []
		for cols in range(2,mini(16,rack.size())+1):
			var rows := ceili(float(rack.size())/cols)
			var dx := 350.0/cols
			var dy := 192.0/rows
			var k := 32
			for a in rack:
				k = mini(k,mini(floori(dx*0.73/a[0].length()),floori(dy*0.7/a.size())))
			k = maxi(1,k)
			var rank := k*10.0+minf(dx,dy)*0.03-rows*0.01
			if rank<=best: continue
			best = rank
			grid.clear()
			for j in rack.size():
				var n := mini(cols,rack.size()-(j/cols)*cols)
				var p := Vector2(198+dx*(j%cols-(n-1)*0.5),173+dy*((j/cols)-(rows-1)*0.5))
				var size := Vector2(Op.size_of(rack[j]))*k
				grid.append({"rect":Rect2((p-size/2).round(),size),"k":k})
		return grid
	var wide := 0
	var high := 0
	for a in rack:
		wide += a[0].length()
		high = maxi(a.size(),high)
	var gap := 64 if rack.size()==2 else 0
	var k := mini(34,mini((308-gap)/wide,170/high))
	var x := 198-(wide*k+gap)/2
	var result := []
	for a in rack:
		var w:int = a[0].length()*k
		var h:int = a.size()*k
		result.append({"rect":Rect2(x,173-h/2,w,h),"k":k})
		x += w+gap
	return result

static func sample(line:PackedVector2Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var len := 0.0
	for j in range(1,line.size()): len += line[j-1].distance_to(line[j])
	if len<1: return pts
	var seg := 1
	var d := 0.0
	for i in SAMPLES:
		var at := i*len/(SAMPLES-1)
		while seg<line.size()-1 and d+line[seg-1].distance_to(line[seg])<at:
			d += line[seg-1].distance_to(line[seg])
			seg += 1
		var a := line[seg-1]
		var b := line[seg]
		pts.append(a.lerp(b,clampf((at-d)/maxf(0.01,a.distance_to(b)),0,1)))
	return pts

static func arc_line(c:Vector2,r:Vector2,start:float,span:float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 41: pts.append(c+Vector2.from_angle(start+span*i/40)*r)
	return pts

# Closed loops select, never cast. Snap the bounding rectangle of the
# enclosed centers to a single piece, including the empty squares.
static func circle(line:PackedVector2Array,boxes:Array) -> Dictionary:
	if line.size()<4: return {}
	var bounds := Rect2(line[0],Vector2.ZERO)
	var length := 0.0
	for i in range(1,line.size()):
		length += line[i-1].distance_to(line[i])
		bounds = bounds.expand(line[i])
	if line[0].distance_to(line[-1])>clampf(length*0.18,12,52): return {}
	if bounds.size.x<10 or bounds.size.y<10: return {}
	var area := 0.0
	for i in line.size(): area += line[i-1].cross(line[i])
	if absf(area)<bounds.get_area()*0.61: return {}
	var selected := {}
	for j in boxes.size():
		var b:Dictionary = boxes[j]
		var dims := Vector2i(b.rect.size/b.k)
		var r := Rect2i()
		for y in dims.y:
			for x in dims.x:
				var p:Vector2 = b.rect.position+Vector2(x+0.5,y+0.5)*b.k
				if Geometry2D.is_point_in_polygon(p,line):
					var cell := Rect2i(x,y,1,1)
					r = cell if not r.has_area() else r.merge(cell)
		if r.has_area():
			if selected: return {"invalid":true}
			selected = {"piece":j,"area":r}
	return selected

static func add(list:Array,op:String,path:PackedVector2Array,params:Dictionary={},both:=false):
	var s := Op.step(op)
	s.merge(params,true)
	list.append({"step":s,"path":sample(path),"demo":true})
	if both:
		var reverse := path.duplicate()
		reverse.reverse()
		list.append({"step":s,"path":sample(reverse),"demo":false})

static func spiral(line:PackedVector2Array) -> int:
	if line.size()<8: return 0
	var a := sample(line)
	if a.is_empty(): return 0
	var total := 0.0
	for i in range(1,a.size()-1):
		total += (a[i]-a[i-1]).angle_to(a[i+1]-a[i])
	if absf(total)<TAU*1.04: return 0
	var start := a[0].distance_to(a[5])+a[2].distance_to(a[7])
	var end := a[-1].distance_to(a[-6])+a[-3].distance_to(a[-8])
	if minf(start,end)<maxf(start,end)*0.82: return 1 if start<end else -1
	return 0

static func pair_forms(list:Array,rack:Array,boxes:Array,left:int,right:int):
	var start := list.size()
	var l:Vector2 = boxes[left].rect.get_center()
	var r:Vector2 = boxes[right].rect.get_center()
	var axis := l.direction_to(r)
	var down := Vector2(-axis.y,axis.x)
	var compact := rack.size()>2
	var span := minf(1.0,l.distance_to(r)/150.0) if compact else 1.0
	var center := (l+r)/2
	for direction in 2:
		var a := l if direction==0 else r
		var b := r if direction==0 else l
		var j_diff:bool = boxes[left].rect.size.y!=boxes[right].rect.size.y
		add(list,"J",[a,b],{"reverse":bool(direction)})
		if j_diff:
			var bias := down*minf(24,span*26)
			add(list,"J",[a+bias,b+bias],{"reverse":bool(direction),"mode":1})
		var s_diff:bool = boxes[left].rect.size.x!=boxes[right].rect.size.x
		for side in (2 if s_diff else 1):
			var offset := axis*span*((side*2-1)*22 if s_diff else 0)
			var rise := down*span*(77 if direction==0 else -77)
			add(list,"S",[l+offset,l+offset+rise,r+offset+rise,r+offset],{"reverse":bool(direction),"mode":side},true)
		if Op.size_of(rack[left])==Op.size_of(rack[right]):
			add(list,"O",[a-down*38*span,center+down*48*span,b-down*38*span],{"mode":direction})
	add(list,"W",[l,r,l],{},true)
	if Op.size_of(rack[left])==Op.size_of(rack[right]):
		var lift := down*38*span
		add(list,"K",[l-lift,r-lift,l+lift,r+lift],{},true)
		var across := PackedVector2Array()
		var along := PackedVector2Array()
		for i in 5:
			var v := 1 if i%2 else -1
			across.append(l.lerp(r,i/4.0)+lift*v)
			along.append(center+(axis*50*v+down*(i-2)*35)*span)
		add(list,"I",across,{},true)
		add(list,"I",along,{"mode":1},true)
	if compact:
		for i in range(start,list.size()): list[i].step.pair = [left,right]

static func templates(rack:Array,focus:Dictionary) -> Array:
	var boxes := layout(rack)
	var list := []
	if not focus:
		for j in rack.size():
			for k in range(j+1,rack.size()): pair_forms(list,rack,boxes,j,k)
	for j in rack.size():
		if focus and focus.piece!=j: continue
		var b:Dictionary = boxes[j]
		var full:Rect2 = b.rect
		var a:Rect2i = focus.area if focus else Rect2i()
		if a.size==Op.size_of(rack[j]): a = Rect2i()
		var rect := Rect2(full.position+Vector2(a.position)*b.k,Vector2(a.size)*b.k) if a.has_area() else full
		var c := rect.get_center()
		var unit := clampf(maxf(rect.size.x,rect.size.y)/2+12,42,99)
		var args := {"piece":j,"area":a}
		for mode in 3:
			if a.has_area() and a.size.x!=a.size.y and mode!=2: continue
			for origin in 4:
				for signum in ([1,-1] if mode==2 else [1 if mode==0 else -1]):
					var path := arc_line(c,Vector2.ONE*unit,(origin-1)*PI/2,signum*(PI if mode==2 else PI/2))
					add(list,"R",path,args.merged({"mode":mode}))
					list[-1].demo = origin==0 and signum!=( -1 if mode==2 else 0)
		for mode in 4:
			var d:Vector2 = [Vector2.DOWN,Vector2.LEFT,Vector2.UP,Vector2.RIGHT][mode]
			add(list,"G",[c,c+d*(rect.size.abs().dot(d.abs())/2+25)],args.merged({"mode":mode}))
		for axis in 2:
			var d := Vector2.RIGHT if axis==0 else Vector2.DOWN
			var normal := Vector2(d.y,d.x)
			var v := d*(rect.size[axis]/2+18)
			var shift_row:Vector2 = normal*b.k*0.5 if not a.has_area() and int(rect.size[1-axis]/b.k)%2==0 else Vector2.ZERO
			add(list,"F",[c-v+shift_row,c+v+shift_row],args.merged({"mode":axis}),true)
			if rack.size()<=2 or focus:
				for cut in range(1,Op.size_of(rack[j])[axis]):
					var mid:Vector2 = full.get_center()+d*(cut*b.k-full.size[axis]/2)
					var w := normal*(full.size[1-axis]/2+16)
					add(list,"P",[mid-w,mid+w],{"piece":j,"cut":cut,"mode":axis},true)
			if a.has_area(): continue
			add(list,"D",[c,c+v,c],{"mode":axis,"piece":j})
			var shift := normal*(rect.size[1-axis]/2+17)
			add(list,"X",[c-v+shift,c+v+shift],{"mode":axis+1,"piece":j})
			add(list,"Y",[c+v+shift,c-v+shift],{"mode":axis+1,"piece":j})
		if not a.has_area():
			add(list,"X",[c,c+rect.size/2+Vector2(21,21)],{"piece":j})
			var coil := PackedVector2Array()
			for i in 61:
				coil.append(c+Vector2.from_angle(3.2*PI*i/60.0)*(4+i*0.94))
			add(list,"X",coil,{"piece":j})
			coil.reverse()
			add(list,"Y",coil,{"piece":j})
	return list

# A cut enters through one edge and exits the other. In particular a flick
# starting inside a plate can never become a split, even near a seam.
static func seam(line:PackedVector2Array,boxes:Array,focus:Dictionary) -> Dictionary:
	if line.size()<2: return {}
	var delta := line[-1]-line[0]
	var axis := 0 if absf(delta.y)>absf(delta.x) else 1
	var n := 1-axis
	for j in boxes.size():
		if focus and focus.piece!=j: continue
		var rect:Rect2 = boxes[j].rect
		var k:int = boxes[j].k
		if minf(line[0][n],line[-1][n])>rect.position[n]-1: continue
		if maxf(line[0][n],line[-1][n])<rect.end[n]+1: continue
		var mid := (line[0][axis]+line[-1][axis])*0.5
		var cut := roundi((mid-rect.position[axis])/k)
		if cut<1 or cut*k>=rect.size[axis]: continue
		var coord := rect.position[axis]+cut*k
		var clean := true
		for p in line:
			if absf(p[axis]-coord)>minf(13,k*0.43):
				clean = false
				break
		if clean:
			var s := Op.step("P")
			s.piece = j
			s.cut = cut
			s.mode = axis
			return s
	return {}

static func recognize(line:PackedVector2Array,forms:Array) -> Dictionary:
	var pts := sample(line)
	if not pts: return {}
	var best := 1.0
	var found := {}
	for form in forms:
		var path:PackedVector2Array = form.path
		var s:Dictionary = form.step
		if pts[0].distance_to(path[0])>40 or pts[-1].distance_to(path[-1])>40: continue
		var error := 0.0
		var length := 0.0
		var drawn := 0.0
		for i in SAMPLES:
			error += pts[i].distance_squared_to(path[i])
			if i:
				length += path[i].distance_to(path[i-1])
				drawn += pts[i].distance_to(pts[i-1])
		if drawn<length*0.57 or drawn>length*1.65: continue
		var tolerance := clampf(12+length*0.07,15,28)
		var cost := sqrt(error/SAMPLES)/tolerance
		if cost<best:
			best = cost
			found = s
	return found
