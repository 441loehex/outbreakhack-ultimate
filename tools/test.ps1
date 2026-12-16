$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot/.."
$engine = './.toolchain/Godot_v4.7.2-stable_win64_console.exe'
& $engine --headless --import
if ($LASTEXITCODE) { throw 'Import failed' }
foreach ($suite in 'run','play','social','conversation','dialogue','endurance','region','visual','plates') {
    & $engine --headless --script "tests/$suite.gd"
    if ($LASTEXITCODE) { throw "Failed suite $suite" }
}
