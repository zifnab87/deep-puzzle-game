extends SceneTree

var game
var failures := 0

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	if not ok:
		failures += 1
		print("FAIL ",game.room," ",what," ",game.foot," silk ",game.silk," ",game.page)

func walk(x:float,jump:=false,cast_y:=0):
	if jump: game.action(KEY_SPACE)
	game.holding = true
	for j in 440:
		var dx:float = x-game.foot.x
		game.axis = signf(dx) if absf(dx)>3 else 0
		game.tick(1.0/60)
		game.folded = maxf(0,game.folded-1.0/60)
		if cast_y and game.foot.y<=cast_y+0.5:
			game.action(KEY_X)
			cast_y = 0
		if j>10 and absf(dx)<5 and game.grounded and absf(game.speed.x)<1: break

func go(x:int,id:int):
	walk(x)
	game.action(KEY_UP)
	check(game.room==id,"expected "+str(id))

func snap():
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/room%d.png"%game.room)

func home():
	game.action(KEY_B)

func run():
	game = preload("res://night.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.music.quiet = true
	await snap()
	go(35,1)
	await snap()
	walk(414)
	walk(357,true)
	walk(345)
	walk(250,true)
	walk(162,true)
	walk(63,true)
	go(36,2)
	await snap()
	walk(365)
	walk(298,true)
	walk(289)
	walk(190,true)
	walk(175)
	walk(86,true)
	check(game.spindle,"spindle")
	game.action(KEY_SPACE)
	home()
	go(35,1)
	walk(414)
	walk(350,true)
	walk(341)
	walk(245,true)
	walk(199,true,104)
	walk(114,true)
	go(114,3)
	walk(105)
	walk(191,true)
	game.action(KEY_X)
	walk(284)
	walk(401,true)
	game.action(KEY_UP)
	check(game.lit==1,"west")
	game.action(KEY_C)
	walk(405)
	check(game.moons==1,'west moon')
	game.action(KEY_SPACE)
	await snap()
	home()
	go(445,4)
	walk(99)
	walk(157,true)
	walk(259,true,136)
	walk(350)
	walk(423,true)
	await snap()
	go(434,5)
	walk(96)
	walk(166,true)
	walk(193)
	walk(312,true)
	check(game.lens,"lens")
	game.action(KEY_SPACE)
	await snap()
	game.action(KEY_C)
	go(431,6)
	walk(240)
	game.action(KEY_C)
	walk(387)
	game.action(KEY_UP)
	check(game.lit==3,"east")
	await snap()
	game.action(KEY_C)
	walk(395)
	check(game.moons==3,"moon")
	game.action(KEY_SPACE)
	home()
	walk(172,true,136)
	walk(240,true)
	go(240,7)
	walk(84)
	walk(136,true)
	walk(160,true,152)
	game.action(KEY_DOWN)
	walk(310)
	game.action(KEY_C)
	await snap()
	go(428,8)
	walk(103)
	walk(174,true)
	walk(200)
	walk(279,true)
	walk(310,true,112)
	walk(420,true)
	game.action(KEY_UP)
	check(game.lit==7,"high")
	game.action(KEY_C)
	walk(414)
	check(game.moons==7,'high moon')
	game.action(KEY_SPACE)
	await snap()
	home()
	walk(240)
	game.action(KEY_UP)
	check(game.page=="credits","credits")
	game.action(KEY_SPACE)
	for x in [103,377,103,103,377,103]:
		if x>240:
			walk(135)
			walk(230,true)
		elif game.foot.x>326:
			walk(342)
			walk(250,true)
		walk(x)
		game.action(KEY_UP)
	walk(142)
	walk(240,true)
	go(240,9)
	walk(85)
	walk(135,true)
	walk(148,true,152)
	game.action(KEY_DOWN)
	walk(261)
	game.action(KEY_C)
	walk(375)
	walk(412,true,80)
	game.action(KEY_DOWN)
	walk(420)
	game.action(KEY_UP)
	check(game.ending==2,"dawn")
	game.action(KEY_SPACE)
	home()
	go(35,1)
	walk(414)
	walk(350,true)
	walk(341)
	walk(245,true)
	walk(199,true,104)
	walk(114,true)
	walk(118,true,24)
	game.action(KEY_DOWN)
	walk(137)
	walk(180)
	walk(250,true)
	walk(355,true)
	game.carry = true
	go(445,0)
	check(game.silk==24,"imported thread")
	walk(140)
	walk(240,true)
	game.action(KEY_UP)
	check(game.sky_song,"sky whale")
	await snap()
	print("Night playthrough failures ",failures)
	quit(failures)





