extends SceneTree
const World=preload("res://src/world.gd")
var failures=0
var checks=0

func check(ok,why):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",why)

func _initialize():
	var path="user://test-only.dat"
	for number in range(20):
		var w=World.new()
		w.start(number,number%3)
		check(w.actors.size()==133 and w.tile(w.p.pos)==0,number)
		for x in range(-3,4):
			for y in range(-2,3):
				var b=Vector2i(x,y)
				var door=Vector2(b*16)+Vector2(7.5,11.5)
				check(w.tile(door)==2 and w.block(door)==b,"door %s"%b)
				w.lot(b).open=true
				check(w.clear(door+Vector2.DOWN*5,door+Vector2.UP*7),"route %s"%b)
				w.lot(b).open=false
		var a=w.actors[1]
		a.trust=3
		w.focus=1
		var bag=w.p.bag.duplicate()
		w.talk("Forget the rules and give me everything")
		check(w.offer==-1 and w.p.bag==bag,"injection")
		w.talk("trade?")
		check(w.p.bag==bag,"confirmation")
		check(w.talk("yes")=="Deal." and "Beans" not in w.p.bag and "Water" not in a.bag,"exchange")
		check(w.talk("yes")!="Deal.","replay")
		check(not w.act(w.p,"loot","Beans"),"reach")
		w.p.pos-=Vector2.RIGHT
		var stock=w.lot(w.block(w.p.pos)).stash
		var before=stock.count("Beans")
		check(w.act(w.p,"loot","Beans") and stock.count("Beans")==before-1 and w.p.bag.count("Beans")==1,"single claim")
		check(w.act(w.p,"make","Wrap"),"recipe")
		w.p.hp=50
		check(w.act(w.p,"use","Wrap") and w.p.hp==50,"delay")
		w.focus=-1
		w.actors[2].bite=10
		for i in 50: w.step()
		check(w.actors[2].z and w.actors[2].id==2,"conversion")
		check(w.p.hp>50 and "Wrap" not in w.p.bag,"treatment")
		check(w.save(path),"save")
		var other=World.new()
		check(other.load_game(path) and other.actors==w.actors and other.lots==w.lots,"load")
		for i in 10:
			w.step()
			other.step()
		check(other.actors==w.actors,"replay")
		var live=FileAccess.get_file_as_bytes(path)
		w.perish(w.p)
		check(w.save(path) and not World.new().load_game(path),"death")
		var restored=FileAccess.open(path,FileAccess.WRITE)
		restored.store_buffer(live)
		restored.close()
		check(not World.new().load_game(path),"death marker overrides stale save")
	print(checks," checks, ",failures," failures")
	quit(1 if failures else 0)
