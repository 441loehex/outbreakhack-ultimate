extends SceneTree
func _initialize():
	call_deferred("capture")

func capture():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.w=preload("res://src/world.gd").new()
	game.w.start(2023,0)
	var wanted=["Bridge","Factory","Field","Cottage","Shop","Rest stop","Forest","Square","Barn"]
	for x in range(-15,40):
		for y in range(-15,16):
			var b=Vector2i(x,y)
			var kind=game.w.place(b)
			if kind not in wanted: continue
			wanted.erase(kind)
			game.w.p.pos=Vector2(b*16)+Vector2(8,8 if kind=="Bridge" else 14)
			game.w.p.prev=game.w.p.pos
			game.w.discover()
			game.page="play"
			await game.snap("user://",kind,[])
	game.w.p.pos=Vector2(7.5,9.5)
	game.w.p.prev=game.w.p.pos
	game.page="region"
	await game.snap("user://","Region",[])
	quit(0 if wanted.is_empty() else 1)
