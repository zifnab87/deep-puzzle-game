extends Node

# Small mono samples are built once. The longer tails overlap on separate voices.
const RATE = 22050
const CHORDS = [[220.0,329.63,440.0,493.88,587.33,739.99],
	[196.0,293.66,392.0,440.0,493.88,659.26],[146.83,220.0,293.66,329.63,440.0,493.88]]
const PATTERN = [1,4,3,-1,2,-1,5,4,0,-1,2,3,-1,4,-1,-1]
var noise := AudioStreamPlayer.new()
var voices: Array[AudioStreamPlayer] = []
var samples := {}
var zone := 1
var next_note := 0.6
var beat := 0
var cursor := 0
var silent := false

func _ready() -> void:
	add_child(noise)
	for i in 10:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	var rng := RandomNumberGenerator.new()
	rng.seed = 79509
	var water := PackedFloat32Array()
	water.resize(RATE*3)
	var low := 0.0
	var mid := 0.0
	for i in water.size():
		var white := rng.randf_range(-1,1)
		low = lerpf(low,white,0.023)
		mid = lerpf(mid,white,0.21)
		var wind := 0.73 + 0.21*sin(TAU*i/water.size())
		water[i] = (2.5*low + mid*0.49 + white*0.06)*wind*minf(1,minf(i,water.size()-1-i)/90)
	noise.stream = _sample(water,true)
	noise.volume_db = -22
	noise.play()
	samples.bell = _tone(440,1.9,0,0.012,0.34)
	samples.pip = _tone(500,0.21,460,0.008,0.16)
	samples.call = _tone(600,0.52,180,0.052,0.07)
	samples.step = _tone(170,0.13,-102,0.003,0.5)
	samples.silk = _tone(196,0.51,198,0.015,0.37)
	samples.unwind = _tone(392,0.58,-196,0.018,0.22)
	samples.string = _tone(329.63,1.05,0,0.003,0.46)

func _sample(values: PackedFloat32Array, looping: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(values.size()*2)
	for i in values.size():
		bytes.encode_s16(i*2,clampi(int(values[i]*29500),-32767,32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = bytes
	if looping:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = values.size()
	return wav

func _tone(hz: float, length: float, glide: float, attack: float, overtone: float) -> AudioStreamWAV:
	var frames := PackedFloat32Array()
	frames.resize(int(RATE*length))
	var phase := 0.0
	for i in frames.size():
		var t := float(i)/RATE
		phase += TAU*(hz + glide*smoothstep(0.0,length*0.6,t))/RATE
		var envelope := minf(1,t/attack)*exp(-4.6*t/length)*minf(1,(length-t)*70)
		frames[i] = envelope*(sin(phase)*0.68 + overtone*sin(phase*2.013)*exp(-5*t) + 0.095*sin(phase*3.99))
	return _sample(frames,false)

func set_zone(row: int, muted: bool) -> void:
	zone = row
	silent = muted
	noise.volume_db = -80 if muted else -23
	noise.pitch_scale = [1.12,0.94,0.72][row]
	if muted:
		for voice in voices:
			voice.stop()

func tick(dt: float) -> void:
	next_note -= dt
	if next_note <= 0:
		var note: int = PATTERN[beat]
		if note >= 0:
			_voice("bell",CHORDS[zone][note]/880.0,-21)
		next_note = [0.83,1.14,1.32][zone]
		beat = (beat+1)%PATTERN.size()

func _voice(kind: String, pitch: float, db: float) -> void:
	if silent:
		return
	var v := voices[cursor]
	cursor = (cursor+1)%voices.size()
	v.stream = samples[kind]
	v.pitch_scale = pitch
	v.volume_db = db
	v.play()

func play(cue: String) -> void:
	match cue:
		"song": _voice("call",1,-12)
		"in": _voice("silk",1,-16)
		"out": _voice("unwind",1,-16)
		"spring": _voice("silk",1.5,-15)
		"jump": _voice("pip",0.83,-20)
		"land": _voice("step",0.84,-17)
		"fall": _voice("step",0.48,-12)
		"knock": _voice("step",1.3,-9)
		"lock": _voice("string",0.5,-12)
		"pin": _voice("string",1.5,-18)
		"chord":
			_voice("string",1,-18)
			_voice("bell",1.5,-19)
		"gate": _voice("bell",0.75,-14)
		"bloom", "sky":
			for pitch in [0.5,0.75,1,1.5]:
				_voice("bell",pitch * (0.667 if cue == "sky" else 1.0),-14)
