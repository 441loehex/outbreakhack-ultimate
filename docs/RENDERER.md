# Rendering alpha 3

[Artwork and gameplay evidence](../evidence/fidelity) · [Alpha 2 technical notes](RENDERER_ALPHA2.md)

## Why the old frame looked soft

The 12×18 atlas was sampled linearly inside a fractional grid. At the old .96 zoom the environment had 5.76×8.64 output pixels per cell and characters had 3.84×5.76. Camera movement changed the sample phase. At balanced contrast the old fragment equation gave 0.7033 times the base for a blank stamp and 1.5244 for a full one before lighting. The lamp followed the viewport. Glyph IDs occupied the alpha channel.

## Drawing and printing

Run the following from the root with Python, Pillow, NumPy and Godot 4.7.2.

```sh
OPENBLAS_NUM_THREADS=1 python3 tools/visual/town.py
python3 tools/visual/proofs.py
godot --headless --import
godot --headless --script tests/plates.gd
godot --audio-driver Dummy -- --capture --motion
```

Use a temporary profile for graphics runs. The last command requires a graphical display. It writes deterministic fixtures and a simulation-driven sequence to user://visual. It bypasses normal save loading and saving. The original bake.py supplies projection utilities. Running it directly regenerates historical alpha 2 assets.

- illustrate.py draws silhouettes, clothing, joint poses and details in local coordinates. town.py builds the block, room, roof, porch and prop layers. Plate pivots in presenter.gd are measured on the original drawing before the transparent border is trimmed. plates.gd restores that offset.
- press.py uses a temporary material channel and a full cell of normalized luminance samples. Candidate glyphs compete on shape correlation and ink area within a material palette. Quiet cells keep the paper. Facet colors and a directional value gradient approximate surface relief. The ink shifts the paper value by a material-specific amount with warmer or cooler highlights. The final PNG holds real opacity including partial shadow coverage. Its import disables mipmaps and alpha-border repair.
- World cells use 6×9 dots. Figure and hand equipment cells use 4×6. The character drawings are 2D articulated poses in 120×150 frames. Six sets each for survivors and infected include eight directions and fourteen poses. Feet anchor at (60,116). The visible equipment sprite follows a wrist socket and can rotate independently.
- Godot draws nearest-filtered plates on integer physical pixel origins. The 1280×720 canvas uses canvas_items for text at output resolution. Camera interpolation and zoom are separate. The environment steps between whole pixel multiples while the HUD stays in place. The former atlas is kept for historical tests only.
- Lighting combines the clock, weather and a falloff centered on the projected bedside lamp. Visible people retain extra reflected light at night. Cast and contact shadows are drawn into plates or under figures. The sun changes color without rotating the baked shadows. Rain and upper-branch movement use the presentation clock.
- Visibility still comes from simulation line of sight. People sort by projected feet in a separate pass. Obstructing trees switch to low trunks and close foreground buildings to closed sections. This keeps silhouettes legible but can cause popping and imperfect depth near vehicles and furniture.

The design follows the supplied account of Ansenjeo's public November 23, November 26 and December 5 statements about illustration conversion, material rules and simulated lighting. Direct access to the social posts and mirrors was blocked. Those statements are attributed guidance. No third-party game artwork or private rendering code was used. This implementation uses neither a live 3D character rig nor a mesh bake.
