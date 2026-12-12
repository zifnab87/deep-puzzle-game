extends "res://game.gd"

# No user save access. Exercise scene physics before inspecting the logic.
func _ready() -> void:
	progress.persistent = false
	super()
	set_physics_process(false)
	progress.muted = true
	music.set_zone(0,true)
	await get_tree().physics_frame
	for i in 12:
		await get_tree().physics_frame
		player.tick(1.0/60,0,false,false)
	print("Feet on actual tiles ", player.feet, " grounded ",player.grounded)
	assert(player.grounded and absf(player.feet.y-168)<1)
	await _capture("shell")
	for index in 4:
		for z in 2:
			_enter(index,z,body.THROATS[index%2])
			pan = 0
			assert(player.feet.y<210)
			_swap()
			assert(side!=z and player.feet.y<210)
			shift = 0
			await _capture("room"+str(index)+str(side))
	print("All depth transfers checked")
	_enter(0,0,84)
	pan = 0
	assert(not passage(1) and not passage(2))
	_tap(organs.BUD)
	holding = false
	_advance(145)
	assert(passage(1) and passage(2))
	_swap()
	_tap(organs.EYE)
	_advance(100)
	assert(progress.secret)
	_enter(1,0,25)
	pan = 0
	_tap(organs.BELL)
	holding = false
	_advance(115)
	assert(organs.first and not progress.lit(1))
	_tap(organs.BELL)
	_advance(52)
	assert(progress.lit(1))
	await _capture("lens")
	_enter(2,0,102)
	pan = 0
	_advance(35)
	assert(organs.first and not organs.second)
	_tap(organs.right-Vector2(0,15))
	holding = false
	_advance(200)
	assert(progress.lit(2))
	_enter(3,0,298)
	pan = 0
	_tap(organs.left-Vector2(0,14))
	_advance(260)
	print("Darkness trial ",beetle.pos,organs.left,organs.glare,organs.first,organs.second)
	assert(beetle.touching(organs.left) and organs.glare and not progress.lit(3))
	await _capture("dark")
	holding = false
	_advance(65)
	assert(progress.awake==15)
	chart = true
	await _capture("body")
	chart = false
	hint_time = 3.2
	await _capture("memory")
	await _traverse()
	print("PASS. Four organs, two negative cases, spiral, map and reflection")

func _advance(frames: int) -> void:
	for i in frames:
		var dt = 1.0/60
		time += dt
		age += dt
		shift = maxf(0,shift-0.1)
		celebration = maxf(0,celebration-0.01)
		pulse = maxf(0,pulse-0.03)
		_life(dt)

func _capture(label: String) -> void:
	for i in 3:
		scene_view.queue_redraw()
		hud.queue_redraw()
		await RenderingServer.frame_post_draw
	var frame = get_viewport().get_texture().get_image()
	var result = frame.save_png("res://.godot/review_"+label+".png")
	assert(result == OK)
func _traverse() -> void:
	chart = false
	_enter(0,0,82)
	pan = 0
	var jumped = false
	for i in 200:
		await get_tree().physics_frame
		if not jumped and player.feet.x>287:
			player.jump(false)
			jumped = true
		player.tick(1.0/60,1,true,false)
		_edges()
		if id == 1:
			break
	print("Walk and jump from the ear to the garden ",id,player.feet)
	assert(id == 1)
	for index in 4:
		for z in 2:
			_enter(index,z,body.THROATS[index%2])
			_vertical()
			assert(id == (index^2))
			var target = id^1
			var right = id%2==0
			player.position.x = body.origin(id).x+(381 if right else 3)
			_edges()
			assert(id == target)
	print("Checked every link on both layers")
