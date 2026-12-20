"""Read the USB product string and check the local build. Never writes to USB.

Usage:
  python check.py status [firmware.bin]   list Stadia-family devices visible through WinUSB / libusb
  python check.py sdp [firmware.bin]      require SDP mode (1FC9:0135) with an FR Blank RT Family controller
  python check.py loader [firmware.bin]   require the temporary flashloader (15A2:0073)

The firmware defaults to build\\v2.3-xbox-v4.5-mod.bin, then firmware\\v2.3-xbox-v4.5-mod.bin.
Pass a path to check another build (e.g. v2.3-xbox-v4.5-tesla-mod.bin or a custom deadzone
build): it must be the right size, patched, and not the unpatched base image.
The prebuilt images are also verified to keep the stock deadzone values.
"""
from pathlib import Path
import hashlib
import struct
import sys

import usb.core
import usb.util

IDS = {(0x15A2, 0x0073), (0x18D1, 0x9400), (0x18D1, 0x946B), (0x1FC9, 0x0135)}
FIRMWARE_SIZE = 1077256
# v4.5 stock-deadzone build (12.5% stick / 10.0% trigger; Connect-Only ADV ON, Suppress Service Changed ON)
DEFAULT_NAME = "v2.3-xbox-v4.5-mod.bin"
DEFAULT_HASH = "13ab380f9d6875fc3a25cf63bd6f7aef638af71abebcda61fa652a16744af841"
# v4.5 Tesla preset, stock deadzones (--keep-service-changed)
TESLA_NAME = "v2.3-xbox-v4.5-tesla-mod.bin"
TESLA_HASH = "5196d3cf85c3730f560c8f229da547837ff7896ba10fc490dd64adae6ef24dbb"
# unpatched wxl0055 v2.3-final.bin
BASE_HASH = "50f9bbc3decbc805a8912b709b20ef839e2ec90b769bdc4c2ec40b1aa01e421e"
KNOWN = {DEFAULT_NAME: DEFAULT_HASH, TESLA_NAME: TESLA_HASH}
# KVS deadzone values kept at stock in the prebuilt images (file offset -> milli-percent)
STOCK_DEADZONES = {
    0x0C40A8: 12500,  # JoyMidDzMilli: inner stick deadzone, 12.5%
    0x0C40C8: 5000,   # JoyEndDzMilli: outer stick deadzone, 5.0%
    0x0C3FE8: 10000,  # TrRestDzMilli: trigger rest deadzone, 10.0%
    0x0C4008: 5000,   # TrPullDzMilli: trigger full-pull deadzone, 5.0%
}


def check_firmware(explicit):
    if explicit:
        firmware = Path(explicit)
        if not firmware.is_file():
            sys.exit(f"STOP: firmware file not found: {firmware}")
    else:
        root = Path(__file__).resolve().parent
        candidates = [root / "build" / name for name in KNOWN]
        candidates += [root / "firmware" / name for name in KNOWN]
        firmware = next((p for p in candidates if p.is_file()), None)
        if firmware is None:
            sys.exit(f"STOP: {DEFAULT_NAME} not found in build\\ or firmware\\. Run prepare.ps1 first.")
    data = firmware.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if len(data) != FIRMWARE_SIZE:
        sys.exit(f"STOP: unexpected firmware size ({len(data)} bytes): {firmware}")
    if digest == BASE_HASH:
        sys.exit("STOP: this is the unpatched v2.3-final.bin, not the v4.5 mod.")
    expected = KNOWN.get(firmware.name)
    if expected is not None and digest != expected:
        sys.exit(f"STOP: unexpected hash for {firmware.name}.")
    if expected is not None:
        for offset, milli in STOCK_DEADZONES.items():
            value = struct.unpack("<I", data[offset:offset + 4])[0]
            if value != milli:
                sys.exit(f"STOP: {firmware.name} changes a deadzone "
                         f"(0x{offset:06x} = {value / 1000:.1f}%, stock {milli / 1000:.1f}%).")
    print(f"Firmware: {firmware}")
    print(f"Firmware SHA-256: {digest}")
    if expected is not None:
        print("Deadzones: stock (12.5% stick / 10.0% trigger)")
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
