extends Node2D

var pos = Vector2.ZERO
var target = Vector2.ZERO
var flutter = 0.0
var tail = []
var roost = Vector2.ZERO
var age = 0.0
var called = false
var windup = 0.0

func arrive(p: Vector2) -> void:
	roost = p
	pos = p
	target = p
	age = 0
	called = false
	windup = 0
	tail.clear()

func hear(p: Vector2) -> void:
	if not called or p.distance_to(target)>42:
		windup = 0.075
	target = p.clamp(Vector2(7,7),Vector2(377,201))
	called = true

func tick(dt: float) -> void:
	age += dt
	windup -= dt
	if not called:
		target = roost + Vector2(31*sin(age*1.6),13*sin(age*2.7))
	var dist = pos.distance_to(target)
	flutter += dt * (32 if dist > 5 else 16)
	if windup > 0:
		pos = pos.move_toward(pos+(pos-target).normalized(),dt*32)
	else:
		var dir = pos.direction_to(target)
		var arc = dir.orthogonal()*clampf(dist/300,0,0.36)
		pos += (dir+arc)*minf(dist,minf(239,dist*10+4)*dt)
	tail.push_front(pos)
	if tail.size()>8:
		tail.pop_back()
