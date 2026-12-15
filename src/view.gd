extends Node2D

var w
var zoom=1.0
var dense=true
var font=ThemeDB.fallback_font
var cam=Vector2.ZERO
var alpha=0.0
const INK="101c23"
const GOLD="ffbd63"
const WHITE="f2eddb"
const MINT="99e4c0"
const RED="ff8272"

func box(x,y,width,height,c):
	draw_rect(Rect2(x,y,width,height),Color(c))

func label(x,y,s,c=WHITE,size=16):
	draw_string(font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(c))

func screen(v):
	return (v-cam)*Vector2(48,34)+Vector2(640,350)/zoom

func tree(x,y,r):
	box(x-36,y-6,86,16,"162c2e88")
	box(x-6,y-60,12,62,"433c32")
	label(x-6,y-5,"||","bc9766",15)
	for i in range(5):
		var k=52-i*7
		box(x-k,y-48-i*16,k*2,22,["203d36","2f5441","416b4e","628556","899c5b"][i])
		label(x-k+2,y-31-i*16,[";:v; /v/;v::","v;: ;;vv;::","/v ;v:v;","; vv ;:","/;v;"][i],"b7bb76" if r%2 else "8ca960",15)

func house(b,x,y):
	var l=w.lot(b)
	var r=w.roll(b.x,b.y)
	var cut=w.inside(w.p.pos) and b==w.block(w.p.pos)
	box(x+154,y+88,455,335,"0b1b2370")
	box(x+144,y+68,480,340,"243036")
	box(x+150,y+74,468,319,["985d47","597071","9b805e","646476"][r%4])
	for j in range(5):
		label(x+154,y+326+j*16,"# = # = # = # = # = # = # = # = # = # = # = # = # = # = #","402f3055",13)
	for side in [212,476]:
		box(x+side,y+336,75,44,INK)
		box(x+side+4,y+339,67,34,"548c97")
		label(x+side+9,y+364,"//  |  //","b5d5c6",18)
	if cut:
		box(x+192,y+100,384,274,"77624c")
		for j in range(15):
			label(x+198,y+118+j*18,"----- | --------- | ----- | ---------- | ------- | -------","b39264",15)
		box(x+432,y+186,144,42,"403b36")
		label(x+438,y+207,"[===] [===]","d7b785",19)
		box(x+485,y+278,69,71,"444346")
		box(x+490,y+283,59,58,"779e98")
		label(x+494,y+302,"[___]",WHITE,19)
		label(x+497,y+331,"/////","4d7174",18)
		box(x+240,y+254,48,46,INK)
		box(x+243,y+258,42,30,"ab713b")
		label(x+246,y+281,"[+]" if l.stash else "[ ]",GOLD,21)
		label(x+234,y+319,"CACHE",GOLD,14)
	else:
		box(x+132,y+32,504,283,"242f37")
		for j in range(15):
			box(x+137,y+37+j*18,494,17,"40515b" if j<8 else "33424d")
			if dense: label(x+143,y+51+j*18,"//   / /   //    /  /   ///   / /   //    ///    / /   //   ///    /  /   ///   / /   //","708087",14)
		box(x+135,y+161,498,9,"849198")
		box(x+255,y+244,255,42,INK)
		label(x+272,y+272,"%03d   %s"%[r%900+100,w.place(b).to_upper()],WHITE,18)
	box(x+336,y+319 if not cut else y+374,48,89 if not cut else 34,INK)
	if not l.open:
		box(x+340,y+326 if not cut else y+376,40,78 if not cut else 28,"c17f44")
		label(x+345,y+399,"###" if l.brace else "| • |",WHITE,16)
	else: label(x+347,y+398,"//",MINT,19)

func ground(b):
	var o=screen(Vector2(b*16)).round()
	var x=o.x
	var y=o.y
	var r=w.roll(b.x,b.y)
	box(x,y,769,545,"4a654c")
	box(x,y,768,67,"8e9484")
	box(x,y+442,768,102,"8e9484")
	box(x,y,95,544,"8e9484")
	box(x+672,y,96,544,"8e9484")
	box(x,y,768,38,"353e45")
	box(x,y+467,768,78,"353e45")
	box(x,y,61,545,"353e45")
	box(x+707,y,62,545,"353e45")
	for i in range(6):
		box(x+93+i*100,y+524,53,4,"dbc182")
		box(x+765,y+55+i*70,3,33,"dbc182")
		label(x+96+i*91,y+493,".    :  '","576268",14)
	for i in range(8):
		box(x+632,y+476+8*i,43,4,"b1b6ab")
	if dense:
		for i in range(88):
			var k=w.roll(b.x,b.y,i)
			label(x+98+k%550,y+79+(k/103)%361,["/|,",";v","||","./"][k%4],"91a25e",15)
	house(b,x,y)
	tree(x+116,y+220,r)
	tree(x+656,y+410,r+1)
	box(x+337,y+408,46,35,"a8a798")
	if r%3:
		box(x+165,y+478,144,47,"202e35")
		box(x+161,y+462,135,49,"ae5d45" if r%2 else "537b83")
		box(x+187,y+458,72,42,"233948")
		label(x+192,y+484,"// |  //","91b7ba",19)
		for a in [176,254]: box(x+a,y+505,24,10,INK)

func actor(a):
	var o=screen(a.prev.lerp(a.pos,alpha))
	var x=o.x
	var y=o.y
	if x< -80 or x>1360/zoom or y< -50 or y>840/zoom: return
	if a!=w.p and not w.clear(w.p.pos,a.pos): return
	box(x-18,y-5,43,10,"0e1828aa")
	if a.hp<=0:
		label(x-26,y,"=|##(x)","b16a53",16)
		return
	var f=a.face
	var stride=sin((w.tick+alpha)*0.63)*6 if a.pos!=a.prev else 0
	var c=RED if a.hit>w.tick else ("a99c77" if a.z else (GOLD if a==w.p else MINT))
	var lean=8*f if a.z else 0
	for i in [-1,1]:
		var leg=x+i*(6+stride)
		box(leg-4,y-23,9,23,"273340")
		label(leg-4,y-5,"|","8997a2",17)
		box(leg-5,y-5,13,6,INK)
	box(x-14,y-50,28,32,INK)
	box(x-11,y-47,22,25,c)
	label(x-10,y-28,"#:" if a.z else "||+",INK,15)
	var arm=20*f if a.z or a.cool>w.tick else stride
	label(x-22+arm,y-29,"/","cf936c",23)
	label(x+12+arm,y-31,"=" if a.z else "\\",c,19)
	if a.gear!="" and not a.z: label(x+15,y-35,"†",WHITE,24)
	box(x-11+lean,y-69,22,22,INK)
	box(x-8+lean,y-64,17,15,"91a593" if a.z else "e5b184")
	label(x-6+lean,y-53,"xx" if a.z else ":)",INK,12)
	box(x-12+lean,y-70,23,7,"613e36" if not a.z else "536159")
	if a.z: label(x-4,y-75,"!",RED,19)
	elif a!=w.p:
		box(x-48,y-95,113,22,INK)
		label(x-43,y-79,("+" if a.follow else "")+a.title,MINT,13)
	else: label(x-7,y-77,"▼",GOLD,16)

func landscape():
	cam=w.p.prev.lerp(w.p.pos,alpha)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*zoom)
	var b=w.block(cam)
	for j in range(-2,3):
		for i in range(-2,3):
			var q=b+Vector2i(i,j)
			var o=screen(Vector2(q*16))
			if o.x>1330/zoom or o.x< -830 or o.y>830/zoom or o.y< -550: continue
			ground(q)
	var order=w.actors.duplicate()
	order.sort_custom(func(a,b2): return a.pos.y<b2.pos.y)
	for a in order: actor(a)
	draw_set_transform(Vector2.ZERO,0)
	if not w.daylight(): box(0,0,1280,720,"0a133f66" if w.inside(cam) else "09113399")
	if w.tick/1800%3==1:
		for i in range(120):
			label((i*311-w.tick*2)%1300,(i*71+w.tick*9)%740,"/","c4e7ef88",14)
