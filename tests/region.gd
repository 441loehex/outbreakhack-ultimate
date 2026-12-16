extends SceneTree
const World=preload("res://src/world.gd")
var failures=0
func check(ok,reason):
	if not ok:
		failures+=1
		if failures<10: printerr(reason)

func _initialize():
	for number in range(12):
		var w=World.new()
		w.start(number,number%3,{"villages":5+number%3,"town_radius":3+number%3})
		var region=w.region
		var queue=[Vector2i.ZERO]
		var visited={Vector2i.ZERO:true}
		while queue:
			var b=queue.pop_back()
			for d in region.roads[b].links:
				check(-d in region.roads[b+d].links,"one way road")
				if not visited.has(b+d):
					queue.append(b+d)
					visited[b+d]=true
		check(region.sites.size()==7+number%3,"settlement count")
		for site in region.sites:
			check(visited.has(site),"isolated site")
			if site in region.sites.slice(2):
				check(w.place(site)=="Square" and w.place(site+Vector2i.RIGHT)=="Market","village services")
		for actor in w.actors: check(w.tile(actor.pos,true)==0,"blocked spawn")
		for y in range(-18,19):
			var crossing=y in [-10,0,11]
			check(w.clear(Vector2(193,y*16+8),Vector2(207,y*16+8),true)==crossing,"river crossing")
		for x in [8,17]: check(w.place(Vector2i(x,0))=="Rest stop","missing rest stop")
		var types={}
		for x in range(-15,41):
			for y in range(-16,17):
				var b=Vector2i(x,y)
				var kind=w.place(b)
				types[kind]=true
				var pos=Vector2(b*16)
				if w.built(b):
					check(w.tile(pos+Vector2(5,8),true)==3 and w.tile(pos+Vector2(7,11),true)==2,"missing interactions")
				else:
					check(not w.inside(pos+Vector2(7,8)),"outdoor interior")
		for kind in ["Forest","Field","Cottage","Factory","Barn","Shop","Rest stop","Bridge"]: check(types.has(kind),"missing "+kind)
		var copy=World.new()
		var path="user://region-test.dat"
		check(w.save(path) and copy.load_game(path) and copy.region.sites==region.sites and copy.region.roads==region.roads,"layout changed on reload")
		w.region=null
		var legacy=World.new()
		check(w.save(path) and legacy.load_game(path) and legacy.region==null and legacy.built(Vector2i(12,2)),"legacy map migration")
	print("12 regional seeds, 5–7 villages, failures ",failures)
	quit(1 if failures else 0)
