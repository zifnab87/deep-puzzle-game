extends Node

const RATE = 22050
const SCALE = [0,4,7,11,12,16,19,23,24,28,31,35]
var muted := false:
	set(value):
		muted = value
		if muted: silence()
var notes := {}
var queue := []
var clock := 0.0

func _ready():
	for k in SCALE.size():
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = RATE
		var bytes := PackedByteArray()
		var count := int(RATE*1.75)
		bytes.resize(count*2)
		var f := 130.81*TAU*pow(2,SCALE[k]/12.0)
		for j in count:
			var t := float(j)/RATE
			var a := t*f
			var value := (sin(a)+0.4*sin(2.003*a)+0.28*sin(3.92*a)*exp(-9*t))
			value *= minf(1,270*t)*exp(-3.75*t)*minf(1,5*(1.75-t))
			bytes.encode_s16(j*2,int(16000*value))
		wav.data = bytes
		notes[k] = wav

func note(k:int,delay:=0.0,db:=-13):
	if not muted: queue.append([clock+delay,k,db])

func complete(last:bool):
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
