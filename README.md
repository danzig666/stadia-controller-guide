# Stadia Controller → Xbox controller · complete Windows guide

Turn a **factory (locked) Google Stadia Controller** into a **wired XInput + Bluetooth "Xbox Wireless Controller"** running the community **v4.5 firmware**. Windows 10/11 x64 only. Everything you need is in this repository and on the [releases page](https://github.com/danzig666/stadia-controller-guide/releases/latest).

| Phase | Steps | Reversible? |
| --- | --- | --- |
| Prepare | [1. Get the files](#1-get-the-files) · [2. Enter SDP mode](#2-enter-sdp-mode) | — |
| Unlock | [3. Burn the FIELD_RETURN eFuse](#3-unlock-the-efuse-only-if-locked) | **No — one-time eFuse** |
| Flash | [4. Check WinUSB and FR status](#4-check-the-first-driver-and-fr-status) · [5. Load the flashloader](#5-load-the-temporary-flashloader) · [6. Write v4.5](#6-write-v44) | Re-flashable |
| Use | [7. Test the controller](#7-test-the-controller) · [Custom deadzones](#optional--custom-deadzones) | — |

**Already unlocked?** If your controller reports `FR Blank RT Family` in SDP mode, skip step 3. **Trying to reconnect a stock Stadia controller?** Start with the [original reset, pairing and recovery guide](RESET-AND-PAIRING.md) — nothing needs flashing for that.

**In a hurry?** Double-click **[`stadia-mod.bat`](stadia-mod.bat)** — an interactive wizard that runs all seven steps below in one terminal window: it prompts for each physical step (SDP mode, the `REOPEN` burn confirmation, the Zadig driver, ...) and checks the controller state in between with `StadiaBurn.exe` and `check.py`. The manual steps below do exactly the same thing by hand.

## What you get

| Feature | Google Bluetooth firmware | Xbox v2.3 | Xbox v4.5 mod (this guide) |
| --- | :---: | :---: | :---: |
| Native Windows XInput | ❌ | ✅ | ✅ |
| Bluetooth connectivity | ✅ | ✅ | ✅ |
| Xbox controller identification | ❌ | ✅ | ✅ |
| 1000 Hz USB polling | ❌ | ✅ | ✅ |
| USB headphone jack (3.5 mm) audio | Limited | ✅ | ✅ |
| Dual-motor vibration | Limited | ✅ | ✅ |
| iOS / Android Xbox recognition | ❌ | ✅ | ✅ |
| Samsung TV (Tizen 8) compatibility fix | ❌ | ❌ | ✅ |
| Android 12 / Android TV auto-reconnect fix | ❌ | ❌ | ✅ |
| Tesla & strict-host auto-reconnect fix | ❌ | ❌ | ✅ |
| Adjustable deadzones | ❌ | ❌ | ✅ |
| Reactive LED ring | ❌ | ❌ | ✅ |
| Live battery level LED colour (Capture + Assistant, charging) | ❌ | ❌ | ✅ |
| Sniper mode | ❌ | ❌ | ✅ |
| Xbox Share button over Bluetooth | ❌ | ❌ | ✅ |
| USB operation without a battery | ❌ | ❌ | ✅ |

Sources: [wxl0055 · v2.3 firmware](https://github.com/wxl0055/stadia-xbox-controller-firmware) · [kleinerluki · v4.5 mod](https://github.com/kleinerluki/stadia-xbox-v4-mod).

### What the v4.5 mod adds in practice

- **BLE auto-reconnect fixes (new in v4.5)** — the controller now fills in its advertising data when waking up in connect-only mode (fixes auto-reconnect on **Tesla**, **Samsung Smart TVs (Tizen 8)** and other strict BLE hosts) and suppresses the spurious GATT Service Changed indication (fixes reconnect on **Android 12 / Android TV**, where buttons otherwise stopped working until the controller was re-paired).
- **Tesla preset** — Tesla needs GATT Service Changed kept enabled, so for a Tesla use the Tesla build (`v2.3-xbox-v4.5-tesla-mod.bin`, patched with `--keep-service-changed`) instead of the default image.
- **Assistant short tap** — cycles the four LED modes: standard white → rumble + trigger reactive → dark-room rumble-only → stealth (off), then white again.
- **Assistant held** — sniper mode: halves right-stick sensitivity to 50% while held.
- **Capture button** — sends Xbox Share over Bluetooth.
- **Reactive lighting** — the ring glows amber/orange on LT/RT pulls and flashes red/amber on rumble.
- **Battery level colours (new in v4.5)** — while the controller is on, press **Capture + Assistant** to flash the live battery colour for 2.5 s (75–100% white, 40–74% warm white, 15–39% amber, 0–14% red); while switched off and charging, the ring glows in the matching colour and updates as it charges.
- **Stealth mode** — LED completely off (no TV glare, longest battery life).
- **USB without a battery** — runs over USB even if the battery is dead.
- **Better BLE identity** — clean 18-byte `ADV_IND` + Microsoft manufacturer data, `"Microsoft"` / `"1914"` DIS fields, GAP name `Xbox Wireless Controller`.
- **Deadzones kept stock** — the prebuilt images in this guide keep the factory deadzone values (the upstream patcher's own defaults are tighter; both are shown below and you can build either — see [Custom deadzones](#optional--custom-deadzones)).

| Deadzone | Stock / v2.3 | Prebuilt here | Upstream patcher defaults |
| --- | ---: | ---: | ---: |
| Stick centre (inner stick) | 12.5% | 12.5% | 6% |
| Stick outer edge | 5% | 5% | 2% |
| Trigger rest | 10% | 10% | 2.5% |
| Trigger full pull | 5% | 5% | 2% |

The prebuilt images feel exactly like the stock controller because every deadzone stays at its factory value. The upstream patcher defaults to tighter values; tighter deadzones can expose stick drift on worn controllers (a 7.5% stick deadzone is a sensible middle ground).

## Before you start (what's the catch?)

**What worked here.** After the write and reboot (on the earlier v4.3 build), Windows reported `045E:02B2`, named the wired device **Xbox 360 Controller for Windows**, and returned a connected XInput slot (Player 1). That was one controller. v4.5.1 is built from the same base image and flashed the same way; its v4.5 additions (the reconnect fixes and the battery-level LED readout; Samsung Tizen 8 confirmed by the mod author, Android TV 12 and Tesla by contributors) are upstream-reported, but the v4.5.1 image itself was not re-tested here. Bluetooth, TV compatibility, vibration, headset audio and the LED effects still need hands-on testing on your side.

> [!WARNING]
> Two things are permanent or risky:
>
> - **Step 3 burns a one-time eFuse** inside the chip (`FIELD_RETURN`). Once burned it cannot be undone by software, hardware or reflashing. The controller still boots its stock firmware normally afterwards — it just stops rejecting unsigned firmware.
> - **Step 6 replaces the application firmware.** An interrupted write or wrong image can leave the controller unusable. This walkthrough makes no backup, and a factory reset won't restore the previous firmware.
>
> The fuse tool's README notes that only PVT production units are supported and that serial numbers starting with `91`–`94` cannot be fused.

More catches:

- **Xbox console support is unconfirmed.** The wired Windows name and the Bluetooth name differ; neither proves compatibility with Xbox One / Series X|S consoles. Intended hosts: Windows PC (Steam, PC Game Pass, Xbox Cloud Gaming), Android, iPhone/iPad and compatible Samsung TVs.
- **Tesla needs the Tesla build.** The default v4.5 image suppresses GATT Service Changed (good for Android 12 / Android TV, but Tesla needs it to stay enabled). For a Tesla, flash `v2.3-xbox-v4.5-tesla-mod.bin` or rebuild with `--keep-service-changed`.
- **The burn tool can change your trust store.** StadiaBurn's *Install USB driver* button imports a self-signed certificate into **Trusted Root Certification Authorities** and **Trusted Publishers**, because the WinUSB driver package (generated by libwdi) is signed with it. That is exactly what running Zadig manually does. Prefer not to? Skip the button and install WinUSB with [Zadig](https://zadig.akeo.ie/) yourself.
- **The exe files are unsigned.** SmartScreen or antivirus may warn on first run.
- **Administrator rights** are needed for the driver installs (one UAC prompt each).
- **Personal, non-commercial research and study only.** The base firmware is under a [non-commercial license](firmware/LICENSE-v2.3.txt); the patcher is MIT. See [NOTICE.md](NOTICE.md).

### What you'll need

A charged Stadia Controller (PVT unit), a USB-C **data** cable (charge-only cables won't pass input), a stable USB port, Windows administrator access, [64-bit Python 3.11](https://www.python.org/downloads/windows/) on PATH, [Git for Windows](https://github.com/git-for-windows/git/releases/latest) (only for cloning) and [Zadig](https://zadig.akeo.ie/) (only if a driver still has to be installed). Disconnect other Stadia controllers and similar NXP devices. Keep the computer awake and on power. Close other flashing tools.

## 1. Get the files

Everything is in this repository and on the [release page](https://github.com/danzig666/stadia-controller-guide/releases/latest):

| File | Where | SHA-256 |
| --- | --- | --- |
| `StadiaBurn.exe` — eFuse unlock tool (English build of the Fuse Tool, v1.0.0) | [release asset](https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/StadiaBurn.exe) · also [danzig666/stadia-fuse-tool-en](https://github.com/danzig666/stadia-fuse-tool-en/releases/tag/v1.0.0) | `c423e32a…` |
| `StadiaFlashTool.zip` — flasher + `stadiatool.py` (upstream v1.0.0, unmodified) | [release asset](https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/StadiaFlashTool.zip) · upstream [wxl0055/stadia-xbox-flasher](https://github.com/wxl0055/stadia-xbox-flasher/releases/tag/v1.0.0) | `c08ef7ad…` |
| `v2.3-xbox-v4.5-mod.bin` — ready-to-flash v4.5 firmware (stock deadzones, Android TV 12 preset) | [`firmware/`](firmware/) · [release asset](https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/v2.3-xbox-v4.5-mod.bin) | `13ab380f…` |
| `v2.3-xbox-v4.5-tesla-mod.bin` — v4.5 Tesla preset (stock deadzones, GATT Service Changed kept enabled) | [`firmware/`](firmware/) · [release asset](https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/v2.3-xbox-v4.5-tesla-mod.bin) | `5196d3cf…` |
| `v2.3-final.bin` — unmodified base image (only for custom builds) | [`firmware/`](firmware/) · [release asset](https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/v2.3-final.bin) | `50f9bbc3…` |
| `patch_v23.py` — patcher (custom deadzones, reconnect options) | [`patcher/`](patcher/) · [patcher.zip](https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/patcher.zip) | `a371face…` |
| `StadiaModFlasher-Windows-x64.zip` — optional upstream GUI flasher v4.5 (DE/EN) | [release asset](https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/StadiaModFlasher-Windows-x64.zip) · upstream [v4.5.1](https://github.com/kleinerluki/stadia-xbox-v4-mod/releases/tag/v4.5.1) | `d06c43ae…` |
| `SHA256SUMS.txt` — every checksum | [SHA256SUMS.txt](SHA256SUMS.txt) | — |

Full hashes are in [`SHA256SUMS.txt`](SHA256SUMS.txt). `13ab380f9d6875fc3a25cf63bd6f7aef638af71abebcda61fa652a16744af841` (default) and `5196d3cf85c3730f560c8f229da547837ff7896ba10fc490dd64adae6ef24dbb` (Tesla preset) are this guide's **stock-deadzone** builds, reproducible bit-exact from the base image with `patcher/patch_stock_dz.py`. If you build with the upstream patcher's own defaults (`--stick-dz 6.0 --trigger-dz 2.5`, outer 2%) you get the [v4.5 author's published reference hashes](https://github.com/kleinerluki/stadia-xbox-v4-mod/tree/4b2fadd852e11d3bf8cd5d6040005a09916e0772): `0f2dad72…` and `0b75869c…`.

> [!NOTE]
> **Two shells — pick one and stick to it.** Every command in this guide comes in two versions: **PowerShell** (the default Windows 10/11 terminal) and **Command Prompt (cmd.exe)**. The two blocks are alternatives for the same step, not two steps to run one after the other. Open either one, keep it open through step 6 and use only its blocks.

Clone the repository (recommended — it contains the firmware and helper scripts):

**PowerShell**
```powershell
Set-Location $HOME
git clone https://github.com/danzig666/stadia-controller-guide.git
Set-Location .\stadia-controller-guide
python --version
```

**Command Prompt (cmd.exe)** — alternative to the PowerShell block above
```bat
cd /d %USERPROFILE%
git clone https://github.com/danzig666/stadia-controller-guide.git
cd stadia-controller-guide
python --version
```

Review [prepare.ps1](prepare.ps1) first. It verifies the SHA-256 of both committed firmware images (default and Tesla), downloads `StadiaFlashTool.zip` from this project's release (upstream release as fallback) and checks its hash, extracts the flasher, copies `libusb-1.0.dll` where `stadiatool.py` can load it, and installs PyUSB 1.3.1 into a local virtual environment. It never accesses the controller. Checksums identify the expected files; they cannot establish that third-party code is safe. `prepare.cmd` is a tiny wrapper that runs the same script from Command Prompt.

**PowerShell**
```powershell
.\prepare.ps1
```

**Command Prompt (cmd.exe)** — alternative
```bat
.\prepare.cmd
```

Wait for **Prepared and verified**. Stop on any error. The outputs are `build\v2.3-xbox-v4.5-mod.bin` and `build\v2.3-xbox-v4.5-tesla-mod.bin`, 1,077,256 bytes each.

### Set up your terminal window

Run the block for your shell now — and again if you open a new window. It assumes the clone location above. The PATH change lasts only for this session. Keep this window open through step 6.

**PowerShell**
```powershell
$repo = Join-Path $HOME 'stadia-controller-guide'
$build = Join-Path $repo 'build'
$py = Join-Path $build 'venv\Scripts\python.exe'
$fw = Join-Path $build 'v2.3-xbox-v4.5-mod.bin'
$check = Join-Path $repo 'check.py'
Set-Location -LiteralPath "$build\StadiaFlashTool\_internal\stadiatool" -ErrorAction Stop
$env:Path = "$PWD;$env:Path"
& $py -I -c "import usb.backend.libusb1 as b; print('USB backend ready:', b.get_backend() is not None)"
```

**Command Prompt (cmd.exe)** — alternative to the PowerShell block above
```bat
set "REPO=%USERPROFILE%\stadia-controller-guide"
set "BUILD=%REPO%\build"
set "PY=%BUILD%\venv\Scripts\python.exe"
set "FW=%BUILD%\v2.3-xbox-v4.5-mod.bin"
set "CHECK=%REPO%\check.py"
cd /d "%BUILD%\StadiaFlashTool\_internal\stadiatool"
set "PATH=%CD%;%PATH%"
"%PY%" -I -c "import usb.backend.libusb1 as b; print('USB backend ready:', b.get_backend() is not None)"
```

Continue only if you see `USB backend ready: True`. The bundled `StadiaFlashTool.exe` GUI is in Chinese and only accepts the unmodified v2.3 image, so this guide drives the bundled `stadiatool.py` from the terminal instead.

## 2. Enter SDP mode

The mint rings mark the buttons to press. **Options** is the narrow three-dot (`···`) button on the upper left. **Assistant** is the round button with a cluster of dots below it.

![Hold the upper-left Options button while connecting USB-C.](images/options.svg)

1. Unplug the controller. Hold the center Stadia button for about four seconds to power it off.
2. Hold **Options (⋯)** while plugging USB-C into the PC. Wait for Windows to detect the Google bootloader (`18D1:946B`). Release Options. A dark ring is normal.

![Press Options and Assistant on the left together with Y at the top and A at the bottom of the right button diamond.](images/sdp.svg)

3. Press **Options + Assistant + A + Y** simultaneously, then release. Wait for the USB reconnect. The controller should now be in serial download protocol (SDP) mode.

| Stage | USB ID | What to do |
| --- | --- | --- |
| Google bootloader | `18D1:946B` | Press the four-button combination |
| SDP | `1FC9:0135` | Check WinUSB and the live SP/FR name |
| Temporary flashloader | `15A2:0073` | Check WinUSB again |
| Wired Xbox mode | `045E:02B2` | Leave Windows drivers alone and test |

The LED ring stays off in SDP mode. SDP lasts until the controller loses power, so you can unplug and replug without repeating the key combination (but a re-enumeration is needed after driver installs).

## 3. Unlock the eFuse (only if locked)

Skip this step if the controller already reports `FR Blank RT Family`. Not sure? StadiaBurn's status line (below) tells you.

The unlock is done by **`StadiaBurn.exe`**, the English build of the [Stadia Fuse Tool](https://github.com/danzig666/stadia-fuse-tool-en) (upstream: [wxl0055/stadia-fuse-tool](https://github.com/wxl0055/stadia-fuse-tool), GPL-3.0; based on [nxp-sdp-overrun](https://codeberg.org/tchebb/nxp-sdp-overrun)). It sends one 2047-byte HID report that overflows the SDP BootROM's request buffer, runs a small payload from the report buffer, burns the `FIELD_RETURN` eFuse (OCOTP, eFuse 0 bit 31) and resets the chip. It reads the **live USB product string**, not the cached Device Manager name.

Run it with the controller in SDP mode (double-click `StadiaBurn.exe`, or run `.\StadiaBurn.exe` in the terminal from the folder that contains it). The status line shows one of:

| Status line in StadiaBurn | Meaning | Do |
| --- | --- | --- |
| **SDP mode · not fused, ready to burn** (`SP Blank RT Family`) | Locked, ready for the burn | continue with 3b |
| **SDP mode · already fused (field return)** (`FR Blank RT Family`) | Already unlocked | skip to step 4 |
| **SDP mode, but the driver is HIDClass** | WinUSB not installed for `1FC9:0135` yet | click **Install USB driver** (bottom left), accept the UAC prompt, then unplug/replug the controller (re-enter SDP if needed) |
| **Normal mode** or **No controller detected** | Not in SDP mode | redo step 2 |

### 3a. Command line (optional)

The windowed exe has no console: `--check` writes its result to `%TEMP%\stadia_burn_cli.txt`. Nothing except `--burn` touches the eFuse.

**PowerShell**
```powershell
.\StadiaBurn.exe --check                          # print status (also written to %TEMP%\stadia_burn_cli.txt)
.\StadiaBurn.exe --install-driver                 # install the WinUSB driver for 1FC9:0135 (admin)
.\StadiaBurn.exe --burn --yes                     # burn without the confirmation dialog
.\StadiaBurn.exe --clean-cache                    # clean the cached device name (admin)
```

**Command Prompt (cmd.exe)** — alternative (run these from the folder that contains `StadiaBurn.exe`)
```bat
.\StadiaBurn.exe --check
.\StadiaBurn.exe --install-driver
.\StadiaBurn.exe --burn --yes
.\StadiaBurn.exe --clean-cache
```

### 3b. Burn the fuse

1. With the status showing **SDP mode · not fused**, click **Burn fuse** (bottom right).
2. Type `REOPEN` in the dialog and click **Burn**.
3. Do not unplug and do not cut power. The chip resets itself and re-enumerates; the status becomes **SDP mode · already fused (field return)** with product `FR Blank RT Family`.
4. The tool then offers to clean the stale Windows device name (`SP Blank` → `FR Blank`). Accept if you like — it needs one more administrator confirmation. Otherwise Device Manager may keep showing the old name until the device node is reinstalled.

You can verify the burn yourself:

| Check | Not fused | Fused |
| --- | --- | --- |
| USB product string | `SP Blank RT Family` | `FR Blank RT Family` |
| SDP HAB mode report (`0x03`) | `0x12343412` (closed) | `0x56787856` (open / field return) |

> [!WARNING]
> The eFuse burn is **permanent**. After the burn the controller still boots the stock firmware normally and works as before — it simply stops rejecting unsigned firmware. The burn itself changes no controller functionality.

## 4. Check the first driver and FR status

Open [Zadig](https://zadig.akeo.ie/) as administrator. Choose **Options → List All Devices**. Find exactly **`1FC9:0135`**. If the current driver is already WinUSB, close Zadig. (StadiaBurn's *Install USB driver* already did this in step 3.) Otherwise select **WinUSB** as the target and choose **Install Driver** or **Replace Driver**. Wait for completion.

> [!CAUTION]
> Verify both halves of the USB ID before each driver change. Generic names such as USB Input Device can also refer to a mouse or keyboard. If the ID is missing or ambiguous, stop. Never replace the driver for the normal Xbox device.

Run the [read-only check](check.py). It reads the live USB product string because Device Manager may cache an older name.

**PowerShell**
```powershell
& $py -I $check sdp
```

**Command Prompt (cmd.exe)** — alternative
```bat
"%PY%" -I "%CHECK%" sdp
```

- **`1FC9:0135 FR Blank RT Family` and `Check passed.`** — continue.
- **`SP Blank RT Family`** — still locked: go back to step 3.
- Missing name or any error — stop. The USB ID alone is shared by locked and unlocked controllers.

`check.py` also accepts a firmware path (`check.py sdp <file>`) for custom builds, and `check.py status` lists the Stadia-family devices Windows exposes through WinUSB/libusb.

## 5. Load the temporary flashloader

This step loads code into RAM. It does not write the application firmware. Run it only after the FR check succeeds.

**PowerShell**
```powershell
& $py -I $check sdp
if ($LASTEXITCODE -eq 0) {
    $env:STADIA_HID_STRIP_ID = '0'
    & $py .\stadiatool.py flashloader
}
```

**Command Prompt (cmd.exe)** — alternative
```bat
"%PY%" -I "%CHECK%" sdp
if not errorlevel 1 (
    set "STADIA_HID_STRIP_ID=0"
    "%PY%" stadiatool.py flashloader
)
```

Expect output like `Found: 1fc9:0135 (NXP SemiConductors Inc FR Blank RT Family )`, `flashloader image is 100672 bytes` and `SDP load result: 0x88888888`. The important confirmation is the **new USB ID**.

Repeat the [Zadig procedure](#4-check-the-first-driver-and-fr-status) for **`15A2:0073`** this time. It can appear as `USB COMPOSITE DEVICE` with the HidUsb driver. Windows tracks the two IDs separately. Close Zadig and verify:

**PowerShell**
```powershell
& $py -I $check loader
```

**Command Prompt (cmd.exe)** — alternative
```bat
"%PY%" -I "%CHECK%" loader
```

Look for `15A2:0073` and `Check passed.` Keep the same controller connected. If you unplug it before the write, the flashloader is gone (RAM only): return to step 2 and run the block above again.

## 6. Write v4.5

> [!WARNING]
> This block erases and rewrites the application partition. Run it once, only after steps 1–5 succeed. Do not unplug the controller, close the terminal, suspend Windows or interrupt the command.

**PowerShell**
```powershell
& $py -I $check loader
if ($LASTEXITCODE -eq 0) {
    $env:STADIA_HID_STRIP_ID = '1'
    & $py .\stadiatool.py flash_firmware $fw
}
```

**Command Prompt (cmd.exe)** — alternative
```bat
"%PY%" -I "%CHECK%" loader
if not errorlevel 1 (
    set "STADIA_HID_STRIP_ID=1"
    "%PY%" stadiatool.py flash_firmware "%FW%"
)
```

The report ID setting changes between stages because the Windows USB backend handles their packets differently. A verified write looked like this:

```text
Found: 15a2:0073 (FREESCALE SEMICONDUCTOR INC. USB COMPOSITE DEVICE)
Detecting MCU type...
MCU: 6c0000 (106XA0)
Detecting Flash type...
Flash: 17c8 (Giga-16m)
Setting up flash
Clearing GPR flags
Flashing to Application A at 0x60040000...
Resetting device
Done!
```

Wait for **Resetting device** and **Done!** followed by a USB reconnect. If the write fails, save the full output and see [Troubleshooting](#troubleshooting).

## 7. Test the controller

**Wired.** Keep USB connected. Run the block for your shell. Look for `Xbox 360 Controller for Windows` (the PowerShell block also shows `Status: OK`; the cmd block prints the `Device Description:` line). Select the controller in Game Controllers, open **Properties → Test**, and move both sticks, press the buttons and squeeze the triggers. Check for movement with the sticks released.

**PowerShell**
```powershell
Get-PnpDevice -PresentOnly | Where-Object InstanceId -Match 'VID_045E&PID_02B2' |
    Select-Object Status, FriendlyName
joy.cpl
```

**Command Prompt (cmd.exe)** — alternative
```bat
pnputil /enum-devices /connected | findstr /i "Xbox"
joy.cpl
```

**Bluetooth.** After reboot and verification, unplug USB. Turn on the controller, hold **Stadia + Y** until the light pulses orange, then open Windows **Settings → Bluetooth & devices → Add device → Bluetooth**. Choose **Xbox Wireless Controller**. Test again with USB unplugged to avoid duplicate inputs.

![Hold the center Stadia button and Y at the top of the right diamond until the light pulses orange.](images/pair.svg)

### Try the extra buttons

![Assistant is the small round button on the left above the Stadia logo. Capture is its partner on the right.](images/controls.svg)

| Action | Expected behavior in v4.5 |
| --- | --- |
| Tap Assistant briefly | Cycle from white to trigger and rumble effects, then rumble only, then lights off, then white again |
| Hold Assistant | Halve right-stick sensitivity while held. Release to aim normally |
| Press Capture over Bluetooth | Send Xbox Share. Host support varies |
| Press Capture + Assistant | Show the live battery level colour for 2.5 seconds (v4.5) |

### Tesla and other strict BLE hosts

v4.5 fixes BLE reconnects on strict hosts (Tesla, Samsung Tizen 8 TVs, Android 12 / Android TV). Tesla is the exception: it needs the GATT Service Changed indication to stay **enabled**, so it uses the Tesla preset instead of the default image.

- **Prebuilt:** [`firmware/v2.3-xbox-v4.5-tesla-mod.bin`](firmware/v2.3-xbox-v4.5-tesla-mod.bin) (stock deadzones), SHA-256 `5196d3cf…`. Flash it exactly like the default image, passing its path to `check.py` and `flash_firmware` (same pattern as [Custom deadzones](#optional--custom-deadzones)).
- **Or build it (PowerShell):** `& $py "$repo\patcher\patch_stock_dz.py" "$repo\firmware\v2.3-final.bin" "$build\v2.3-xbox-v4.5-tesla-mod.bin" --keep-service-changed`
- **Or build it (cmd.exe):** `"%PY%" "%REPO%\patcher\patch_stock_dz.py" "%REPO%\firmware\v2.3-final.bin" "%BUILD%\v2.3-xbox-v4.5-tesla-mod.bin" --keep-service-changed`

## Alternative — upstream Windows GUI flasher

The v4.5 author also ships a bilingual (DE/EN) GUI tool, **`StadiaModFlasher.exe`** (`StadiaModFlasher-Windows-x64.zip`): sliders for the stick and trigger deadzones, checkboxes for the Connect-Only ADV and Suppress GATT Service Changed fixes (uncheck Service Changed for Tesla), and a one-click **Patch & Flash Controller**. Upstream says it needs no Zadig driver install (native HID + WinUSB). It is *not* verified in this walkthrough — the terminal path above (PowerShell or cmd) is the tested one. The zip contains no firmware: point it at your own `v2.3-final.bin` and `restricted_ivt_flashloader.bin` (inside `StadiaFlashTool.zip` under `_internal\stadiatool\data\`).

Download: [this project's release asset](https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/StadiaModFlasher-Windows-x64.zip) (mirror, SHA-256 `d06c43ae…`) or the [upstream v4.5.1 release](https://github.com/kleinerluki/stadia-xbox-v4-mod/releases/tag/v4.5.1).

## Optional — custom deadzones

The prebuilt images keep the stock deadzones (12.5% stick / 10% trigger). To get the tighter response — or any other values — patch the base image yourself: Python only, no compiler. `patch_v23.py` accepts `--stick-dz` 1.0–25.0 and `--trigger-dz` 0.5–20.0 (percent), plus `--keep-service-changed` (Tesla) and `--no-connect-only-adv`. Note that `patch_v23.py` also always tightens the two outer deadzones to 2% (stock 5%) — `patch_stock_dz.py` is the wrapper used for the prebuilt images and restores all four values to stock, so use it if you only want the reconnect fixes. Example with tighter deadzones (7.5% stick / 3.0% trigger):

**PowerShell**
```powershell
& $py "$repo\patcher\patch_v23.py" "$repo\firmware\v2.3-final.bin" "$build\v2.3-xbox-v4.5-mod-7.5.bin" --stick-dz 7.5 --trigger-dz 3.0
```

**Command Prompt (cmd.exe)** — alternative
```bat
"%PY%" "%REPO%\patcher\patch_v23.py" "%REPO%\firmware\v2.3-final.bin" "%BUILD%\v2.3-xbox-v4.5-mod-7.5.bin" --stick-dz 7.5 --trigger-dz 3.0
```

Then point the checks and the write at your file instead of `$fw` (PowerShell) / `%FW%` (cmd):

**PowerShell**
```powershell
$custom = "$build\v2.3-xbox-v4.5-mod-7.5.bin"
& $py -I $check sdp $custom
if ($LASTEXITCODE -eq 0) {
    $env:STADIA_HID_STRIP_ID = '0'
    & $py .\stadiatool.py flashloader
}
# after the flashloader and its WinUSB driver are ready:
& $py -I $check loader $custom
if ($LASTEXITCODE -eq 0) {
    $env:STADIA_HID_STRIP_ID = '1'
    & $py .\stadiatool.py flash_firmware $custom
}
```

**Command Prompt (cmd.exe)** — alternative
```bat
set "CUSTOM=%BUILD%\v2.3-xbox-v4.5-mod-7.5.bin"
"%PY%" -I "%CHECK%" sdp "%CUSTOM%"
if not errorlevel 1 (
    set "STADIA_HID_STRIP_ID=0"
    "%PY%" stadiatool.py flashloader
)
rem after the flashloader and its WinUSB driver are ready:
"%PY%" -I "%CHECK%" loader "%CUSTOM%"
if not errorlevel 1 (
    set "STADIA_HID_STRIP_ID=1"
    "%PY%" stadiatool.py flash_firmware "%CUSTOM%"
)
```

For a custom file `check.py` verifies the size, rejects the unpatched base image, and prints the file's SHA-256 instead of requiring the fixed default hash. The prebuilt stock-deadzone images stay bit-exact reproducible: `python patcher\patch_stock_dz.py firmware\v2.3-final.bin out.bin` yields `13ab380f…`, adding `--keep-service-changed` yields the Tesla hash `5196d3cf…`, and the upstream patcher's own defaults (`python patcher\patch_v23.py firmware\v2.3-final.bin out.bin`) yield `0f2dad72…`.

## Troubleshooting

| Symptom | Next step |
| --- | --- |
| PowerShell can't run scripts | Review the script and check `Get-ExecutionPolicy -List`. On a managed PC follow your administrator's policy. |
| Download error, wrong hash or existing build folder | Stop. Check the release and your network. Preserve previous files by renaming `build` before retrying. Never skip a failed hash check. |
| `v2.3-xbox-v4.5-mod.bin not found in build\ or firmware\` | Run `.\prepare.ps1` (PowerShell) or `.\prepare.cmd` (cmd) from the repository folder. `check.py` looks in `build\` first, then `firmware\`. |
| StadiaBurn shows **Normal mode** | Not in SDP mode: redo step 2 (Options while plugging in, then Options + Assistant + A + Y). |
| StadiaBurn shows **SDP mode, but the driver is HIDClass** | Click **Install USB driver**, accept UAC, unplug/replug the controller (re-enter SDP if needed). |
| StadiaBurn shows **already fused** | Skip step 3 and continue with step 4. |
| Power loss or unplug during the burn | The burn is the riskiest moment. Reconnect in SDP mode and check the product string: `FR Blank RT Family` means the fuse is set, `SP Blank RT Family` means it is not. |
| Device Manager still shows `SP Blank` after the burn | Windows cached the name. Use **Clean name cache** in StadiaBurn (admin) or trust the live product string. |
| `NoBackendError` | Repeat the [session setup](#set-up-your-terminal-window). Make sure `libusb-1.0.dll` is in the current folder (`dir libusb-1.0.dll` in cmd, `Test-Path .\libusb-1.0.dll` in PowerShell) and Python is 64-bit. |
| `.\prepare.cmd` fails in cmd | Check that you are in the cloned repository folder (`cd /d %USERPROFILE%\stadia-controller-guide`) and cloned the latest `main`. Or run `powershell -ExecutionPolicy Bypass -File prepare.ps1` directly. |
| PowerShell / cmd cannot find `python` | Install 64-bit Python 3.11 with "Add python.exe to PATH" ticked, then open a new terminal window. |
| No matching device or access denied | Close other controller tools. Check the cable, current USB ID and WinUSB binding. Use a direct USB port when starting over before the write. |
| Still at `18D1:946B` | Release Options, then press all four buttons together. |
| Disconnected after loading RAM only | Restart at step 2. Skip any WinUSB installation already complete for that ID. |
| Write started but no `Done!` | Keep power connected. Save the last message and USB ID. Avoid repeated writes. Consult the [mod maintainer](https://github.com/kleinerluki/stadia-xbox-v4-mod/issues) before recovery. |
| Two gamepads, or stale Bluetooth pairing | Disconnect one transport. Remove the old pairing on the host, then pair again. |
| Battery colour check does nothing | Only the v4.5 images have the battery readout. Confirm the flashed image with `check.py` (it prints the firmware SHA-256) — an older v4.4/v4.3 image will not show it. |
| Tesla: buttons stop working after an auto-reconnect | Flash the Tesla preset (`v2.3-xbox-v4.5-tesla-mod.bin`, or `--keep-service-changed`). It keeps the GATT Service Changed indication enabled, which Tesla needs. |
| Android TV 12 / Android TV loses buttons after a reconnect | Make sure the default v4.5 image is flashed (Suppress GATT Service Changed ON). v4.3 and older did not have this fix. |
| Auto-reconnect fails after waking the controller | Use the v4.5 default image (Connect-Only ADV fix ON). Rebuild with `--no-connect-only-adv` only if a host needs the old advertising behaviour. |
| Stick drift after flashing | The prebuilt images keep the stock deadzones, so drift should match stock. If you built with tighter values (the patcher's 6% default or `--stick-dz`), raise it again — e.g. `--stick-dz 7.5`, or rebuild with `patch_stock_dz.py` — see [Custom deadzones](#optional--custom-deadzones). |

## What's in this repository

| Path | What it is |
| --- | --- |
| [`README.md`](README.md) | this guide |
| [`RESET-AND-PAIRING.md`](RESET-AND-PAIRING.md) | original reset, pairing, recovery and input-test guide |
| [`stadia-mod.bat`](stadia-mod.bat) | interactive wizard: runs the whole walkthrough with prompts and controller state checks |
| [`firmware/v2.3-xbox-v4.5-mod.bin`](firmware/v2.3-xbox-v4.5-mod.bin) | ready-to-flash v4.5 firmware, default build |
| [`firmware/v2.3-xbox-v4.5-tesla-mod.bin`](firmware/v2.3-xbox-v4.5-tesla-mod.bin) | ready-to-flash v4.5 firmware, Tesla preset |
| [`firmware/v2.3-final.bin`](firmware/v2.3-final.bin) | unmodified v2.3 base image (custom builds) |
| [`firmware/LICENSE-v2.3.txt`](firmware/LICENSE-v2.3.txt) | non-commercial license of the base firmware |
| [`patcher/patch_v23.py`](patcher/patch_v23.py) | upstream patcher for custom builds |
| [`patcher/patch_stock_dz.py`](patcher/patch_stock_dz.py) | wrapper that builds v4.5 with stock deadzones (used for the prebuilt images) |
| [`patcher/LICENSE`](patcher/LICENSE) | MIT license of the patcher |
| [`prepare.ps1`](prepare.ps1) | verifies both firmware images, downloads the flasher, sets up PyUSB |
| [`prepare.cmd`](prepare.cmd) | tiny cmd.exe wrapper that runs `prepare.ps1` |
| [`check.py`](check.py) | read-only USB checks (`status`, `sdp`, `loader`) |
| [`SHA256SUMS.txt`](SHA256SUMS.txt) | all SHA-256 checksums |
| [`NOTICE.md`](NOTICE.md) | credits and third-party licenses |
| [`images/`](images/) | controller illustrations |

The release assets (`StadiaBurn.exe`, `StadiaFlashTool.zip`, `StadiaModFlasher-Windows-x64.zip`, `patcher.zip`) are the compiled and third-party tools and are not committed to Git. Download them from the [releases page](https://github.com/danzig666/stadia-controller-guide/releases/latest).

## Sources and credits

- [wxl0055 · Stadia Xbox Controller Firmware v2.3](https://github.com/wxl0055/stadia-xbox-controller-firmware) — the base firmware
- [wxl0055 · Stadia Xbox Flasher v1.0.0](https://github.com/wxl0055/stadia-xbox-flasher/releases/tag/v1.0.0) — `StadiaFlashTool.zip` and `stadiatool.py`
- [wxl0055 · Stadia Fuse Tool](https://github.com/wxl0055/stadia-fuse-tool) — original eFuse unlock tool
- [danzig666 · Stadia Fuse Tool, English edition](https://github.com/danzig666/stadia-fuse-tool-en) — `StadiaBurn.exe` used in step 3
- [kleinerluki · Stadia Xbox v4.5 Firmware Mod](https://github.com/kleinerluki/stadia-xbox-v4-mod/tree/4b2fadd852e11d3bf8cd5d6040005a09916e0772) — patcher, GUI flasher, features and flashing notes
- Android 12 / Android TV reconnect fix (PR #1): [@knives69](https://github.com/knives69) · Tesla connect-only advertising fix (Issue #2): [@audioslayer](https://github.com/audioslayer)
- [Thomas Hebb · nxp-sdp-overrun](https://codeberg.org/tchebb/nxp-sdp-overrun) — exploit payload and technique behind the fuse tool
- [GaryOderNichts · Looking into the Stadia Controller](https://garyodernichts.blogspot.com/2023/01/looking-into-stadia-controller.html) — reverse engineering and `stadiatool`
- [Zadig](https://zadig.akeo.ie/) and [PyUSB 1.3.1](https://pypi.org/project/pyusb/1.3.1/)
- [Original Stadia reset and pairing guide](RESET-AND-PAIRING.md) and its controller illustrations

Licenses: firmware — non-commercial ([`firmware/LICENSE-v2.3.txt`](firmware/LICENSE-v2.3.txt)); patcher — MIT ([`patcher/LICENSE`](patcher/LICENSE)); fuse tool — GPL-3.0; the rest as noted in [NOTICE.md](NOTICE.md).

Independent community documentation. No affiliation with Google, Microsoft, Xbox, NXP or the upstream authors.
