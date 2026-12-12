extends "res://pixel.gd"

const PAINT = [Color("25243f"),Color("ff657b"),Color("ffc442"),Color("43e2c5"),Color("ac88ff")]
const TONES = [Color("ff9368"),Color("95e49a"),Color("5adde2"),Color("d4a0ff")]
const BASE = [Color("713a53"),Color("295758"),Color("224b78"),Color("443569")]
const PANEL = Color("201d37")
const DEEP = Color("110f25")
const STEEL = Color("514866")
const EMBLEMS = [
	["00100","01110","11111","01110","00100"],
	["00100","01110","11011","10001","11111"],
	["11011","11011","00000","11011","11011"],
	["01110","10001","10001","10001","01110"]
]
const GLYPHS = {
"J":["0000000","0010100","1010101","0110110","1010101","0010100","0000000"],
"S":["0010100","0110110","0000000","1111111","0000000","0110110","0010100"],
"W":["0000100","0111110","0000100","0000000","0010000","0111110","0010000"],
"R":["0011100","0100010","1001011","1000111","1000000","0100010","0011100"],
"D":["0000000","1110111","1010101","1010101","1010101","1110111","0000000"],
"F":["0001000","0101010","1101011","1101011","1101011","0001000","0001000"],
"C":["0011100","0100010","1001001","1011101","1001001","0100010","0011100"],
"P":["0001000","1101011","1101011","1101011","1101011","1101011","0001000"],
"X":["1110111","1000001","1011101","0010100","1011101","1000001","1110111"],
"G":["0001000","0001000","0101010","0011100","0001000","0000000","1111111"],
"I":["1010101","1010101","0101010","0101010","1010101","1010101","0000000"],
"O":["1111100","1000100","1011111","1010101","1111101","0010001","0011111"],
"K":["1100011","1110111","0110110","0000000","0110110","1110111","1100011"]
}
var accent:Color
var base:Color
var chapter:int
var variant:int

func badge(p:Vector2,pattern:Array,col:Color,size:int):
	for y in pattern.size():
		for x in pattern[y].length():
			if pattern[y][x]=="1":
				box(p.x+x*size,p.y+y*size,size,size,col)

func theme(i:int):
	chapter = i/4
	variant = i%4
	accent = TONES[chapter].lerp(PAINT[variant+1],0.2)
	base = BASE[chapter].lerp(PAINT[variant+1],0.09)

func backdrop():
	for y in range(0,224,4):
		box(0,y,640,4,INK.lerp(base,sin(y*0.0105)))
	for j in 108:
		var x := j*199%640
		var y := 38+(j*j*41+j*7)%166
		var a := sin(clock+j)
		box(x,y,1,1,Color(IVORY,0.6+0.38*a))
		if j%11==0: jewel(Vector2(x,y),1,Color(accent,0.5))
	for sign_x in [-1,1]:
		for i in 7:
			var x:int = 320+sign_x*(12+10*i)
			var y:int = 48+(i*37+variant*7)%51
			match chapter:
				0:
					box(x-5,y,10,152,base.darkened(0.35))
					box(x-3,y,2,152,base.lightened(0.18))
					box(x-6,y,12,4,BRASS)
					box(x-6,y,12,1,GOLD)
					box(x-3,y+7,6,6,INK)
				1:
					box(x,32,1,y,base)
					for k in 6:
						jewel(Vector2(x+(k%2*2-1)*3,42+k*11),3,accent.darkened(k*0.08))
					jewel(Vector2(x,y+30),5,RED)
					jewel(Vector2(x-1,y+28),1,IVORY)
				2:
					var v := fposmod(clock*12+i*59,160)
					draw_arc(Vector2(x,207-v),2+i%4,0,TAU,16,Color(TEAL,0.45))
					for k in 17:
						box(x+round(sin(k*0.4+clock)*5),210-k*3,3,4,base.darkened(0.26))
				3:
					box(x,31,1,y-31,Color(LILAC,0.5))
					jewel(Vector2(x,y),4,accent)
					jewel(Vector2(x,y),2,IVORY)
	for j in 28:
		var x := fposmod(j*23+sin(clock+j)*3,640)
		var y := 38+fposmod(j*117-clock*7,176)
		box(x,y,1,2,accent)
	box(0,216,640,144,DEEP)
	box(0,216,640,2,base)
	box(0,218,640,1,accent.darkened(0.3))

func cabinet(x:int,y:int,w:int,h:int,c:Color):
	box(x+3,y+5,w-6,h,DEEP)
	box(x,y+5,w,h-10,DEEP)
	box(x+5,y,w-10,h,DEEP)
	box(x+2,y+5,w-4,h-10,c.darkened(0.45))
	box(x+5,y+2,w-10,h-4,c.darkened(0.45))
	box(x+5,y+2,w-10,2,c)
	box(x+5,y+5,w-10,h-11,PANEL)
	box(x+8,y+8,w-16,h-18,INK)
	for dx in [6,w-7]:
		for dy in [6,h-8]:
			jewel(Vector2(x+dx,y+dy),2,DEEP)
			jewel(Vector2(x+dx,y+dy),1,c)

func tile(x:int,y:int,s:int,v:int,beat:bool):
	var col:Color = accent.lerp(IVORY,0.28) if v>=0 else DIM
	if beat: col = col.lerp(Color.WHITE,0.45)
	box(x,y,s-1,s-1,col.darkened(0.61))
	box(x+1,y+1,s-3,s-5,col)
	box(x+2,y+1,s-5,2,col.lightened(0.55))
	box(x+1,y+3,2,s-7,col.lightened(0.22))
	box(x+s-4,y+3,2,s-6,col.darkened(0.23))
	box(x+s-5,y+s-6,2,2,col.darkened(0.13))
	var k := maxi(1,(s-6)/6)
	if v>0:
		badge(Vector2(x+(s-5*k)/2,y+(s-5*k)/2-1),EMBLEMS[v-1],col.darkened(0.58),k)
	else: label(x+s/2,y+s/2-4,"?",IVORY,1,true)

func musician(active:bool):
	var y := 125+roundi(sin(clock*(10 if active else 3))*2)
	var skin:Color = PAINT[variant+1].lerp(accent,0.4)
	glow(Vector2(320,y),skin,55)
	# Mechanical music box, feet, body and articulated mallets.
	for i in 5:
		box(284+i*2,184-i*5,72-i*4,5,BRASS if i%2 else base)
		box(284+i*2,184-i*5,72-i*4,1,GOLD)
	for side in [-1,1]:
		var x:int = 320+side*13
		box(x-4,y+13,8,166-y-12,DEEP)
		box(x-2,y+14,4,166-y-13,BRASS)
		box(x-6,159,12,6,GOLD)
		var lift := 7 if active and sin(clock*14)*side>0 else 0
		box(318+side*22,y+10-lift,4,15+lift,GOLD)
		jewel(Vector2(320+side*22,y+8-lift),4,IVORY)
	box(302,y,36,29,DEEP)
	box(305,y,30,27,skin.darkened(0.26))
	box(309,y+9,22,16,IVORY)
	for i in 5: box(312+i*4,y+12,2,10,BRASS)
	for side in [-1,1]:
		var x:int = 320+side*16
		match variant:
			0:
				for i in 10: box(x-i,y-31+i*2,i*2,2,skin)
			1:
				box(x-6,y-38,12,28,skin)
				box(x-3,y-34,6,18,IVORY)
			2:
				jewel(Vector2(x,y-22),11,skin)
				jewel(Vector2(x,y-23),6,IVORY)
			3:
				for i in 5: box(x+side*i*3-4,y-22-i*3,8,8,skin)
				jewel(Vector2(x+side*12,y-36),4,GOLD)
	box(295,y-17,50,21,DEEP)
	box(300,y-22,40,31,DEEP)
	box(297,y-15,46,18,skin)
	box(302,y-20,36,27,skin)
	box(301,y-12,38,15,DEEP)
	for side in [-1,1]:
		var x:int = 320+side*10
		var blink := fposmod(clock,3.8)<0.12
		box(x-2,y-9,5,2 if blink else 7,IVORY)
		box(x-5,y,9,1,RED)
	jewel(Vector2(320,y-2),2,GOLD)
	# Four regional headpieces, each on four different silhouettes.
	match chapter:
		0:
			box(309,y-24,22,5,BRASS)
			for i in [-1,0,1]: jewel(Vector2(320+i*8,y-25),4,GOLD)
		1:
			box(319,y-30,2,10,TEAL)
			jewel(Vector2(315,y-30),5,TEAL)
			jewel(Vector2(325,y-33),4,accent)
		2:
			for i in 3: jewel(Vector2(312+i*8,y-23),4,IVORY)
		3:
			jewel(Vector2(320,y-28),8,GOLD)
			jewel(Vector2(320,y-28),4,IVORY)
	for j in 7:
		var h := 2+roundi((sin(clock*12+j)+1)*4) if active else 2
		box(301+j*6,181-h,4,h,accent)
