$ErrorActionPreference='Stop'
Set-Location "$PSScriptRoot/.."
$dir='dist/dialogue'
New-Item $dir -ItemType Directory -Force | Out-Null
function FetchVerified($url,$path,$hash) {
    curl.exe -fLsS --connect-timeout 20 --max-time 180 --retry 3 $url -o $path
    if ($LASTEXITCODE -or (Get-FileHash $path).Hash -ne $hash) { throw "Download or checksum failure for $path" }
}
FetchVerified 'https://github.com/ggml-org/llama.cpp/releases/download/b6500/llama-b6500-bin-win-cpu-x64.zip' '.toolchain/llama.zip' '73e00267e852e666a6fce2c3fb7a2603dd1934a37259f3f45c2c1b6983fa605a'
Expand-Archive .toolchain/llama.zip .toolchain/llama -Force
Get-ChildItem .toolchain/llama -Recurse -File | Where-Object { $_.Extension -eq '.dll' -or $_.Name -eq 'llama-server.exe' -or $_.Name -like 'LICENSE*' } | Copy-Item -Destination $dir
if (!(Test-Path "$dir/llama-server.exe")) { throw 'No CPU server' }
curl.exe -fsSL --connect-timeout 20 --max-time 180 --retry 3 https://raw.githubusercontent.com/ggml-org/llama.cpp/b6500/LICENSE -o "$dir/llama-license.txt"
if ($LASTEXITCODE) { throw 'Missing MIT terms' }
curl.exe -fsSL --connect-timeout 20 --max-time 180 --retry 3 https://www.apache.org/licenses/LICENSE-2.0.txt -o "$dir/Qwen-license.txt"
if ($LASTEXITCODE) { throw 'Missing Apache terms' }
FetchVerified 'https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/91cad51170dc346986eccefdc2dd33a9da36ead9/qwen2.5-1.5b-instruct-q4_k_m.gguf' "$dir/model.gguf" '6a1a2eb6d15622bf3c96857206351ba97e1af16c30d7a74ee38970e434e9407e'
