extends Node2D

const ATLAS=preload("res://assets/visual/ink.png")
const SHADER=preload("res://src/ink.gdshader")
var center_point=Vector2(640,433)
var textures={}
var pose={}
var camera=Vector2.ZERO
var scale_factor=1.0
var world
var fraction=0.0
var hour=0.0
var quality=1
var light=1.0
var visible_ids={}

func _ready():
	show_behind_parent=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	material=ShaderMaterial.new()
	material.shader=SHADER
	material.set_shader_parameter("ink",ATLAS)
	var sizes={"shadow":1,"tool":1,"lot":2,"house":12,"room":3,"tree":4,"car":3,"door":3,"crate":2,"human":6,"sick":6}
	for kind in sizes:
		for i in sizes[kind]:
			var key=kind+str(i)
			textures[key]=load("res://assets/visual/"+key+".png")

static func project(p:Vector2):
	return Vector2(p.x*52-p.y*40,p.x*26+p.y*34)

static func inverse(p:Vector2):
	return Vector2(p.x*34+p.y*40,-p.x*26+p.y*52)/2808

func screen(pos):
	return center_point+project(pos-camera)*scale_factor

func update_scene(w,a,z,q,brightness):
	if world!=w:
		pose.clear()
		visible_ids.clear()
	world=w
	camera=w.p.prev.lerp(w.p.pos,a)
	scale_factor=z
	fraction=a
	quality=q
	light=brightness
	hour=fmod(9.+w.tick/1200.,24.)
	var day=clampf(minf(hour-5.,20.-hour)*.5,0.,1.)
	var sunset=maxf(0.,1.-absf(hour-18.)*.56)
	var sun=Vector3(.32,.54,.79).lerp(Vector3(1.12,1.10,1.03),day)
	sun=sun.lerp(Vector3(1.59,.84,.53),sunset)
	if w.tick/1800%3==1: sun*=Vector3(.73,.88,.99)
	material.set_shader_parameter("sunlight",sun*light)
	material.set_shader_parameter("lamp",(1.-day)*(.95 if w.inside(camera) else .44))
	material.set_shader_parameter("contrast",[.55,.69,.88][q])
	queue_redraw()

func paint(key,pos,offset,tint=Color.WHITE):
	var texture=textures[key]
	var extent=texture.get_size()*Vector2(6,9)
	var point=screen(pos)-offset*scale_factor
	var rect=Rect2(point.round(),extent*scale_factor)
	if rect.intersects(Rect2(0,0,1280,720)): draw_texture_rect(texture,rect,false,tint)

func figure(a,position_on_map):
	var delta=a.pos-a.prev
	var state=pose.get(a.id,[1,0.,position_on_map])
	if delta.length_squared()>.00001:
		state[0]=posmod(roundi(delta.angle()*4/PI),8)
	state[1]+=minf(1.,position_on_map.distance_to(state[2]))
	state[2]=position_on_map
	pose[a.id]=state
	var frame=8 if (world.tick+a.id)%55<29 else 13
	if delta.length_squared()>.00001: frame=int(state[1]*5.6)%8
	if a.cool>world.tick+6: frame=10
	if a.busy!="": frame=11
	if a.hit>world.tick: frame=9
	if a.hp<=0: frame=12
	var key=("sick" if a.z else "human")+str(a.id%6)
	var origin=screen(position_on_map)
	var target=Rect2((origin-Vector2(60,116)*scale_factor).round(),Vector2(120,150)*scale_factor)
	var source=Rect2(state[0]*30,frame*25,30,25)
	paint("shadow0",position_on_map,Vector2(72,36),Color(1,1,1,.75))
	draw_texture_rect_region(textures[key],target,source,Color(1.31,1.28,1.26))
	if a.gear!="" and not a.z and a.hp>0:
		paint("tool0",position_on_map,Vector2(18,96))

func _draw():
	if not world: return
	var w=world
	var b=w.block(camera)
	var objects=[]
	var indoor=w.inside(w.p.pos)
	for j in range(-2,3):
		for i in range(-2,3):
			var q=b+Vector2i(i,j)
			var pos=Vector2(q*16)
			var center=screen(pos+Vector2(8,8))
			if center.x< -780*scale_factor or center.x>1280+780*scale_factor or center.y< -510*scale_factor or center.y>720+770*scale_factor: continue
			var r=w.roll(q.x,q.y)
			paint("lot"+str(r%2),pos,Vector2(648,6))
			var cut=q==w.block(w.p.pos) and (indoor or (w.p.pos-Vector2(q*16)).floor()==Vector2(7,11))
			var kind=w.PLACES.find(w.place(q))
			var l=w.lots.get(q,{"open":false,"brace":0,"stash":[]})
			var key="room"+str(kind%3) if cut else "house"+str(kind)
			var depth=project(pos+Vector2(8,7)).y
			objects.append([depth-300 if cut else depth,key,pos,Vector2(408,324),Color.WHITE])
			if cut:
				objects.append([depth-280,"crate"+str(int(not l.stash.is_empty())),pos+Vector2(5.5,8.5),Vector2(72,90),Color.WHITE])
			var door=pos+Vector2(7.5,11.55 if cut else 12.21)
			objects.append([depth-260 if cut else depth+1,"door"+str(int(l.open)),door,Vector2(96,171),Color.WHITE])
			if l.brace: objects.append([depth-259 if cut else depth+2,"door2",door,Vector2(96,171),Color.WHITE])
			for t in [Vector2(2.55,9.3),Vector2(13.45,5.1),Vector2(12.96,12.88)]:
				var point=pos+t
				var wind=sin((w.tick+fraction)*.067+r%40)*.026 if quality else 0.
				objects.append([project(point).y,"tree"+str((r+int(t.x))%4),point+Vector2(wind,0),Vector2(210,405),Color.WHITE])
			if r%4!=3 or q==Vector2i.ZERO:
				var point=pos+Vector2(4.5,15.1)
				objects.append([project(point).y,"car"+str(r%3),point,Vector2(183,189),Color.WHITE])
	visible_ids.clear()
	for a in w.actors:
		var point=a.prev.lerp(a.pos,fraction)
		if not Rect2(-90,-30,1460,950).has_point(screen(point)): continue
		if a.id!=0 and (not w.clear(w.p.pos,a.pos,true) or w.inside(a.pos) and not indoor): continue
		visible_ids[a.id]=true
		objects.append([project(point).y,a,point])
	objects.sort_custom(func(a,b2): return a[0]<b2[0])
	for o in objects:
		if o[1] is Dictionary:
			figure(o[1],o[2])
		else:
			var delta=screen(o[2])-center_point
			if o[1].begins_with("tree") or o[1].begins_with("car"):
				var fade=1.
				for id in visible_ids:
					var v=world.actors[id]
					var distance=project(o[2]-v.pos)
					if distance.y<0: continue
					var obstacle=Vector2(185,417) if o[1].begins_with("tree") else Vector2(157,122)
					fade=minf(fade,clampf(maxf((absf(distance.x)-obstacle.x+42)/42,(distance.y-obstacle.y+55)/55),.055,1.))
				o[4].a=fade
			if o[1].begins_with("house") and (camera.x<o[2].x+3 or camera.y<o[2].y+3) and absf(delta.x)<520*scale_factor and delta.y<80*scale_factor:
				o[4].a=.24
			paint(o[1],o[2],o[3],o[4])
