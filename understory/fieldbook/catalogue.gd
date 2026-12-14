extends RefCounted
## Each bed has three authored maps. The last three crossings weave it into
## another bed. Routes belong exclusively to the demonstration player.
const TITLES = ["First sight", "Second use", "Hidden use", "The far bank", "Double stitch", "The cipher"]
const CLIMATES = ["grove","rain","coast","frost","mill","kiln","ink","cave","dusk","night"]
const UNDERPATH = "wxsUxpRwddRRdd"
const REVEALS = [
	"The leaf above the start has a red pin. A loose stitch runs to a faint pink glint.",
	"W opens the way to the marked leaf. Use X there, then walk back down with S.",
	"Fly up to the pin before releasing X. That puts wings and brass on the same spot.",
	"Pluck with Space while the moth and bobbin overlap. The old seam becomes a second bank.",
	"Light opens green leaves from beside them. A pink leaf has a dark centre. Eclipse it with the moth.",
	"One position supports two steps. The shadow opens pink and the fringe opens green.",
	"Bring the moth over the second pink leaf. Step through its shadow to the rose."
]
const NOTES = [
	"The two gold cups face each other. Is the line between you straight?",
	"The brass bridge wants weight on the red stitch behind you.",
	"Two halves of an inscription glow near your moth. Watch the shapes its flight leaves."
]
const PASSAGES = [
	"Stand on the left cup. Fly two tiles right to the other cup and pluck with Space.",
	"At the red pin, tap X, wait with E, then tap X. Walk right while the bobbin holds the pin.",
	"The gap in each mark faces the way to fly. Read both pairs from left to right. C recalls the moth."
]

static func read():
	var list = []
	for row in FileAccess.get_file_as_string("res://fieldbook/beds.txt").split("\n", false):
		if row.begins_with("#"):
			continue
		var fields = row.split("|")
		if row.begins_with("@"):
			var links = []
			for n in fields[4].split(" "):
				links.append(int(n)-1)
			list.append({"name":fields[0].substr(1),"icon":fields[1],"law":fields[2],"secret":fields[3],"links":links,"beds":[]})
		else:
			list.back().beds.append({"title":fields[0],"map":fields[1],"route":fields[2].replace(" ",""),"tell":fields[3]})
	return list

static func build(items:Array, id:int, trial:int) -> Dictionary:
	var a = items[id]
	var slot = trial%3
	var first = a.beds[slot]
	var link = a.links[slot]
	var second = items[link].beds[[1,2,0][slot]]
	var beds = [first]
	var ids = [id]
	var route:String = first.route
	var title:String = first.title
	var runes = cipher(id,link)
	if trial>=3:
		beds.append(second)
		ids.append(link)
		title = a.name+"  ×  "+items[link].name
		var passage = ["cRRpdd", "xexdd", "c"+runes+"dd"][slot]
		route += passage+"c"+second.route
	return {"id":id,"trial":trial,"title":title,"ids":ids,"beds":beds,"route":route,"runes":runes,
		"biome":CLIMATES[posmod((id-1)/5+trial,10)] if id else "mill"}

static func cipher(id:int,link:int) -> String:
	# Two strokes for each shore. At the centre of an 11 x 5 board
	# each pair returns to the middle row or stays on it.
	var strokes = ["UD","DU","RL","UR","DR","RR","RU","RD"]
	return strokes[(id*3+link)%8]+strokes[(link*7+id/5)%8]
