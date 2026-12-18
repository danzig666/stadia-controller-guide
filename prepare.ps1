# Windows PowerShell 5.1+ with Python 3.11 on PATH. No device access.
$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$root = Join-Path $repo 'build'
if (Test-Path -LiteralPath $root) { throw 'Move or rename the existing build folder before starting a fresh build.' }
New-Item -ItemType Directory -Path $root | Out-Null

$fwName = 'v2.3-xbox-v4.3-mod.bin'
$fwHash = '2d4b095bc545b5d5c50d233ce5eabab48a8e5a548ecb086263eebc6568fb550c'
$source = Join-Path $repo "firmware\$fwName"
if (-not (Test-Path -LiteralPath $source)) { throw "Missing firmware\$fwName. Re-clone the repository or download it from the release page." }
if ((Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $fwHash) { throw "Unexpected SHA-256 for firmware\$fwName." }
$fw = Join-Path $root $fwName
Copy-Item -LiteralPath $source -Destination $fw
Write-Host "Verified $fwName"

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
    'https://github.com/danzig666/stadia-controller-guide/releases/download/v1.0.0/StadiaFlashTool.zip',
    'https://github.com/wxl0055/stadia-xbox-flasher/releases/download/v1.0.0/StadiaFlashTool.zip'
)

Expand-Archive -LiteralPath "$root\StadiaFlashTool.zip" -DestinationPath "$root\StadiaFlashTool"
$internal = "$root\StadiaFlashTool\_internal"
Copy-Item -LiteralPath "$internal\libusb-1.0.dll" -Destination "$internal\stadiatool\libusb-1.0.dll"
python -m venv "$root\venv"
if ($LASTEXITCODE -ne 0) { throw 'Python venv creation failed.' }
& "$root\venv\Scripts\python.exe" -m pip install pyusb==1.3.1
if ($LASTEXITCODE -ne 0) { throw 'PyUSB installation failed.' }
Write-Host "Prepared and verified $fw. No device was accessed."
