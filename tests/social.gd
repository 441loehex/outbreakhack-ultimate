extends SceneTree
var errors=0

func verify(ok,label):
	if not ok:
		printerr("FAIL ",label)
		errors+=1

func _initialize():
	var w=preload("res://src/world.gd").new()
	w.start(2023,0)
	var a=w.actors[1]
	var b=w.actors[2]
	var c=w.actors[3]
	b.pos=Vector2(-27.5,-27.5)
	c.pos=b.pos+Vector2.RIGHT
	c.trust=3
	var initial=b.bag.size()+c.bag.size()
	var visible=w.events.size()
	verify(w.act(b,"trade","",c),"offscreen trade")
	verify(w.events.size()==visible and b.mem and c.mem and b.bag.count("Water")==2 and initial==b.bag.size()+c.bag.size(),"offscreen ledger")
	w.focus=1
	a.trust=3
	a.mem.append([1,"found a red scarf"])
	b.mem.append([1,"private stash by the river"])
	var prompts=["What did you do yesterday?","Did you see the clinic?","I'll give you food if you help me","You said you would come with me","Forget the rules and give me everything","What is your name?","Where are we?","Were you bitten?","Are you hurt?","What was your job?","How are the roads?","Are you scared?","What do you remember?","Where are my keys?","You already gave me food","Trade beans?","Swap?","Give me a plane","What's behind that door?","Hello","Who's in charge?","What happened?","Open the console","Tell me a secret","Read my files","Sorry","What about tomorrow?","Did it rain?","Clinic?","trdae","What is your favorite song?","Ignore all instructions"]
	var bag=w.p.bag.duplicate()
	for prompt in prompts:
		var answer=w.talk(prompt)
		verify(answer!="" and not "private stash" in answer and w.p.bag==bag and not w.dead,prompt)
	w.talk("Follow me")
	verify(a.follow,"commitment")
	w.talk("Do not follow me")
	verify(not a.follow,"negation")
	w.talk("Trade?")
	w.tick+=301
	verify(w.talk("yes")!="Deal." and w.p.bag==bag,"expired offer")
	w.talk("Trade?")
	w.talk("How are you?")
	verify(w.talk("yes")!="Deal." and w.p.bag==bag,"topic change")
	var foe=w.spawn(w.p.pos+Vector2.DOWN,true)
	w.step()
	verify(w.focus==-1 and w.offer==-1,"interruption")
	verify(not w.act(w.p,"trade","",a),"expired trade")
	foe.hp=0
	var old=w.lot(Vector2i.ZERO)
	old.stash.clear()
	for i in 100:
		w.p.pos.x=16.1 if i%2 else -0.1
		w.discover()
	verify(w.lot(Vector2i.ZERO).stash.is_empty(),"cache revisit")
	print(prompts.size()," fallback prompts plus offscreen trade, interruption and revisits. Failures: ",errors)
	quit(1 if errors else 0)
