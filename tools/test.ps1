$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot/.."
& './.toolchain/Godot_v4.7.2-stable_win64_console.exe' --headless --script tests/run.gd
if ($LASTEXITCODE) { throw 'Scenario tests failed' }
