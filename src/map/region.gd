extends RefCounted
const SettlementPlacer=preload("settlement_placer.gd")
const BiomeGenerator=preload("biome_generator.gd")
const RoadNetworkBuilder=preload("road_network_builder.gd")
const POI=preload("poi_populator.gd")
const DEFAULTS={"town_radius":4,"villages":6,"forest_threshold":.10,"field_threshold":-.09}
var sites
var roads
var biomes
var settings
var radius
var number
var cache={}

func _init(seed_value,options={}):
	number=seed_value
	var cfg=DEFAULTS.duplicate()
	cfg.merge(options,true)
	settings=cfg
	radius=clampi(cfg.town_radius,3,5)
	sites=SettlementPlacer.centers(number,cfg.villages)
	biomes=BiomeGenerator.new(number,cfg.forest_threshold,cfg.field_threshold)
	roads=RoadNetworkBuilder.new(sites,biomes).roads

func place(b):
	if not cache.has(b):
		var zone=SettlementPlacer.zone(b,sites,radius)
		var r=hash(Vector3i(b.x,b.y,number))&0x7fffffff
		var kind=POI.type_for(b,zone,biomes.sample(b),roads.get(b),r)
		if zone=="village" and b+Vector2i.LEFT in sites: kind="Market"
		cache[b]=kind
	return cache[b]
