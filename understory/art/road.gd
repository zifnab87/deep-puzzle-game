@tool
extends "res://art/pixel.gd"
## An optional drawing puzzle over the last five studies. No visit flags.
## The four rubbings live in the same frame. Only the player's line carries over.
const FRAGMENTS := ["rubbing","knot","flock","lantern"]
const POINTS := [
	Vector2(72,120),Vector2(72,74),Vector2(111,74),Vector2(150,74),
	Vector2(189,74),Vector2(189,39),Vector2(228,39),Vector2(228,108)
]
const PARTS := [[0,1],[1,2],[2,5],[5,7]]
var fragment := -1
var final_room := false
var held := false
var tracing := false
var pen := Vector2.ZERO
var last := Vector2.ZERO
var reached := -1
var shown := false
var solved := false

func prepare(slug: String, step: int):
	fragment = FRAGMENTS.find(slug) if step in [0,5] else -1
	final_room = slug=="burrow" and step==5
	visible = fragment>=0 or final_room
	held = false
	shown = false
	solved = false
	tracing = false
	reached = -1
	queue_redraw()

func begin(p: Vector2):
	held = true
	pen = p
	last = p
	tracing = final_room and p.distance_to(POINTS[0])<15
	reached = 0 if tracing else -1
	shown = fragment>=0 and p.distance_to(POINTS[PARTS[fragment][0]])<20
	queue_redraw()

func move_pen(p: Vector2):
	if fragment>=0 and Geometry2D.get_closest_point_to_segment(POINTS[PARTS[fragment][0]],last,p).distance_to(POINTS[PARTS[fragment][0]])<20:
		shown = true
	if tracing:
		# Subdivide fast mouse moves so a straight sweep can cross several marks.
		var count := maxi(1,ceili(p.distance_to(last)/3.0))
		for j in range(1,count+1):
			var sample := last.lerp(p,j/float(count))
			var target := mini(reached+1,POINTS.size()-1)
			if sample.distance_to(POINTS[target])<=10:
				reached = target
			elif Geometry2D.get_closest_point_to_segment(sample,POINTS[reached],POINTS[target]).distance_to(sample)>15:
				tracing = false
				break
	last = p
	pen = p
	queue_redraw()

func end(p: Vector2) -> bool:
	move_pen(p)
	held = false
	solved = tracing and reached==POINTS.size()-1 and p.distance_to(POINTS.back())<=13
	queue_redraw()
	return solved

func _draw():
	if not visible:
		return
	var origin: Vector2 = POINTS[0 if final_room else PARTS[fragment][0]]
	if not held:
		glow(origin,19,GOLD,0.65)
		glint(origin,2,GOLD)
		hoop(origin,5,Color(PAPER,0.6))
		return
	rect(0,0,W,H,Color(INK,0.85))
	border_frame()
	glint(origin,3,GOLD)
	hoop(origin,7,GOLD)
	if final_room or shown:
		icon("pin",Vector2(111,90),1.6)
		icon("bell",Vector2(189,25),1.6)
		icon("door",Vector2(228,124),1.6)
	if final_room:
		for i in range(maxi(0,reached)):
			line(POINTS[i],POINTS[i+1],CORAL,3)
		if reached>=0:
			line(POINTS[reached],pen,GOLD if tracing else CORAL,2)
			glint(POINTS[reached],2,PAPER)
		if not tracing:
			hoop(pen,10,CORAL)
		for s in [-1,1]:
			glint(POINTS.back()+Vector2(11*s,0),1,PAPER)
	elif shown:
		for i in range(PARTS[fragment][0],PARTS[fragment][1]):
			line(POINTS[i],POINTS[i+1],GOLD,3)
			glint(POINTS[i+1],2,MINT)
	glow(pen,36,MINT,0.46)
	hoop(pen,5,MINT)

func border_frame():
	for y in [23,142]:
		line(Vector2(51,y),Vector2(249,y),Color(GOLD,0.52))
	for x in [51,249]:
		line(Vector2(x,23),Vector2(x,142),Color(GOLD,0.52))
		for y in [23,142]:
			glint(Vector2(x,y),2,MINT)
