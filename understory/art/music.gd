extends Node
## Short generated chimes. Listening is optional. Every cue has a visual counterpart.
const RATE := 22050
var voices := {}
var enabled := false:
	set(value):
		enabled = value
		if not enabled:
			for voice in get_children():
				voice.stop()
				voice.stream = null
				voice.queue_free()

func _exit_tree():
	voices.clear()

func chime(degree: int, gain := -21.0):
	if not enabled or DisplayServer.get_name()=="headless":
		return
	var index := posmod(degree,12)
	if not voices.has(index):
		voices[index] = make_voice(index)
	var voice := AudioStreamPlayer.new()
	voice.stream = voices[index]
	voice.volume_db = gain
	add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()

func make_voice(index: int) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	var pitch := 146.83 * pow(2.0,[0,3,5,7,10,12,15,17,19,22,24,27][index]/12.0)
	var samples := PackedByteArray()
	samples.resize(RATE*2)
	for i in RATE:
		var t := i/float(RATE)
		var wave := sin(t*TAU*pitch)+0.26*sin(t*TAU*pitch*2.005)+0.12*sin(t*TAU*pitch*3)
		var envelope := minf(1,t/0.009)*exp(-5.4*t)*(1.0-t)
		samples.encode_s16(i*2,roundi(wave*envelope*20000))
	stream.data = samples
	return stream

# Timed touches are counted only while the reel runs forward. Seeking,
# reversing or pausing never plays a skipped cluster of notes.
func effect(family: String, room: int, bad: bool, before: float, after: float):
	if not enabled or before>=after:
		return
	var tones := []
	match family:
		"thread":
			match room:
				0: tones = [[0.724 if bad else 0.841,2],[0.92,0 if bad else 7]]
				1: tones = [] if bad else [[0.68,5],[0.86,8]]
				2: tones = [[0.72 if bad else 0.85,3],[0.93,0 if bad else 9]]
				3: tones = [[0.68,2]] if bad else [[0.69,9],[0.811,3]]
				4: tones = [[0.65,4]] if bad else [[0.65,4],[0.807,4]]
				5: tones = [[0.661,7],[0.745,0],[0.843,7],[0.929,0 if bad else 10]]
		"interval":
			match room:
				0: tones = [[0.11,1],[0.23 if bad else 0.69,6]]
				1: tones = [[0.46,5],[0.54 if bad else 0.78,5]]
				2: tones = [[0.39,3],[0.56 if bad else 0.84,3]]
				3: tones = [[0.23,4],[0.44,4],[0.63,4]] if bad else [[0.23,4],[0.44,4]]
				4: tones = [[0.05,2],[0.14,2],[0.23,2],[0.45,2],[0.72,7]]
				5: tones = [[0.08,1],[0.49,1],[0.69,6],[0.9,6]]
		"resonance":
			tones = [[0.18,3],[0.47,3],[0.78,1 if bad else 8]]
		"script":
			if room in [1,3]:
				tones = [[0.37,2],[0.61,4],[0.85,7]] if bad else [[0.37,7],[0.61,2],[0.85,4]]
			if room==5:
				tones = [[0.445,4 if bad else 2],[0.51,7],[0.57,2 if bad else 4]]
	for tone in tones:
		if before<tone[0] and after>=tone[0]:
			chime(tone[1],-17.5)
