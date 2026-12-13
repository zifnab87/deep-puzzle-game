extends Control
## The index and reader share one modal, so transport keys cannot move
## the stage while the reader is typing.
const Pixel = preload("res://art/pixel.gd")
const Entry = preload("res://ui/entry.tscn")
const PAGE_SIZE := 10

signal selected(index: int, step: int)
signal related(index: int, step: int)
signal dismissed
signal notes_changed

var entries: Array = []
var filtered := []
var bookmarks: Array = []
var notes: Dictionary = {}
var page := 0
var current := 0
var prepared := false
var typing := false

func setup(catalogue: Array, favorites: Array, memos: Dictionary):
	entries = catalogue
	bookmarks = favorites
	notes = memos
	%ThemeFilter.add_item("All mechanics")
	for group in ["Motion & forces","Space & light","Sound & time","Living systems","Signs & interfaces"]:
		%ThemeFilter.add_item(group)
	for i in PAGE_SIZE:
		var button := Entry.instantiate()
		%Grid.add_child(button)
		button.pressed.connect(choose.bind(i))
	%ThemeFilter.item_selected.connect(filter_changed)
	%Search.text_changed.connect(filter_changed)
	%Search.text_submitted.connect(func(_value):
		if not filtered.is_empty():
			choose(0))
	%OnlySaved.toggled.connect(filter_changed)
	%Reset.pressed.connect(reset)
	%PageNext.pressed.connect(turn_page.bind(1))
	%PageBack.pressed.connect(turn_page.bind(-1))
	%Close.pressed.connect(func(): dismissed.emit())
	%Notebook.text_changed.connect(edit)
	%Text.meta_clicked.connect(open_link)
	%Copy.pressed.connect(copy_page)
	prepared = true

func open_link(meta):
	var target := str(meta).split("/")
	if target.size()==2:
		related.emit(int(target[0]),int(target[1]))
	else:
		selected.emit(current,int(meta))

func open_index(index: int, saved: bool):
	current = index
	show()
	%Index.show()
	%Reader.hide()
	%OnlySaved.set_pressed_no_signal(saved)
	%Search.clear()
	%ThemeFilter.select(0)
	filter_changed()
	if not saved:
		page = current / PAGE_SIZE
		populate()
	%Search.grab_focus()

func reset():
	%Search.clear()
	%ThemeFilter.select(0)
	%OnlySaved.set_pressed_no_signal(false)
	filter_changed()
	%Search.grab_focus()

func filter_changed(_event = null):
	if not prepared:
		return
	page = 0
	filtered.clear()
	var query: String = %Search.text.strip_edges().to_lower()
	var theme_index: int = %ThemeFilter.selected - 1
	for i in entries.size():
		if %OnlySaved.button_pressed and i not in bookmarks:
			continue
		if theme_index>=0 and int(entries[i].topic) != theme_index:
			continue
		if query.is_valid_int():
			if i+1 != int(query):
				continue
		elif not query.is_empty():
			var haystack: String = entries[i].search + " " + str(notes.get(i,"")).to_lower()
			if not query in haystack:
				continue
		filtered.append(i)
	populate()

func turn_page(direction: int):
	page = clampi(page + direction,0,maxi(0,(filtered.size()-1)/PAGE_SIZE))
	populate()

func populate():
	var begin := page * PAGE_SIZE
	var count := filtered.size()
	%ModeName.text = "Saved mechanics" if %OnlySaved.button_pressed else "Field index"
	%PageBack.disabled = page==0
	%PageNext.disabled = begin+PAGE_SIZE >= count
	%Empty.visible = count==0
	%Results.text = "%d – %d   of   %d" % [mini(begin+1,count),mini(begin+PAGE_SIZE,count),count]
	for i in PAGE_SIZE:
		var button: Button = %Grid.get_child(i)
		button.visible = begin+i < count
		if not button.visible:
			continue
		var ix: int = filtered[begin+i]
		var entry: Dictionary = entries[ix]
		button.get_node("%IndexNo").text = "%02d" % (ix+1)
		button.get_node("%Name").text = entry.name
		var topic: Label = button.get_node("%Topic")
		topic.text = entry.short
		var font := topic.get_theme_font("font")
		var text_size := 16
		while text_size>13 and font.get_string_size(topic.text,0,-1,text_size).x>topic.size.x:
			text_size -= 1
		topic.add_theme_font_size_override("font_size",text_size)
		button.get_node("%Item").texture = Pixel.sprite(entry.icon)
		button.get_node("%Bookmark").text = "★" if ix in bookmarks else ("●" if ix==current else "")
		button.tooltip_text = entry.law

func choose(i: int):
	if page*PAGE_SIZE+i < filtered.size():
		selected.emit(filtered[page*PAGE_SIZE+i],0)

func open_reader(index: int, step: int):
	current = index
	show()
	%Reader.show()
	%Index.hide()
	var entry: Dictionary = entries[index]
	%ModeName.text = "%02d   /   %s" % [index+1,entry.name]
	%Design.text = entry.why
	# Keep the entire argument above the notes, including with fallback fonts.
	for font_size in range(18,13,-1):
		%Design.add_theme_font_size_override("font_size",font_size)
		if %Design.get_visible_line_count()>=%Design.get_line_count():
			break
	%Text.text = "[color=#edc789]"+entry.law+"[/color]\n\n"+connections(index,true)+"\n"+outline(entry,true,step)
	%Text.scroll_to_line(0)
	typing = false
	%Notebook.text = notes.get(index,"")
	typing = true
	%Saved.text = "Notes save automatically on this device."
	%Copy.text = "Copy page + notes"
	%Close.grab_focus()

func outline(entry: Dictionary, markup: bool, selected_step := 0) -> String:
	var out := ""
	for j in 6:
		var i := (j+selected_step)%6
		var room: Dictionary = entry.rooms[i]
		var title := "%02d    %s" % [i+1,room.name]
		if markup:
			title = "[url=%d][color=#f6dda7][b]%s   →  Watch[/b][/color][/url]" % [i,title]
		out += title+"\n"+room.goal+"\n\n"
		out += ("Return to " if i==5 else "Learned at ")+room.place+"\n"+room.tell+"\n\n"
		if room.has("partner"):
			var other: Dictionary = entries[room.partner]
			var origin := int(room.link[1])
			var pair: String = "Pair with "+other.name+"  /  "+other.rooms[origin].name
			out += ("[url=%d/%d][color=#89e7cf]%s   →[/color][/url]" % [room.partner,origin,pair] if markup else pair)+"\n"+other.law+"\n\n"
		var mistake: String = "Mistake   /   "+room.wrong
		out += ("[color=#ffad94]"+mistake+"[/color]" if markup else mistake)+"\n"+room.reason+"\n\n"
		for k in room.moves.size():
			var move: Dictionary = room.moves[k]
			var key := "%d    %s" % [k+1,move.keys]
			out += ("[b][color=#89e7cf]"+key+"[/color][/b]" if markup else key)+"\n"+move.action+"\n"
			if move.has("from"):
				var source := int(move.from)
				var link := "Learned in %02d   /   %s" % [source+1,entry.rooms[source].name]
				out += ("[url=%d][color=#f6dda7]%s  →[/color][/url]" % [source,link] if markup else link)+"\n"+entry.rooms[source].insight+"\n"
			out += "\n"
		out += "\n"
	return out

func edit():
	if not typing:
		return
	notes[current] = %Notebook.text
	%Saved.text = "Saving…"
	notes_changed.emit()

func confirm_write(ok: bool):
	if visible and %Reader.visible:
		%Saved.text = "Saved on this device." if ok else "Could not save. Copy your notes before leaving."

func copy_page():
	var entry: Dictionary = entries[current]
	DisplayServer.clipboard_set(entry.name+"\n"+entry.law+"\n\n"+connections(current,false)+outline(entry,false)+"Design notes\n"+entry.why+"\n\nMy notes\n"+notes.get(current,""))
	%Copy.text = "Copied"

func connections(index: int, markup: bool) -> String:
	var result := ""
	for i in entries.size():
		for j in 6:
			var room: Dictionary = entries[i].rooms[j]
			if room.get("partner",-1)!=index:
				continue
			var label := "%02d   %s   /   %s" % [i+1,entries[i].name,room.name]
			result += ("[url=%d/%d][color=#89e7cf]%s   →[/color][/url]" % [i,j,label] if markup else label)+"\n"
	if not result.is_empty():
		result = "Where this rule returns\n"+result+"\n"
	if entries[index].slug in ["rubbing","knot","flock","lantern","burrow"]:
		result += "The lost road\nHold the right mouse button over the gold glint in the first or last room of studies 47–50. The four pieces share a frame. Draw the route in one stroke in study 51, room 6. Release between the two sparks.\n\n"
		for k in range(46,51):
			var label := "%02d   %s" % [k+1, entries[k].rooms[5].name]
			result += ("[url=%d/5][color=#f6dda7]%s   →[/color][/url]" % [k,label] if markup else label)+"\n"
	return result
