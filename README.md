# Stadia Controller • Xbox firmware on Windows

Turn an **already FR-unlocked Google Stadia Controller** into a wired XInput gamepad with the v4.3 community mod. This walkthrough covers Windows 10/11 x64, from downloading the files to checking your first button press.

**Just trying to reconnect a regular Stadia controller?** Start with the [original reset, pairing and recovery guide](RESET-AND-PAIRING.md). You can do that without flashing anything.

[Before you start](#before-you-start) · [Prepare](#1-prepare-the-files) · [Connect](#2-enter-usb-service-mode) · [Drivers](#3-check-the-first-driver-and-fr-status) · [Write](#5-write-v43) · [Test](#6-test-the-controller) · [Troubleshooting](#troubleshooting)

## Before you start

**What worked here.** After a successful write and reboot, Windows reported `045E:02B2`, named the wired device **Xbox 360 Controller for Windows**, and returned a connected XInput slot. This was one controller. Bluetooth, TV compatibility, vibration, headset audio and the LED effects below are upstream claims that still need hands-on testing.

> [!WARNING]
> Flashing replaces the controller's application firmware. An interrupted write or wrong image can leave it unusable. This walkthrough makes no backup. Have a recovery plan before continuing. A factory reset won't restore the previous firmware.
>
> The prerequisite FR hardware change is permanent. Google's Bluetooth conversion alone doesn't establish FR status. This guide checks for FR and stops on locked or unidentified devices. It includes no unlock procedure.

### What's the catch?

- **Xbox console support is unconfirmed.** The wired Windows name and Bluetooth name differ. Neither proves console compatibility.
- **The mod changes sensitivity.** Center deadzone drops from 12.5% to 6% and resting trigger deadzone from 10% to 2.5%. Worn sticks may drift. Check them before playing.
- **Audio uses USB.** The authors report 3.5 mm headset support and 1000 Hz polling over USB. Bluetooth rumble depends on the host. The Samsung TV fix was developed for Tizen 8.
- **Personal, non-commercial research and study only.** Read the [base firmware license](https://github.com/wxl0055/stadia-xbox-controller-firmware/blob/8730b7604da0ca3e2822189e3e5f4c11dbbd3a05/LICENSE-v2.3) before downloading. The patcher's MIT license applies to the patcher. This repository distributes no firmware, drivers or flashing binaries.

### What you'll need

A charged controller, a USB-C **data** cable, a stable USB port, Windows administrator access for drivers, [64-bit Python 3.11](https://www.python.org/downloads/windows/) on PATH, [Git for Windows](https://github.com/git-for-windows/git/releases/latest) and [Zadig](https://zadig.akeo.ie/). Disconnect other Stadia controllers and similar NXP devices. Keep the computer awake and connected to power. Close other flashing tools.

## 1. Prepare the files

Open a normal PowerShell window. Run each block in order. Copy only the commands. If PowerShell shows `>>` while waiting for more input, press **Ctrl+C** and paste the complete block again.

```powershell
Set-Location $HOME
git clone https://github.com/danzig666/stadia-controller-guide.git
Set-Location .\stadia-controller-guide
python --version
```

Review [prepare.ps1](prepare.ps1) first. It downloads the pinned base image, patcher and flasher from their authors, checks SHA-256 before use, builds the default mod, extracts the flasher and installs PyUSB 1.3.1 in a local virtual environment. It never accesses the controller. Checksums identify the expected files. They cannot establish that third-party code is safe.

```powershell
.\prepare.ps1
```

Wait for **Prepared and verified**. Stop on any error. The output is `build\v2.3-xbox-v4.3-mod.bin`, 1,077,256 bytes. The [v4.3 author](https://github.com/kleinerluki/stadia-xbox-v4-mod/tree/f6f90bddbc07ea3fe8889ced03c2355a4122d1bd) publishes this default SHA-256:

```text
2d4b095bc545b5d5c50d233ce5eabab48a8e5a548ecb086263eebc6568fb550c
```

### Set up this PowerShell window

Run this block now and again if you open a new window. It assumes the clone location above. The PATH change lasts only for this session. Keep this window open through step 5.

```powershell
$repo = Join-Path $HOME 'stadia-controller-guide'
$build = Join-Path $repo 'build'
$py = Join-Path $build 'venv\Scripts\python.exe'
$fw = Join-Path $build 'v2.3-xbox-v4.3-mod.bin'
$check = Join-Path $repo 'check.py'
Set-Location -LiteralPath "$build\StadiaFlashTool\_internal\stadiatool" -ErrorAction Stop
$env:Path = "$PWD;$env:Path"
& $py -I -c "import usb.backend.libusb1 as b; print('USB backend ready:', b.get_backend() is not None)"
```

Continue only if you see `USB backend ready: True`. The v1.0.0 graphical flasher accepts the unmodified v2.3 image. The mod author uses the bundled Python tool for the patched image.

## 2. Enter USB service mode

The mint rings mark the buttons to press. **Options** is the narrow three-dot button on the upper left. **Assistant** is the round button with a cluster of dots below it.

![Hold the upper-left Options button while connecting USB-C.](images/options.svg)

1. Unplug the controller. Hold the center Stadia button for about four seconds to power it off.
2. Hold **Options (⋯)** while plugging USB-C into the PC. Wait for Windows to detect the Google bootloader (`18D1:946B`). Release Options. A dark ring is normal.

![Press Options and Assistant on the left together with Y at the top and A at the bottom of the right button diamond.](images/sdp.svg)

3. Press **Options + Assistant + A + Y** simultaneously, then release. Wait for the USB reconnect. The controller should now be in serial download protocol (SDP) mode.

| Stage | USB ID | What to do |
| --- | --- | --- |
| Google bootloader | `18D1:946B` | Press the four-button combination |
| SDP | `1FC9:0135` | Check WinUSB and the live FR name |
| Temporary flashloader | `15A2:0073` | Check WinUSB again |
| Wired Xbox mode | `045E:02B2` | Leave Windows drivers alone and test |

## 3. Check the first driver and FR status

Open [Zadig](https://zadig.akeo.ie/) as administrator. Choose **Options → List All Devices**. Find exactly **`1FC9:0135`**. If the current driver is already WinUSB, close Zadig. Otherwise select **WinUSB** as the target and choose **Install Driver** or **Replace Driver**. Wait for completion.

> [!CAUTION]
> Verify both halves of the USB ID before each driver change. Generic names such as USB Input Device can also refer to a mouse or keyboard. If the ID is missing or ambiguous, stop. Never replace the driver for the normal Xbox device.

Run the [read-only check](check.py). It reads the live USB product string because Device Manager may cache an older name.

```powershell
& $py -I $check sdp
```

- **`1FC9:0135 FR Blank RT Family` and `Check passed.`** Continue.
- **`SP Blank RT Family`**, missing name or any error — stop. The USB ID alone is shared by locked and unlocked controllers.

## 4. Load the temporary flashloader

This step loads code into RAM. It does not write the application firmware. Run only after the FR check succeeds.

```powershell
& $py -I $check sdp
if ($LASTEXITCODE -eq 0) {
    $env:STADIA_HID_STRIP_ID = '0'
    & $py .\stadiatool.py flashloader
}
```

Wait for the device to reconnect. Our run printed `SDP load result: 0x88888888`. The important confirmation is the **new USB ID**.

Repeat the [Zadig procedure](#3-check-the-first-driver-and-fr-status) for **`15A2:0073`** this time. It can appear as `USB COMPOSITE DEVICE` with the HidUsb driver. Windows tracks the two IDs separately. Close Zadig and verify:

```powershell
& $py -I $check loader
```

Look for `15A2:0073` and `Check passed.` Keep the same controller connected. If you unplug it before the write, return to step 2.

## 5. Write v4.3

> [!WARNING]
> This block erases and rewrites the application partition. Run it once, only after steps 1–4 succeed. Do not unplug the controller, close PowerShell, suspend Windows or interrupt the command.

```powershell
& $py -I $check loader
if ($LASTEXITCODE -eq 0) {
    $env:STADIA_HID_STRIP_ID = '1'
    & $py .\stadiatool.py flash_firmware $fw
}
```

The report ID setting changes between stages because the Windows USB backend handles their packets differently. Wait for **Resetting device** and **Done!** followed by a USB reconnect. If the write fails, save the full output and see [Troubleshooting](#troubleshooting).

## 6. Test the controller

**Wired.** Keep USB connected. Run the following in PowerShell. Look for `Xbox 360 Controller for Windows` with status `OK`. Select the controller in Game Controllers, open **Properties → Test**, and move both sticks, press the buttons and squeeze the triggers. Check for movement with the sticks released.

```powershell
Get-PnpDevice -PresentOnly | Where-Object InstanceId -Match 'VID_045E&PID_02B2' |
    Select-Object Status, FriendlyName
joy.cpl
```

**Bluetooth.** After reboot and verification, unplug USB. Turn on the controller, hold **Stadia + Y** until the light pulses orange, then open Windows **Settings → Bluetooth & devices → Add device → Bluetooth**. Choose **Xbox Wireless Controller**. Test again with USB unplugged to avoid duplicate inputs.

![Hold the center Stadia button and Y at the top of the right diamond until the light pulses orange.](images/pair.svg)

### Try the extra buttons

![Assistant is the small round button on the left above the Stadia logo. Capture is its partner on the right.](images/controls.svg)

| Action | Expected behavior in v4.3 |
| --- | --- |
| Tap Assistant briefly | Cycle from white to trigger and rumble effects, then rumble only, then lights off, then white again |
| Hold Assistant | Halve right-stick sensitivity while held. Release to aim normally |
| Press Capture over Bluetooth | Send Xbox Share. Host support varies |

## Troubleshooting

| Symptom | Next step |
| --- | --- |
| PowerShell can't run scripts | Review the script and check `Get-ExecutionPolicy -List`. On a managed PC follow your administrator's policy. |
| Download error, wrong hash or existing build folder | Stop. Check the upstream links and your network. Preserve any previous files by renaming `build` before retrying. Never skip a failed hash check. |
| Missing ZIP or wrong folder | Run `Get-Location`. Start setup from the cloned repository. The archive belongs under `build`. |
| `NoBackendError` | Repeat the [session setup](#set-up-this-powershell-window). Verify `Test-Path .\libusb-1.0.dll` returns True and Python is 64-bit. |
| No matching device or access denied | Close other controller tools. Check the cable, current USB ID and WinUSB binding. Use a direct USB port when starting over before the write. |
| Still at `18D1:946B` | Release Options, then press all four buttons together. |
| Disconnected after loading RAM only | Restart at step 2. Skip any WinUSB installation already complete for that ID. |
| Write started but no `Done!` | Keep power connected. Save the last message and USB ID. Avoid repeated writes. Consult the [mod maintainer](https://github.com/kleinerluki/stadia-xbox-v4-mod/issues) before recovery. |
| Two gamepads, or stale Bluetooth pairing | Disconnect one transport. Remove the old pairing on the host, then pair again. |

## Sources and credits

- [wxl0055 • v2.3 firmware](https://github.com/wxl0055/stadia-xbox-controller-firmware) and [Windows flasher v1.0.0](https://github.com/wxl0055/stadia-xbox-flasher/releases/tag/v1.0.0)
- [kleinerluki • v4.3 patcher, controls and flashing notes](https://github.com/kleinerluki/stadia-xbox-v4-mod/tree/f6f90bddbc07ea3fe8889ced03c2355a4122d1bd)
- [Zadig • Windows USB drivers](https://zadig.akeo.ie/) and [PyUSB](https://pypi.org/project/pyusb/1.3.1/)
- [Original Stadia reset and pairing guide](RESET-AND-PAIRING.md) and its controller illustrations

Independent community documentation. No affiliation with Google, Microsoft or the upstream authors.
