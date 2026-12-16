extends Node2D

const Corridor=preload("res://src/map/art.gd")
const Plates=preload("res://src/plates.gd")
# Legacy proof used only by tests/visual.gd.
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
var figure_tint=Color.WHITE

func _ready():
	show_behind_parent=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	material=ShaderMaterial.new()
	material.shader=SHADER
	for key in Plates.ART.keys()+Corridor.ART.keys():
		textures[key]=load("res://assets/plates/"+key+".png")

var pixels=1.
func snap_pixel(point):
	return (point*pixels).round()/pixels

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
	pixels=get_viewport().get_stretch_transform().get_scale().x
	scale_factor=maxf(1.,roundf(z*pixels))/pixels
	fraction=a
	quality=q
	light=brightness
	hour=fmod(9.+w.tick/1200.,24.)
	var day=clampf(minf(hour-5.,20.-hour)*.5,0.,1.)
	figure_tint=Color(1.95,1.55,1.32).lerp(Color(1.06,1.05,1.04),day)
	var sunset=maxf(0.,1.-absf(hour-18.)*.56)
	var sun=Vector3(.42,.59,.79).lerp(Vector3(1.04,1.025,.99),day)
	sun=sun.lerp(Vector3(1.59,.84,.53),sunset)
	if w.tick/1800%3==1: sun*=Vector3(.73,.88,.99)
	material.set_shader_parameter("sunlight",sun*light)
	var lamp_pos=Vector2(w.block(camera)*16)+Vector2(11.44,7.56)
	material.set_shader_parameter("lamp_at",screen(lamp_pos)-Vector2(0,65)*scale_factor)
	material.set_shader_parameter("radius",235.*scale_factor)
	material.set_shader_parameter("lamp",.65*(1.-day) if w.inside(camera) else 0.)
	queue_redraw()

func paint(key,pos,offset,tint=Color.WHITE):
	var texture=textures[key]
	var crop=Plates.ART[key] if key in Plates.ART else Corridor.ART[key]
	var point=screen(pos)+(Vector2(crop[0],crop[1])-offset)*scale_factor
	var rect=Rect2(snap_pixel(point),texture.get_size()*scale_factor)
	if not rect.intersects(Rect2(0,0,1280,720)): return
	if quality and key.begins_with("tree"):
		# Shift upper boughs in whole texels. Keep the root locked to its shadow.
		var breeze=sin((world.tick+fraction)*.082+pos.y)
		var top=0
		for end in [90,165,245,texture.get_height()]:
			var size=Vector2(texture.get_width(),end-top)
			var sway=roundf(breeze*(1.-top/245.)*quality)
			draw_texture_rect_region(texture,Rect2(rect.position+Vector2(sway,top)*scale_factor,size*scale_factor),Rect2(Vector2(0,top),size))
			top=end
	else:
		draw_texture_rect(texture,rect,false,tint)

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
	if not a.mem.is_empty() and world.tick-a.mem.back()[0]<6 and a.mem.back()[1].begins_with("struck "):
		frame=10
		for other in world.actors:
			if other.hit>world.tick and a.mem.back()[1]=="struck "+other.title:
				state[0]=posmod(roundi((other.pos-a.pos).angle()*4/PI),8)
				break
	if a.busy!="": frame=11
	if a.hit>world.tick: frame=9
	if a.hp<=0: frame=12
	var key=("sick" if a.z else "human")+str(a.id%6)
	var origin=screen(position_on_map)
	var target=Rect2(snap_pixel(origin-Vector2(60,116)*scale_factor),Vector2(120,150)*scale_factor)
	var source=Rect2(state[0]*120,frame*150,120,150)
	paint("shadow0",position_on_map,Vector2(72,36),Color(1,1,1,.75))
	draw_texture_rect_region(textures[key],target,source,figure_tint)
	if a.gear in world.GEAR and not a.z and a.hp>0:
		var kit="kit"+str(world.GEAR.find(a.gear))
		var wrist=Plates.WRIST[a.id%6][frame*8+state[0]]
		var grip=target.position+Vector2(wrist[0],wrist[1])*scale_factor
		var crop=Plates.ART[kit]
		var angle=project(Vector2.from_angle(state[0]*PI/4)).angle()+PI/2
		draw_set_transform(grip,angle if frame==10 else (-.54 if wrist[0]<60 else .54),Vector2.ONE*scale_factor)
		draw_texture(textures[kit],Vector2(crop[0]-24,crop[1]-48))
		draw_set_transform(Vector2.ZERO)

func segment(a,b,color,width):
	draw_line(snap_pixel(screen(a)),snap_pixel(screen(b)),Color(color),width*scale_factor)

func fence(pos,length):
	for i in length:
		var foot=pos+Vector2(i,0)
		var top=screen(foot)-Vector2(0,44)*scale_factor
		draw_line(screen(foot),top,Color("483926"),6*scale_factor)
		if i>0:
			for h in [7,26]:
				var end=top+Vector2(0,h)*scale_factor
				draw_line(end-project(Vector2.RIGHT)*scale_factor,end,Color("c49c64"),5*scale_factor)

func landscape_block(objects,q,pos,name,r):
	var ground=name if name in ["Field","Forest","Square","Meadow"] else ("River" if name in ["Bridge","River"] else "Meadow")
	paint(ground,pos,Vector2(648,6))
	var road=world.region.roads.get(q)
	if road and name=="Cottage":
		# Route the lane along the lot perimeter, leaving the house footprint clear.
		var corners=[Vector2(1,1),Vector2(15,1),Vector2(15,15),Vector2(1,15)]
		for i in 4: segment(pos+corners[i],pos+corners[(i+1)%4],"b18e5c",87)
		for d in road.links:
			segment(pos+Vector2(8,8)+Vector2(d)*7,pos+Vector2(8,8)+Vector2(d)*8,"b18e5c",87)
	elif road and name!="Square":
		var center=pos+Vector2(8,8)
		for d in road.links:
			var end=center+Vector2(d)*8
			var width=182 if road.highway or name=="Bridge" else 89
			segment(center,end,"5c513f",width+10)
			segment(center,end,"424b4d" if road.highway or name=="Bridge" else "b18e5c",width)
			if road.highway:
				for i in [1,4,7]: segment(center+Vector2(d)*i,center+Vector2(d)*(i+.8),"e7c675",4)
		if name=="Bridge":
			for y in [6,10]: fence(pos+Vector2(3,y),11)
	if name=="Field" or name=="Barn": fence(pos+Vector2(1,13),13)
	if name in ["Forest","Meadow","Rest stop"]:
		var rng=RandomNumberGenerator.new()
		rng.seed=r
		var count=22 if name=="Forest" else (7 if name=="Rest stop" else r%4)
		for i in count:
			var point=pos+Vector2(rng.randf_range(1,15),rng.randf_range(1,5 if road else 15))
			objects.append([project(point).y,"tree"+str(rng.randi()%4),point,Vector2(210,405),Color.WHITE])
	if name=="Rest stop" or (name=="Highway" and q.x==10):
		for i in 3:
			var point=pos+Vector2(3+i*4,11+(i%2)*2)
			objects.append([project(point).y,"car"+str(i),point,Vector2(183,189),Color.WHITE])
		fence(pos+Vector2(1,5),6)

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
			var name=w.place(q)
			var special=name in w.POI.WALLS
			if not w.built(q) or name in ["Barn","Cottage"]:
				landscape_block(objects,q,pos,name,r)
				if not w.built(q): continue
			else:
				paint("lot"+str(r%2),pos,Vector2(648,6))
			if name in ["Clinic","Pharmacy"]:
				fence(pos+Vector2(9,13),5)
			var cut=q==w.block(w.p.pos) and (indoor or (w.p.pos-Vector2(q*16)).floor()==Vector2(7,11))
			var kind=w.PLACES.find(w.place(q))
			var l=w.lots.get(q,{"open":false,"brace":0,"stash":[]})
			var key="room"+str(kind%3) if cut else "house"+str(kind)
			var depth=project(pos+Vector2(8,7)).y
			var local=camera-pos
			var ahead=local.x<3 or local.y<3
			var edge=project(local-local.clamp(Vector2(3,3),Vector2(13,12)))
			if not special and ahead and edge.y<0 and edge.length()<235:
				objects.append([depth,"section0",pos,Vector2(408,324),Color.WHITE])
			else:
				if special: key=name+("Inside" if cut else "Outside")
				objects.append([depth-300 if cut else depth,key,pos,Vector2(480,450) if special else Vector2(408,324),Color.WHITE])
				if not cut and not special:
					objects.append([depth+3,"porch"+str(kind),pos,Vector2(408,324),Color.WHITE])
					objects.append([depth+4,"roof"+str(kind),pos,Vector2(408,324),Color.WHITE])
				if cut:
					objects.append([depth-280,"crate"+str(int(not l.stash.is_empty())),pos+Vector2(5.5,8.5),Vector2(72,90),Color.WHITE])
				var door=pos+Vector2(7.5,11.55 if cut else 12.21)
				objects.append([depth-260 if cut else depth+1,"door"+str(int(l.open)),door,Vector2(96,171),Color.WHITE])
				if l.brace: objects.append([depth-259 if cut else depth+2,"door2",door,Vector2(96,171),Color.WHITE])
			if special: continue
			for t in [Vector2(2.55,9.3),Vector2(13.45,5.1),Vector2(12.96,12.88)]:
				var point=pos+t
				objects.append([project(point).y,"tree"+str((r+int(t.x))%4),point,Vector2(210,405),Color.WHITE])
			if r%4!=3 or q==Vector2i.ZERO:
				var point=pos+Vector2(4.5,15.1)
				objects.append([project(point).y,"car"+str(r%3),point,Vector2(183,189),Color.WHITE])
	visible_ids.clear()
	var people=[]
	for a in w.actors:
		var point=a.prev.lerp(a.pos,fraction)
		if not Rect2(-90,-30,1460,950).has_point(screen(point)): continue
		if a.id!=0 and (not w.clear(w.p.pos,a.pos,true) or w.inside(a.pos) and not indoor): continue
		visible_ids[a.id]=true
		people.append([project(point).y,a,point])
	objects.sort_custom(func(a,b2): return a[0]<b2[0])
	for o in objects:
		if o[1].begins_with("tree"):
			var prune=indoor and w.block(o[2])==b and o[2].y>b.y*16+12
			for person in people:
				var gap=project(o[2]-person[2])
				if gap.y>0 and gap.y<422 and absf(gap.x)<196:
					prune=true
					break
			if prune: o[1]="root0"
		paint(o[1],o[2],o[3],o[4])
	people.sort_custom(func(a,b2): return a[0]<b2[0])
	for person in people:
		figure(person[1],person[2])
