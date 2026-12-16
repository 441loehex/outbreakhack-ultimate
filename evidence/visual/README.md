# Capture index

All images here are game viewport output. The comparison and final directories contain separate builds. No retouching or composited concept art.

- baseline/*.png came from godot -- --capture in an archived 276d6bc checkout. The default 09:00 seed 2023 interior is encounter.png.
- comparison/shape.png and round1.png show the same projected scene with shape-first and material-aware lookup. round2.png shows the first silhouette revision. These are development captures before the final HUD and geometry changes.
- final/*.png are the 20 controlled fixtures from e90760a with the production shader and UI. See manifest.json for state, SHA-256, resolution and device. Direct visual review includes the encounter and street at game scale, plus smaller views of the other fixture poses. Mechanical verification of the full set does not substitute for art review.
- motion/walk.mp4 is encoded directly from 100 sequential viewport captures over ten simulated seconds. Movement starts in the home, crosses the threshold, changes direction, slows and encounters an infected actor in rain. Ten frames per second are sampled from the 20 Hz world, without audio. Selected PNGs are kept losslessly. The manifest hashes are for the uncompressed sequence before video encoding. This is a scripted sequence, not a real-time FPS demonstration.

Run godot --audio-driver Dummy -- --capture --motion with a temporary user profile to reproduce. The absolute output location is Godot user://visual. The build timestamp and graphics driver can affect rendered hashes.
