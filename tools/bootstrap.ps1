$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot/.."
$root = Join-Path $PWD '.toolchain'
New-Item $root -ItemType Directory -Force | Out-Null
function Fetch-Verified($name, $digest) {
    $file = "$root/$name"
    if (!(Test-Path $file)) {
        Invoke-WebRequest "https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/$name" -OutFile "$file.part"
        Move-Item "$file.part" $file
    }
    if ((Get-FileHash $file -Algorithm SHA512).Hash -ne $digest) { throw "Invalid digest for $name" }
    return $file
}
$editor = Fetch-Verified 'Godot_v4.7.2-stable_win64.exe.zip' '83decd58fdf67b9d657958a1ae6bf1929c20785315a81effe245874cdc57acb709bf868e00778a96984338c1b29dafdb453c6847747694621c6ecf5da2259993'
Expand-Archive $editor $root -Force
$pack = Fetch-Verified 'Godot_v4.7.2-stable_export_templates.tpz' 'ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($pack)
$dest = "$env:APPDATA/Godot/export_templates/4.7.2.stable"
New-Item $dest -ItemType Directory -Force | Out-Null
try {
    [IO.Compression.ZipFileExtensions]::ExtractToFile($archive.GetEntry('templates/windows_release_x86_64.exe'), "$dest/windows_release_x86_64.exe", $true)
} finally { $archive.Dispose() }
