@tool
extends EditorPlugin

# Only the active editor's session may consume a request. No server, command
# interpreter, remote code, or paths supplied by the caller.
const ROOT = "res://.godot/rain_bridge/"
var session := ""
var last_id := ""
var poll: Timer

func _enter_tree() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	session = "%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	_write("session.txt", session)
	poll = Timer.new()
	add_child(poll)
	poll.timeout.connect(_read_request)
	poll.start(0.25)

func _exit_tree() -> void:
	if is_instance_valid(poll):
		poll.queue_free()
	if FileAccess.file_exists(ROOT+"session.txt") and FileAccess.get_file_as_string(ROOT+"session.txt") == session:
		_write("session.txt", "")

func _write(file_name: String, data: String) -> void:
	var file := FileAccess.open(ROOT+file_name,FileAccess.WRITE)
	if file:
		file.store_string(data)
		file.close()

func _nodes(node: Node, result: Array, depth: int) -> void:
	if result.size() >= 500 or depth > 24:
		return
	var script = node.get_script()
	result.append({"name":node.name,"type":node.get_class(),"depth":depth,
		"script":script.resource_path if script else ""})
	for child in node.get_children():
		_nodes(child,result,depth+1)

func _read_request() -> void:
	if not FileAccess.file_exists(ROOT+"request.txt"):
		return
	var msg := FileAccess.get_file_as_string(ROOT+"request.txt").strip_edges().split(" ")
	if msg.size() != 3 or msg[0] != session or msg[1] == last_id:
		return
	last_id = msg[1]
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ROOT+"request.txt"))
	var reply := {"id":last_id, "session":session, "version":Engine.get_version_info().string,
		"project":ProjectSettings.get_setting("application/config/name")}
	match msg[2]:
		"status": pass
		"capture":
			var view := EditorInterface.get_base_control().get_viewport()
			var frame := view.get_texture().get_image()
			if frame and not frame.is_empty() and frame.save_png(ROOT+"editor.png") == OK:
				reply.image = "editor.png"
			else:
				reply.error = "No editor image available"
		"play":
			if not EditorInterface.is_playing_scene():
				EditorInterface.play_main_scene()
		"stop":
			if EditorInterface.is_playing_scene():
				EditorInterface.stop_playing_scene()
		"scan":
			EditorInterface.get_resource_filesystem().scan()
		_: reply.error = "Unsupported request"
	var root := EditorInterface.get_edited_scene_root()
	reply.playing = EditorInterface.is_playing_scene()
	reply.scene = root.scene_file_path if root else ""
	reply.nodes = []
	if root:
		_nodes(root,reply.nodes,0)
	_write("response.json",JSON.stringify(reply))
