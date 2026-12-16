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

Final validation passed 1,720 simulation assertions, the scripted input path, 32 offline rule prompts with limited invariants, the 180-minute endurance scenario and 3,184 visual assertions both headlessly and with the OpenGL display. Most visual assertions sample projection round trips. The stress script (tests/bench.gd) measured p95 step time of 1.534, 3.422 and 10.426 ms at 32/100, 50/200 and 100/500 respectively. These do not measure graphics. A 1920 × 1080 capture was inspected in addition to the 1280 × 720 set. The 100 movement frames were captured by the engine and encoded at 10 fps. No interactive 1080p frame-rate claim is made.

The [staging workflow](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49682958489) checked both binaries before upload and after downloading them. GitHub public asset digests matched the downloaded SHA256SUMS.txt.

    58be894b95c85a28a64057d5a8b620f651af5511b6bf1034b70f1c09f8b46f34  OutbreakSetup.exe
    44cf5a1b395a3dcdcadc29c6f833b4d93ab1835f5ae74ecc25d04989d079a2c7  Portable.zip

| Build | Sample | p50 ms | p95 ms | p99 ms | 1% low FPS | Draw calls |
|---|---:|---:|---:|---:|---:|---:|
| baseline | 0 | 28.797 | 35.646 | 44.767 | 19.7 | 650.0 |
| baseline | 1 | 28.904 | 37.24 | 45.798 | 17.5 | 650.0 |
| baseline | 2 | 28.497 | 37.948 | 49.542 | 16.2 | 650.0 |
| alpha2 | 0 | 22.145 | 29.509 | 40.457 | 20.8 | 78.0 |
| alpha2 | 1 | 21.092 | 29.24 | 41.023 | 20.2 | 78.0 |
| alpha2 | 2 | 24.162 | 42.392 | 57.163 | 14.9 | 78.0 |
| alpha2-extra | 0 | 22.633 | 29.98 | 45.15 | 19.4 | 78.0 |

Alpha 2 sample 2 overlapped the capture process near the end. The additional isolated 60-second run used the same harness with its exit count reduced to one. All results are retained in [frames.json](../evidence/visual/frames.json). The slow frame target and 60 FPS goal are not met. Observed alpha 2 process RSS during the benchmark was around 182 MiB. No target GPU memory or battery readings were available.

## Art alpha 3 · December 16, 2026

Game and installer commit e7a2f56dc488f014f5ddac243935b3c05ef21bbe. [Windows 2025 runner](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49906619264) passed the tests and packaging, two silent installs with headless launches and one uninstall. The second install exercised same-version replacement. A real alpha 2 upgrade with player data remains untested.

Linux Godot 4.7.2 ran godot --headless --script tests/NAME.gd for run, play, social, visual, plates, endurance and bench. All returned successfully. The [log](../evidence/fidelity/tests/linux.txt) includes 1,720 simulation checks, playable input, 32 social prompts, 3,184 visual checks, 76 exact RGBA comparisons, 672 wrist coordinates and a simulated three-hour run. The old atlas checks in visual are historical. The new plates suite reads the production textures.

### Rendering

Godot Compatibility on Xvfb at 100 DPI using Mesa 25.0.7 llvmpipe. Run godot --audio-driver Dummy -- --capture --motion at 1280×720 and repeat with --resolution 1366x768 and 1920x1080 before the argument separator, omitting --motion. Checked SHA-256 for all 129 + 29 + 29 frames on disk. [Selected native images and manifests](../evidence/fidelity) preserve the comparison. Captures contain fixtures and a scripted walk. Actual Windows high-DPI scaling, fullscreen behavior and the target Intel GPU remain unverified.

| Requested window | Captured viewport | Minimum, default, close pixel multiples |
|---|---|---|
| 1280×720 | 1280×720 | 1, 1, 2 |
| 1366×768 | 1365×768 | 1, 1, 2 |
| 1920×1080 | 1920×1080 | 1, 2, 3 |

The five phase fixtures advance the camera by 0.2 projected horizontal design pixels per frame. Relative to the first image, 6.53%, 7.65%, 26.44% and 26.56% of pixels changed. Separate layer anchors cross rounding boundaries at different times. Nearest sampling preserves individual strokes but does not eliminate single-pixel movement.

The [one-run harness](../evidence/fidelity/profiles/once.gd) uses tests/frames.gd with one 60-second run after warmup. Invoke with godot --audio-driver Dummy --script evidence/fidelity/profiles/once.gd. These are isolated samples on cloud software graphics. They do not establish sustained laptop performance.

| Version | Frames | p50 ms | p95 ms | p99 ms | Slowest 1% FPS | Last draw count | Engine peak bytes |
|---|---:|---:|---:|---:|---:|---:|---:|
| Alpha 2 | 2408 | 24.26 | 30.92 | 43.06 | 18.64 | 78 | 38,832,484 |
| Alpha 3 | 3034 | 19.03 | 26.23 | 34.06 | 25.32 | 72 | 41,990,010 |

Engine memory excludes driver texture allocations. The larger native sheets increase texture storage. No claim of locked 60 FPS or user acceptance.

## NPC alpha 4

Commit e6d4a9af25c80a87077853af98644b5b67a6bc82. The conversation test injects Godot key presses and releases through the viewport, including consecutive Enter submissions. It checks the input text, retained focus, answers, two unrecognized prompts, wait and patrol commands. In each of three fresh starts at seed 2023 the first survivor covered approximately 17.43 simulation units in 300 ticks, including a trunk visit and four inspection duties. The first three-hour endurance run retained 133 actor records with 26 living humans and seven conversions.

[Linux suite](../evidence/npc/linux.txt) · [Conversation panel](../evidence/npc/conversation.png) · [Save check](../evidence/npc/compatibility.txt)

The panel was captured after the second submitted question under Xvfb with Mesa llvmpipe. A separate disposable test loaded the world script from 25a8951, saved at tick 80, loaded through the new world script, checked all actors for equality and ran 250 additional ticks. The release installer smoke test exercises a clean install and same-version replacement on Windows. The save test runs separately under Linux.

The parser recognizes English phrases. It can miss paraphrases or misread mixed requests. NPC activities describe navigation goals. Window and shelf inspections have no separate interaction animation. Trading, inventory use, looting and movement use world actions.

## Local AI alpha 5

The [Windows build](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49914067758) at 64b1d80658a5fba82a3d915af46ec5ecf398b2d3 passed a two-turn inference test in the installed executable. The test asks about coping with loneliness after mentioning a dog named Milo. It requires the Local AI path on both turns and Milo in response to a follow-up asking the dog's name. An earlier build failed the smoke stage. The first routing implementation incorrectly handled that follow-up as an NPC introduction. The corrected version reserves specific requests for rules.

[Linux test output](../evidence/dialogue/linux.txt) covers direct requests, ten conversational prompts, isolation of speaker history, parsing, trade confirmation, keyboard input, visual checks, imported textures, simulation and endurance. Linux used synthetic data for the HTTP transport check. The real model check ran on the Windows runner. No target-laptop timing, fluency score, general memory guarantee or comparative model benchmark is claimed.

### Recall review

The intermediate model output contained the correct name but claimed ownership of the player's dog and added a spurious movie reference. That draft was withheld. The revised test in the [follow-up build](https://github.com/441loehex/outbreakhack-ultimate/actions/runs/49915709401) requires the answer to equal the recalled name after punctuation normalization. The additional tests check missing and over-elaborate names. This is a regression case, not a general language evaluation.

The replacement Windows runner completed the installed test at 2bd96841a2efeaea0522763acdc4ed4019222481. The first generated answer was “It's tough being alone sometimes, but I try to stay busy and find ways to connect with others. Sometimes just talking helps ease the loneliness.” The second answer displayed “Milo.” The earlier runner stalled during packaging.
