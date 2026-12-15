extends SceneTree

func _initialize():
	var w=preload("res://src/world.gd").new()
	w.start(2023,0)
	var total=w.actors.size()
	var ids={}
	for i in 3600:
		w.step()
		if w.dead: break
	var alive=0
	var turned=0
	for a in w.actors:
		if ids.has(a.id) or a.hp<0 or a.bag.size()>w.capacity(a):
			printerr("Invariant failed for ",a.id)
			quit(1)
			return
		ids[a.id]=true
		if not a.z and a.hp>0: alive+=1
		if a.z and a.id<=32: turned+=1
	print("minutes=",w.tick/20," humans alive including player=",alive," turned=",turned," events=",w.serial," records=",ids.size()," player dead=",w.dead)
	quit(0 if total==ids.size() and w.tick==3600 else 1)
