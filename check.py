"""Read the USB product string and check the local build. Never writes to USB.

Usage:
  python check.py status [firmware.bin]   list Stadia-family devices visible through WinUSB / libusb
  python check.py sdp [firmware.bin]      require SDP mode (1FC9:0135) with an FR Blank RT Family controller
  python check.py loader [firmware.bin]   require the temporary flashloader (15A2:0073)

The firmware defaults to build\\v2.3-xbox-v4.3-mod.bin, then firmware\\v2.3-xbox-v4.3-mod.bin.
Pass a path to check a custom build: it must be the right size, patched, and not the base image.
"""
from pathlib import Path
import hashlib
import sys

import usb.core
import usb.util

IDS = {(0x15A2, 0x0073), (0x18D1, 0x9400), (0x18D1, 0x946B), (0x1FC9, 0x0135)}
FIRMWARE_NAME = "v2.3-xbox-v4.3-mod.bin"
FIRMWARE_SIZE = 1077256
# v4.3 default build (6.0% stick / 2.5% trigger deadzones)
DEFAULT_HASH = "2d4b095bc545b5d5c50d233ce5eabab48a8e5a548ecb086263eebc6568fb550c"
# unpatched wxl0055 v2.3-final.bin
BASE_HASH = "50f9bbc3decbc805a8912b709b20ef839e2ec90b769bdc4c2ec40b1aa01e421e"


def check_firmware(explicit):
    if explicit:
        firmware = Path(explicit)
        if not firmware.is_file():
            sys.exit(f"STOP: firmware file not found: {firmware}")
        custom = True
    else:
        root = Path(__file__).resolve().parent
        candidates = (root / "build" / FIRMWARE_NAME, root / "firmware" / FIRMWARE_NAME)
        firmware = next((p for p in candidates if p.is_file()), None)
        if firmware is None:
            sys.exit(f"STOP: {FIRMWARE_NAME} not found in build\\ or firmware\\. Run prepare.ps1 first.")
        custom = False
    data = firmware.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if len(data) != FIRMWARE_SIZE:
        sys.exit(f"STOP: unexpected firmware size ({len(data)} bytes): {firmware}")
    if digest == BASE_HASH:
        sys.exit("STOP: this is the unpatched v2.3-final.bin, not the v4.3 mod.")
    if not custom and digest != DEFAULT_HASH:
        sys.exit("STOP: unexpected v4.3 firmware hash.")
    print(f"Firmware: {firmware}")
    print(f"Firmware SHA-256: {digest}")
    return digest


def find_devices():
    return [d for d in usb.core.find(find_all=True) if (d.idVendor, d.idProduct) in IDS]


def product_of(dev):
    try:
        return (dev.product or "").strip()
    except (usb.core.USBError, ValueError):
        return ""


def check(stage, firmware):
    check_firmware(firmware)
    devices = find_devices()
    if stage == "status":
        if not devices:
            print("No Stadia-family USB device is visible through WinUSB / libusb right now.")
            print("(An SDP device still on the stock HID driver is only visible to StadiaBurn.exe and Device Manager.)")
        for dev in devices:
            print(f"{dev.idVendor:04X}:{dev.idProduct:04X} {product_of(dev)}")
            usb.util.dispose_resources(dev)
        return
    if len(devices) != 1:
        sys.exit(f"STOP: found {len(devices)} matching USB devices. Connect only the target.")
    dev = devices[0]
    try:
        product = product_of(dev)
        print(f"{dev.idVendor:04X}:{dev.idProduct:04X} {product}")
        dev.get_active_configuration()
        if stage == "sdp":
            if (dev.idVendor, dev.idProduct) != (0x1FC9, 0x0135):
                sys.exit("STOP: not in SDP mode (expected 1FC9:0135).")
            if product == "SP Blank RT Family":
                sys.exit("STOP: controller is locked (SP Blank RT Family). Run the eFuse unlock in step 3 first.")
            if product != "FR Blank RT Family":
                sys.exit("STOP: FR status not confirmed.")
        elif (dev.idVendor, dev.idProduct) != (0x15A2, 0x0073):
            sys.exit("STOP: flashloader not detected.")
        print("Check passed.")
    finally:
        usb.util.dispose_resources(dev)


if __name__ == "__main__":
    args = sys.argv[1:]
    if not args or args[0] not in ("status", "sdp", "loader"):
        sys.exit("Expected: status, sdp or loader (optionally followed by a firmware path)")
    check(args[0], args[1] if len(args) > 1 else None)
