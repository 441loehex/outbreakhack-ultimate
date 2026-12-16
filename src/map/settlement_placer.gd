extends RefCounted

const SITES=[Vector2i(-10,-8),Vector2i(6,12),Vector2i(20,-12),Vector2i(35,9),Vector2i(-8,11),Vector2i(23,12),Vector2i(5,-11)]

static func centers(number,count):
	var result=[Vector2i.ZERO,Vector2i(26,0)]
	var rng=RandomNumberGenerator.new()
	rng.seed=number
	for site in SITES.slice(0,clampi(count,5,7)):
		result.append(site+Vector2i(rng.randi_range(-1,1),rng.randi_range(-1,1)))
	return result

static func zone(b,sites,radius):
	for i in sites.size():
		var delta=b-sites[i]
		var d=delta.length()
		if i<2:
			if d<=1.6: return "core"
			if d<=radius: return "suburb"
			if d<=radius+1.6 and delta.x>0: return "industry"
		elif d<=2.1:
			if d==0: return "square"
			return "village"
	return ""
