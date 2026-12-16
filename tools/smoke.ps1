$ErrorActionPreference = 'Stop'
function Invoke-Checked($exe, $options) {
    $task = Start-Process $exe -ArgumentList $options -PassThru
    if (!$task.WaitForExit(60000)) { throw "Timeout $exe" }
    if ($task.ExitCode) { throw "$exe failed with $($task.ExitCode)" }
}
$folder = Join-Path $env:LOCALAPPDATA "Programs\OutbreakhackUltimate"
if (Test-Path $folder) { throw 'Use an isolated clean Windows runner' }
1..2 | ForEach-Object {
    Invoke-Checked "$PSScriptRoot/../dist/OutbreakSetup.exe" '/S'
    Invoke-Checked "$folder\Outbreak.exe" '--headless --quit-after 10'
}
try { Invoke-Checked "$folder\Outbreak.exe" "--headless --log-file $PWD\dialogue-test.log -- --dialogue-test" } finally {
Get-Content dialogue-test.log | Select-String "Dialogue test" | ForEach-Object { Write-Output "::notice::$_" }
}
Invoke-Checked "$folder\Uninstall.exe" "/S _?=$folder"
if (Test-Path "$folder\Outbreak.exe") { throw 'Uninstall failed' }
