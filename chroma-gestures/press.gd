extends RefCounted

# A plate is a rectangle of characters. Dots are timed rests.
# The left plate is always A. Functions never mutate their input.
const INFO = {
	"J":["JOIN","SET B TO THE RIGHT OF A. ALIGN THE TOPS."],
	"S":["STACK","PUT B UNDER A. ALIGN THE LEFT EDGES."],
	"W":["SWAP","EXCHANGE A AND B."],
	"R":["TURN","ROTATE A ONE QUARTER TURN CLOCKWISE."],
	"D":["DOUBLE","COPY A TO ITS RIGHT. THE TWO COPIES STAY JOINED."],
	"F":["FLIP","REFLECT A LEFT TO RIGHT."],
	"P":["SPLIT","CUT ONE EVEN WIDTH PLATE IN HALF. LEFT IS A."],
	"X":["GROW","EACH TILE OF A BECOMES A TWO BY TWO SQUARE."],
	"G":["FALL","DROP THE TILES OF A DOWN EACH COLUMN IN ORDER."],
	"I":["WEAVE","ALTERNATE COLUMNS OF EQUAL SIZE PLATES. A GOES FIRST."],
	"O":["PRINT","STAMP A OVER B. DOTS LET B SHOW. MATCH BOTH SIZES."],
	"K":["CANCEL","OVERLAPS VANISH. KEEP THE OTHER TILES. MATCH BOTH SIZES."]
}

static func read_plate(s:String) -> Array:
	return Array(s.split("/"))

static func initial(d:Dictionary) -> Array:
	var result := [read_plate(d.a)]
	if d.has("b"): result.append(read_plate(d.b))
	return result

static func run(rack:Array,op:String) -> Array:
	var a:Array = rack[0]
	var b:Array = rack[1] if rack.size()>1 else []
	var w:int = a[0].length()
	var h := a.size()
	var out := []
	var keep := not b.is_empty()
	if op in ["J","S","W","I","O","K"]:
		if b.is_empty(): return []
		keep = false
		if op in ["I","O","K"] and (h!=b.size() or w!=b[0].length()): return []
	match op:
		"W": return [b,a]
		"J":
			for i in maxi(h,b.size()):
				var l:String = a[i] if i<h else ".".repeat(w)
				var r:String = b[i] if i<b.size() else ".".repeat(b[0].length())
				out.append(l+r)
		"S":
			for row in a+b:
				out.append(row.rpad(maxi(w,b[0].length()),"."))
		"R":
			for x in w:
				var s := ""
				for y in h: s += a[h-y-1][x]
				out.append(s)
		"D":
			for row in a: out.append(row+row)
		"F":
			for row in a: out.append(row.reverse())
		"X":
			for row in a:
				var s := ""
				for v in row: s += v+v
				out.append(s)
				out.append(s)
		"G":
			out.resize(h)
			out.fill("")
			for x in w:
				var col := ""
				for row in a:
					if row[x]!=".": col += row[x]
				col = col.lpad(h,".")
				for y in h: out[y] += col[y]
		"I","O","K":
			for y in h:
				var row := ""
				for x in w:
					var v:String = a[y][x]
					var u:String = b[y][x]
					if op=="I": row += v+u
					elif op=="K" and u!="." and v!=".": row += "."
					else: row += u if v=="." else v
				out.append(row)
		_: return []
	if out.size()>8 or out[0].length()>8: return []
	return [out,b] if keep else [out]
