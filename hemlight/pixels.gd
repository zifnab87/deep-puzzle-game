extends Node2D

const INK = Color("101127")
const IVORY = Color("fff1bf")
const GOLD = Color("ffbc58")
const TEAL = Color("66f0da")
const RED = Color("ff7286")
const LILAC = Color("b8b2df")
const BRASS = Color("ac6350")
const DIM = Color("716892")
const FONT = {
"A":"699f99","B":"e9e99e","C":"788887","D":"e9999e","E":"f8e88f",
"F":"f8e888","G":"789997","H":"999f99","I":"e4444e","J":"711196",
"K":"9acaa9","L":"88888f","M":"9ff999","N":"9ddbb9","O":"699996",
"P":"e99e88","Q":"6999b7","R":"e99ea9","S":"78611e","T":"e44444",
"U":"999996","V":"999966","W":"999ff9","X":"996699","Y":"aa4444",
"Z":"f1248f","1":"4c444e","2":"69168f","3":"e1611e","4":"99f111",
"5":"f8e11e","6":"68e996","7":"f12444","8":"696996","9":"699716",
"0":"699996","-":"000e00",".":"000004","/":"112488","?":"691204",
"+":"004e40","!":"444404","'":"440000",">":"842248","<":"124421",
":":"040040","=":"00e0e0"
}
var letters := {}
var clock := 0.0

func make_letters():
	for c in FONT:
		var img := Image.create_empty(4,6,false,Image.FORMAT_RGBA8)
		for y in 6:
			for x in 4:
				if FONT[c][y].hex_to_int() & (8>>x):
					img.set_pixel(x,y,Color.WHITE)
		letters[c] = ImageTexture.create_from_image(img)

func label(x:int,y:int,s:String,col:=IVORY,scale_px:=1,center:=false):
	if center: x -= s.length()*5*scale_px/2
	for c in s:
		if c in letters:
			draw_texture_rect(letters[c],Rect2(x,y,4*scale_px,6*scale_px),false,col)
		x += 5*scale_px

func box(x:float,y:float,w:float,h:float,col:Color):
	draw_rect(Rect2(round(x),round(y),round(w),round(h)),col)

func bar(a:Vector2,b:Vector2,t:int,col:Color):
	box(minf(a.x,b.x)-t/2,minf(a.y,b.y)-t/2,absf(a.x-b.x)+t,absf(a.y-b.y)+t,col)

func jewel(p:Vector2,r:int,c:Color):
	for y in range(-r,r+1):
		var n := r-absi(y)
		box(p.x-n,p.y+y,2*n+1,1,c)

func glow(p:Vector2,c:Color,r:int):
	for j in range(1,5):
		draw_circle(p,r*j/4,Color(c,0.055))

func sprite(p:Vector2,rows:Array,colors:Array):
	for y in rows.size():
		for x in rows[y].length():
			var n := int(rows[y][x])
			if n: box(p.x+x,p.y+y,1,1,colors[n-1])

func tailor(p:Vector2):
	var bob := int(sin(clock*4)>0)
	var pos := p+Vector2(-7,-16+bob)
	glow(p+Vector2(0,-6),GOLD,16)
	sprite(pos,[
		"000000000011100","000000001144100","000000114441000",
		"000001444410000","000014443331000","000144433333100",
		"001443333333310","011111111111110","144422222222441",
		"013321151151210","001321151151210","000122222222100",
		"001555544444410","115544333331110","144443333333100",
		"111111111111110","000144100144100"],[INK,Color("282040"),Color("c54a51"),GOLD,IVORY])
	for j in 3:
		box(pos.x+12+j,pos.y-2-j,1,1,IVORY)
