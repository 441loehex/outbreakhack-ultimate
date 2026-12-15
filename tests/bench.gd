extends SceneTree

func _initialize():
	for load_size in [[32,100],[50,200],[100,500]]:
		var w=preload("res://src/world.gd").new()
		w.start(2023,0)
		for j in load_size[0]-32: w.spawn(Vector2(5+j%6,4+j%2),false)
		for j in load_size[1]-100: w.spawn(Vector2(j%70-32,14+16*(j%4)),true)
		var times=[]
		for j in 400:
			var start=Time.get_ticks_usec()
			w.step()
			times.append(Time.get_ticks_usec()-start)
		times.sort()
		print("people/infected ",load_size," ticks=",w.tick," p50/p95/p99 us=",times[199],"/",times[379],"/",times[395]," peak engine bytes=",OS.get_static_memory_peak_usage())
	quit()
