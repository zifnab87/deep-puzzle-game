extends RefCounted

const B = preload("res://materials/bench.gd")
const CHAPTERS = ["THE WORKSHOP","THE SEAM","THE REFLECTION","THE IMPRESSION","THE ABSENCE","THE RESONANCE","THE MACHINE","THE CANON"]
const COLORS = ["ffba75","ffa1a6","84d4ff","ffce58","71ebcd","c5a6ff","ff9573","f9df97"]

# Fixtures have rivets or a stitched edge. A piece's first cell is its stud.
# The same material definitions and board rules apply across all chapters.
const DATA = [
	["FIRST LIGHT","12./.3./...","Drag the stone into the gold frame.","Every tile on a stone travels together.",
		[["stone",1,2,"12/.3"]]],
	["QUARTER TURN","31./.2./...","Tap a stone to turn it around its stud.","A tap turns the entire stone clockwise.",
		[["stone",2,2,"12/3."]]],
	["COUNTERPOINT","113/2.4/...","Fit both stones inside the frame.","Two pieces can share an edge.",
		[["stone",0,1,"1/2"],["stone",3,2,"34/1."]]],
	["THE RED THREAD","1../23./...","Pull the ribbon across its stitched edge.","The seam holds fast. The fabric folds over.",
		[["ribbon",4,1,"1/2",5],["anchor",6,2,"3"]]],
	["BOOKBINDING","314/.24/...","Fold the ribbon and place the stone.","Read the ribbon from the seam outward.",
		[["ribbon",3,1,"13/2.",5],["stone",1,3,"44"]]],
	["KEYHOLE","143/222/31.","The riveted tile stays where it is.","A hole can fit around a fixed tile.",
		[["hollow",0,1,"1.3/222"],["anchor",6,1,"4"],["ribbon",3,3,"13",5]]],
	["SILVER WATER","21./.3./...","Drop the stone's stud on the silver mirror.","The mirror reverses left and right.",
		[["stone",0,1,"12/3."],["mirror",3,2,"0"]]],
	["STILL LAKE",".4./12./..3","Look at the direction of the silver line.","A horizontal mirror exchanges top and bottom.",
		[["stone",1,2,"12/.4"],["mirror",3,2,"0",1],["anchor",7,3,"3"]]],
	["THE OTHER SIDE","321/234/..1","Build around the rivet.","A reflected stone can still turn.",
		[["hollow",0,1,"123/4.2"],["mirror",3,2,"0"],["anchor",6,2,"3"],["stone",2,4,"1"]]],
	["SOFT WAX",".../12./...","Press the wax onto the engraved brass.","Each wax tile remembers the mark underneath.",
		[["wax",1,3,"00"],["die",2,1,"12"]]],
	["TYPESETTER",".../143/...","Try collecting marks from both stamps.","Only the cells touching brass change.",
		[["wax",0,2,"000"],["die",1,0,"123"],["die",3,3,"4"]]],
	["REVERSE PRINT","21./.34/...","Make an impression that faces the other way.","Wax keeps its marks when reflected.",
		[["wax",0,1,"00/0."],["die",2,0,"12/3."],["mirror",3,3,"0"],["anchor",7,2,"4"]]],
	["CLEAR AS DAY","31./24./...","Slide the glass over the riveted tiles.","Clear glass lets a mark show through.",
		[["glass",1,2,"01/20"],["anchor",5,1,"3./.4"]]],
	["SILENCE","1.3/..1/...","Try covering a mark with its twin.","Equal marks under glass vanish together.",
		[["anchor",5,1,"123/.4."],["glass",1,1,"2./41"]]],
	["A MISSING NOTE","1../.34/...","Make an impression, then leave a silence.","The same mark can add a note or remove it.",
		[["wax",0,0,"00/00"],["die",2,0,"12/43"],["glass",0,3,"02./4.4"]]],
	["CALL AND ANSWER","1.3/2.4/...","Drag either ringing piece and watch its twin.","Resonance carries motion across empty space.",
		[["echo",1,2,"1/2"],["echo",3,2,"3/4"]]],
	["IN UNISON","1.3/2.4/.1.","What happens when one twin turns?","Both turn around their own studs.",
		[["echo",1,2,"12"],["echo",3,2,"34"],["anchor",6,3,"1"]]],
	["ONE STILL VOICE","21./.4./.34","Can you affect just one of the twins?","Only a stud touching the mirror reflects.",
		[["echo",0,1,"12"],["echo",0,3,"34"],["mirror",3,1,"0"],["anchor",6,2,"4"]]],
	["LODESTONE",".../.41/...","Bring the magnet close to the iron.","Iron jumps one gap and travels with its magnet.",
		[["magnet",0,2,"4"],["iron",4,2,"1"]]],
	["THE LOOKING GLASS","32./.1./...","The silver mirror has no rivets this time.","A loose mirror can travel under a stud.",
		[["stone",2,1,"23/1."],["lens",0,3,"0"]]],
	["POLARITY",".../214/.3.","Build a machine, then change its reflection.","The iron stays attached in the mirror.",
		[["magnet",0,1,"4"],["iron",4,1,"12/3."],["lens",1,4,"0"]]],
	["PALIMPSEST","32./.1./23.","Fold, print and reflect on the same board.","The frame must contain every loose piece.",
		[["wax",0,0,"00/0."],["die",2,0,"23/1."],["mirror",3,2,"0"],["ribbon",3,3,"32",5]]],
	["A REST BETWEEN","..3/2../.4.","Silence two notes without separating the twins.","Clear cells do not erase the notes below.",
		[["echo",0,0,"1/2"],["echo",2,0,"3/4"],["glass",1,2,"1../..4/.4."]]],
	["THE LAST CANON","1.4/.2./31.","Give the whole frame a single voice.","One layer changes what you hear in another.",
		[["wax",0,0,"000"],["die",1,2,"421"],["lens",3,4,"0"],["glass",4,3,"02./.2."],["ribbon",3,3,"13",5]]]
]

static func start(i:int) -> Array:
	var result := []
	for a in DATA[i][4]:
		result.append(B.piece(a[0],a[1],a[2],a[3],a[4] if a.size()>4 else 0))
	return result

static func target(i:int) -> Dictionary:
	return B.score([B.piece("stone",B.FRAME.position.x,B.FRAME.position.y,DATA[i][1])])
