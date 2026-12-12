extends Node

# Short sampled instruments with independent strike, bass and sustaining tails.
const RATE = 22050
var bank := {}
var events := []
var quiet := false
var time := 0.0
const SCALE = [0,0,4,7,9]

func instrument(n:int,kind:int) -> AudioStreamWAV:
	var id := n+100*kind
	if bank.has(id): return bank[id]
	var frames := int(RATE*[1.45,2.4,2.7,0.65][kind])
	var data := PackedByteArray()
	data.resize(frames*2)
	var step := TAU*130.8128*pow(2,n/12.0)/RATE
	for j in frames:
		var t := float(j)/RATE
		var p := step*j
		var v := 0.0
		match kind:
			0: v = (sin(p)+0.4*sin(2.003*p)+0.23*sin(4.02*p)*exp(-6*t))*exp(-3.3*t)*minf(1,320*t)
			1: v = (sin(p)+0.32*sin(p*2)+0.18*sin(p*3))*exp(-1.75*t)*minf(1,70*t)
			2: v = (sin(p)+sin(p*1.004)+0.5*sin(p*2.005))*sin(PI*j/frames)*0.46
			3: v = (sin(64*(1-exp(-20*t))+t*246)+0.32*sin(1299*t)*sin(5843*t)*exp(-28*t))*exp(-8*t)
		data.encode_s16(j*2,int(14300*v*minf(1,(frames-j)/400.0)))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	bank[id] = wav
	return wav

func _ready():
	for n in [12,16,19,21,24,28,31,33,36,40,43,45]: instrument(n,0)
	for n in [-12,-5,0]: instrument(n,1)
	for n in [0,7,12,16,19,21]: instrument(n,2)
	instrument(0,3)

func cue(n:int,delay:=0.0,db:=-14.0,kind:=0):
	if not quiet: events.append([time+delay,n,db,kind])

func _process(dt):
	time += dt
	for i in range(events.size()-1,-1,-1):
		var e:Array = events[i]
		if e[0]>time: continue
		events.remove_at(i)
		if quiet: continue
		var p := AudioStreamPlayer.new()
		p.stream = instrument(e[1],e[3])
		p.volume_db = e[2]
		add_child(p)
		p.finished.connect(p.queue_free)
		p.play()

func flourish(colors:Array,final:=false):
	if quiet: return
	events.clear()
	cue(-5,0,-10,1)
	cue(7,0,-16,2)
	for j in colors.size():
		var n:int = SCALE[colors[j]]
		cue(n+12,j*0.115,-9)
		cue(n+24,j*0.115+0.19,-21)
	var hit := colors.size()*0.115
	for i in (3 if final else 1):
		var at := hit+i*1.15
		cue(0,at,-8,3)
		cue(-12,at,-7,1)
		cue(0,at+0.025,-14,1)
		for n in [0,7,12,16,19,21]: cue(n,at-0.18,-19,2)
		for j in 8:
			cue(SCALE[1+j%4]+(24 if j<4 else 36),at+0.064*j,-14)
		cue(36,at+0.63,-13)
