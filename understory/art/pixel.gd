@tool
extends Node2D
## Pixel operations shared by the scenery and the moving illustrations.
const W := 300
const H := 160
const PAPER := Color("fff5d5")
const GOLD := Color("ffcb73")
const MINT := Color("76f8d4")
const CORAL := Color("ff7956")
const INK := Color("0d0e24")
const INKS := {
	"W": PAPER, "Y": GOLD, "A": MINT, "O": Color("a13c3f"), "B": Color("313054"),
	"R": CORAL, "G": Color("d18a44"), "V": Color("299b96"), "K": INK,
	"P": Color("f5a1b7"), "D": Color("242141")
}
const ART := {
	"bell": ["...GGG...","....G....","...YYY...","..YWWYG..","..WYGYG..","..YGGYG..",".YGGGGYG.","YYYYYYYYY","....O...."],
	"seed": [".......V.","....V.V..",".....V...","...GGV...","..YWWGG..",".YWYGGG..",".YYGGGO..",".OGGGO...","..OOO...."],
	"moth": [".........","W..Y.Y..W","WW..Y..WW","YWWYYYWWY",".OYWWWYO.","..OYVYO..",".WGGYGGW.",".YV...VY.","........."],
	"crow": ["......W..",".....KKK.","....KKYKO","KK..KKKK.",".KKKBBK..","..KBBK...",".KKKK....","..Y.Y....",".YY.YY..."],
	"fish": ["....V....","...VAV...","Y.AAAAA..","YVVAWAWA.",".YAVAAAKA","YVVAVVVA.","Y.VVVVV..","...VV....","........."],
	"bee": ["..W...W..",".WAW.WAW.","..WWWWW..","..YKYKY..",".YYKYKWY.","KYYKYKKYO","..YKYKY..","...K.K...","........."],
	"bat": [".........","K.......K","KK.K.K.KK","KBBKKKBBK","KBBYKYBBK","KBKKKKKBK",".K.KBK.K.","....K....","........."],
	"mouse": [".....O.O.","....OYPYO",".....OOO.","....OYOK.",".O..OYOYO","Y.OYYYYO.","O.OOOOP..",".O.Y.Y...","........."],
	"snail": ["..YYY....",".YGGGY...","YGOOOGY.V","YGOYOGYV.","YGOGGGYVV",".YGGGYVKV","..YYYVVVV",".VVVVVVV.","AAAAAAAAA"],
	"frog": ["..V...V..",".VWV.VWV.",".VKVVVKV.","..VVVVV..",".VVAAAVV.","VVAAAAAVV","AVVAAAVVA",".VAVVVA..","VV.....VV"],
	"crab": ["Y...Y...Y","YG.O.O.GY",".G.W.W.G.",".OGGGGGO.","..GKGKG..",".OGGGGGO.","G.O...O.G",".G.....G.","........."],
	"hare": ["....W.W..","....YPY..","....YPY..","....WWW..","...WWKWY.","W.YWWWW..",".YYYYYY..",".YWWY.Y..",".YYY.YYY."],
	"mushroom": ["...OOO...","..ORRRO..",".RWRRRWR.","ORRRWRRRO","RRWRRRRRR","..GYYYG..","...WY....","...WY....","..YYY...."],
	"tree": ["....V....","...VAV...","..VAVVV..",".VAVVVVV.","..VVGAV..","VVVGGVVVV","...YGG...","...OGG...","..GOGGG.."],
	"leaf": ["........V",".....VVAV","...VVAAVV","..VAAAVV.",".VVAVVVV.",".VAVVVV..",".AVV.V...","V........","........."],
	"flower": ["...YY....","..YWWY...","YGYWWYGY.","YWWWGWWY.",".GWWWWG..","..YYVYY..","....VV.VV",".VV.VVV..","...VV...."],
	"feather": ["......WWW",".....WYA.","....WYYA.","...WYAV..","..WYAA...",".WYA.A...",".YA......",".A.......","V........"],
	"fruit": ["...G..VV.","....GVV..","..RRGRR..",".RWRRRRR.","RWRRRRRRO","RRRRRROOO",".RRROOOO.",".OROOOG..","..OO.OO.."],
	"stone": [".........","...WWW...","..WAAAB..",".WAAABBB.","WAAABBBBB","AAABBBBBD","ABBBBBDDD",".BBBBBDD.","..DDDDD.."],
	"box": ["GYYYYYYYG","YGOOOOOGY","YOYOOOYOY","YOOYOYOOY","YOOOYOOOY","YOOYOYOOY","YOYOOOYOY","YGOOOOOGY","GYYYYYYYG"],
	"wheel": ["...GGG...",".GGYYYGG.",".GY.G.YG.","GY..G..YG","GGGGWGGGG","GY..G..YG",".GY.G.YG.",".GGYYYGG.","...GGG..."],
	"sand": ["...YY....","..YY..Y..",".....Y...","...G.....","....Y....","...GYG...","..GYWYG..",".GYYYGYG.","YYYYGGGGG"],
	"ice": ["...WWWAA.","..WAAWAVV",".WAWAWAVV","WWWWWWAVV","WAAVVWAAV","WAVAVWAV.","WVAVVWA..","WAVVVW...","WWWWWA..."],
	"drop": ["....A....","....W....","...AWA...","...WAA...","..WWAAA..",".AWAAVVA.",".AWAVVVA.","..AVVVA..","...AAA..."],
	"fire": [".....Y...","...G.O...","...ROOG..",".Y.ROYG..",".ROYGYGR.","ROYWWYGRR","RGYWWYYGR",".RYWWWYR.","..RGYGR.."],
	"crystal": ["....W....","...WAA...","..WAAAA..",".WAWAVVA.","AWAAAVVAV",".WAAVVVA.","..AAVVA..","...AVA...","....A...."],
	"star": ["....Y....","....W....","...GWG...","..GWWWG..","YYWWWWWYY","..GWWWG..","...GWG...","....W....","....Y...."],
	"moon": ["...YYY...","..YW..Y..",".YW......","YWW......","YWW......","YWY.....Y",".YWY...Y.","..YYYYY..","...YYY..."],
	"sun": ["....Y....",".Y..Y..Y.","...GGG...","..GWWWG..","YYGWWWGYY","..GWWWG..","...GGG...",".Y..Y..Y.","....Y...."],
	"prism": ["....W....","....W....","...WAW...","...WAA...","..WAAAV..","..WAVVV..",".WAVVVVA.",".WAAVVVA.","WWWWWWWWW"],
	"mirror": ["...GGG...","..GWAWG..",".GWWAAVG.",".GWAAWVG.",".GAAVWVG.","..GVVVG..","...GGG...","....G....","...GGG..."],
	"eye": ["....G....","..G...G..","...WWW...",".WWAAAWW.","WWAAKAAWW",".WWAAAWW.","...WWW...","..G...G..","....G...."],
	"shell": ["..WWWWW..",".WYWYWYW.","YYWYYYWWY","WYYWYYWYW",".GYYWYYG.","..GYYYG..","...GYG...","..GGYGG..","...GGG..."],
	"skull": ["..WWWWW..",".WWWWWWW.","WYYWWWWWY","WKKKWKKKY","WKKKWKKKY",".YYWKWWY.","..YYYYY..","..W.W.W..","........."],
	"key": ["..YYY....",".Y...Y...","Y..W..Y..","Y.....Y..",".Y...Y...","..YYYY...","......Y.Y",".......YY","......Y.Y"],
	"clock": ["...YYY...",".YYWWWYY.",".YWWKWWY.","YWWWKWWWY","YWWWKKKWY","YWWWWWWWY",".YWWWWWY.",".YYWWWYY.","...YYY..."],
	"lamp": ["...GGG...","...G.G...","..YYYYY..",".GGYYYGG.",".GYWWWYG.",".GYWWWYG.",".GGYYYGG.","..GGGGG..","...YYY..."],
	"drum": ["..YYYYY..",".YWWWWWY.","YWWWWWWWY","GYYYYYYYG","RGRRRRRGR","ROGRRRGOR","ROOGRGOOR","GYYYGYYYG",".GGGGGGG."],
	"flag": [".G.......",".GYYY....",".GRRYYY..",".GRRRRRRY",".GORRRRR.",".G..OORR.",".G.......",".G.......","GGG......"],
	"book": ["....Y....",".WWWYWWW.","WYYYGYYYW","WGWYGWYGW","WYYYGYYYW","WGWYGWYGW","WYYYGYYYW","GOOYGYOOG","...OGO..."],
	"note": [".......Y.","....YYYY.","..YY...Y.","..Y....Y.","..Y....Y.","..Y..YYY.","YYY.YYYY.","YYY..YY..",".Y......."],
	"rune": ["....Y....","...YWY...","..Y.A.Y..",".Y..A..Y.","Y.AAWAA.Y",".Y..A..Y.","..Y.A.Y..","...YWY...","....Y...."],
	"wind": ["......AA.",".....A..A","..AAAAAAA",".........","AAAAAAAA.",".......AA","..AAAA..A","......AA.","........."],
	"rope": ["..GGGG...",".G....G..","G......G.","G......G.",".G....G..","..GGGG...","...GG....","....G....","...G....."],
	"spring": [".YYYYYYY.","......G..","...GGG...","..G......","...GGG...","......G..","...GGG...","..G......",".YYYYYYY."],
	"cloud": [".........","...WAA...","..WWWWA..",".AWWWAA..","WWWWWWAA.","WWWWAAAAA","AAAAAAAAA",".VVVVVVV.","........."],
	"mask": ["Y.......Y","GYY...YYG",".GWYYYWG.",".WGWYWGW.",".WKKYKKW.",".YWGYGWY.","..YWYWY..","...YYY...","....G...."],
	"door": ["...YYY...","..YKKKY..",".YKKWKKY.",".YKWWWKY.",".YKKWKKY.",".YKKKKGY.",".YKKKKKY.",".YKKKKKY.","YYYYYYYYY"],
	"portal": ["...AAA...","..AW.WA..",".AW...WA.","AV..W..VA","AV.WWW.VA","AV..W..VA",".AW...WA.","..AW.WA..","...AAA..."],
	"bone": ["......YW.",".....YWWY",".....YWW.","....YW...","...YW....","..YW.....",".WWY.....","YWWY.....",".WY......"],
	"jar": ["..YYYYY..","...G.G...","..G...G..",".GWAAVVG.","GWWAAAVVG","GWAAAAVVG",".GAAAVVG.","..GAVVG..","..GGGGG.."],
	"pin": ["....O....","...YRO...","...RRO...","....W....","....W....","....W....","....Y....","....Y....","....Y...."],
	"web": ["A...A...A",".A..A..A.","..AAAAA..","..A.A.A..","AAAAAAAAA","..A.A.A..","..AAAAA..",".A..A..A.","A...A...A"],
	"pot": ["....V...V",".V.V.VVV.","..VV.V...",".GGGGGGG.",".YYYYYYY.","..ROOOR..","..ROOOR..","...RRR...","...OOO..."],
	"kite": ["....Y....","...YGR...","..YGGGR..",".YGGGGGR.","..ROOOR..","...ROR...","....R....","...G.....","....G...."],
	"coin": ["...YYY...","..YGGGY..",".YGYWGGY.",".YGWYWGY.",".YGGWGGY.",".YGGGGGY.","..YGGGY..","...YYY...","........."],
	"heart": [".RR...RR.","RYRR.RYRR","RWRRRRYRR","RRRRRRRRR",".RRRRRRR.","..ORRRO..","...ORO...","....O....","........."],
	"snow": ["....W....",".W..A..W.","..W.A.W..","...WAW...","WAAAWAAAW","...WAW...","..W.A.W..",".W..A..W.","....W...."],
	"boot": [".YWYY....",".YGGG....",".YGGG....",".YGGG....",".YGGGGG..",".YGGGGGY.",".YGGGGGGY",".OOOOOOOO","........."],
	"gear": ["...GGG...",".G.YYY.G.",".GGYYYGG.","GYG...GYG","GYG.W.GYG","GYG...GYG",".GGYYYGG.",".G.YYY.G.","...GGG..."],
	"nest": ["..Y.Y.Y..",".YWWWWYY.",".YWAWWAY.","YOOOYGGGY","GYGYGYGYG",".OGOGOGO.","..OGYGO..","...OOO...","........."],
	"wave": [".......A.",".....AAWA","...AAWW..","..AWAV...",".AWAV....","AWAV..WAA","WAVVAAWAA","AVVAVVVVV","VVVVVVVVV"],
	"wayfarer": [".....AA....A...","......AW..AW...",".....GYYYGG....","....GYWWWWYG...","...GWWWWWWWYG..","...YWYKKKKKKG..","...YWWKAKKAKG..","...GYWKKKKKKG..","....GYYYYYYG...","...ROORRRRRO...","....BGORGGY....","....VBVYBVA....","...VAVVYVVA....","....BBVVVB.....","....GGBBBG.....","....GG..GG....."],
	"flyer": [".WW......WW.","..WYA..AYW..","...YAVVAY...","..AAYYYYA...","...YWWYY....","....YY......"],
	"gem": ["...G...","..GWG..",".GWWYG.","GWWAYYG",".GWYYG.","..GYG..","...G..."]
}

static var textures := {}
static var halo: Texture2D

static func sprite(id: String) -> Texture2D:
	if id in textures:
		return textures[id]
	var pattern: Array = ART[id]
	var pixels := Image.create(pattern[0].length()+2,pattern.size()+2,false,Image.FORMAT_RGBA8)
	for y in pattern.size():
		for x in pattern[y].length():
			var pigment: String = pattern[y][x]
			if pigment == ".":
				continue
			for shift in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if pixels.get_pixel(1+x+shift.x,1+y+shift.y).a == 0:
					pixels.set_pixel(x+1+shift.x,y+1+shift.y,INK)
			pixels.set_pixel(x+1,y+1,INKS[pigment])
	textures[id] = ImageTexture.create_from_image(pixels)
	return textures[id]

func icon(id: String, p: Vector2, mag := 1.0, tint := Color.WHITE, rotation_value := 0.0, facing := 1):
	var tex := sprite(id)
	draw_set_transform(p.round(),rotation_value,Vector2(mag*facing,mag))
	draw_texture(tex,(-tex.get_size()*0.5).round(),tint)
	draw_set_transform(Vector2.ZERO)

func glow(p: Vector2, radius: float, hue: Color, strength := 0.45):
	if halo == null:
		var pixels := Image.create(64,64,false,Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var falloff := maxf(0,1.0-Vector2(x-31.5,y-31.5).length()/32)
				pixels.set_pixel(x,y,Color(1,1,1,falloff*falloff))
		halo = ImageTexture.create_from_image(pixels)
	draw_texture_rect(halo,Rect2(p-Vector2.ONE*radius,Vector2.ONE*radius*2),false,Color(hue,strength))

func rect(x: float, y: float, w: float, h: float, c: Color):
	draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),c)

func line(a: Vector2, b: Vector2, hue: Color, thick := 1.0):
	draw_line(a.round(),b.round(),hue,thick)

func circle(p: Vector2, r: float, hue: Color):
	draw_circle(p.round(),r,hue)

func glint(p: Vector2, size: float, hue: Color):
	rect(p.x-size,p.y,size*2+1,1,hue)
	rect(p.x,p.y-size,1,size*2+1,hue)
	rect(p.x,p.y,1,1,PAPER)

func hoop(p: Vector2, radius: float, color: Color):
	if radius > 0.1:
		draw_arc(p.round(),radius,0,TAU,48,color,1.0,false)
