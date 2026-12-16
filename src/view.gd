extends Node2D

var w
var zoom=1.0
var font=ThemeDB.fallback_font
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

var presenter=preload("res://src/presenter.gd").new()
var quality=1
var brightness=1.0
func landscape():
	presenter.update_scene(w,alpha,zoom,quality,brightness)
var marker=true
var hud=true
var desired_zoom=1.0
var last_message=""
var message_tick=0
var journal_offset=0

func panel(x,y,width,height):
	box(x,y,width,height,"0c191eeb")
	box(x,y,3,height,"d9ab67")

func hud_view(page):
	var a=w.p
	panel(24,22,244,65)
	label(42,49,"%02d:%02d     %s"%[(w.tick/1200+9)%24,w.tick/20%60,w.place(w.block(a.pos)).to_upper()],WHITE,17)
	label(42,73,"BRIAR FALLS    /    OH",GOLD,12)
	panel(917,22,339,65)
	for i in range(4):
		var value=[a.hp,a.food,a.water,a.energy][i]
		var x=934+79*i
		label(x,44,["HEALTH","FOOD","WATER","ENERGY"][i],"b0c1ba",12)
		label(x,64,int(value),RED if value<26 else WHITE,15)
		box(x,72,61,3,"405254")
		box(x,72,.61*value,3,RED if value<26 else (GOLD if i==0 else MINT))
	if marker:
		var y=presenter.center_point.y-120*presenter.scale_factor
		draw_colored_polygon(PackedVector2Array([Vector2(633,y),Vector2(647,y),Vector2(640,y+7)]),Color(GOLD))
	var warn=("BITTEN   " if a.bite>=0 else "")+("BLEEDING   " if a.bleed else "")+a.busy.to_upper()
	if warn!="":
		panel(24,96,260,36)
		label(42,120,warn,RED,17)
	if w.message!=last_message:
		last_message=w.message
		message_tick=w.tick
	if last_message!="" and w.tick-message_tick<84:
		var width=font.get_string_size(last_message,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+32
		panel(640-width/2,104,width,34)
		label(656-width/2,127,last_message,WHITE,15)
	if page!="play": return
	var local=a.pos-Vector2(w.block(a.pos)*16)
	var nearby=[]
	if w.built(w.block(w.p.pos)) and local.distance_to(Vector2(5.5,8.5))<=2: nearby.append("E   Search cache")
	elif w.built(w.block(w.p.pos)) and local.distance_to(Vector2(7.5,11.5))<=2:
		var l=w.lots[w.block(a.pos)]
		nearby.append("E   "+("Break brace" if l.brace else ("Close door" if l.open else "Open door")))
	var speaker=null
	for id in presenter.visible_ids:
		var other=w.actors[id]
		if id!=0 and not other.z and other.hp>0 and other.pos.distance_to(a.pos)<=3:
			if speaker==null or other.pos.distance_squared_to(a.pos)<speaker.pos.distance_squared_to(a.pos):
				speaker=other
	if speaker!=null:
		nearby.append("T   Talk to "+speaker.title+"   /   "+speaker.get("activity","nearby"))
	if not nearby.is_empty():
		var note="      /      ".join(nearby)
		var width=font.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+44
		panel(640-width/2,649,width,42)
		label(662-width/2,676,note,GOLD,16)
	panel(24,649,207,42)
	label(41,676,"I    Bag     /     "+(a.gear if a.gear else "Empty hands"),WHITE,15)
	panel(1140,649,116,42)
	label(1158,676,"H    Help",WHITE,15)

func rain():
	if w.tick/1800%3!=1: return
	var t=w.tick+alpha
	for i in [44,110,180][quality]:
		var p=Vector2(fposmod(i*477.31-3*t,1300)-10,fposmod(i*i*53.7+10*t,750)-20)
		draw_line(p,p+Vector2(-3,10),Color("ccedf347"),1.2)

