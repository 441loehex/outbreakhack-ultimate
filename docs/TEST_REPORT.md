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
