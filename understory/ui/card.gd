@tool
extends Button

const Pixel = preload("res://art/pixel.gd")
const NAMES = preload("res://fieldbook/catalogue.gd").LABELS

func show_beat(beat: Dictionary, index: int, selected: bool):
	set_pressed_no_signal(selected)
	%Phase.text = "%02d  %s" % [index+1, NAMES[index]]
	%BeatTitle.text = beat.name
	%Emblem.texture = Pixel.sprite(beat.icon)
	var font: Font = %BeatTitle.get_theme_font("font")
	var size := 17
	while size>12 and font.get_string_size(beat.name,0,-1,size).x>156:
		size -= 1
	%BeatTitle.add_theme_font_size_override("font_size",size)
	%Phase.add_theme_color_override("font_color",Color("89edd2") if selected else Color("94a8c0"))
	tooltip_text = beat.goal + "   ·   " + str(index+1)
