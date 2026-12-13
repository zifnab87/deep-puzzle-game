extends "res://workshop.gd"
const State = preload("res://catalogue.gd")
const Tile = preload("res://collections/number_tile.tscn")
const ACCENT := [Color("7dfad5"),Color("ffab7b"),Color("a4caff"),Color("ffafe4")]
var game: State
var cam: Camera3D
var library
var stacks
var bolts := []
var inflight := {}
var phases := []

func setup(state: State, camera: Camera3D, cabinets, piles):
	game = state
	cam = camera
	library = cabinets
	stacks = piles

func spawn_tile(n: int) -> Node3D:
	var tile := Tile.instantiate()
	tile.value = n
	add_child(tile)
	return tile

func tick(dt: float):
	flights(dt)
	for j in range(phases.size()-1,-1,-1):
		phases[j][0] -= dt
		if phases[j][0] <= 0:
			flash(phases[j][1],phases[j][2],true)
			phases.remove_at(j)

func hand_spot(n:int) -> Vector3:
	var slot := game.bag.find(n)
	var x := 720.0+(slot-(game.capacity()-1)*0.5)*66.0 if slot>=0 else 720.0
	return cam.project_position(Vector2(x,741),1.1)

func draw_in(n:int):
	var start:Vector3 = stacks.ground[n].tile.global_position if n in stacks.ground else cam.position-cam.basis.z*3.0+cam.basis.y*1.1
	var copy_id := game.active
	stacks.restack(n)
	stacks.animate_tiles(0,0)
	var tile := spawn_tile(n)
	bolts.append({"body":tile,"from":start,"end":Vector3.ZERO,"n":copy_id,"k":"","t":0.0,"duration":0.39,"size":1.0})
	inflight[copy_id] = tile

func cancel_inflight(n:int) -> Vector3:
	var origin := hand_spot(n)
	if inflight.has(n):
		var body:Node3D = inflight[n]
		origin = body.global_position
		inflight.erase(n)
		for j in range(bolts.size()-1,-1,-1):
			if bolts[j].body==body: bolts.remove_at(j)
		body.queue_free()
	return origin

func deliver(n:int,k:String,origin:Vector3,slot:int):
	var rack = library.cases[k]
	var delay := maxf(0.0,(slot/rack.cols+1-rack.extent)*rack.duration-0.52)
	var tile := spawn_tile(n)
	var stream := group(self)
	var c:Color = ACCENT[game.rules.find(k)%4]
	for i in 9:
		bulb(stream,origin,Vector3.ONE*0.025,c,"lit")
	stream.visible = false
	tile.visible = false
	bolts.append({"body":tile,"slot":slot,"trail":stream,"from":origin,"end":rack.destination(slot),"n":n,"k":k,"t":-delay,"duration":0.56,"size":clampf(origin.distance_to(cam.position)*0.12,0.14,0.84)})

func flash(p:Vector3,c:Color,big:=false):
	var fx := group(self,p)
	var bloom := fade_light(fx,Vector3.ZERO,Color(c,0.88),3.7 if big else 1.7)
	var ring := torus(fx,Vector3.ZERO,0.23,0.006,Color(c,0.52),true,"lit")
	var tween := create_tween().bind_node(fx).set_parallel()
	tween.tween_property(ring,"scale",Vector3.ONE*(1.14 if big else 0.48),0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(bloom,"scale",Vector3.ONE*0.01,0.43)
	for j in (20 if big else 7):
		var particle := bulb(fx,Vector3.ZERO,Vector3.ONE*0.056,c,"lit")
		var angle := TAU*j/7.0
		var v := Vector3(cos(angle),sin(angle)+0.4,0.34+j*0.025)*(0.47+j*0.063)
		tween.tween_property(particle,"position",v,0.43).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(particle,"scale",Vector3.ONE*0.002,0.32).set_delay(0.087)
	tween.chain().tween_callback(fx.queue_free)

func flights(dt:float):
	for j in range(bolts.size()-1,-1,-1):
		var f:Dictionary = bolts[j]
		f.t += dt
		if f.t<0: continue
		var tile:Node3D = f.body
		var v := minf(1.0,f.t/f.duration)
		var pickup:bool = f.k==""
		var dest:Vector3 = hand_spot(f.n) if pickup else f.end
		if v>=1.0:
			if pickup:
				inflight.erase(f.n)
			else:
				f.trail.queue_free()
				library.cases[f.k].show_value(f.n)
				flash(dest+library.cases[f.k].basis.z*0.2,ACCENT[game.rules.find(f.k)%4])
			tile.queue_free()
			bolts.remove_at(j)
			continue
		var t := smoothstep(0,1,v)
		var bend := sin(t*PI)
		tile.visible = true
		tile.position = f.from.lerp(dest,t)+cam.basis.x*(0.39*sin(TAU*t))+Vector3.UP*bend*(0.66 if pickup else 1.48)
		tile.basis = cam.basis
		if pickup:
			tile.rotate_object_local(Vector3.UP,TAU*t)
		else:
			tile.rotate_object_local(Vector3.UP,0.49*sin(TAU*t))
			tile.rotate_object_local(Vector3.BACK,0.34*sin(TAU*t))
			f.trail.visible = true
			for i in 9:
				var at := maxf(0,t-(i+1)*0.032)
				var mote:Node3D = f.trail.get_child(i)
				mote.position = f.from.lerp(dest,at)+cam.basis.x*(0.39*sin(TAU*at))+Vector3.UP*sin(at*PI)*1.48
				mote.scale = Vector3.ONE*(0.068*(1.0-i*0.089)*sin(PI*at))
		tile.scale = Vector3.ONE*(lerpf(1,0.055,t) if pickup else lerpf(f.size,minf(0.47,library.cases[f.k].span),t)+0.21*bend)
