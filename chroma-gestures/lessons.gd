extends RefCounted

const Op = preload("res://operation.gd")
const P = preload("res://press.gd")

# Title, plates, allowed signs, example, teaching step, new gesture, prompt.
# Each chapter keeps a small vocabulary. Every move is made by drawing.
const ROOMS = [
	["FIRST CHORD","1./12/11",".2/32/22","J","J",0,"JOIN","DRAW FROM THE LEFT PIECE TO THE RIGHT."],
	["BACKBEAT","13/21","42/34","JW","WJ",0,"SWAP","GO ACROSS AND BACK WITHOUT LETTING GO."],
	["PINWHEEL","13./.22","4/1/4","JWR","RJ",0,"ROTATE","SWEEP A QUARTER CIRCLE AROUND THE PIECE."],
	["TWIN BELLS","21/3.","4/2","DJR","DJ",0,"DOUBLE","PULL OUT FROM THE CENTER AND COME BACK."],
	["GLASS LAKE","12./.31","4.1/23.","FRWJ","FJ",0,"FLIP","SWIPE ACROSS A ROW OF TILES, EDGE TO EDGE."],
	["ORGAN PIPES","41./233/..1","42/13","SRWJ","SR",0,"JOIN BELOW","DRAW A U FROM A TO B UNDER BOTH PIECES."],
	["HALF LIGHT","12.3/.441/213.","","PFJS","PFJ",0,"SPLIT","DRAW STRAIGHT THROUGH A SEAM BETWEEN TILES."],
	["BIG BLOOM","12/.3","34.4/1.2.","SXJWR","XJR",0,"GROW","SPIRAL OUT FROM THE CENTER OF A PIECE."],
	["RAIN ORGAN","1.2./3..1/.4.2/21.3","","GFR","GGG",0,"FALL","FLICK FROM THE CENTER TOWARD AN EDGE."],
	["SHUTTLE","1./34/.2","41/.2/13","WIFJG","FIG",1,"WEAVE","STITCH A ZIGZAG ACROSS TWO EQUAL PIECES."],
	["STAINED SKY","42./.1./3.2",".2./2.1/14.","ORWF","RO",1,"PRINT","DRAW A V FROM THE FRONT PIECE TO THE BACK."],
	["GHOST NOTES","1.1/23./.4.","..4/1.3/4.1","KWRG","RKGG",1,"CANCEL","DRAW A Z ACROSS BOTH TO ERASE OVERLAPS."],
	["DIAGONAL","13.2/.441/2.31","","FRPWIJ","PIR",2,"LOOP","LOOP A SQUARE, RELEASE, THEN TURN IT."],
	["ECHO CHAMBER","11224433/11224433/33..4411/33..4411","","PYWIFRG","YPIG",0,"SHRINK","SPIRAL INWARD TO FOLD REPEATED TILES."],
	["PAPER TIGER","1.3/23.","3./.1/24","WRIGPD","RIDG",3,"LOCAL FALL","LOOP A REGION, RELEASE, THEN FLICK INSIDE."],
	["THE LAST CANON","1.3/42./31./2.1","","PRFWIG","PIRGF",-1,"FINALE","COMBINE WHAT YOU KNOW. MATCH EVERY MARK."]
]
const SETTINGS = {
	6:{0:{"cut":3}},
	7:{1:{"reverse":true}},
	8:{1:{"mode":1},2:{"mode":2}},
	9:{0:{"piece":1},2:{"mode":1}},
	10:{1:{"mode":1}},
	11:{3:{"mode":1}},
	12:{1:{"mode":1},2:{"area":Rect2i(0,1,2,2)}},
	13:{3:{"mode":1}},
	14:{3:{"mode":1,"area":Rect2i(2,0,4,3)}},
	15:{0:{"mode":1},2:{"area":Rect2i(1,0,2,2)},3:{"mode":3},4:{"mode":1}}
}

static func start(i:int) -> Array:
	var row:Array = ROOMS[i]
	var rack := [P.read_plate(row[1])]
	if row[2]!="": rack.append(P.read_plate(row[2]))
	return rack

static func route(i:int) -> Array:
	var result := []
	var sequence:String = ROOMS[i][4]
	for j in sequence.length():
		var s := Op.step(sequence[j])
		s.merge(SETTINGS.get(i,{}).get(j,{}),true)
		if s.op=="P" and not s.cut:
			var rack := Op.process_steps(start(i),result,result.size())
			s.cut = Op.cut_at(s,rack[0])
		result.append(s)
	return result

static func available(i:int,s:Dictionary) -> bool:
	if not s or s.op not in ROOMS[i][3]: return false
	if s.reverse and i<7: return false
	if s.op=="R" and s.mode==2 and i<4: return false
	if s.area.has_area() and i<12: return false
	return true

static func goal(i:int) -> Array:
	var steps := route(i)
	return Op.process_steps(start(i),steps,steps.size())
