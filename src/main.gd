extends "res://src/view.gd"

const World=preload("res://src/world.gd")
const SAVE="user://briar.dat"
const STARTS=["Home","Stranded traveler","Clinic shift"]
var page="title"
var field=LineEdit.new()
var selection=0
var acc=0.0
var reply=""
var last_question=""
var sound=true
var can_resume=false
var timer=0
var error=""
var capture=false
var brain=preload("res://src/dialogue.gd").new()
var fallback=""
var pending_actor=-1
var source="Offline"
var speaker=AudioStreamPlayer.new()

func _ready():
	add_child(brain)
	brain.answered.connect(receive_line)
	add_child(presenter)
	preferences(false)
	Engine.max_fps=60
	add_child(field)
	add_child(speaker)
	field.position=Vector2(70,600)
	field.size=Vector2(850,42)
	field.max_length=240
	field.keep_editing_on_text_submit=true
	field.hide()
	field.text_submitted.connect(submit)
	w=World.new()
	can_resume=not ("--capture" in OS.get_cmdline_user_args()) and w.load_game(SAVE)
	if not can_resume:
		w=World.new()
		w.start(2023,0)
	get_tree().auto_accept_quit=false
	capture="--capture" in OS.get_cmdline_user_args()
	if OS.has_feature("windows") and not OS.has_feature("editor") and not capture:
		if DisplayServer.get_name()!="headless" or "--dialogue-test" in OS.get_cmdline_user_args():
			brain.boot(OS.get_executable_path().get_base_dir().path_join("dialogue"))
	if "--dialogue-test" in OS.get_cmdline_user_args():
		dialogue_test()
		return
	if capture:
		w=World.new()
		w.start(2023,0)
		page="play"
		captures()

func captures():
	var root="user://visual"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
	var manifest=[]
	var scenes=["encounter","street","interior","clinic","dusk","rain","night","open","brace","talk","bag","map","title","close","combat","death","directions","identities","pause","unmarked","empty","threshold","kit","wide"]
	for i in 5: scenes.append("phase"+str(i))
	for scene in scenes:
		w=World.new()
		w.start(2023,2 if scene=="clinic" else 0)
		page="play"
		field.hide()
		hud=scene!="unmarked"
		zoom=1.0
		if scene in ["street","dusk","rain","night","combat","death","directions","identities"]:
			w.p.pos=Vector2(7.5,15.7)
			zoom=1.0
		if scene in ["directions","identities"]:
			hud=false
			w.p.pos=Vector2(8,15.2)
			for i in 8:
				var a=w.actors[i+1]
				a.pos=Vector2(2.4+i*1.52,13.43)
				a.prev=a.pos-Vector2.from_angle(PI*i/4)*.1
				if scene=="identities":
					a.z=i%3!=0
					if i%3==2: a.hp=0
		if scene=="street": w.p.pos=Vector2(9.8,15.4)
		if scene=="wide": zoom=1./presenter.pixels
		if scene=="empty": w.lot(Vector2i.ZERO).stash.clear()
		if scene=="threshold":
			w.act(w.p,"door")
			w.p.pos=Vector2(7.5,11.5)
		if scene=="kit":
			page="bag"
			w.p.bag=World.GEAR.duplicate()
		if scene=="rain": w.tick=1880
		if scene=="dusk": w.tick=10800
		if scene in ["night","interior"]: w.tick=15600
		if scene in ["close","interior"]: zoom=2.0
		if scene in ["open","brace"]:
			w.p.pos=Vector2(7.5,12.76)
			if scene=="open": w.act(w.p,"door")
			else:
				w.act(w.p,"make","Brace")
				w.act(w.p,"brace")
		if scene in ["night","combat","death"]:
			var infected=w.spawn(w.p.pos+Vector2(1.35,-.3),true)
			if scene=="combat": w.act(w.p,"strike","",infected)
			if scene=="death": w.perish(infected)
		if scene in ["bag","map","title","pause"]: page=scene
		if scene=="talk":
			w.focus=1
			page="talk"
			reply=w.talk("What was your job?")
			field.placeholder_text="Enter to send    /    Esc to leave"
			field.show()
		if scene.begins_with("phase"):
			w.p.pos.x+=int(scene.right(1))*.2/52.
			hud=false
		w.p.prev=w.p.pos
		await snap(root,scene,manifest)
	if "--motion" in OS.get_cmdline_user_args():
		w=World.new()
		w.start(2023,0)
		w.tick=1800
		w.act(w.p,"door")
		page="play"
		hud=false
		for i in 200:
			var dir=Vector2.DOWN if i<28 else (Vector2.RIGHT if i<68 else (Vector2.LEFT*.45 if i<142 else Vector2.ZERO))
			if i==6: w.act(w.p,"door")
			if i==145: w.spawn(w.p.pos+Vector2.RIGHT*.9,true)
			if i==150: strike()
			w.step(dir)
			if i%2==0: await snap(root,"move%03d"%i,manifest)
	var f=FileAccess.open(root+"/frames.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(manifest,"  "))
	f.close()
	get_tree().quit()

func snap(root,scene,manifest):
	landscape()
	queue_redraw()
	await RenderingServer.frame_post_draw
	queue_redraw()
	await RenderingServer.frame_post_draw
	var img=get_viewport().get_texture().get_image()
	var path=root+"/"+scene+".png"
	if img.save_png(path)!=OK: push_error("Could not save "+scene)
	manifest.append({"frame":scene,"sha256":FileAccess.get_sha256(path),"tick":w.tick,"position":[w.p.pos.x,w.p.pos.y],"zoom":zoom,"physical_scale":presenter.scale_factor*presenter.pixels,"page":page,"size":[img.get_width(),img.get_height()],"quality":quality,"seed":w.key,"engine":Engine.get_version_info().string,"device":RenderingServer.get_video_adapter_name()})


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
	zoom=desired_zoom
	if page in ["play","talk"]:
		acc+=minf(dt,0.2)
		while acc>=World.STEP:
			acc-=World.STEP
			var dir=Vector2.ZERO
			if page=="play":
				dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
				dir=presenter.inverse(dir).normalized()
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
	landscape()
	queue_redraw()

func finish_turn(a,line):
	reply=line
	if not a.has("chat"): a.chat=[]
	a.chat.append([last_question,line])
	if a.chat.size()>3: a.chat.pop_front()

func receive_line(line):
	if page!="talk" or w.focus!=pending_actor or pending_actor<1: return
	if brain.asks_for_name(last_question):
		line=brain.grounded_name(w.actors[pending_actor],line)
		fallback="I can't place the name. Remind me?"
	source="Local AI" if line!="" else "Offline rules"
	finish_turn(w.actors[pending_actor],line if line!="" else fallback)
	pending_actor=-1

func dialogue_test():
	set_process(false)
	w=World.new()
	w.start(2023,0)
	w.focus=1
	page="talk"
	for prompt in ["I miss my dog Milo. How do you handle loneliness?","What was my dog's name?"]:
		submit(prompt)
		while pending_actor>=0: await get_tree().process_frame
		print("Dialogue test ",source," ",reply)
		if source!="Local AI" or reply.is_empty() or ("name" in prompt and reply.to_lower()!="milo."):
			get_tree().quit(1)
			return
	get_tree().quit()

func close_panel():
	brain.cancel()
	pending_actor=-1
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
		w.message="Walk toward the gold trunk. E to search. H for controls."
		persist()
	elif page=="talk":
		if s.strip_edges().is_empty() or w.focus<1: return
		brain.cancel()
		pending_actor=-1
		last_question=s.strip_edges()
		fallback=w.talk(s,brain.alive())
		field.clear()
		var a=w.actors[w.focus]
		if w.open_question and brain.alive():
			pending_actor=w.focus
			source="Local AI"
			reply=a.title+" is thinking..."
			brain.ask(brain.messages(w,a,last_question))
		else:
			source="Offline rules"
			finish_turn(a,fallback)

func interact():
	var local=w.p.pos-Vector2(w.block(w.p.pos)*16)
	if w.built(w.block(w.p.pos)) and local.distance_to(Vector2(5.5,8.5))<=2: page="cache"; selection=0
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
			MOUSE_BUTTON_WHEEL_UP: desired_zoom=minf(2.,presenter.scale_factor+1./presenter.pixels)
			MOUSE_BUTTON_WHEEL_DOWN: desired_zoom=maxf(1./presenter.pixels,presenter.scale_factor-1./presenter.pixels)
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
	if k==KEY_F2 and page=="play": hud=not hud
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
		if k==KEY_V: quality=(quality+1)%3
		if k==KEY_L: brightness=.85 if brightness>=1.29 else brightness+.15
		if k==KEY_P: marker=not marker
		if k==KEY_B: sound=not sound
		if k in [KEY_L,KEY_V,KEY_P,KEY_B]: preferences(true)
		return
	if k==KEY_TAB and w.region and page in ["map","region"]:
		page="map" if page=="region" else "region"
		return
	if page=="journal":
		if k in [KEY_UP,KEY_DOWN]: journal_offset=clampi(journal_offset+(1 if k==KEY_UP else -1),0,maxi(0,w.events.size()-13))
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
		KEY_J: page="journal"; journal_offset=0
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
				source="Local AI" if brain.alive() else "Offline rules"
				last_question=""
				reply="I'm "+a.title+". I'm "+a.get("activity","keeping watch")+". What do you need?"
				field.placeholder_text="Ask about work, trade or health. Try “wait here”, “patrol” or “follow me”."
				field.clear()
				field.show()
				field.grab_focus.call_deferred()

func strike():
	var a=w.closest(w.p,true,1.81)
	if a==null or not w.act(w.p,"strike","",a): w.message="Get closer or catch your breath."
	else: beep(115)

func _draw():
	if not w: return
	pass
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
		if hud and page in ["play","talk"]: hud_view(page)
		if page=="talk":
			panel(43,440,1150,219)
			if last_question!="": draw_string(font,Vector2(69,513),"You    /    "+last_question,HORIZONTAL_ALIGNMENT_LEFT,1050,16,Color(GOLD))
			label(69,475,w.actors[w.focus].title+"    •    LIVE    /    "+source+"    /    Enter to send    /    Esc to leave",MINT,19)
			draw_multiline_string(font,Vector2(69,555),reply,HORIZONTAL_ALIGNMENT_LEFT,1050,17,2,Color(WHITE))
		elif page!="play":
			panel(235,95,810,520)
			label(270,140,"FIELD GUIDE" if page=="pause" else page.to_upper()+"    /    PAUSED",GOLD,23)
			label(875,140,"ESC   Back")
			if page=="pause":
				var lines=["WASD   Move    I   Bag    T   Talk    E   Interact    C   Craft    M   Map    J   Log","SHIFT   Quiet walk     /     Wheel   Zoom     /     F11   Full screen","R   Rest indoors or cancel treatment     /     F   Call out","B   Brace closed door     /     E   Break brace or toggle door","Click   Strike nearest infected     /     Right click   Interact","Trade beans for water. Ask trusted people to follow you.","Treat bleeding in your bag. A bite cannot be cured.","V   Detail   "+["Low","Balanced","High"][quality]+"       B   Audio   "+("On" if sound else "Off"),
				"L   Brightness   %d%%    P   Marker   %s    F2   Hide HUD"%[roundi(brightness*100),"On" if marker else "Off"],"F5   Save      /      Q   Save and quit"]
				for i in lines.size(): label(270,184+42*i,lines[i],WHITE,18)
			elif page=="region": draw_region()
			elif page=="map":
				if w.region: label(270,592,"TAB   Regional roads and settlements",MINT)
				for b in w.seen:
					var v=b-w.block(a.pos)
					if absi(v.x)<=3 and absi(v.y)<=3: draw_map_point(v,b)
			elif page=="journal":
				var logbook=w.events.slice(maxi(0,w.events.size()-13-journal_offset),w.events.size()-journal_offset)
				for i in logbook.size(): label(270,183+i*31,"%04d   %s"%[logbook[i][1]/20,logbook[i][2]])
			else:
				var items=rows()
				if items.is_empty(): label(270,210,"Empty")
				var first=(selection/24)*24
				for i in range(first,mini(first+24,items.size())):
					var s=items[i]
					if s in World.GEAR:
						var icon=presenter.textures["kit"+str(World.GEAR.find(s))]
						draw_texture_rect(icon,Rect2(Vector2(560+380*((i-first)/12),161+31*(i%12)),(icon.get_size()*.5).round()),false)
					if page=="craft": s+="     /     "+" + ".join(World.RECIPES[s])
					label(270+380*((i-first)/12),183+31*(i%12),("›   " if i==selection else "    ")+s,GOLD if i==selection else WHITE,17)
				label(270,582,"↑ ↓   Select     ENTER   Use / Take / Make     X   Store from bag near cache",MINT)
	if error!="": label(55,610,error,RED,22)

func draw_map_point(v,b):
	var x=584+v.x*107
	var y=360+v.y*57
	box(x-4,y-24,103,53,"223639")
	if v==Vector2i.ZERO: box(x-4,y-24,103,3,GOLD)
	label(x+4,y+6,w.place(b),GOLD if v==Vector2i.ZERO else WHITE,13)

func preferences(write):
	var cfg=ConfigFile.new()
	var path="user://display.cfg"
	if write:
		for key in ["quality","brightness","marker","sound"]:
			cfg.set_value("display",key,get(key))
		if cfg.save(path)!=OK: error="Unable to save display settings."
	elif cfg.load(path)==OK:
		quality=clampi(int(cfg.get_value("display","quality",1)),0,2)
		brightness=clampf(float(cfg.get_value("display","brightness",1)),.8,1.4)
		marker=bool(cfg.get_value("display","marker",true))
		sound=bool(cfg.get_value("display","sound",true))

func draw_region():
	var origin=Vector2(470,367)
	var region=w.region
	var colors={"Field":"af914d","Forest":"29574a","Meadow":"728350","River":"367ba4","Bridge":"367ba4","Cottage":"d7b984","Factory":"78828a","Depot":"78828a","Barn":"ad613d","Dirt road":"728350","Highway":"728350"}
	for x in range(-16,42):
		for y in range(-15,16):
			var b=Vector2i(x,y)
			var p=origin+Vector2(b)*13
			box(p.x-6,p.y-6,13,13,colors.get(w.place(b),"b5aa92"))
	for b in region.roads:
		var p=origin+Vector2(b)*13
		var road=region.roads[b]
		for d in road.links:
			draw_line(p,p+Vector2(d)*7,Color("ffcc70" if road.highway else "efdeb7"),4 if road.highway else 2)
	for i in region.sites.size():
		var p=origin+Vector2(region.sites[i])*13
		draw_circle(p,6 if i<2 else 4,Color(INK))
		if i<2:
			panel(p.x-56,p.y-33,114,24)
			label(p.x-50,p.y-16,["BRIAR FALLS","EAST FORK"][i],WHITE,14)
	var here=origin+Vector2(w.block(w.p.pos))*13
	if Rect2(260,166,754,403).has_point(here):
		draw_circle(here,8,Color(WHITE))
		draw_circle(here,5,Color(RED))
	label(270,592,"TAB   Local map       •   Village       Red   You       Gold   Highway       Blue   River",MINT,15)
