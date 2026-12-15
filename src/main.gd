extends "res://src/view.gd"

const World=preload("res://src/world.gd")
const SAVE="user://briar.dat"
const STARTS=["Home","Stranded traveler","Clinic shift"]
var page="title"
var field=LineEdit.new()
var selection=0
var acc=0.0
var reply=""
var sound=true
var can_resume=false
var timer=0
var error=""
var capture=false
var speaker=AudioStreamPlayer.new()

func _ready():
	Engine.max_fps=60
	add_child(field)
	add_child(speaker)
	field.position=Vector2(70,600)
	field.size=Vector2(850,42)
	field.max_length=240
	field.hide()
	field.text_submitted.connect(submit)
	w=World.new()
	can_resume=w.load_game(SAVE)
	if not can_resume:
		w=World.new()
		w.start(2023,0)
	get_tree().auto_accept_quit=false
	capture="--capture" in OS.get_cmdline_user_args()
	if capture:
		w=World.new()
		w.start(2023,0)
		page="play"
		captures()

func captures():
	for scene in ["encounter","street","interior"]:
		if scene=="street":
			w.p.pos=Vector2(7.5,14.5)
			w.p.prev=w.p.pos
		if scene=="interior":
			w.p.pos=Vector2(7.5,9.5)
			w.p.prev=w.p.pos
			w.tick=15600
		queue_redraw()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://evidence/"+scene+".png")
	get_tree().quit()

func beep(hz):
	if not sound: return
	var wav=AudioStreamWAV.new()
	var bytes=PackedByteArray()
	for i in range(1600):
		bytes.append(int(45*sin(i*hz*TAU/16000)*pow(1-i/1600.0,2))&255)
	wav.format=AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate=16000
	wav.data=bytes
	speaker.stream=wav
	speaker.play()

func persist():
	if capture: return true
	if w.save(SAVE):
		error=""
		return true
	error="Save failed. Free disk space and press F5 to retry."
	return false

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if page in ["title","seed"] or persist(): get_tree().quit()

func _process(dt):
	if capture: return
	if page in ["play","talk"]:
		acc+=minf(dt,0.2)
		while acc>=World.STEP:
			acc-=World.STEP
			var dir=Vector2.ZERO
			if page=="play":
				dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
				if Input.is_key_pressed(KEY_SHIFT): dir*=0.45
			var before=w.serial
			w.step(dir)
			if before!=w.serial and w.sounds and w.sounds.back()[2]==w.tick and w.sounds.back()[0].distance_to(w.p.pos)<10: beep(95)
			elif w.tick%9==0 and dir.length()>0.6: beep(62)
			if w.dead:
				page="dead"
				field.hide()
				can_resume=false
				persist()
				break
			if w.tick%600==0: persist()
			if page=="talk" and w.focus<0: close_panel()
		alpha=acc/World.STEP
	queue_redraw()

func close_panel():
	w.focus=-1
	w.offer=-1
	field.hide()
	page="play"
	selection=0

func submit(s):
	if page=="seed":
		w=World.new()
		w.start(int(s) if s.is_valid_int() else 2023,selection)
		close_panel()
		w.message="Briar Falls  /  Find the cache by the bed. Press E to search."
		persist()
	elif page=="talk":
		reply=w.talk(s)
		field.clear()

func interact():
	var local=w.p.pos-Vector2(w.block(w.p.pos)*16)
	if local.distance_to(Vector2(5.5,8.5))<=2: page="cache"; selection=0
	elif not w.act(w.p,"door"): w.message="Stand near the cache or the amber door."
	else: beep(170)

func rows():
	match page:
		"bag": return w.p.bag
		"cache": return w.lot(w.block(w.p.pos)).stash
		"craft": return World.RECIPES.keys()
	return []

func _input(e):
	if capture: return
	if e is InputEventMouseButton and e.pressed and page=="play":
		match e.button_index:
			MOUSE_BUTTON_RIGHT: interact()
			MOUSE_BUTTON_LEFT: strike()
			MOUSE_BUTTON_WHEEL_UP: zoom=minf(1.6,zoom+0.1)
			MOUSE_BUTTON_WHEEL_DOWN: zoom=maxf(0.7,zoom-0.1)
		return
	if not e is InputEventKey or not e.pressed or e.echo: return
	var k=e.keycode
	if k==KEY_F11:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if DisplayServer.window_get_mode()==0 else DisplayServer.WINDOW_MODE_WINDOWED)
		return
	if page in ["seed","talk"]:
		if k==KEY_ESCAPE:
			field.hide()
			if page=="seed": page="title"
			else: close_panel()
		return
	if k==KEY_F5 and page!="title": persist()
	if page=="dead":
		if k==KEY_ENTER and error=="": page="title"
		return
	if page=="title":
		if k==KEY_C and can_resume: page="play"
		if k>=KEY_1 and k<=KEY_3:
			selection=k-KEY_1
			page="seed"
			field.placeholder_text="World seed (default 2023)"
			field.clear()
			field.show()
			field.grab_focus.call_deferred()
		if k==KEY_Q: get_tree().quit()
		return
	if k==KEY_ESCAPE:
		if page=="play": page="pause"
		else: close_panel()
		return
	if page=="pause":
		if k==KEY_Q and persist(): get_tree().quit()
		if k==KEY_V: dense=not dense
		if k==KEY_B: sound=not sound
		return
	if page!="play":
		var items=rows()
		if items.is_empty(): return
		if k==KEY_UP or k==KEY_DOWN: selection=posmod(selection+(1 if k==KEY_DOWN else -1),items.size())
		if k==KEY_ENTER or (k==KEY_X and page=="bag"):
			var id="store" if k==KEY_X else {"bag":"use","cache":"loot","craft":"make"}[page]
			if not w.act(w.p,id,items[selection]): w.message="Cannot do that here. Check capacity, supplies and wounds."
			else: beep(440)
			selection=maxi(0,mini(selection,items.size()-1))
		return
	match k:
		KEY_SPACE: strike()
		KEY_E: interact()
		KEY_I: page="bag"
		KEY_C: page="craft"
		KEY_M: page="map"
		KEY_J: page="journal"
		KEY_H: page="pause"
		KEY_B:
			if not w.act(w.p,"brace"): w.message="Bring a brace to a closed door."
		KEY_R:
			if w.p.busy!="": w.p.busy=""
			elif not w.act(w.p,"rest"): w.message="Rest indoors."
		KEY_F: w.act(w.p,"signal")
		KEY_T:
			var a=w.closest(w.p,false,3)
			if a==null: w.message="No survivor within speaking distance."
			else:
				w.focus=a.id
				page="talk"
				reply="I'm listening."
				field.placeholder_text="Ask about work, trade, injuries or following you..."
				field.clear()
				field.show()
				field.grab_focus.call_deferred()

func strike():
	var a=w.closest(w.p,true,1.81)
	if a==null or not w.act(w.p,"strike","",a): w.message="Get closer or catch your breath."
	else: beep(115)

func _draw():
	if not w: return
	landscape()
	if page in ["title","seed","dead"]:
		box(0,0,1280,720,"08141bc9")
		box(50,84,7,112,GOLD)
		label(81,112,"B R I A R    F A L L S      /      O H I O      +      2 0 2 3",MINT,16)
		label(75,191,"OUTBREAKHACK",WHITE,78)
		label(81,233,"U L T I M A T E",GOLD,30)
		if page=="dead":
			label(80,360,"Your story ended after %d minutes."%(w.tick/20),RED,31)
			label(80,410,"This world is closed.   ENTER   Return to title")
		else:
			label(80,315,"ONE LIFE    /    Death ends the world. A new start replaces your save.",RED,19)
			for i in range(3): label(80,370+i*45,"[ %d ]     %s"%[i+1,STARTS[i]],WHITE,24)
			if page=="seed": label(80,558,STARTS[selection]+"    /    ENTER to begin    •    ESC cancel",GOLD,19)
			elif can_resume: label(80,550,"[ C ]     Continue",MINT,25)
			label(80,680,"OFFLINE   /   Rule-based dialogue      •      Q   Quit",WHITE,15)
	else:
		var a=w.p
		box(18,16,1244,59,"0d1a21ee")
		label(36,52,"%02d:%02d   /   %s"%[(w.tick/1200+9)%24,w.tick/20%60,w.place(w.block(a.pos)).to_upper()],GOLD,19)
		label(353,51,"HEALTH   %d       FOOD   %d       WATER   %d       STAMINA   %d       /   %s"%[a.hp,a.food,a.water,a.energy,a.gear],WHITE,17)
		label(40,105,("BITTEN   " if a.bite>=0 else "")+("BLEEDING   " if a.bleed else "")+a.busy.to_upper(),RED,22)
		box(18,631,1244,74,"0d1a21ee")
		label(37,659,w.message if w.message else "Stay close to cover. Noise draws the dead.",GOLD,17)
		label(37,688,"WASD   Move     E   Door / Cache     T   Talk     SPACE   Strike     I   Bag     C   Craft     M   Map     J   Journal     H   Help",WHITE,16)
		if page=="talk":
			box(43,482,1150,177,INK)
			label(69,517,w.actors[w.focus].title+"    •    LIVE    /    Offline rules    /    ESC leave",MINT,19)
			label(69,565,reply,WHITE,17)
		elif page!="play":
			box(235,95,810,520,"0e1e26fa")
			label(270,140,page.to_upper()+"    /    PAUSED",GOLD,23)
			label(875,140,"ESC   Back")
			if page=="pause":
				var lines=["SHIFT   Quiet walk     /     Wheel   Zoom     /     F11   Full screen","R   Rest indoors or cancel treatment     /     F   Call out","B   Brace closed door     /     E   Break brace or toggle door","Click   Strike nearest infected     /     Right click   Interact","Trade beans for water. Ask trusted people to follow you.","Treat bleeding in your bag. A bite cannot be cured.","V   Dense glyphs: "+str(dense)+"       B   Audio: "+str(sound),"F5   Save      /      Q   Save and quit"]
				for i in lines.size(): label(270,198+46*i,lines[i],WHITE,18)
			elif page=="map":
				for b in w.seen:
					var v=b-w.block(a.pos)
					if absi(v.x)<=3 and absi(v.y)<=3: label(590+v.x*108,365+v.y*55,w.place(b),GOLD if v==Vector2i.ZERO else WHITE,14)
			elif page=="journal":
				var logbook=w.events.slice(-13)
				for i in logbook.size(): label(270,183+i*31,"%04d   %s"%[logbook[i][1]/20,logbook[i][2]])
			else:
				var items=rows()
				if items.is_empty(): label(270,210,"Empty")
				for i in items.size():
					var s=items[i]
					if page=="craft": s+="     /     "+" + ".join(World.RECIPES[s])
					label(270+380*(i/12),183+31*(i%12),("›   " if i==selection else "    ")+s,GOLD if i==selection else WHITE,17)
				label(270,582,"↑ ↓   Select     ENTER   Use / Take / Make     X   Store from bag near cache",MINT)
	if error!="": label(55,610,error,RED,22)
