extends "res://interface/press.gd"

const ENEMIES = preload("res://art/threats.png")
var hand = []
var foes = []
var echoes = []
var chosen = []
var aim = -1
var forced = false
var previous = 0

func refresh(table):
	var g = table.g
	if not table.rolling.is_empty() or g.phase != "battle":
		return
	var state = hash([g.hand,g.stage,g.turn,g.aim,g.wake,table.picks,table.steer])
	if state == previous:
		return
	previous = state
	hand = g.hand.duplicate(true)
	foes = [g.threat(0),g.threat(1),g.threat(2)]
	aim = g.aim
	chosen = table.picks.duplicate()
	forced = table.steer
	echoes.clear()
	for c in hand:
		echoes.append(g.matches_wake(c))
	get_viewport().render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()

func _draw():
	if hand.size() < 5:
		return
	for i in 5:
		var pos = Vector2(4 + i*222,5)
		card(pos,hand[i],i+1,chosen.has(i),"",echoes[i])
		if chosen.has(i):
			draw_rect(Rect2(pos,CARD_SIZE).grow(-2),GOLD,false,5)
			var first = chosen[0] == i
			var odds = ("100%" if first else "0%") if forced else ("65%" if first else "35%")
			draw_rect(Rect2(pos+Vector2(135,44),Vector2(67,31)),GOLD)
			center(pos.x+135, pos.y+67,67,odds,20,NIGHT,label_font)
	for i in 3:
		enemy(Vector2(4+i*222,285),foes[i],i == aim)

func enemy(p, foe, aimed):
	draw_set_transform(p)
	var edge = GOLD if aimed else Color("bd7152")
	draw_rect(Rect2(0,0,212,269),Color("200f0c"))
	draw_rect(Rect2(3,3,206,263),edge,false,6 if aimed else 2)
	center(8,33,196,foe.name,26,edge,title_font)
	var cell = ENEMIES.get_size() / 3.0
	var crop = Rect2(Vector2(foe.id % 3, floori(foe.id / 3.0))*cell,cell).grow(-4)
	crop.position.y += 53
	crop.size.y -= 116
	art_frame(Rect2(10,44,192,137),crop,edge)
	draw_rect(Rect2(10,181,192,42),Color("922819"))
	center(11,211,190,"%d ATTACK" % foe.attack,26,MILK,label_font)
	var detail = "Break at %d" % foe.threshold
	if foe.bonus:
		detail += "  •  +3 hit"
	center(9,252,194,detail,23,edge,label_font)
	draw_set_transform(Vector2.ZERO)

func art_frame(box, crop, edge):
	draw_texture_rect_region(ENEMIES,box,crop)
	draw_rect(box,edge,false,1)
