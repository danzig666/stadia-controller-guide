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
- **`v2.3-xbox-v4.4-mod.bin`** - the default v4.4 build produced by applying the v4.4 patcher to that
  base image (Connect-Only ADV fix ON, Suppress GATT Service Changed ON). The firmware it contains
  stays under the same non-commercial license. It is reproducible byte-for-byte:
  `python patcher/patch_v23.py firmware/v2.3-final.bin out.bin` with default settings produces
  SHA-256 `20212cf99cab906df7a1d038999bf180c568cfddc35022afca1406da09fa3c98`.
- **`v2.3-xbox-v4.4-tesla-mod.bin`** - the v4.4 Tesla preset (GATT Service Changed kept enabled):
  `python patcher/patch_v23.py firmware/v2.3-final.bin out.bin --keep-service-changed` produces
  SHA-256 `84d88dd73136c961c5d34e9b776297f702baf7d131b33b39464369ce30c8d17f`.

## Patcher (`patcher/`)

- **`patch_v23.py`** (and the optional `patcher.zip` release asset) - Stadia Xbox v4.4 Firmware Mod
  Patcher by **kleinerluki** (built collaboratively with Antigravity, with community contributions:
  `@knives69`, PR #1, Android 12 / Android TV reconnect fix; `@audioslayer`, Issue #2, Tesla /
  strict-host connect-only advertising fix):
  <https://github.com/kleinerluki/stadia-xbox-v4-mod> (pinned revision
  `46359432b08c4915db35cb5079d05335fda33dcd`, tag `v4.4.0`).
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
