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
- **`v2.3-xbox-v4.3-mod.bin`** - the default build produced by applying the v4.3 patcher to that
  base image. The firmware it contains stays under the same non-commercial license.
  It is reproducible byte-for-byte:
  `python patcher/patch_v23.py firmware/v2.3-final.bin out.bin` with default settings produces
  SHA-256 `2d4b095bc545b5d5c50d233ce5eabab48a8e5a548ecb086263eebc6568fb550c`.

## Patcher (`patcher/`)

- **`patch_v23.py`** (and the optional `patcher.zip` release asset) - Stadia Xbox v4.3 Firmware Mod
  Patcher by **kleinerluki** (built collaboratively with Antigravity):
  <https://github.com/kleinerluki/stadia-xbox-v4-mod> (pinned revision `f6f90bddbc07ea3fe8889ced03c2355a4122d1bd`).
  License: **MIT** - see [`patcher/LICENSE`](patcher/LICENSE).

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

## Illustrations (`images/`)

Original simplified front-view SVG drawings made for this guide. The mint rings mark the buttons
to press.

## Helper scripts

`prepare.ps1`, `check.py` and the README text in this repository are provided as-is, without
warranty. Flashing custom firmware and burning fuses are done at your own risk.
