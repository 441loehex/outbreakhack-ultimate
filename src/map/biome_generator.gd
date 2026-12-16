extends RefCounted
var noise=FastNoiseLite.new()
var forest_cut:float
var field_cut:float

func _init(number,forest,fields):
	noise.seed=number
	noise.frequency=.095
	noise.fractal_octaves=3
	forest_cut=forest
	field_cut=fields

func sample(b):
	if b.x==12: return "river"
	var h=noise.get_noise_2d(b.x,b.y)
	if h>forest_cut: return "forest"
	if h<field_cut: return "field"
	return "meadow"
