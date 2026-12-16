extends SceneTree
# Fixed poses isolate presentation cost. Time a separate full simulation step.
var g
var sim
var start
var last
var frames=[]
var steps=[]
var sample=0
var length=60
func _initialize():
	call_deferred("begin")
func begin():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.page="play"
	g.w=preload("res://src/world.gd").new()
	g.w.start(2023,0)
	sim=preload("res://src/world.gd").new()
	sim.start(2023,0)
	Engine.max_fps=0
	for i in 12: g.w.spawn(Vector2(4+i*0.68,14.4),i%3==0)
	start=Time.get_ticks_usec()+3000000
	last=start
	if "--short" in OS.get_cmdline_user_args(): length=5
	print(RenderingServer.get_video_adapter_name()," ",root.size)
func _process(_dt):
	if not start: return false
	var now=Time.get_ticks_usec()
	var t=(now-start)*0.000001
	var phase=fposmod(t,15)
	g.w.tick=int(phase*20)+(1800 if phase>=10 else 0)
	g.page="talk" if phase<3 else "play"
	g.w.focus=1 if phase<3 else -1
	g.reply="I used to work the night shift."
	g.w.p.pos=Vector2(7.5,9.5) if phase<5 else Vector2(7.5+sin(t)*3,14)
	g.w.p.prev=g.w.p.pos
	if g.has_method("landscape") and "presenter" in g: g.landscape()
	g.queue_redraw()
	if sim.dead or sim.tick>1200:
		sim=preload("res://src/world.gd").new()
		sim.start(2023,0)
	var mark=Time.get_ticks_usec()
	sim.step()
	if t>=0:
		steps.append(Time.get_ticks_usec()-mark)
		frames.append(now-last)
	last=now
	if t>=length:
		frames.sort()
		steps.sort()
		var n=frames.size()
		var slow=frames.slice(n-ceili(n*0.01))
		print(JSON.stringify({"run":sample,"seconds":length,"frames":n,"p50_us":frames[n/2],"p95_us":frames[int(n*.95)],"p99_us":frames[int(n*.99)],"low_fps":1e6*slow.size()/slow.reduce(func(x,y):return x+y),"step95_us":steps[int(n*.95)],"draws":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"engine_bytes":OS.get_static_memory_peak_usage()}))
		sample+=1
		frames.clear()
		steps.clear()
		start=now
		if sample==3 or length==5: quit()
	return false
