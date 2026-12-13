@tool
extends RefCounted

const LABELS := ["FIRST CONTACT","EXPERIMENT","REVERSAL","COMBINATION","DEEP SECRET","THE RETURN"]

static func read() -> Array:
	var result := []
	var order = JSON.parse_string(FileAccess.get_file_as_string("res://fieldbook/order.json"))
	if not order is Array:
		push_error("Missing fieldbook/order.json")
		return []
	for slug in order:
		var file := "res://fieldbook/%s.json" % slug
		var family = JSON.parse_string(FileAccess.get_file_as_string(file))
		if family == null or family.slug!=slug or family.rooms.size()!=LABELS.size():
			push_error("Check "+file)
			return []
		family.search = (family.name+" "+family.law+" "+family.why).to_lower()
		for room in family.rooms:
			if room.has("link"):
				var dest: int = order.find(room.link[0])
				if dest<0 or dest==result.size() or int(room.link[1]) not in range(5):
					push_error("Broken partner in "+file+" / "+room.name)
					return []
				room.partner = dest
			for key in room:
				if key!="stage":
					family.search += " "+str(room[key]).to_lower()
		result.append(family)
	for entry in result:
		for room in entry.rooms:
			if room.has("partner"):
				entry.search += " "+result[room.partner].name.to_lower()
	return result
