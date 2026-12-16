# Alpha evidence | 2026-12-16

Game source and packaging as of the alpha tag. Linux x86-64, EPYC 9V74, four CPU quota, 32 GiB cgroup, Godot 4.7.2. No target laptop or Windows desktop session.

Run from repository root with Godot on PATH.

| Command | Observed |
| --- | --- |
| godot --headless --script tests/run.gd | 1,720 assertions passed across 20 seeds, including negative lots, entry lanes, swaps, claims, healing, conversion, save/load, replay and death |
| godot --headless --script tests/play.gd | Input path passed using injected key events and direct text submission. No save writes. |
| godot --headless --script tests/social.gd | 32 rule-based prompts passed narrow checks for nonempty responses, unchanged player inventory, survival and absence of one private phrase. Also exercised offscreen trade, interruption and 100 boundary switches. No fluency or LLM result. |
| godot --headless --script tests/endurance.gd | 180 simulated minutes, 22 living humans including player, 11 converted, 654 events, 133 unique records |
| godot --headless --script tests/bench.gd | 400 fixed steps per load. See below. |
| godot --audio-driver Dummy -- --capture | Three frames inspected under Xvfb at 1280 × 720, seed 2023, default density. Capture fixture moves camera subject and clock. |
| godot --headless --export-release "Windows Desktop" dist/Outbreak.exe | Export succeeded. Linux release template next to exported Outbreak.pck ran with --headless --quit-after 10. |
| makensis installer/setup.nsi | NSIS 3.11-1 compiled locally. |
| unzip -t dist/Portable.zip | All three entries passed. |

Simulation step time in milliseconds, including decisions and movement, excluding graphics, sound and model. This short synthetic load uses extra actors in clusters. It cannot establish target FPS, heat, process memory or long-session stability.

| NPCs / infected | p50 | p95 | p99 |
| --- | ---: | ---: | ---: |
| 32 / 100 | 0.631 | 1.307 | 1.666 |
| 50 / 200 | 1.680 | 3.064 | 4.075 |
| 100 / 500 | 5.117 | 9.300 | 15.102 |

Initial tests assumed one can per cache and replayed an active conversation as if still open after loading. Fixtures now check count deltas and end the conversation before replay. The social test initially placed a participant inside a wall and correctly rejected that trade. The input fixture initially suppressed input with capture mode. It now overrides persistence and drains audio before shutdown. The Linux release template refused --main-pack so the PCK was tested beside a matching executable.

Final Linux rerun also checked 15-second trade offer expiry, topic change, explicit refusal to follow and rejection of an older living save restored over a dead snapshot. The death marker takes precedence. A new game only clears it after a successful snapshot replacement.

## Windows build history

- [49676452871](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49676452871) failed in package. Direct job log retrieval was blocked.
- [49676740732](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49676740732) isolated the failure to NSIS. Changed paths and working directory.
- [49676942651](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49676942651) built and launched but the uninstall check found the executable. Changed the uninstaller's directory argument to native Windows syntax.
- [49677198164](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49677198164) passed at df333fb. The smoke script checks exit codes for silent install and headless launch twice, then removal of the executable. It does not exercise a GUI, verify a save on upgrade or check all uninstall residues.
- [49677392926](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49677392926) passed on 77ec92608a3859697154bede779c20395f637801. Windows x64 prerequisites, tests/run.gd, export, package, install and launch twice, removal and artifact storage succeeded. CI warned about deprecated Node 20 actions running on Node 24.
- [49677643873](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49677643873) validated the Windows packages before and after transfer. The local upload endpoint returned HTTP 403. The staging job used the pinned Windows artifact instead. Public release metadata matched the downloaded SHA256SUMS.txt. The locally cross-built files have different hashes and are not the published files.

Published Windows SHA-256 values

    1c9a175f45ac2955ec09398f133940cf95566e0557dc4cd4d1f3a97cbf993e0d  Portable.zip
    c63aa295e86bca95304ec073e0277b460ff6f51cf7463d3ddef4a823354e766f  OutbreakSetup.exe

# Visual alpha 2 | December 16, 2026

The [Windows x64 workflow](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49682488863) on e90760a imported the art, ran the headless suites, built the installer and portable archive and passed the isolated silent install, two headless launches with a reinstall, and executable removal. This is not a manual GUI playtest. A separate disposable Linux instance of the original 276d6bc checkout produced a live schema 1 seed 42 motor inn fixture after 35 steps. The visual branch loaded, saved, reloaded and ended the world, then rejected the ended save. No real player data was used.

Run godot --headless --script tests/visual.gd after importing. The suite checks glyph presence and orientation, positive and negative projection round trips within 0.002 world units, seams, cache and door anchors, wall occlusion, texture library size, read-only rendering and brace collision. Headless checks alone cannot prove visibility. Use the same command without --headless to exercise drawing.

## Frame measurement

Use godot --audio-driver Dummy --script tests/frames.gd with no sleep or FPS cap. Three consecutive 60-second samples after warmup. Same driver and 1280 × 720 virtual display, EPYC 9V74, four-core CPU quota, Mesa 25.0.7 llvmpipe LLVM 19.1.7 software OpenGL. The 15-second loop changes between a conversation overlay, quiet room and crowded street with a rain phase. It includes a separately timed simulation step each frame, with 145 visible-world actor records and a separate 133-record simulation. The baseline uses the same harness against the archived 276d6bc code. Frame intervals are wall-clock process callbacks, not GPU timestamps. The 1% low is the reciprocal of the average duration of the slowest 1% of frames. Draw counts are point samples. Static engine memory is not process RSS or VRAM. Shared cloud activity was not controlled.
