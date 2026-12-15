$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot/.."
& ./tools/test.ps1
New-Item dist -ItemType Directory -Force | Out-Null
& './.toolchain/Godot_v4.7.2-stable_win64_console.exe' --headless --export-release 'Windows Desktop' dist/Outbreak.exe
if ($LASTEXITCODE) { throw 'Export failed' }
& "${env:ProgramFiles(x86)}/NSIS/makensis.exe" installer/setup.nsi
if ($LASTEXITCODE) { throw 'Installer failed' }
Compress-Archive -Path dist/Outbreak.exe,dist/Outbreak.pck,THIRD_PARTY_NOTICES.md -DestinationPath dist/Portable.zip -Force
Get-FileHash dist/Portable.zip,dist/OutbreakSetup.exe | ForEach-Object { "$($_.Hash)  $(Split-Path $_.Path -Leaf)" } | Set-Content dist/SHA256SUMS.txt -Encoding ascii
