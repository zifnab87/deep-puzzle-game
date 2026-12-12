extends Node

var samples := {}
var quiet := false
var beat := 0

func _ready():
	for n in [0,2,4,7,9,12,14,16,19,21,24,26,28,31,33]:
		var data := PackedByteArray()
		data.resize(44100)
		var freq := 130.81*pow(2,n/12.0)
		for j in 22050:
			var t := j/22050.0
			var a := TAU*freq*t
			var wave := sin(a)+0.25*sin(2.003*a)+0.12*sin(3.98*a)*exp(-9*t)
			data.encode_s16(j*2,int(15000*wave*minf(1,200*t)*exp(-5*t)*(1-t)))
		var sound := AudioStreamWAV.new()
		sound.format = AudioStreamWAV.FORMAT_16_BITS
		sound.mix_rate = 22050
		sound.data = data
		samples[n] = sound
	var timer := Timer.new()
	add_child(timer)
	timer.timeout.connect(pulse)
	timer.start(0.68)

func pulse():
	var pattern := [0,19,12,16,7,21,14,19,4,16,12,21,2,14,9,16]
	note(pattern[beat%16],-26 if beat%4 else -21)
	beat += 1

func note(n:int,db:float=-10):
	if quiet: return
	var p := AudioStreamPlayer.new()
	p.stream = samples[n]
	p.volume_db = db
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func flourish(secret:bool):
	for n in [12,16,19,24,28,31] if secret else [7,12,16,19]:
		note(n)
		await get_tree().create_timer(0.09).timeout

