# Windows PowerShell 5.1+ with Python 3.11 on PATH. No device access.
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot 'build'
if (Test-Path -LiteralPath $root) { throw 'Move or rename the existing build folder before starting a fresh build.' }
New-Item -ItemType Directory -Path $root | Out-Null
function Get-VerifiedDownload($url, $name, $sha) {
    $file = Join-Path $root $name
    Write-Host "Downloading $name"
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $sha) {
        throw "Unexpected SHA-256 for $name. Stop and review the upstream release."
    }
}
Get-VerifiedDownload 'https://raw.githubusercontent.com/wxl0055/stadia-xbox-controller-firmware/8730b7604da0ca3e2822189e3e5f4c11dbbd3a05/firmware/v2.3-final.bin' 'v2.3-final.bin' '50f9bbc3decbc805a8912b709b20ef839e2ec90b769bdc4c2ec40b1aa01e421e'
Get-VerifiedDownload 'https://raw.githubusercontent.com/kleinerluki/stadia-xbox-v4-mod/f6f90bddbc07ea3fe8889ced03c2355a4122d1bd/patch_v23.py' 'patch_v23.py' '864c23e5b0222534cbef1914739c78b46e7848b66e6c4f10c4726eb98c31e28f'
Get-VerifiedDownload 'https://github.com/wxl0055/stadia-xbox-flasher/releases/download/v1.0.0/StadiaFlashTool.zip' 'StadiaFlashTool.zip' 'c08ef7ad12195ccf5c26f0843f7f2093e171d3d3ca1f5f4cd8ce645f1398ec12'
$fw = Join-Path $root 'v2.3-xbox-v4.3-mod.bin'
python -I "$root\patch_v23.py" "$root\v2.3-final.bin" $fw
if ($LASTEXITCODE -ne 0 -or (Get-FileHash $fw).Hash -ne '2d4b095bc545b5d5c50d233ce5eabab48a8e5a548ecb086263eebc6568fb550c') { throw 'Build failed or unexpected firmware hash.' }
Expand-Archive -LiteralPath "$root\StadiaFlashTool.zip" -DestinationPath "$root\StadiaFlashTool"
$internal = "$root\StadiaFlashTool\_internal"
Copy-Item -LiteralPath "$internal\libusb-1.0.dll" -Destination "$internal\stadiatool\libusb-1.0.dll"
python -m venv "$root\venv"
if ($LASTEXITCODE -ne 0) { throw 'Python venv creation failed.' }
& "$root\venv\Scripts\python.exe" -m pip install pyusb==1.3.1
if ($LASTEXITCODE -ne 0) { throw 'PyUSB installation failed.' }
Write-Host "Prepared and verified $fw. No device was accessed."
