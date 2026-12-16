# OUTBREAKHACK ULTIMATE

An experimental single-player survival game set in Briar Falls, Ohio, in 2023. Windows x64 alpha 0.1.0-alpha.6. No subscription, account or network is required to play. Windows packages include local English dialogue using Qwen2.5 1.5B Instruct. Direct requests use simulation rules. See [dialogue details](docs/DIALOGUE.md).

![Briar Falls encounter](evidence/fidelity/scenes/encounter.png)

[Street](evidence/fidelity/scenes/street.png) · [Night](evidence/fidelity/scenes/night.png) · [Motion](evidence/fidelity/motion/walk.mp4) · [Rendering notes](docs/RENDERER.md)

## Start playing

Get the [prerelease assets](https://github.com/441loehex/outbreakhack-ultimate/releases). Compare the download with SHA256SUMS.txt using PowerShell Get-FileHash. The unsigned installer may trigger SmartScreen. Install for the current user or extract Portable.zip into its own folder and run Outbreak.exe beside Outbreak.pck.

Press 1 for home, 2 for the motor inn or 3 for the clinic. Enter a number or leave the field blank for seed 2023. **Starting replaces the previous world. Death ends it.** Press C at the title to continue a living save.

Walk northwest toward the gold trunk, press E, select supplies with the arrows and take them with Enter. Press Esc to return. Approach the nearby survivor and press T. Press Enter after each message and Esc to finish. Try “What are you doing?”, “Wait here” or “Patrol”. Survivors pause to talk and resume their duties when you leave. Try “What was your job?”, “Trade?”, “Yes” or “Come with me.” Conversation runs in real time. Trust affects cooperation. Move southwest toward the amber door, open it with E and explore. Noise carries.

| Keys | Action |
| --- | --- |
| WASD, Shift, wheel | Move relative to the screen, walk slowly, zoom |
| E or right click | Cache or door |
| Space or click | Strike nearest infected |
| I, arrows, Enter, X | Select, use or equip, store near cache |
| C, B | Craft, brace closed door |
| T, Enter, Esc | Talk, send, leave |
| F, R | Call out, rest indoors or cancel treatment |
| M, J | Discovered locations, event journal |
| H or Esc | Pause and help. V changes detail, L brightness, P marker and B sound |
| F2, F11 | Hide HUD, toggle full screen |
| F11, F5 | Full screen, save |
| Q from pause | Save and quit |

Run the installer again while the game is closed to update. For portable updates extract into a fresh folder. Uninstall through Installed apps or remove the portable application files. Both builds use the same save under %APPDATA%/Godot/app_userdata/OUTBREAKHACK ULTIMATE. Removal retains user data. Future alpha save compatibility is unverified.

## Development

Use Godot 4.7.2 Compatibility. On Windows with NSIS 3.11 installed, run ./tools/bootstrap.ps1 then ./tools/package.ps1 in PowerShell. Use tools/smoke.ps1 only on disposable Windows runners. See [test report](docs/TEST_REPORT.md), [known gaps](docs/STATUS.md), [specification](docs/IMPLEMENTATION_SPEC.md) and [notices](THIRD_PARTY_NOTICES.md). Original project licensing remains undecided. The engine's licenses do not relicense game code.
