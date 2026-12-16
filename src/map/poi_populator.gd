extends RefCounted
# Left, back, right and front wall coordinates. The entrance stays at (7,11).
const WALLS={"Cottage":[4,5,10,11],"Shop":[4,2,11,11],"Factory":[2,1,13,11],"Barn":[3,4,11,11]}
const DIVIDERS={"Cottage":Rect2i(8,6,1,2),"Shop":Rect2i(8,5,3,1),"Factory":Rect2i(9,3,1,5),"Barn":Rect2i(4,6,3,1)}
const OUTDOORS=["Forest","Meadow","Field","River","Bridge","Square","Highway","Dirt road","Rest stop"]
const DENSITY={"Factory":4,"Shop":3,"House":2,"Cottage":1,"Barn":1,"Rest stop":2,"Clinic":3}

static func type_for(b,zone,terrain,road,r):
	if b.y==0 and b.x in [0,1,2]: return ["House","Motor Inn","Clinic"][b.x]
	match zone:
		"core": return ["Shop","Market","Pharmacy","Diner","Apartments","Library","Shop"][r%7]
		"suburb": return ["House","House","Apartments","Cabin","House","Fire Station"][r%6]
		"industry": return "Depot" if r%4==0 else "Factory"
		"square": return "Square"
		"village": return "Cottage"
	if terrain=="river": return "River" if road==null else "Bridge"
	if road!=null:
		if road.highway: return "Rest stop" if b.x in [8,17] and b.y==0 else "Highway"
		return "Dirt road"
	if terrain=="field" and r%9==0: return "Barn"
	return terrain.capitalize()

static func loot(kind,_r):
	match kind:
		"Cottage": return ["Water","Apple","Cloth","Gauze"]
		"Factory": return ["Scrap","Wire","Board","Nails","Tape","Pack"]
		"Shop": return ["Water","Beans","Cereal","Coffee","Kit","Rice"]
		"Barn": return ["Board","Cord","Apple","Herbs","Nails"]
	return [] if kind in OUTDOORS else null
