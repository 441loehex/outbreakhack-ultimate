extends SceneTree
const View=preload("res://src/presenter.gd")
const World=preload("res://src/world.gd")
var failures=0
var count=0

func check(result,message):
	count+=1
	if not result:
		failures+=1
		printerr("FAIL ",message)

func _initialize():
	call_deferred("run")

func snapshot(w):
	return w.digest(var_to_bytes([w.actors,w.seen,w.lots,w.events,w.tick,w.serial,w.sounds]))

func run():
	var view=View.new()
	root.add_child(view)
	var w=World.new()
	w.start(2023,0)
	var atlas=view.ATLAS.get_image()
	var masks=[]
	for code in range(1,95):
		var rect=Rect2i(code%16*12,code/16*18,12,18)
		var data=atlas.get_region(rect).get_data()
		check(data.has(255) and data.has(0),"atlas cell "+str(code))
		masks.append(data)
	check(masks[46]!=masks[91],"diagonal orientation")
	for zoom in [.68,.96,1.65]:
		view.scale_factor=zoom
		for i in range(-500,501):
			var p=Vector2(i*8.18,-i*7.31)
			check(view.inverse((view.screen(p)-view.center_point)/zoom).distance_to(p)<.002,"round trip")
	var generated=w.region
	w.region=null # Schema 1 always had a building in every block.
	for x in range(-10,10):
		var block=Vector2(x*16,0)
		check(view.project(block+Vector2(16,0))==view.project(block)+Vector2(832,416),"seam")
		check(w.tile(block+Vector2(5,8))==3,"cache")
		check(w.tile(block+Vector2(7,11),true)==2,"door")
		check(w.tile(block+Vector2(4,11))==1,"wall")
	w.region=generated
	var hidden=w.spawn(Vector2(7.5,12.5),true)
	var before=snapshot(w)
	var resource_count=view.textures.size()
	for i in 12:
		view.update_scene(w,.5,.68+i*.07,i%3,1.)
		if i<10: view.camera=Vector2(i*120-900,-i*3)
		await process_frame
	check(view.textures.size()==resource_count,"fixed cache")
	check(not view.visible_ids.has(hidden.id),"wall visibility")
	check(snapshot(w)==before,"read-only render")
	check(w.act(w.p,"make","Brace") and w.act(w.p,"brace"),"brace")
	check(w.lots[Vector2i.ZERO].brace>0 and w.tile(Vector2(7.5,11.5))==2,"brace collision")
	check(w.p.pos.distance_to(Vector2(7.5,11.5))==2,"door reach")
	print(count," visual checks, ",failures," failures")
	quit(1 if failures else 0)
