# Briar Falls corridor

Godot 4.7.2. Start a new world and press M then Tab to see the regional chart. Tab switches back to explored blocks. This fictional Ohio setting uses no geographic survey, census data or OSM imports. The two example locations in the request were placeholders. Settlement positions, density and land cover are design choices.

![Regional overview](../evidence/region/Region.png)

## Tune a world

Edit Region.DEFAULTS in src/map/region.gd to change the title screen defaults. A test or custom scenario can override them per world.

```gdscript
var world = preload("res://src/world.gd").new()
world.start(2023, 0, {
    "town_radius": 5,
    "villages": 7,
    "forest_threshold": 0.06,
    "field_threshold": -0.12
})
```

- Town radius ranges from 3 to 5 blocks. A block spans 16 simulation units. Briar Falls and East Fork have fixed centers so the three starts and named destinations stay consistent.
- Five to seven villages use seeded offsets around spaced anchors. Each has a square, a market and a cottage cluster.
- Lower forest_threshold for more woodland. Raise field_threshold for more crops. Keep the field threshold below the forest threshold. These are FastNoiseLite cutoffs, so the resulting proportions vary by seed.
- SettlementPlacer sets district boundaries. BiomeGenerator supplies correlated terrain. RoadNetworkBuilder uses four-way weighted A* with cheaper existing roads and a forest penalty. Three east-west crossings interrupt a north-south water barrier. POIPopulator owns wall bounds, interior partitions, loot and the infected sampling weights. Population stays at 100 initial infected. Weights change relative spawn probability, with no guaranteed count per building.
- Roads represent a block graph. Settlement blocks use local street grids or perimeter paths. The regional chart shows the graph centerlines. Water collision restricts crossings to bridge decks. Vehicles, fence rails, medical perimeter barriers and trees are scenery. Shop upper stories are exteriors only. The same barn and cottage designs repeat. The wider world beyond the chart continues the rural terrain.

## Reproduction

Run godot --headless --import then godot --headless --script tests/region.gd. The suite checks 12 seeds, road connectivity, village services, spawn tiles, cache and door placement, river crossings, custom options and legacy geography. Run godot --audio-driver Dummy --script tests/scenery.gd with a graphical display and disposable user directory for the [fixtures](../evidence/region). The starting point of each capture is scripted.

The committed PNGs work without Python. To edit them run python3 tools/visual/corridor.py with the existing Pillow and NumPy art toolchain. Change the corresponding coordinates in poi_populator.gd when changing footprints.

Schema 1 loads the old town generator. Schema 2 persists region settings alongside the seed and world state. Use this build to resume new saves. Alpha 5 cannot read schema 2. Starting over replaces the previous save.
