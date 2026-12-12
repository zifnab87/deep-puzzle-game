extends "res://stage.gd"

const S = preload("res://spells.gd")
const Op = preload("res://operation.gd")
const SHADE = DEEP
const HONEY = GOLD
const JADE = TEAL
const PAPER = IVORY
const SEA = STEEL
var rack := []
var focus := {}
var pair_pick := []
var plus_line := []
var candidate := {}
var forms := []
var stroke := PackedVector2Array()

func thread(line:PackedVector2Array,c:Color,t:=1.0):
	var n := mini(line.size(),1+int(t*(line.size()-1)))
	if n<2: return
	var path := line.slice(0,n)
	draw_polyline(path,Color(SHADE,0.82),4)
	draw_polyline(path,c,1.8)
	jewel(path[0],2,c)
	jewel(path[-1],4,PAPER)
	glow(path[-1],c,10)

func clear_selection():
	focus = {}
	pair_pick = []
	plus_line = []
	candidate = {}

func chosen_rect(boxes:Array) -> Rect2:
	var b:Dictionary = boxes[focus.piece]
	var r:Rect2i = focus.area
	return Rect2(b.rect.position+Vector2(r.position)*b.k,Vector2(r.size)*b.k)

func join_center() -> Vector2:
	var boxes := S.layout(rack)
	var a:Rect2 = boxes[pair_pick[0]].rect
	var b:Rect2 = boxes[pair_pick[1]].rect
	var center := (a.get_center()+b.get_center())*0.5
	if a.get_center().y==b.get_center().y:
		center.x = (minf(a.end.x,b.end.x)+maxf(a.position.x,b.position.x))*0.5
	center.y = clampf(center.y,138,207)
	return center

func plus_join() -> Dictionary:
	var center:Vector2 = (plus_line[0]+plus_line[1])/2
	var pos := join_center()
	var vertical := absf(center.y-pos.y)>40
	var join := Op.step("S" if vertical else "J")
	join.reverse = (pair_pick[0]>pair_pick[1])!=(vertical and center.y<pos.y)
	if rack.size()>2:
		join.pair = [mini(pair_pick[0],pair_pick[1]),maxi(pair_pick[0],pair_pick[1])]
	return join

func sweep(rect:Rect2) -> Dictionary:
	# Record the farthest angular travel so a short return stroke forming
	# the head of a hand-drawn arrow cannot undo its shaft.
	var line := S.sample(stroke)
	if not line: return {}
	var center := rect.get_center()
	var scale_by := rect.size*0.5+Vector2.ONE*14
	var prev := (line[0]-center)/scale_by
	if prev.length()<0.56 or prev.length()>2.2: return {}
	var angle := 0.0
	var peak := 0.0
	for p in line:
		var v := (p-center)/scale_by
		if v.length()<0.46 or v.length()>2.45:
			if absf(peak)>0.88: break
			return {}
		angle += prev.angle_to(v)
		if absf(angle)>absf(peak): peak = angle
		prev = v
	if absf(peak)<0.89 or absf(peak)>4.47: return {}
	var s := Op.step("R")
	s.piece = focus.piece
	s.mode = 2 if absf(peak)>2.43 else 0 if peak>0 else 1
	if focus.area.size!=Op.size_of(rack[s.piece]): s.area = focus.area
	return s

func interpret() -> Dictionary:
	if stroke.size()<2: return {}
	var boxes := S.layout(rack)
	if pair_pick:
		if plus_line:
			var a:Vector2 = plus_line[0]
			var b:Vector2 = plus_line[1]
			var d := stroke[-1]-stroke[0]
			var center := (a+b)/2
			if absf((b-a).normalized().dot(d.normalized()))<0.7 and center.distance_to((stroke[0]+stroke[-1])/2)<36:
				return plus_join()
		return {}
	var coil := S.spiral(stroke)
	if coil and not focus:
		var s := Op.step("X" if coil>0 else "Y")
		var at := stroke[0] if coil>0 else stroke[-1]
		var dist := INF
		for j in boxes.size():
			var d:float = boxes[j].rect.get_center().distance_to(at)
			if d<dist:
				s.piece = j
				dist = d
		return s
	var cut := S.seam(stroke,boxes,focus)
	if cut: return cut
	var best := S.recognize(stroke,forms)
	if best and best.op=="P": return {}
	if focus and (not best or best.op=="R"):
		var turn := sweep(chosen_rect(boxes))
		if turn: return turn
	return best

func rim(rect:Rect2,c:Color):
	draw_rect(rect,c,false,1)
	for x in [rect.position.x,rect.end.x]:
		for y in [rect.position.y,rect.end.y]: jewel(Vector2(x,y),2,c)

func arrow_tip(path:PackedVector2Array,c:Color):
	if path.size()<3: return
	var point := path[-1]
	var tangent := (point-path[maxi(0,path.size()-4)]).normalized()
	var wing := tangent.orthogonal()
	for side in [-1,1]:
		var tail:Vector2 = point-tangent*9+wing*side*6
		draw_line(point,tail,SHADE,5)
		draw_line(point,tail,c,2)

func turn_guide(selection:Rect2):
	var r := selection.size*0.5+Vector2(14,14)
	var center := selection.get_center()
	for sign_x in [-1,1]:
		var path := PackedVector2Array()
		var quarter:bool = focus.area.size.x==focus.area.size.y or focus.area.size==Op.size_of(rack[focus.piece])
		var n := 30 if quarter else 60
		for i in n+1:
			var angle := i*PI/60
			var v := Vector2(sin(angle)*sign_x,-cos(angle))
			var offset := Vector2(signf(v.x)*sqrt(absf(v.x)),signf(v.y)*sqrt(absf(v.y)))
			path.append(center+r*offset)
		var bright:bool = candidate and candidate.op=="R" and (candidate.mode==2 or (candidate.mode==0)==(sign_x==1))
		var color := JADE if bright else HONEY
		draw_polyline(path,Color(SHADE,0.93),4)
		draw_polyline(path,color,1.5)
		arrow_tip(path,color)
		var t := minf(1,fposmod(clock,1.8)/1.35)
		var point := path[roundi(t*n)]
		glow(point,color,9)
		jewel(point,2,PAPER)
	jewel(center-Vector2(0,r.y),4,PAPER)
