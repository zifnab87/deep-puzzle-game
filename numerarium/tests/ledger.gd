extends SceneTree
const State = preload("res://catalogue.gd")
const Book = preload("res://numbers.gd")
var failures := 0

func check(ok:bool,s:String):
	if not ok:
		failures += 1
		print("FAIL ",s)

func _initialize():
	var s := State.new(true)
	print("Inventory ",s.stock.size()," values / ",s.required," copies in ",s.rules.size()," families")
	check(s.required==3000 and s.rules.size()==24,"total")
	check(s.take(7) and s.take(11) and s.take(36) and s.take(36) and not s.take(8),"capacity")
	check(s.stamp(2036,"prime")=="wrong" and s.earned==0 and s.active==2036 and s.bag==[7,11,36,2036],"no hand filtering")
	check(s.stamp(7,"prime")=="select" and s.earned==0,"ignore stale command")
	check(s.stamp(2036,"sq")=="ok" and s.marks.sq==[36] and s.count("tri")==0 and s.active==0,"one shelf only")
	check(s.select(36) and s.stamp(36,"sq")=="repeat" and s.earned==1 and s.mistakes==1,"cannot double file")
	check(s.select(7) and s.stamp(7,"prime")=="ok" and s.marks.prime==[7] and s.bag==[11,36] and s.active==0,"only chosen prime")
	check(s.stamp(0,"prime")=="select" and s.bag==[11,36],"no automatic next")
	check(s.select(36) and s.release()==36 and s.take(36) and s.active==36,"return a copy")
	s.light = "family"
	s.pinned = "sq"
	s.rebuild_light()
	check(36 not in s.lit and 25 in s.lit and 8 not in s.lit,"lamp skips already filed")
	s.light = "divisor"
	s.operand = 12
	s.rebuild_light()
	check(s.lit.keys()==[1,2,3,4,6,12],"divisors")
	s.light = "multiple"
	s.rebuild_light()
	check(36 in s.lit and 20 not in s.lit and 1901 not in s.lit,"multiples")
	var path := "res://.godot/save-v2.cfg"
	var legacy := ConfigFile.new()
	legacy.set_value("hall","filed",{1:"fibo",13:"fibo",5:"fibo"})
	legacy.set_value("hall","order",[1,13,5])
	legacy.save(path)
	var old := State.new(false,path)
	check(old.marks.fibo == [1,5,13] and old.earned == 3,"repair filing order")
	s.testing = false
	s.storage = path
	s.location = Vector3(3,14.85,5)
	s.floor_id = 1
	s.save()
	var restored := State.new(false,path)
	check(restored.active==36 and restored.bag==s.bag and restored.marks==s.marks and restored.earned==2 and restored.filed==s.filed and restored.location==s.location and restored.floor_id==1 and restored.lit==s.lit,"save round trip")
	s = State.new(true)
	check(s.rows.perfect==[6,28,496] and s.rows.special.size()==6 and s.pile(8).size()==4,"special lists")
	var record := 0
	for n in s.stock:
		if n<=Book.LIMIT:
			var current := Book.divisors(n).size()+1
			check((n in s.rows.high)==(current>record),"divisor record")
			record = maxi(current,record)
		check(not s.pile(n).is_empty(),"coverage "+str(n))
		for k in s.rules:
			check(not Book.explain(k,n).is_empty(),"explanation")
			if not Book.fits(k,n): continue
			check(s.take(n),"take "+str(n))
			var before := s.earned
			check(s.stamp(s.active,k)=="ok" and s.earned==before+1 and n in s.marks[k],"exactly one copy filed")
		check(s.active==0 and s.bag.is_empty() and not s.take(n),"finish "+str(n))
	check(s.done() and s.earned==3000 and s.completed()==24 and s.capacity()==8 and s.mistakes==0,"full completion")
	s.testing = false
	s.storage = path
	s.save()
	var full := State.new(false,path)
	check(full.done() and full.earned==3000 and full.filed==s.filed and full.marks==s.marks,"restore all cabinets after 3000 transactions")
	print("Ledger checks: ",failures," failures. ",s.earned," copies, ",s.restored_numbers()," numbers.")
	quit(1 if failures else 0)
