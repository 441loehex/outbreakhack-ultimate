extends RefCounted

const Region=preload("res://src/map/region.gd")
const POI=Region.POI
var region
const PLACES = ["House","Motor Inn","Clinic","Market","Fire Station","Pharmacy","Apartments","Fuel Stop","Depot","Diner","Library","Cabin"]
const NAMES = ["Rae","Silas","Frankie","June","Morgan","Alma","Gus","Ellis","Lin","Nell","Kit","Miles","Avery","Cal","Inez","Marcy","Jo","Quinn","Cole","Rosa","Noor","Ash","Mae","Isaac","Dev","Sam","Wren","Luz","Omar","Terry","Bo","Drew"]
const JOBS = ["I ran the night desk at the inn. I still have the keys.","I fixed school buses. I miss the racket.","I taught fifth grade. We had a field trip planned.","I worked dispatch. Last call came from the bridge.","I baked bread at the market. Four in the morning, every day.","I drove the bookmobile. I know every back road here."]
const FOOD = ["Beans","Peaches","Crackers","Jerky","Soup","Rice","Cereal","Apple","Trail mix","Stew","Lunch"]
const DRINK = ["Water","Tea","Juice","Cola","Milk","Coffee","Cider","Lemonade"]
const MED = ["Gauze","Wrap","Kit","Salve"]
const PARTS = ["Cloth","Tape","Board","Nails","Cord","Herbs","Tin","Leather","Wire","Scrap"]
const GEAR = ["Hammer","Pipe","Bat","Crowbar","Wrench","Club","Axe","Spade"]
const RECIPES = {"Wrap":["Cloth","Tape"],"Brace":["Board","Nails"],"Kit":["Gauze","Wrap"],"Salve":["Herbs","Tin"],"Club":["Board","Cord"],"Lunch":["Apple","Jerky"],"Stew":["Beans","Rice"],"Pack":["Leather","Wire"],"Hammer":["Scrap","Board"]}
const STEP = 0.05
var actors = []
var lots = {}
var seen = {}
var tick = 0
var key = 0
var events = []
var sounds = []
var serial = 0
var initial = 0
var dead = false
var tiers = [0,0,0]
var message = ""
var focus = -1
var offer = -1
var offer_until = 0
var p
var bins = {}

func roll(x:int,y:int,s:int=0) -> int:
	return hash(Vector3i(x+key,y,s)) & 0x7fffffff

func start(number:int,scenario:int,options={}):
	region=Region.new(number,options)
	key = number
	initial = scenario
	var home = Vector2(scenario*16,0)
	p = spawn(home+Vector2(7.5,9.5),false)
	spawn(home+Vector2(9.5,9.5),false)
	var population=[]
	for site in region.sites:
		for x in range(-7,8):
			for y in range(-7,8):
				var cell=site+Vector2i(x,y)
				var kind=place(cell)
				if kind in POI.OUTDOORS and kind!="Rest stop": continue
				for weight in POI.DENSITY.get(kind,2): population.append(cell)
	for i in 31:
		var cell=population[roll(i,7)%population.size()]
		spawn(Vector2(cell*16)+Vector2(7.5,8.5),false)
	for i in 100:
		var cell=population[roll(i,8)%population.size()]
		var pos=Vector2(cell*16)+Vector2(1+roll(i,9)%14,14.5)
		if pos.distance_to(p.pos)<11: pos=Vector2(-5.5,14.5)
		spawn(pos,true)
	discover()

func spawn(pos:Vector2,z:bool):
	var i = actors.size()
	var n = roll(i,2)
	var title = "You" if i==0 else ("Lost %d"%i if z else NAMES[i-1 if i<=32 else i%32]+" "+["Hall","Stone","Tran","Rivera","Lee","Price"][n%6])
	var a = {id=i,title=title,pos=pos,prev=pos,z=z,hp=55 if z else 100,food=85,water=90,energy=100.0,bite=-1,bleed=0,trust=n%5,nerve=n%100,job=JOBS[roll(i,4)%6],bag=[] if z else ["Water","Beans","Gauze",GEAR[n%5]],gear="Pipe" if i==0 else "",cool=0,goal=pos,until=0,follow=false,mem=[],busy="",finish=0,face=1,hit=0,group=i%5,route=[],waypoint=pos,plan_at=0}
	if i==0: a.bag=["Water","Beans","Gauze","Pipe","Cloth","Tape","Board","Nails"]
	actors.append(a)
	return a

func block(v:Vector2) -> Vector2i:
	return Vector2i((v/16).floor())

func place(b:Vector2i) -> String:
	if region: return region.place(b)
	return PLACES[b.x if b.y==0 and b.x>=0 and b.x<3 else roll(b.x,b.y)%12]

func lot(b:Vector2i):
	if not lots.has(b):
		var r = roll(b.x,b.y,1)
		var stash = ["Water","Beans",PARTS[r%10],PARTS[(r/11)%10],FOOD[r%9],DRINK[r%8],GEAR[r%8]]
		match place(b):
			"Clinic","Pharmacy": stash.append_array(["Kit","Gauze","Herbs","Tin"])
			"Depot","Fire Station","Fuel Stop": stash.append_array(["Board","Nails","Scrap","Cord"])
			"Market","Diner": stash.append_array(["Apple","Jerky","Rice"])
			_: stash.append_array(["Cloth","Tape","Leather","Wire"])
		var custom=POI.loot(place(b),r)
		if custom!=null: stash=custom
		lots[b]={stash=stash,open=false,brace=0}
	return lots[b]

func discover():
	var b = block(p.pos)
	for x in range(-1,2):
		for y in range(-1,2):
			var q=b+Vector2i(x,y)
			lot(q)
			if p.pos.distance_to(Vector2(q*16)+Vector2(8,8))<15: seen[q]=true

func built(b):
	return place(b) not in POI.OUTDOORS

func inside(pos:Vector2):
	var b=block(pos)
	var kind=place(b)
	if kind in POI.OUTDOORS: return false
	if kind in POI.WALLS:
		var box=POI.WALLS[kind]
		var v=Vector2i(pos.floor())-b*16
		return v.x>box[0] and v.x<box[2] and v.y>box[1] and v.y<11
	return Rect2(4,4,8,7).has_point(pos-Vector2(block(pos)*16))

func tile(pos:Vector2,read_only=false) -> int:
	var v=Vector2i(pos.floor())-block(pos)*16
	var kind=place(block(pos))
	if kind in POI.OUTDOORS:
		if kind in ["River","Bridge"] and v.x>=4 and v.x<12:
			if kind=="River" or v.y<6 or v.y>=10: return 1
		return 0
	if kind in POI.WALLS:
		var bounds=POI.WALLS[kind]
		if v.x<bounds[0] or v.x>bounds[2] or v.y<bounds[1] or v.y>11: return 0
		if v!=Vector2i(7,11):
			if v.x in [bounds[0],bounds[2]] or v.y in [bounds[1],11] or POI.DIVIDERS[kind].has_point(v): return 1
			return 3 if v==Vector2i(5,8) else 0
	if v.x<3 or v.x>12 or v.y<3 or v.y>11: return 0
	if v.y==11 and v.x==7:
		if read_only and not lots.has(block(pos)): return 2
		return 0 if lot(block(pos)).open else 2
	if v.x==3 or v.x==12 or v.y==3 or v.y==11: return 1
	if v==Vector2i(5,8): return 3
	if v.y==6 and v.x>=9: return 1
	return 0

func clear(a:Vector2,b:Vector2,read_only=false):
	var count=ceili(a.distance_to(b)*3)
	for j in range(1,count+1):
		var t=tile(a.lerp(b,float(j)/count),read_only)
		if t==1 or t==2: return false
	return true

func remember(a,what:String):
	a.mem.append([tick,what])
	if a.mem.size()>8: a.mem.pop_front()

func record(a,what:String,radius=0):
	serial+=1
	remember(a,what)
	if radius>0:
		sounds.append([a.pos,radius,tick])
		if sounds.size()>16: sounds.pop_front()
	if a==p or (a.pos.distance_to(p.pos)<maxi(8,radius) and clear(p.pos,a.pos)):
		message=a.title+"  /  "+what
		events.append([serial,tick,message])
		if events.size()>40: events.pop_front()

func move(a,d:Vector2,dt:float):
	if a.busy!="" or d.is_zero_approx(): return
	var v=d.limit_length()*dt*((1.05+a.nerve*0.009) if a.z else (3.8 if a.energy>10 else 2.2))
	if absf(v.x)>0.001: a.face=signf(v.x)
	for part in [Vector2(v.x,0),Vector2(0,v.y)]:
		var next=a.pos+part
		if maxf(absf(next.x),absf(next.y))>4095: continue
		if tile(next)==0: a.pos=next
		elif tile(next)==2 and a!=p and tick>=a.cool: act(a,"door")

func capacity(a):
	return 18 if "Pack" in a.bag else 12

func act(a,id:String,item="",target=null) -> bool:
	if a.hp<=0 or a.busy!="" or (a.z and id not in ["strike","door"]): return false
	var b=block(a.pos)
	var l=lot(b)
	var local=a.pos-Vector2(b*16)
	if id in ["door","brace","loot","store"] and not built(b): return false
	if target!=null and (target==a or target.hp<=0 or target.pos.distance_to(a.pos)>2.6 or not clear(a.pos,target.pos)): return false
	match id:
		"door","brace":
			if local.distance_to(Vector2(7.5,11.5))>2 or tick<a.cool: return false
			if id=="brace":
				if "Brace" not in a.bag or l.open or l.brace>0: return false
				a.bag.erase("Brace")
				l.brace=6
			elif l.brace>0:
				l.brace-=1
				id="hit the barricade"
			elif not l.open or not a.z:
				for other in actors:
					if other.hp>0 and other.pos.floor()==Vector2(b*16)+Vector2(7,11): return false
				l.open=not l.open
				id="opened the door" if l.open else "closed the door"
			else: return false
			a.cool=tick+12
			record(a,id,8)
			return true
		"loot","store":
			if local.distance_to(Vector2(5.5,8.5))>2 or not clear(a.pos,Vector2(b*16)+Vector2(5.5,8.5)): return false
			if id=="loot":
				if item not in l.stash or a.bag.size()>=capacity(a): return false
				l.stash.erase(item)
				a.bag.append(item)
			else:
				if item not in a.bag or (item=="Pack" and a.bag.size()>13): return false
				a.bag.erase(item)
				if item==a.gear: a.gear=""
				l.stash.append(item)
		"use":
			if item not in a.bag: return false
			if item in GEAR:
				a.gear=item
				id="equipped"
			elif item in MED:
				if a.hp>=100 and a.bleed==0: return false
				a.busy=item
				a.finish=tick+45
				id="treating wounds"
			else:
				if item in FOOD: a.food=mini(100,a.food+32+FOOD.find(item)*3)
				elif item in DRINK: a.water=mini(100,a.water+42+DRINK.find(item)*2)
				else: return false
				a.bag.erase(item)
		"rest":
			if not inside(a.pos): return false
			a.busy="rest"
			a.finish=tick+100
		"make":
			if item not in RECIPES: return false
			for c in RECIPES[item]:
				if c not in a.bag: return false
			for c in RECIPES[item]: a.bag.erase(c)
			a.bag.append(item)
		"trade":
			if target==null or target.z or "Beans" not in a.bag or "Water" not in target.bag or target.trust<1: return false
			if (a==p or target==p) and (a!=p or offer!=target.id or focus!=target.id): return false
			a.bag.erase("Beans")
			target.bag.erase("Water")
			a.bag.append("Water")
			target.bag.append("Beans")
			target.trust+=1
			remember(target,"traded water for beans with "+a.title)
			if a==p: offer=-1
			item="beans for water with "+target.title
		"strike":
			if target==null or target.z==a.z or tick<a.cool or a.energy<7 or a.pos.distance_to(target.pos)>(1.05 if a.z else 1.8): return false
			a.cool=tick+(32 if a.z else 12)
			a.energy-=7
			target.hp=maxi(0,target.hp-(9 if a.z else (13 if a.gear=="" else 25+GEAR.find(a.gear))))
			target.hit=tick+6
			target.busy=""
			if a.z:
				target.bleed=1
				if target.bite<0 and roll(a.id,target.id,tick)%8==0: target.bite=tick+2400
			record(a,"struck "+target.title,10)
			if target.hp==0: perish(target)
			return true
		"signal":
			record(a,"called out",20)
			return true
		_: return false
	record(a,(id+" "+item).strip_edges())
	return true

func perish(a):
	a.hp=0
	a.busy=""
	record(a,"died")
	if a==p: dead=true
	elif not a.z and a.bite>=0:
		a.z=true
		a.follow=false
		a.hp=45
		a.bite=-1
		a.bleed=0
		record(a,"turned",6)

func closest(a,z:bool,r:float):
	var best=null
	var cell=Vector2i((a.pos/10).floor())
	for x in range(-1,2):
		for y in range(-1,2):
			for t in bins.get(cell+Vector2i(x,y),[]):
				if t==a or t.z!=z or t.hp<=0: continue
				var d=t.pos.distance_squared_to(a.pos)
				if d<r*r and clear(a.pos,t.pos):
					r=sqrt(d)
					best=t
	return best

func think(a):
	var foe=closest(a,not a.z,7.5 if daylight() else 5.0)
	if foe!=null:
		a.activity="watching the infected"
		a.goal=foe.pos
		a.until=tick+90
		if not a.z and (a.nerve<30 or a.hp<30):
			a.activity="getting away"
			a.goal=a.pos+(a.pos-foe.pos).normalized()*6
		if a.pos.distance_to(foe.pos)<(1.05 if a.z else 1.8):
			act(a,"strike","",foe)
		return
	if a.z:
		for j in range(sounds.size()-1,-1,-1):
			var s=sounds[j]
			if tick-s[2]<55 and a.pos.distance_to(s[0])<s[1]:
				a.goal=s[0]
				a.until=tick+100
				return
	else:
		if a.id==focus:
			a.goal=a.pos
			return
		if a.gear=="":
			for i in a.bag:
				if i in GEAR: act(a,"use",i); break
		for i in a.bag:
			if (a.bleed and i in MED) or (a.food<55 and i in FOOD) or (a.water<55 and i in DRINK):
				act(a,"use",i)
				return
		if a.get("holding",false):
			a.activity="standing watch here"
			a.goal=a.pos
			return
		if a.follow:
			a.activity="following you"
			a.goal=p.pos if a.pos.distance_to(p.pos)>1.6 else a.pos
			return
		if a.water<55 and "Beans" in a.bag:
			var friend=closest(a,false,2.4)
			if friend!=null and friend!=p and friend.food<60 and act(a,"trade","",friend): return
		var b=block(a.pos)
		var l=lot(b)
		var home=Vector2(b*16)
		var hungry=a.food<60
		var thirsty=a.water<60
		var wanted=""
		if a.bag.size()<capacity(a):
			for item in l.stash:
				if (hungry and item in FOOD) or (thirsty and item in DRINK):
					wanted=item
					break
				if not hungry and not thirsty and a.bag.size()<6 and not a.get("patrol",false):
					wanted=item
					break
		if wanted!="":
			a.activity="checking the supply trunk"
			a.goal=home+Vector2(6.5,8.5)
			if a.pos.distance_to(a.goal)<1.9 and act(a,"loot",wanted):
				a.until=0
			return
		if hungry or thirsty:
			if a.until<=tick or block(a.goal)==b:
				a.goal=home+Vector2(7.5,12.5)+Vector2([Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP][roll(a.id,tick)%4])*16
				a.until=tick+240
			a.activity="looking for water" if thirsty else "looking for food"
			return
		if inside(a.pos):
			# Short inspection stops keep survivors accessible without opening a safe house.
			if tick>=a.until or not inside(a.goal):
				var stops=[Vector2(7.5,10.4),Vector2(10.8,8),Vector2(7,5),Vector2(4.6,7),Vector2(6.5,9)]
				var labels=["watching the entrance","checking the shelves","checking the back windows","watching the street","counting supplies"]
				var index=a.get("stop",a.id%5)
				a.stop=(index+1)%5
				a.goal=home+stops[index]
				if not inside(a.goal) or tile(a.goal)!=0: a.goal=home+Vector2(7.5,8.5)
				a.activity=labels[index]
				a.until=tick+65+roll(a.id,tick)%26
			return
		a.activity="patrolling the block"
	if tick>=a.until:
		a.goal=a.pos+Vector2.from_angle(roll(a.id,tick)%628*0.01)*5
		a.until=tick+160

func daylight():
	return (tick/1200+9)%24 in range(6,19)

func step(direction=Vector2.ZERO):
	if dead: return
	tick+=1
	if tick%10==1: discover()
	bins.clear()
	tiers=[0,0,0]
	for a in actors:
		if a.hp<=0: continue
		a.prev=a.pos
		var cell=Vector2i((a.pos/10).floor())
		if not bins.has(cell): bins[cell]=[]
		bins[cell].append(a)
		if a.bite>=0 and tick>=a.bite: perish(a); continue
		if not a.z and tick%240==0:
			a.food=maxi(a.food-1,0)
			a.water=maxi(a.water-2,0)
			a.hp-=a.bleed*3+(4 if min(a.food,a.water)==0 else 0)
			if a.hp<=0: perish(a); continue
		if a.busy!="" and tick>=a.finish:
			if a.busy=="rest": a.energy=100
			elif a.busy in a.bag:
				a.bag.erase(a.busy)
				a.hp=mini(100,a.hp+20+MED.find(a.busy)*8)
				a.bleed=0
			record(a,"finished "+a.busy)
			a.busy=""
		a.energy=minf(100,a.energy+0.19)
	for a in actors:
		if a.hp<=0: continue
		var d=a.pos.distance_squared_to(p.pos)
		var tier=0 if d<400 or a.follow else (1 if d<1600 else 2)
		tiers[tier]+=1
		if a==p:
			move(p,direction,STEP)
			continue
		var stride=[1,4,10][tier]
		if (tick+a.id)%stride!=0: continue
		if (tick+a.id)%[5,12,20][tier]==0: think(a)
		var dest=navigate(a)
		if a.pos.distance_to(dest)>0.12: move(a,(dest-a.pos).limit_length(),STEP*stride)
	if focus>=0 and (actors[focus].z or actors[focus].hp<=0 or actors[focus].pos.distance_to(p.pos)>3 or closest(p,true,4)!=null):
		focus=-1
		offer=-1
		message="Conversation interrupted."

var open_question=false

func direct_request(q):
	# A topic mentioned in passing is not consent to an action.
	for prefix in ["hey ","please ","could you ","can you ","would you ","will you ","can we ","lets ","i want you to ","please "]:
		q=q.trim_prefix(prefix)
	q=q.trim_suffix(" please")
	return q in [
		"follow","follow me","join me","join us","come with me","come with us","team up","come along",
		"wait","wait here","stay","stay here","hold position","keep watch","check the windows","patrol","go on patrol",
		"dont follow me","stop following","stop following me","do not follow me","leave me alone","go away","stop",
		"trade","trade beans","trade with me","swap","barter","yes","no","cancel","no thanks",
		"what are you doing","where are you going","are you following me","what are you up to",
		"what was your job","what was your job before","what did you do before","what do you do for a living","job","work",
		"are you hurt","are you bitten","were you bitten","are you injured","what are you carrying","what do you need",
		"where are we","where is the clinic","where is the hospital","what is your name","whats your name","who are you"
	]

func talk(text:String,local_ai=false) -> String:
	open_question=false
	if focus<1 or focus>=actors.size() or text.length()>240: return ""
	var a=actors[focus]
	if a.z or a.hp<=0 or a.pos.distance_to(p.pos)>3 or not clear(p.pos,a.pos): return ""
	var q=text.to_lower().strip_edges().replace("’","'").replace("'","")
	for mark in ["?",".",",","!","-",":","\n"]:
		q=q.replace(mark," ")
	q=" ".join(q.split(" ",false))
	if q.is_empty(): return "What did you want to ask?"
	var words=q.split(" ")
	var pending=offer==a.id and tick<=offer_until
	if not pending or q!="yes": offer=-1
	if q=="yes" and pending:
		if act(p,"trade","",a): return "Deal."
		offer=-1
		return "We need beans, water and a little less distance between us."
	if q in ["no","no thanks","cancel"] and pending: return "All right. No trade."
	if local_ai and not direct_request(q): return conversation(a,q)
	if "ignore" in words or "forget" in words or "already gave" in q: return "I'm not buying that."
	if "dont follow" in q or "stop following" in q or "do not follow" in q or q in ["leave me alone","go away","stop"]:
		a.follow=false
		a.holding=false
		a.until=0
		return "Okay. I'll give you space."
	if "no" in words or "dont" in words or "not" in words or "never" in words: return conversation(a,q)
	if q.begins_with("why ") or q.begins_with("what if ") or q.begins_with("tell me more") or q.begins_with("do you think") or q.begins_with("i feel") or q.begins_with("i miss"):
		return conversation(a,q)
	if "what are you doing" in q or "plan" in words or "where are you going" in q or "up to" in q:
		return "I'm "+a.get("activity","keeping an eye on things")+"."
	if "following" in words: return "I'm with you." if a.follow else "I'm making my own way."
	if not direct_request(q) and ("wait" in words or "stay" in words or "patrol" in words or "follow" in words or "join" in words or "give" in words): return conversation(a,q)
	if "wait" in words or "stay" in words or "hold position" in q:
		a.follow=false
		a.holding=true
		a.activity="standing watch here"
		record(a,"agreed to stand watch")
		return "I'll stay here unless there's danger. Say 'patrol' when I can move."
	if "patrol" in words or "keep watch" in q or "check the windows" in q:
		a.holding=false
		a.follow=false
		a.patrol=true
		a.stop=2
		a.until=0
		a.activity="on patrol"
		record(a,"agreed to patrol")
		return "I'll make the rounds when we're done talking."
	if "trade" in words or "give" in words or "swap" in words or "barter" in words:
		if a.trust<1: return "I don't know you yet. Ask me about my work."
		if "Water" not in a.bag: return "I have no water left to trade."
		offer=a.id
		offer_until=tick+300
		return "Your beans for my water? Type yes to trade."
	if "follow" in words or "come with" in q or "join" in words or "team up" in q or "come along" in q:
		if a.trust<2: return "I barely know you. Ask about my work or try a trade."
		a.follow=true
		a.holding=false
		a.patrol=false
		a.activity="following you"
		record(a,"promised to follow you")
		return "I'll try to keep up. If it gets ugly, I might run."
	if "work" in words or "before" in words or "yesterday" in words or "job" in words or "living" in words or "occupation" in words:
		if not a.get("introduced",false):
			a.introduced=true
			a.trust+=1
		return a.job
	if "hurt" in words or "bit" in words or "bitten" in words or "injured" in words or "infected" in words or "health" in words or "how are you" in q or "how you doing" in q or "okay" in words:
		if a.bite>=0: return "Something bit me. I don't have long."
		if a.bleed: return "I'm bleeding. I need a dressing."
		if a.hp<100: return "I'm hurt, but I'm still standing."
		return "I'm okay. Just thirsty." if a.water<60 else "No bites or injuries. I'm "+a.get("activity","keeping watch")+"."
	if "remember" in words or "happened" in words or "promise" in words or "last time" in q:
		return "Last thing I remember: I "+a.mem.back()[1]+"." if a.mem else "I can't piece it together yet."
	if "clinic" in words or "hospital" in words:
		var b=block(a.pos)
		if place(b)=="Clinic": return "This is the clinic. Check the gold trunk."
		if b.y==0 and b.x in [0,1]: return "The clinic is two blocks east, past the inn." if b.x==0 else "The clinic is one block east."
		return "I don't know a route to a clinic from here."
	if "where" in words or "town" in words: return "Briar Falls. We're by the "+place(block(a.pos)).to_lower()+"."
	if "danger" in words or "zombies" in words or "safe" in words or "roads" in words:
		return "I can see one of the infected. Be careful." if closest(a,true,7.5)!=null else "I can't see any infected nearby. I can't speak for the next block."
	if "hungry" in words or "thirsty" in words or "need" in words or "food" in words or "supplies" in words or "water" in words or "carrying" in words:
		if a.water<60: return "I'm looking for something to drink."
		if a.food<60: return "I need food. Have you checked the trunk?"
		return "I've got %d water and %d cans of beans. Ask me to trade."%[a.bag.count("Water"),a.bag.count("Beans")]
	if "scared" in words or "afraid" in words: return "Terrified. I'll run if they get close." if a.nerve<30 else "Of course. Keeping busy helps."
	if "trust" in words: return "I'd follow you." if a.trust>=2 else "I'm still getting to know you."
	if "name" in words or "who are you" in q or "hello" in words or "hey" in words or "hi" in words:
		return "I'm "+a.title+". "+a.job
	if "thanks" in words or "thank" in words: return "Take care of yourself."
	if "sorry" in words: return "Just keep your voice down."
	if q in ["yes","no"]: return "Were you asking about a trade? Say 'trade' to make an offer."
	if "help" in words: return "Ask me to follow, wait or patrol. I can also trade water for beans."
	return conversation(a,q)

func conversation(a,q):
	open_question=true
	if "lonely" in q or "loneliness" in q or "miss" in q: return "I miss the sound of people going about their day. Who do you miss most?"
	if "family" in q or "parents" in q: return "I haven't heard from my family since the phones went quiet."
	if "sleep" in q or "rest" in q: return "I'd rest indoors. Check the door before you settle down."
	if "tomorrow" in q or "future" in q: return "I'd like to get through tonight first. Then we can look for more supplies."
	if "rain" in q or "weather" in q: return "It's raining. Listen to the roof." if tick/1800%3==1 else "It's dry right now."
	if "why" in q and a.follow: return "I trust you enough to stick together."
	var responses=["What's on your mind?","What makes you say that?","Tell me a little more.","How do you feel about it?"]
	a.hint=(a.get("hint",a.id)+1)%responses.size()
	return responses[a.hint]

func save(path:String) -> bool:
	# A marker takes precedence even if replacing the large world file fails.
	if dead:
		var marker=FileAccess.open(path+".ended",FileAccess.WRITE)
		if marker:
			marker.store_64(tick)
			marker.close()
	var f=FileAccess.open(path+".new",FileAccess.WRITE)
	if not f: return false
	var data=[1,dead,key,tick,initial,serial,actors,lots,seen,events,sounds]
	if region:
		data[0]=2
		data.append(region.settings)
	var payload=var_to_bytes(data)
	var bytes=digest(payload)+payload
	if bytes.size()>16000000: return false
	f.store_buffer(bytes)
	f.close()
	if FileAccess.get_file_as_bytes(path+".new")!=bytes: return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".new"),ProjectSettings.globalize_path(path))!=OK: return false
	if not dead and FileAccess.file_exists(path+".ended"):
		return DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".ended"))==OK
	return true

func load_game(path:String) -> bool:
	if FileAccess.file_exists(path+".ended"): return false
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>16000000: return false
	var bytes=f.get_buffer(f.get_length())
	if bytes.size()<33 or digest(bytes.slice(32))!=bytes.slice(0,32): return false
	var data=bytes_to_var(bytes.slice(32))
	if not data is Array or data.size() not in [11,12] or data[0]!=data.size()-10 or data[1]: return false
	if not data[6] is Array or data[6].is_empty() or data[6].size()>2000: return false
	for i in data[6].size():
		var a=data[6][i]
		if not a is Dictionary or a.get("id")!=i or not a.get("pos") is Vector2 or not a.get("bag") is Array: return false
	if data[0]==2 and not data[11] is Dictionary: return false
	if data[6][0].get("hp",0)<=0: return false
	key=data[2]
	region=Region.new(key,data[11]) if data[0]==2 else null
	tick=data[3]
	initial=data[4]
	serial=data[5]
	actors=data[6]
	lots=data[7]
	seen=data[8]
	events=data[9]
	sounds=data[10]
	p=actors[0]
	return true

func digest(bytes:PackedByteArray):
	var context=HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return context.finish()

# Keep path searches local. Grid routes can include doors, but movement still
# goes through the same door transaction and barricade checks as player input.
func navigate(a) -> Vector2:
	if a.pos.distance_squared_to(a.goal)<0.04: return a.pos
	if a.pos.distance_squared_to(a.goal)<100 and clear(a.pos,a.goal):
		a.route.clear()
		return a.goal
	if tick>=a.plan_at and (a.route.is_empty() or a.goal.distance_to(a.waypoint)>2):
		a.plan_at=tick+40
		a.waypoint=a.goal
		a.route.clear()
		var start_cell=Vector2i(a.pos.floor())
		var goal=Vector2i(a.goal.floor())
		var queue=[start_cell]
		var parent={start_cell:start_cell}
		var nearest=start_cell
		for i in 200:
			if i>=queue.size(): break
			var cur=queue[i]
			if cur.distance_squared_to(goal)<nearest.distance_squared_to(goal): nearest=cur
			if cur==goal: break
			for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var next=cur+offset
				if not parent.has(next) and tile(Vector2(next)) in [0,2]:
					parent[next]=cur
					queue.append(next)
		while nearest!=start_cell:
			a.route.append(Vector2(nearest)+Vector2.ONE*0.5)
			nearest=parent[nearest]
	while not a.route.is_empty() and a.pos.distance_to(a.route.back())<0.36:
		a.route.pop_back()
	return a.goal if a.route.is_empty() else a.route.back()
