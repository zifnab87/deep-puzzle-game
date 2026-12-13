@tool
extends RefCounted
const Book = preload("res://numbers.gd")
const SAVE := "user://numerarium_v3.cfg"
const LEGACY := "user://numerarium_v2.cfg"
const GIFTS := [
	[1,"Lantern","L lights up multiples, divisors or a chosen family."],
	[3,"Long reach","Pick up a number from 8 m away."],
	[5,"Compass","Q leads to the nearest glowing stack, or any stack with the lantern off."],
	[8,"Stack lift","Shift-click to take as many copies from a stack as fit."],
	[12,"Deep pockets","Space for six copies. Move faster on foot."],
	[16,"Lodestone","Hold Space to pull in nearby copies. Follows the lantern."],
	[24,"Express post","E sends one selected copy to your pinned cabinet from anywhere."],
	[40,"Travel chest","Carry eight copies at once."],
	[60,"Seven-league boots","Guided walks become faster. The lodestone reaches twice as far."],
	[100,"Far sight","Pick up any visible number without walking."],
	[150,"Quick post","Ctrl-click one stack to send its top copy to the pinned cabinet."],
	[250,"Star compass","Press G to draw a single glowing copy from anywhere."]
]
var floor_id := 0
var pinned := ""
var light := ""
var operand := 2
var lit := {}
var testing := false
var storage := SAVE
var save_result := OK
var bag := []
var stock := []
var filed := {}
var rules := Book.HEAD.keys()
var rows := {}
var marks := {}
var families := {}
var active := 0
var earned := 0
var required := 0
var mistakes := 0
var muted := false
var light_graphics := false
var sensitivity := 1.0
var zoom := 1.0
var restored := false
var read_error := false
var location := Vector3(0,3.8,-0.65)
var facing := Vector2(0,-0.284)

func _init(test:=false,path:=SAVE):
	testing = test
	storage = path
	for k in rules:
		rows[k] = []
		marks[k] = []
	for n in range(1,Book.LIMIT+Book.SPECIAL.size()+1):
		stock.append(n)
		families[n] = []
		for k in rules:
			if Book.fits(k,n):
				rows[k].append(n)
				families[n].append(k)
				required += 1
		assert(not families[n].is_empty())
	if not testing:
		var source := storage
		if not FileAccess.file_exists(source):
			if FileAccess.file_exists(storage + ".bak"):
				source = storage + ".bak"
			elif storage == SAVE:
				source = LEGACY
		if FileAccess.file_exists(source):
			restored = restore(source)
			read_error = not restored
	rebuild_light(false)

# A fresh state is populated off-screen first. Bad slots never replace the
# current game. Rebuilding marks by rank repairs older filing-order saves.
func restore(path: String) -> bool:
	var file := ConfigFile.new()
	if file.load(path) != OK or not file.has_section_key("hall","filed"):
		return false
	var saved = file.get_value("hall","filed")
	if not saved is Dictionary:
		return false
	for copy_id in saved:
		if not copy_id is int or not valid(copy_id):
			return false
		var k = saved[copy_id]
		var n := number(copy_id)
		if k not in rules or n not in rows[k] or n in marks[k]:
			return false
		marks[k].insert(marks[k].bsearch(n),n)
		filed[copy_id] = k
		earned += 1
	var hand = file.get_value("hall","hand",[])
	if not hand is Array:
		return false
	for copy_id in hand:
		if not copy_id is int or not available(copy_id) or full():
			return false
		bag.append(copy_id)
	var selected = file.get_value("hall","active",0)
	if selected in bag:
		active = selected
	for field in ["floor","misses","operand"]:
		if not file.get_value("hall",field,0) is int:
			return false
	for field in ["sensitivity","zoom"]:
		if typeof(file.get_value("hall",field,1.0)) not in [TYPE_INT, TYPE_FLOAT]:
			return false
	var place = file.get_value("hall","location",location)
	var look = file.get_value("hall","facing",facing)
	if not place is Vector3 or not look is Vector2 or not place.is_finite() or not look.is_finite():
		return false
	if not file.get_value("hall","mute",false) is bool:
		return false
	mistakes = file.get_value("hall","misses",0)
	muted = file.get_value("hall","mute",false)
	light_graphics = file.get_value("hall","light_graphics",false) == true
	sensitivity = clampf(file.get_value("hall","sensitivity",1.0),0.25,2.5)
	zoom = clampf(file.get_value("hall","zoom",1.0),0.7,1.8)
	floor_id = clampi(file.get_value("hall","floor",0),0,1)
	var pin = file.get_value("hall","pin","")
	var lamp = file.get_value("hall","lamp","")
	pinned = pin if pin in rules else ""
	if lamp in ["multiple","divisor","factors"] or (lamp == "family" and pinned != ""):
		light = lamp
	operand = clampi(file.get_value("hall","operand",2),1,Book.LIMIT)
	location = Vector3(clampf(place.x,-21.75,21.75),clampf(place.y,2.8+floor_id*12,3.8+floor_id*12),clampf(place.z,-21.75,21.75))
	facing = Vector2(look.x,clampf(look.y,-1.47,0.86))
	return true

func save():
	if testing:
		return
	save_result = ERR_FILE_CORRUPT if read_error else write_to(storage)

func write_to(path: String) -> Error:
	var file := ConfigFile.new()
	var data := {
		"floor": floor_id, "pin": pinned, "lamp": light, "operand": operand,
		"filed": filed, "hand": bag, "active": active, "misses": mistakes,
		"mute": muted, "light_graphics": light_graphics, "sensitivity": sensitivity, "zoom": zoom,
		"location": location, "facing": facing,
		"time": Time.get_datetime_string_from_system(false,true)
	}
	for key in data:
		file.set_value("hall",key,data[key])
	# Stage each save next to its destination. Keep the last complete file
	# available if a write is interrupted.
	var temp := path + ".tmp"
	var error := file.save(temp)
	if error != OK:
		return error
	var directory := DirAccess.open(path.get_base_dir())
	if not directory:
		return DirAccess.get_open_error()
	var name := path.get_file()
	if directory.file_exists(name):
		error = directory.rename(name,name + ".bak")
		if error != OK:
			return error
	error = directory.rename(name + ".tmp",name)
	if error != OK and directory.file_exists(name + ".bak"):
		directory.rename(name + ".bak",name)
	return error

func capacity() -> int:
	return 8 if earned>=40 else (6 if earned>=12 else 4)

func reach() -> float:
	return 60.0 if earned>=100 else (8.0 if earned>=3 else 7.0)

func throw_range() -> float:
	return 11.0 if earned>=12 else 9.0

func full() -> bool:
	return bag.size()>=capacity()

# IDs 8, 2008, 4008 and 6008 are four interchangeable physical books.
# No ID has a preassigned destination.
func number(copy_id:int) -> int:
	return ((copy_id-1)%2000)+1 if copy_id>0 else 0

func valid(copy_id:int) -> bool:
	return copy_id>0 and number(copy_id) in families and (copy_id-1)/2000<families[number(copy_id)].size()

func available(copy_id:int) -> bool:
	return valid(copy_id) and copy_id not in filed and copy_id not in bag

func pile(n:int) -> Array:
	var result := []
	for i in families[n].size():
		var copy_id:int = n+i*2000
		if available(copy_id): result.append(copy_id)
	return result

func restored_numbers() -> int:
	var total := 0
	for n in stock:
		if missing(n).is_empty(): total += 1
	return total

func count(k:String) -> int:
	return marks[k].size()

func complete(i:int) -> bool:
	return count(rules[i])==rows[rules[i]].size()

func completed() -> int:
	var result := 0
	for i in rules.size():
		if complete(i): result += 1
	return result

func done() -> bool:
	return filed.size()==required

func missing(n:int) -> Array:
	var result := []
	for k in families[n]:
		if n not in marks[k]: result.append(k)
	return result

func tally(n:int) -> String:
	var total:int = families[n].size()
	return "%d / %d"%[total-missing(n).size(),total]

func select(copy_id:int) -> bool:
	if copy_id not in bag: return false
	active = copy_id
	save()
	return true

func take(n:int) -> bool:
	if full() or n not in stock: return false
	var books := pile(n)
	if books.is_empty(): return false
	var copy_id:int = books.front()
	bag.append(copy_id)
	if light=="family": lit.erase(n)
	return select(copy_id)

func release(copy_id:=0) -> int:
	if copy_id==0: copy_id = active
	if copy_id not in bag: return 0
	var n := number(copy_id)
	bag.erase(copy_id)
	if light=="family": update_beacon(n)
	if copy_id==active: active = 0
	save()
	return n

# A delayed walk can only deliver the original selected copy to one shelf.
func stamp(copy_id:int,k:String) -> String:
	if copy_id==0 or active!=copy_id or copy_id not in bag or k not in rules: return "select"
	var n := number(copy_id)
	if n in marks[k]: return "repeat"
	if not Book.fits(k,n):
		mistakes += 1
		save()
		return "wrong"
	marks[k].insert(marks[k].bsearch(n),n)
	filed[copy_id] = k
	earned += 1
	bag.erase(copy_id)
	if light=="family": update_beacon(n)
	active = 0
	save()
	return "ok"

func floor_rules() -> Array:
	return rules.slice(floor_id*12,floor_id*12+12)

func lamp_text() -> String:
	match light:
		"multiple": return "Multiples of %d"%operand
		"divisor": return "Divisors of %d"%operand
		"factors": return "%d prime factors"%operand
		"family": return Book.HEAD[pinned][0]
	return "Lantern off"

# Family guidance only needs one copy of each value. Suppress further
# compass and magnet pickups while that value is already being carried.
func update_beacon(n:int):
	lit.erase(n)
	if pinned not in rules or n not in rows[pinned] or n in marks[pinned]: return
	for copy_id in bag:
		if number(copy_id)==n: return
	lit[n] = true

func rebuild_light(write:=true):
	lit.clear()
	for n in stock:
		if light=="family" and pinned in rules:
			update_beacon(n)
		elif n<=Book.LIMIT:
			if light=="multiple" and n%operand==0: lit[n] = true
			if light=="divisor" and operand%n==0: lit[n] = true
			if light=="factors" and Book.factors(n).size()==operand: lit[n] = true
	if write: save()

func shown(n:int) -> bool:
	return light=="" or n in lit
