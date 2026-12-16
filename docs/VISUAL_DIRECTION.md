# Briar Falls | field illustration

The player should be able to read a street by roof pitches and shadows, a room by its floor and furniture, and a person by weight and gesture. Type is the drawing tool. Keep real labels and instructions on a separate layer.

## Palette and shape

- Charcoal asphalt carries small punctuation, short muted dashes and crosswalks. Warm pale paving frames darker garden strips. Shadows use cool green and graphite.
- Diagonal seams and weathered sienna define timber. Slate roofs use staggered shingle runs, ridge caps and contrasting fascia. Glass is cool blue in recessed dark frames. Medical sites use pearl and sage with a warm cross.
- Overlapping crowns mix ochre, rust and olive, with directionally lit clusters of fine branches and leaf letters. Moving figures use smaller cells for contrast around cuffs, faces and shoes. Infected bodies lean into an uneven reach.
- Morning and noon use neutral warm light. Dusk warms highlights and cools shadows. At night, warm central fill separates the near environment from blue distance. Rain adds muted reflections in the palette and fine streaks. These are presentation cues only.

## Reference ledger, December 16, 2026

[Ansenjeo](https://www.instagram.com/ansenjeo/), [Senje](https://www.youtube.com/channel/UCs6p0xLf-WckOCsAeN12xiA), [ztryfu](https://www.instagram.com/ztryfu/), [Anzen](https://anzendigitalmedia.com/articles/ascii-goes-3d-solo-developers-text-graphics-worlds), [Alex Harri](https://alexharri.com/blog/ascii-rendering), [Acerola video](https://www.youtube.com/watch?v=gg40RWiaHRY) and the supplied docs.godotengine.org pages returned proxy 403. No creator footage or private technique was verified. The accessible negative reference was the repository's 09:00 encounter, reproduced in an isolated checkout. No separate image attachment was present.

[ASCII Engine](https://github.com/NYLLON-SOFTWARE/ascii-engine) README describes transform-anchored glyph assets, a separate character surface, directional edge selection and instanced rendering. In the [wide screenshot](https://raw.githubusercontent.com/NYLLON-SOFTWARE/ascii-engine/main/docs/screenshots/valley.jpg) a small bright figure separates from dark, broken banks and widely spaced background marks. That contrast informed this project's figure silhouettes. The README states no project-wide source license. No code, assets or dependencies were taken. The [AcerolaFX release description](https://github.com/GarrettGunnell/AcerolaFX/releases) describes matching edges as well as luminance. The six-region lookup here is original.

## Critique and revision history

1. [First pass](../evidence/visual/comparison/round1.png). Foreground leaves crossed the torso, the rear counter ran offscreen and high-contrast bright timber drowned faces. Lowered camera anchor, made actor-specific edge masks, reduced the ink gain, increased density variation, and adjusted canopies.
2. [Second pass](../evidence/visual/comparison/round2.png). The front of the room was truncated by a 936-pixel bake. Traffic and roof detail looked too similar at street scale. The full-width interface swallowed both edges. Increased building canvas height to 1080, articulated individual shingles and branch clusters, moved the foreground tree, and replaced the persistent strips with corner panels and contextual hints.
3. During the walk, a tree popped out of view near the player. The presenter now computes an opacity ramp for trees and cars against visible figures. The animation still uses discrete poses, with a hard room cut at the threshold.

## Visual sign-off | partial

These are subjective scores. Each category targets 4 of 5.

| Area | Score | Frame and finding |
| --- | ---: | --- |
| A. Glyph construction | 4 | encounter and close show recognizable material strokes at normal scale. Timber remains busy. |
| B. Shape and depth | 4 | street shows a shingled gable, recessed windows, cars, broken crowns and curbs. The shared block plan repeats. |
| C. Palette and light | 4 | night, dusk and interior distinguish near warm light from cool roads. Shadows are baked. |
| D. Human motion | 3 | directions and motion show gait and leaning figures. Hand props are generic, poses are stepped, and overlapping actors can merge. |
| E. Readability | 4 | encounter, clinic and street show the major forms and interaction anchors. Small gear is harder to read at distance. |
| F. State fidelity | 3 | open and brace reflect simulation state. Door overlays and depth sorting near the porch are approximate. Decorative props can be walked through. |
| G. Interface | 4 | encounter, talk, pause and bag keep controls readable. Some panels still use fixed virtual coordinates. |
| H. Stability | 3 | motion and the benchmark show lower typical frame times but roof switching is abrupt, fine strokes can shimmer and slow frames exceed budget. |

No direct match to the unavailable reference footage is claimed. Next priorities are hand attachment across directions, depth-sliced porch and walls, and temporal sampling on the target GPU.
