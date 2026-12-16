# Rendering alpha 2

Godot 4.7.2 Compatibility. The runtime needs no font download or external renderer. The committed index images look nearly transparent in ordinary image viewers because alpha is a glyph address. Keep lossless import, unfiltered cell sampling and mipmaps off.

## Pipeline

Run python3 tools/visual/bake.py with NumPy, Pillow and DejaVu Sans Mono Bold installed at the path in that file. Run godot --headless --import afterward. The script constructs projected roof planes, rooms, branching trees, street surfaces, props and articulated actor poses. Each point maps to (52x − 40y, 26x + 34y − 50z). Runtime uses the same ground transform, a determinant of 2808 and the inverse for screen-relative movement. Doorway, cache, room and wall anchors follow the existing world units. The street is a grid. Visual variations do not change navigation.

The font sheet has 16 columns of 12 × 18 texels. The bake sorts each material family by measured coverage. Six luminance samples produce a binary deviation vector matched to normalized glyph templates. High contrast selects oriented strokes. Material families take precedence in nearly filled, lower-contrast regions. Empty cells have address zero. Other cells store average lit RGB and glyph index plus one. The shader expands the map at six by nine design pixels per cell, four by six for figures, shading both negative space and ink. The UI bypasses this shader. No frame readback except explicit captures.

The two bake modes compare a shape-first threshold and cached art-directed selection on the same detailed projected geometry. They share a runtime shader. No full 3D GPU experiment was run. See comparison/shape.png and comparison/round1.png under evidence/visual. The differences are modest near window trim and shelves. The material variant retained more recognizable grain. Short five-second uncapped probes gave p95 40.2 and 34.1 ms respectively, both 30 draw calls in the last sampled scene and about 37.6 MB Godot static allocation peak. Those probes are too short to establish a speed advantage. The optional --compare bake emits ignored alternate textures for inspection.

## Runtime boundaries

The presenter reads the world without invoking actions or creating lots. It culls a 5 × 5 neighborhood and layers by projected ground depth, with cut rooms and independent door and container state. Trees and parked cars are scenery. Deeper wall occlusion and furniture still use coarse layers. The small fixed texture library is shared across all lots. No per-character viewport, individual glyph nodes, remote service or filesystem work occurs while painting. Pose state is keyed by actor and reset with a new world. The wardrobe and eight-direction cycle use the original identity through infection and collapse. Figures use a general hand-tool silhouette for equipped gear. The 20 Hz simulation remains authoritative. Local settings use display.cfg separately from world data.

For capture use godot --audio-driver Dummy -- --capture --motion with a disposable user directory and a real graphics backend. Images and frames.json go to user://visual. The capture branch skips normal save loading and saving. It sets poses, position, clock, encounters and menus directly for comparison. The movement sequence calls the world step and action paths. Do not treat fixtures as unassisted play.
