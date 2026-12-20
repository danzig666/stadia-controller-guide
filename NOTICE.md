# Credits, third-party components and licenses

Everything in this repository builds on other people's work. All credit belongs to them.
This project is an independent community guide and has no affiliation with Google, Microsoft,
Xbox, NXP or the upstream authors.

## Firmware images (`firmware/`)

- **`v2.3-final.bin`** - Stadia Xbox Controller Firmware v2.3 by **xuelingwang (wxl0055)**:
  <https://github.com/wxl0055/stadia-xbox-controller-firmware> (pinned revision `8730b7604da0ca3e2822189e3e5f4c11dbbd3a05`).
  License: **non-commercial** - see [`firmware/LICENSE-v2.3.txt`](firmware/LICENSE-v2.3.txt).
  Personal, non-commercial research and study use only; commercial use, resale or commercial
  redistribution requires the copyright holder's written permission.
- **`v2.3-xbox-v4.4-mod.bin`** - the default v4.4 build with the stock deadzones restored
  (Connect-Only ADV fix ON, Suppress GATT Service Changed ON; 12.5% stick / 10.0% trigger / 5.0% outer
  deadzones). The firmware it contains stays under the same non-commercial license. It is
  reproducible byte-for-byte with this guide's wrapper:
  `python patcher/patch_stock_dz.py firmware/v2.3-final.bin out.bin` produces
  SHA-256 `ab8f626cc4ada54f738aab232cdb1f0be6bd0d1e25e5070b7122557beac41491`.
- **`v2.3-xbox-v4.4-tesla-mod.bin`** - the v4.4 Tesla preset with stock deadzones (GATT Service
  Changed kept enabled): `python patcher/patch_stock_dz.py firmware/v2.3-final.bin out.bin --keep-service-changed`
  produces SHA-256 `0878509cfc5ac45f1db8e9b2e0aa2a652a3c4b099b9bace409da9a8ad8666ab4`.

## Patcher (`patcher/`)

- **`patch_v23.py`** (and the optional `patcher.zip` release asset) - Stadia Xbox v4.4 Firmware Mod
  Patcher by **kleinerluki** (built collaboratively with Antigravity, with community contributions:
  `@knives69`, PR #1, Android 12 / Android TV reconnect fix; `@audioslayer`, Issue #2, Tesla /
  strict-host connect-only advertising fix):
  <https://github.com/kleinerluki/stadia-xbox-v4-mod> (pinned revision
  `46359432b08c4915db35cb5079d05335fda33dcd`, tag `v4.4.0`).
  License: **MIT** - see [`patcher/LICENSE`](patcher/LICENSE).
- **`patch_stock_dz.py`** - this guide's wrapper around `patch_v23.py` (MIT, written by danzig666):
  runs the upstream patcher with the stock stick/trigger deadzones and restores the two outer
  deadzone values that `patch_v23.py` always tightens, producing the prebuilt images in `firmware/`.

## Windows tools (release assets)

- **`StadiaBurn.exe`** - Stadia Controller Fuse Tool, English edition by **danzig666**:
  <https://github.com/danzig666/stadia-fuse-tool-en> (release `v1.0.0`), license **GPL-3.0**.
  Upstream tool by **wxl0055**: <https://github.com/wxl0055/stadia-fuse-tool>; exploit payload and
  technique from **nxp-sdp-overrun** by Thomas Hebb (GPL-3.0);
  libwdi-generated WinUSB driver package by Pete Batard (LGPL-3.0); libusb-1.0 (LGPL-2.1).
  Burns the `FIELD_RETURN` eFuse, which is irreversible.
- **`StadiaFlashTool.zip`** - Stadia Xbox Flasher `v1.0.0` by **wxl0055**:
  <https://github.com/wxl0055/stadia-xbox-flasher/releases/tag/v1.0.0> (unmodified copy of the
  upstream release asset). It bundles `stadiatool.py`, which derives from GaryOderNichts'
  `stadiatool` (<https://garyodernichts.blogspot.com/2023/01/looking-into-stadia-controller.html>),
  plus a Python runtime and libusb. The GUI is in Chinese and only accepts the unmodified
  `v2.3-final.bin` hash, so this guide drives `stadiatool.py` from PowerShell instead.
- **`StadiaModFlasher-Windows-x64.zip`** - the optional bilingual (DE/EN) Windows GUI flasher from
  the `v4.4.0` upstream release of **kleinerluki/stadia-xbox-v4-mod**
  (<https://github.com/kleinerluki/stadia-xbox-v4-mod/releases/tag/v4.4.0>); an unmodified copy of
  the upstream release asset. It contains the patcher and flashing tool but no firmware.

## Illustrations (`images/`)

Original simplified front-view SVG drawings made for this guide. The mint rings mark the buttons
to press.

## Helper scripts

`prepare.ps1`, `prepare.cmd` (a tiny cmd.exe wrapper for `prepare.ps1`), `check.py` and the README
text in this repository are provided as-is, without warranty. Flashing custom firmware and burning
fuses are done at your own risk.
