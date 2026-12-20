# Windows PowerShell 5.1+ with Python 3.11 on PATH. No device access.
$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$root = Join-Path $repo 'build'
if (Test-Path -LiteralPath $root) { throw 'Move or rename the existing build folder before starting a fresh build.' }
New-Item -ItemType Directory -Path $root | Out-Null

$firmwares = @(
    @{ Name = 'v2.3-xbox-v4.5-mod.bin';       Hash = '13ab380f9d6875fc3a25cf63bd6f7aef638af71abebcda61fa652a16744af841' },
    @{ Name = 'v2.3-xbox-v4.5-tesla-mod.bin'; Hash = '5196d3cf85c3730f560c8f229da547837ff7896ba10fc490dd64adae6ef24dbb' }
)
foreach ($item in $firmwares) {
    $source = Join-Path $repo "firmware\$($item.Name)"
    if (-not (Test-Path -LiteralPath $source)) { throw "Missing firmware\$($item.Name). Re-clone the repository or download it from the release page." }
    if ((Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $item.Hash) { throw "Unexpected SHA-256 for firmware\$($item.Name)." }
    Copy-Item -LiteralPath $source -Destination (Join-Path $root $item.Name)
    Write-Host "Verified $($item.Name)"
}
$fw = Join-Path $root 'v2.3-xbox-v4.5-mod.bin'

function Get-VerifiedDownload($name, $sha, $urls) {
    $file = Join-Path $root $name
    Write-Host "Downloading $name"
    foreach ($url in $urls) {
        try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file; break }
        catch { Write-Host "  failed: $url" }
    }
    if (-not (Test-Path -LiteralPath $file)) { throw "Could not download $name." }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $sha) {
        throw "Unexpected SHA-256 for $name. Stop and review the upstream release."
    }
}
Get-VerifiedDownload 'StadiaFlashTool.zip' 'c08ef7ad12195ccf5c26f0843f7f2093e171d3d3ca1f5f4cd8ce645f1398ec12' @(
    'https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/StadiaFlashTool.zip',
    'https://github.com/wxl0055/stadia-xbox-flasher/releases/download/v1.0.0/StadiaFlashTool.zip'
)

Expand-Archive -LiteralPath "$root\StadiaFlashTool.zip" -DestinationPath "$root\StadiaFlashTool"
$internal = "$root\StadiaFlashTool\_internal"
Copy-Item -LiteralPath "$internal\libusb-1.0.dll" -Destination "$internal\stadiatool\libusb-1.0.dll"
python -m venv "$root\venv"
if ($LASTEXITCODE -ne 0) { throw 'Python venv creation failed.' }
& "$root\venv\Scripts\python.exe" -m pip install pyusb==1.3.1
if ($LASTEXITCODE -ne 0) { throw 'PyUSB installation failed.' }
Write-Host "Prepared and verified $fw (and the Tesla preset). No device was accessed."
