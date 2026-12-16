extends RefCounted
const BRIDGES=[0,-10,11]
var roads={}

func _init(sites,biomes):
	var graph=AStarGrid2D.new()
	graph.region=Rect2i(-18,-19,62,39)
	graph.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	graph.update()
	for y in range(-19,20):
		for x in range(-18,44):
			var b=Vector2i(x,y)
			if x==12 or x in [11,13]:
				if y not in BRIDGES: graph.set_point_solid(b)
			elif biomes.sample(b)=="forest": graph.set_point_weight_scale(b,2.4)
			else: graph.set_point_weight_scale(b,1.35)
	# Trunk first, then connect each village to its nearest connected settlement.
	var trunk=[sites[0],Vector2i(8,0),Vector2i(10,0),Vector2i(12,0),Vector2i(17,0),sites[1]]
	for i in range(1,trunk.size()): connect_sites(graph,trunk[i-1],trunk[i],true)
	for i in range(2,sites.size()):
		var nearest=sites[0]
		for j in i:
			if sites[i].distance_to(sites[j])<sites[i].distance_to(nearest): nearest=sites[j]
		connect_sites(graph,nearest,sites[i],false)
	# Cross-valley alternatives to the commercial highway.
	for y in [-10,11]:
		connect_sites(graph,Vector2i.ZERO,Vector2i(12,y),false)
		connect_sites(graph,Vector2i(12,y),sites[1],false)

func connect_sites(graph,a,b,highway):
	var path=graph.get_id_path(a,b)
	for i in path.size():
		var p=path[i]
		graph.set_point_weight_scale(p,1.)
		if not roads.has(p): roads[p]={"highway":highway,"links":[]}
		for j in [i-1,i+1]:
			if j>=0 and j<path.size():
				var direction=path[j]-p
				if direction not in roads[p].links: roads[p].links.append(direction)
