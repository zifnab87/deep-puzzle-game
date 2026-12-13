@tool
extends RefCounted
const PLAYS := preload("res://art/stage.gd").PLAYS
const LABELS := ["FIRST CONTACT","EXPERIMENT","REVERSAL","COMBINATION","DEEP SECRET","THE RETURN"]

static func read() -> Array:
	var result := []
	for animation in PLAYS:
		var slug: String = animation.resource_path.get_file().get_basename()
		var file := "res://fieldbook/%s.json" % slug
		var family = JSON.parse_string(FileAccess.get_file_as_string(file))
		if family == null or family.slug!=slug or family.rooms.size()!=LABELS.size():
			push_error("Check "+file)
			return []
		family.search = JSON.stringify(family).to_lower()
		result.append(family)
	return result
