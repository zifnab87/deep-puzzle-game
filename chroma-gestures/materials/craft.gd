extends "res://stage.gd"

const B = preload("res://materials/bench.gd")
const R = preload("res://materials/rooms.gd")
const K = 40
const ORIGIN = Vector2(32,78)
const MILK = Color("fff5d6")
const IRIS = Color("9498cc")
const TINT = {
	"stone":Color("93bece"), "hollow":Color("a7cebd"), "wax":Color("ffb765"),
	"ribbon":Color("ed7782"), "anchor":Color("8e96b0"), "die":Color("dfa043"),
	"glass":Color("52e4ce"), "mirror":Color("81beff"), "lens":Color("81beff"),
	"iron":Color("92a6b1"), "magnet":Color("ff7956"), "echo":Color("b49aff")
}
const NAMES = {
	"stone":"STONE", "anchor":"ANCHOR", "ribbon":"RIBBON", "hollow":"HOLLOW STONE",
	"wax":"WAX", "die":"BRASS STAMP", "glass":"GLASS", "mirror":"MIRROR",
	"lens":"LOOSE MIRROR", "echo":"RESONANT STONE", "magnet":"MAGNET", "iron":"IRON"
}
const PROPERTIES = {
	"stone":"Drag the stone. Tap to turn around the gold stud.",
	"hollow":"Empty spaces can wrap around other tiles.",
	"anchor":"The bolts hold this tile in place.",
	"ribbon":"Fold the fabric across the stitched seam.",
	"glass":"Clear cells reveal marks. Twins cancel. Different marks clash.",
	"wax":"Press wax on brass to copy a mark. Press again to replace it.",
	"die":"The brass stays here. Its engravings transfer to wax.",
	"mirror":"Land a gold stud here to reflect across the silver line.",
	"lens":"Drag under a stud to reflect. Tap the mirror to turn its axis.",
	"echo":"Move or turn a ringing stone and its twin follows.",
	"magnet":"Bring iron within one empty square. It locks on contact.",
	"iron":"Move it with a magnet. Once attached, they travel as one."
}

var level := 0
var complete := 0
var parts := []
var goal := {}
var saved := []
var hot := ""
var buttons := {}
var focus_id := -1
var chosen := -1
var preview := {}
var animated := {}
var animation_start := -4.0
var cleared_at := -5.0
var finished := false
var book := false
var hint := false
var muted := false
var readout := ""
var readout_until := 0.0
var play_start := -6.0
var hover_cell := Vector2i(-1,-1)
var flash_at := Vector2i(-1,-1)
var flash_begin := -4.0

func center(pos:Vector2i) -> Vector2:
	return ORIGIN+(Vector2(pos)+Vector2(0.5,0.5))*K

func mark(pos:Vector2,n:int,color:Color):
	if not n: return
	var origin := pos-Vector2(10,10)
	badge(origin+Vector2(0,1),EMBLEMS[n-1],Color(1,1,1,0.25),4)
	badge(origin,EMBLEMS[n-1],color,4)

func rivet(pos:Vector2):
	box(pos.x-2,pos.y-2,5,5,INK)
	box(pos.x-1,pos.y-1,3,3,IRIS)
	box(pos.x-1,pos.y,3,1,INK)

func tile_face(kind:String,n:int,stud:bool,axis:int,shine:bool,under:=0):
	var color:Color = TINT[kind]
	if shine: color = color.lightened(0.13)
	var dark := color.darkened(0.66)
	var light := color.lightened(0.49)
	var cut := 3 if kind in ["wax","glass","die"] else 1
	var backing := Color(INK,0.28) if kind=="glass" else DEEP
	box(-19+cut,-19,38-2*cut,39,backing)
	box(-19,-19+cut,38,39-2*cut,backing)
	if kind=="glass":
		draw_rect(Rect2(-18,-18,36,36),Color(color,0.17))
		draw_rect(Rect2(-18,-18,36,36),color,false,2)
		for j in 7:
			box(-14+j,-8-j,2,2,MILK)
			box(9+j,15-j,1,1,light)
		if under and n==under:
			box(-13,-13,26,26,INK)
			jewel(Vector2.ZERO,3,DIM)
			for side in [-1,1]:
				box(9*side-2,0,5,1,TEAL)
		elif n:
			box(-12,-12,24,24,color)
			mark(Vector2.ZERO,n,INK)
		elif under: mark(Vector2.ZERO,under,INK)
	elif kind in ["mirror","lens"]:
		box(-18,-18,36,36,dark)
		box(-16,-16,32,32,Color("3c6087"))
		for i in 12:
			box(-15+i,-5-i,3,2,Color("77adc4"))
			box(3+i,15-i,2,2,Color("77adc4"))
		if axis==0:
			box(-2,-15,4,30,MILK)
			for j in 5:
				box(-12+j,-j,2,j*2+1,TEAL)
				box(10-j,-j,2,j*2+1,TEAL)
		else:
			box(-15,-2,30,4,MILK)
			for j in 5:
				box(-j,-12+j,j*2+1,2,TEAL)
				box(-j,10-j,j*2+1,2,TEAL)
	elif kind=="die":
		box(-17,-17,34,34,BRASS)
		box(-15,-15,30,30,INK)
		for i in 5:
			box(-11+i*5,-17,3,2,GOLD)
			box(-11+i*5,15,3,2,GOLD)
		mark(Vector2.ZERO,n,HONEY_COLOR)
	else:
		box(-18+cut,-18,36-2*cut,36,dark)
		box(-18,-18+cut,36,36-cut*2,dark)
		box(-17,-17+cut,34,32-cut*2,color)
		box(-17+cut,-17,34-cut*2,32,color)
		box(-15,-17,30,2,light)
		box(-17,-14,2,25,light)
		box(14,-13,2,26,color.darkened(0.21))
		box(-14,12,28,2,color.darkened(0.18))
		match kind:
			"stone","hollow":
				for p in [Vector2(11,-12),Vector2(-12,10),Vector2(13,9)]:
					box(p.x,p.y,2,2,color.darkened(0.27))
				if kind=="hollow":
					box(10,-12,4,4,dark)
					box(11,-11,2,2,color)
			"wax":
				for i in 5:
					box(-13+6*i,12+int(i%2),4,2,light)
				if not n:
					draw_circle(Vector2.ZERO,10,color.darkened(0.16))
					draw_circle(Vector2(0,1),8,color)
			"ribbon":
				for j in 8:
					for side in [-1,1]: box(-15+j*4,side*13,2,1,MILK)
			"echo":
				for side in [-1,1]:
					for k in 3: box(-9+8*k,side*13,3,2,MILK)
			"magnet":
				for x in [-12,9]:
					box(x,-14,4,27,dark)
					box(x,-13,4,6,MILK)
				box(-10,10,20,3,dark)
			"iron":
				for i in 5:
					box(-12+5*i,-14,3,2,dark)
					box(-12+5*i,12,3,2,dark)
		mark(Vector2(0,-1),n,INK)
	if kind in B.FIXED:
		for side in [-1,1]:
			for y in [-13,13]: rivet(Vector2(13*side,y))
	elif stud and kind not in ["ribbon","iron"]:
		jewel(Vector2(-13,-13),5,INK)
		jewel(Vector2(-13,-13),3,GOLD)
		box(-14,-15,2,2,MILK)

const HONEY_COLOR = Color("ffe596")

func piece_art(state:Array,j:int,grid:Dictionary,highlight:bool):
	var p:Dictionary = state[j]
	var anchor := center(p.at)
	var stretch := Vector2.ONE
	var angle := 0.0
	var opacity := 1.0
	if not preview and animated and clock-animation_start<0.32:
		var t := smoothstep(0,0.32,clock-animation_start)
		var effect:String = animated.effect
		if j in animated.active:
			if effect in ["TURN","RESONATE"] and animated.tap:
				angle = (t-1)*PI/2
				if p.bond>=0:
					var root := center(state[p.bond].at)
					anchor = root+(anchor-root).rotated(angle)
			if effect=="FOLD":
				stretch.x = 2*t-1
				var hinge:float = ORIGIN.x+p.axis*K
				anchor.x = hinge+(anchor.x-hinge)*stretch.x
			if effect=="CATCH" and p.kind=="iron":
				anchor = center(animated.old[j].at).lerp(anchor,t)
			if effect=="REFLECT" and j==animated.reflect_id:
				stretch[animated.axis] = 2*t-1
			if effect=="IMPRINT" and p.kind=="wax":
				stretch = Vector2.ONE*(1-0.09*sin(PI*t))
	if absf(stretch.x*stretch.y)<0.015: return
	if p.kind=="ribbon":
		for off in p.cells:
			var y := center(p.at+off).y
			for i in 6:
				var x:float = ORIGIN.x+p.axis*K
				box(x-3,y-17+6*i,7,4,DEEP)
				box(x-2,y-17+6*i,5,3,MILK)
	if p.kind in ["echo","magnet","lens"]:
		glow(anchor,TINT[p.kind],27+roundi(sin(clock*4)*3))
	for off in p.cells:
		var pos := anchor+(Vector2(off)*K*stretch).rotated(angle)
		var under := 0
		if p.kind=="glass":
			var stack:Array = grid.get(p.at+off,[])
			if stack.size()==2: under = B.note(state[stack[-1]],p.at+off)
		draw_set_transform(pos.round(),angle,stretch)
		tile_face(p.kind,p.cells[off],off==Vector2i.ZERO,p.axis,highlight,under)
		for d in [Vector2i.RIGHT,Vector2i.DOWN]:
			if p.cells.has(off+d):
				var mid := Vector2(d)*20
				box(mid.x-3,mid.y-3,6,6,TINT[p.kind].darkened(0.2))
				box(mid.x-2,mid.y-2,4,3,TINT[p.kind].lightened(0.4))
		if highlight: draw_rect(Rect2(-19,-19,38,38),MILK,false,1)
		draw_set_transform(Vector2.ZERO)
	if p.kind=="ribbon":
		var ys := {}
		for off in p.cells: ys[off.y] = true
		for row in ys:
			for i in 6:
				var x:float = ORIGIN.x+p.axis*K
				var y:float = anchor.y+row*K-17+6*i
				box(x-3,y,7,4,DEEP)
				box(x-2,y,5,3,MILK)

func frame_box(rect:Rect2,c:Color):
	draw_rect(rect,c,false,1)
	for x in [rect.position.x,rect.end.x]:
		for y in [rect.position.y,rect.end.y]:
			jewel(Vector2(x,y),4,DEEP)
			jewel(Vector2(x,y),2,c)

func board():
	var state:Array = preview.parts if preview and not preview.why else parts
	var grid := B.layers(state)
	var score := B.score(state)
	var shown := focus_id if chosen<0 else chosen
	var active := B.group(parts,shown) if shown>=0 else []
	for y in 5:
		for x in 8:
			var spot := Vector2i(x,y)
			var pos := center(spot)
			var inside := B.FRAME.has_point(spot)
			box(pos.x-19,pos.y-19,38,38,Color("393047") if inside else Color("221f3d"))
			if inside:
				box(pos.x-17,pos.y-17,34,34,Color("30283d"))
				jewel(pos,2,Color("705268"))
			else:
				box(pos.x-1,pos.y-1,2,2,STEEL)
	if preview:
		for id in active:
			var old:Dictionary = parts[id]
			for off in old.cells:
				draw_rect(Rect2(center(old.at+off)-Vector2(17,17),Vector2(34,34)),Color(MILK,0.33),false,1)
	for layer in 3:
		for j in state.size():
			var p:Dictionary = state[j]
			var z := 0 if p.kind in B.TOOLS else 2 if p.kind=="glass" else 1
			if z==layer: piece_art(state,j,grid,j in active)
	frame_box(Rect2(ORIGIN+Vector2(B.FRAME.position)*K-Vector2.ONE*2,Vector2(B.FRAME.size)*K+Vector2.ONE*4),TEAL if finished else GOLD)
	if preview and preview.why or clock<flash_begin+0.6:
		var at:Vector2i = preview.at if preview and preview.why else flash_at
		var cell := at.clamp(Vector2i.ZERO,B.BOARD.size-Vector2i.ONE)
		var p := center(cell)
		frame_box(Rect2(p-Vector2(18,18),Vector2(36,36)),RED)
		jewel(p,8,RED)
		label(p.x,p.y-3,"!",INK,1,true)
	if chosen>=0 and not preview:
		glow(center(parts[chosen].at),GOLD,24)

func target_art():
	var state:Array = preview.parts if preview and not preview.why else parts
	var score := B.score(state)
	var count := 0
	var n := 0
	for y in 3:
		for x in 3:
			var at := B.FRAME.position+Vector2i(x,y)
			var pos := Vector2(496+x*38,109+y*38)
			var symbol:int = goal.get(at,0)
			var ok:bool = score.get(at,0)==symbol
			var playing:bool = symbol>0 and clock-play_start>n*0.115 and clock-play_start<n*0.115+0.24
			if symbol: n += 1
			if symbol and ok: count += 1
			var ink := TEAL if ok and symbol else HONEY_COLOR
			box(pos.x-18,pos.y-18,36,36,ink.darkened(0.35) if symbol else STEEL)
			box(pos.x-17,pos.y-17,34,34,Color("33304c") if symbol else PANEL)
			if symbol:
				if playing: glow(pos,GOLD,26)
				mark(pos,symbol,MILK if playing else ink)
				if ok: box(pos.x-7,pos.y+13,14,2,TEAL)
			else: jewel(pos,2,DIM)
	frame_box(Rect2(475,88,118,118),GOLD)
	label(534,218,"%d / %d MARKS"%[count,goal.size()],TEAL if count==goal.size() else LILAC,1,true)
	if count==goal.size() and not B.matches(state,goal):
		label(534,231,"FIT EVERY PIECE INSIDE",GOLD,1,true)
