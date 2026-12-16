extends SceneTree
var failures=0
var game
func check(ok,what):
	if not ok:
		failures+=1
		printerr("FAIL ",what)

func key(code,unicode_value=0):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.pressed=down
		e.keycode=code
		e.unicode=unicode_value
		root.push_input(e)

func say(line):
	for letter in line:
		key(letter.to_upper().unicode_at(0),letter.unicode_at(0))
	check(game.field.text==line,"typing "+line)
	key(KEY_ENTER)
	check(game.field.text.is_empty() and game.field.has_focus(),"focus "+line)
	return game.reply

func _initialize():
	call_deferred("run")

func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.page="play"
	game.w=preload("res://src/world.gd").new()
	var w=game.w
	w.start(2023,0)
	w.step()
	var a=w.actors[1]
	key(KEY_T)
	await process_frame
	check(a.title in say("hello"),"identity")
	check(say("what do you do for a living")==a.job,"career")
	check(say("purple")!=say("purple"),"clarification")
	check("water" in say("what are you carrying"),"inventory")
	say("please wait here")
	key(KEY_ESCAPE)
	var start=a.pos
	for i in 80: w.step()
	check(a.pos==start,"hold")
	key(KEY_T)
	await process_frame
	say("patrol")
	key(KEY_ESCAPE)
	for i in 60: w.step()
	check(a.pos.distance_to(start)>2,"patrol")
	for scenario in 3:
		var sim=preload("res://src/world.gd").new()
		sim.start(2023,scenario)
		var friend=sim.actors[1]
		var activities={}
		var distance=0.
		for i in 300:
			sim.step()
			distance+=friend.prev.distance_to(friend.pos)
			activities[friend.get("activity","")]=true
		print("Start ",scenario," distance ",distance," activities ",activities.keys())
		check(distance>8 and activities.size()>=4,"autonomous routines")
	print("Conversation and activity failures ",failures)
	game.free()
	quit(1 if failures else 0)
