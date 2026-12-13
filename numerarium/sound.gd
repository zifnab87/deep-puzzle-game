extends Node

const RATE = 22050
const SCALE = [-12,-5,0,4,7,9,12,14,16,19,21,24,26,28,31]
var muted := false:
	set(value):
		muted = value
		if muted: silence()
var notes := {}
var queue := []
var clock := 0.0

func _ready():
	if DisplayServer.get_name()=="headless": return
	for k in SCALE.size():
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = RATE
		var bytes := PackedByteArray()
		var count := int(RATE*2.05)
		bytes.resize(count*2)
		var f := 164.81*TAU*pow(2,SCALE[k]/12.0)
		for j in count:
			var t := float(j)/RATE
			var a := t*f
			var value := (sin(a)+0.32*sin(2.003*a)+0.18*sin(3.92*a)*exp(-7*t)+0.12*sin(1.007*a))
			value *= minf(1,270*t)*exp(-3.35*t)*minf(1,5*(2.05-t))
			bytes.encode_s16(j*2,int(12900*value))
		wav.data = bytes
		notes[k] = wav

	# Short damped wooden latch, layered under the rising notes.
	var latch := AudioStreamWAV.new()
	latch.format = AudioStreamWAV.FORMAT_16_BITS
	latch.mix_rate = RATE
	var pcm := PackedByteArray()
	pcm.resize(2*2205)
	for j in 2205:
		var t := float(j)/RATE
		var body := sin(TAU*(213*t-610*t*t))*exp(-60*t)
		var tap := sin(TAU*1380*t)*exp(-160*t)
		pcm.encode_s16(j*2,int(17400*(body+tap*0.65)))
	latch.data = pcm
	notes[-1] = latch

func shelf_click(row:int,total:int):
	note(-1,0,-13)
	var key := mini(12,2+roundi(10.0*row/total))
	note(key,0.016,-20 if row<total else -15)
	if row==total:
		note(key-3,0.074,-19)
		note(key+2,0.145,-17)

func note(k:int,delay:=0.0,db:=-13):
	if not muted and notes.has(k): queue.append([clock+delay,k,db])

func chime(last:bool):
	for j in 8: note([0,2,4,5,6,9,7,8][j],0.076*j,-12)
	for k in [0,2,5,8]: note(k,0.61,-15)
	if last:
		for j in 10: note(j,1.0+0.07*j,-14)
		for k in [0,4,5,8,10]: note(k,1.9,-13)

func _process(dt:float):
	clock += dt
	for i in range(queue.size()-1,-1,-1):
		var cue:Array = queue[i]
		if cue[0]>clock: continue
		queue.remove_at(i)
		if muted: continue
		var p := AudioStreamPlayer.new()
		p.stream = notes[cue[1]]
		p.volume_db = cue[2]
		add_child(p)
		p.finished.connect(p.queue_free)
		p.play()

func silence():
	queue.clear()
	for p in get_children():
		p.stop()
		p.queue_free()

func _exit_tree():
	silence()

var beat := 0
var remaining := 0.6
func accompany(dt:float,amount:float,room:int):
	if muted: return
	remaining -= dt
	if remaining>0: return
	remaining += 0.56-amount*0.095
	var steps := [[0,2,4,5,7,6,4,2],[0,2,3,4,8,7,4,3],[1,4,5,6,9,7,6,4],[2,4,6,7,8,6,5,3]]
	var pattern:Array = steps[(beat/8+room)%4]
	if beat%4==0 or (amount>0.22 and beat%2==0) or (amount>0.68):
		note(pattern[beat%8],0,-32 if beat%4==0 else -35)
	if beat%8==0: note(pattern[3],0.2,-34)
	beat += 1

func gather(n:int,chain:int):
	note(4+(n+chain)%6,0,-18)
	note(8+chain%4,0.038,-24)

func send(bays:int,count:int):
	for j in mini(bays+1,7): note([3,5,6,8,9,11,13][j],0.046*j,-18)
	for j in mini(4,count): note([6,8,11,12][j],0.49+0.07*j,-19)
