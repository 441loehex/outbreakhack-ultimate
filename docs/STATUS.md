# Continuation checkpoint

Branch main. Resolve the exact checkout with git rev-parse HEAD. Engine/game baseline f58c597, Windows workflow and installer d243f41. Run godot --headless --script tests/run.gd and tests/play.gd via the same command before changes. See TEST_REPORT for evidence and IMPLEMENTATION_SPEC for numbered requirements.

| IDs | Implementation and status | Remaining verification or work |
| --- | --- | --- |
| 01–03 | Partial. Godot 4.7.2 Compatibility, original offline game, fixed 20 Hz and interpolated camera | Physical Windows laptop, external references, original license decision |
| 04, 19 | Partial. src/world.gd, tests/run.gd and social.gd. Deterministic 16 × 16 lots out to ±4095 units, 35 tested lots per seed, 12 labels and themed caches | Shared floor plan, cosmetic windows and cars, no ownership or evolving districts. Lots retained until 16 MB save ceiling. No disk paging, long-distance navigation or new frontier population. |
| 05–06, 17–18, 20 | Partial. Spatial bins, three distance cadences, shared actions, bounded path search, needs, trust, trading, follow and interruptible treatment | No cold event scheduler, capable group leadership, directed social graph, secrets, deception or complete action parity. NPCs can stick on geometry. Far motion is approximate. No ranged combat. |
| 07, 21 | Fallback only in world.gd. social.gd covers narrow safety properties | Model host blocked by HTTP 403. No inference, wizard, model intent schema or quality benchmark. Keyword matching can misinterpret negation. |
| 08, 12 | Partial. Hunger, thirst, energy, noise, infection and atomic checksummed snapshots with dead flag and independent death marker, tests/run.gd | No migrations, backup recovery or disk-full tests. Save is synchronous. If both marker and save writes fail an older snapshot can remain. |
| 09, 22 | Partial. src/view.gd and src/main.gd, actual captures under evidence | Simple glyph layers, generated cues, rain and light tint. No renderer comparison, directional audio, adaptive quality or full accessibility. |
| 10–11, 23–24 | Partial. Three starts, 32 named NPCs, 100 infected, nine recipes, tests/play.gd, endurance.gd, bench.gd | Validate 30 minutes manually, benchmark actual graphics, improve key mapping, visibility, item balance and input coverage. |
| 13–16, 25–26 | Alpha only. tools, installer, Windows workflow, notices, README, test report | Stable blocked on remaining required gates. No model assets, uninstall purge option, signature or physical Windows validation. |

## Next independent work

Run godot --headless --script tests/social.gd. Extend the fixture with actor-specific beliefs and add structured actions for following and trade. Verify host access before attempting any model retrieval. Keep the offline path available.

Windows Actions 49676452871 failed during packaging. Log download returned HTTP 403. Run 49676740732 isolated the failure to NSIS. Use gh workflow run windows.yml --ref main after pushing packaging changes, then gh run list --limit 1. Only use tools/smoke.ps1 in a fresh disposable Windows profile.

## Release checkpoint

Published [v0.1.0-alpha.1](https://github.com/441loehex/outbreakhack-ultimate/releases/tag/v0.1.0-alpha.1) from 77ec92608a3859697154bede779c20395f637801. Remote tag verified. Windows run 49677392926 and staging run 49677643873 passed. Main subsequently added the pinned staging workflow at 1e98e5d and release evidence. Do not reuse the staging workflow for another release without changing the pinned build and draft. Keep this tag immutable. Windows installer smoke coverage is limited to the cases in TEST_REPORT. Continue from the social test above, preserving the alpha save and death marker.

## Visual alpha 2 | current checkpoint superseding earlier visual rows

Published v0.1.0-alpha.2 at e90760a3e1f5dc44fa88fc9788dc3bab3f4fd3b6. Recovery branch visual-alpha2 at d228a4a includes screenshot evidence. Main carries the verification report. The alpha.1 tag still points to 77ec926. Windows build 49682488863 and staging run 49682958489 passed. The one-release workflow is pinned to those alpha.2 inputs. Never reuse a previous release draft or replace either tag.

G0 and G1 are recorded in VISUAL_DIRECTION and RENDERER. G2 and G3 use the new glyph-only world presentation with the original simulation. G4 remains partial under the per-category rubric. G5 is verified for packaging and CI smoke, not the physical Windows laptop. See TEST_REPORT. Restore either portable build to a separate directory for rollback. Both read the same schema and ending marker. Starting a new world replaces the save.

Next command after import is godot --script tests/visual.gd on a real graphics backend. Reproduce the door overlap with godot -- --capture --motion and inspect move012 through move024. Split the façade and porch by depth, attach gear to the animated wrist, and compare the same frames before changing simulation or expanding content. Physical Windows display, narrow-window scaling, battery and thermal measurements remain open.
