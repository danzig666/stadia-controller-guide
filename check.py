"""Read the USB product string and check the local build. Never write to USB."""
from pathlib import Path
import hashlib
import sys
import usb.core
import usb.util

IDS = {(0x15A2, 0x0073), (0x18D1, 0x9400), (0x18D1, 0x946B), (0x1FC9, 0x0135)}
EXPECTED = "2d4b095bc545b5d5c50d233ce5eabab48a8e5a548ecb086263eebc6568fb550c"


def check(stage):
    firmware = Path(__file__).resolve().parent / "build" / "v2.3-xbox-v4.3-mod.bin"
    if hashlib.sha256(firmware.read_bytes()).hexdigest() != EXPECTED:
        sys.exit("STOP: unexpected v4.3 firmware hash.")
    devices = [d for d in usb.core.find(find_all=True) if (d.idVendor, d.idProduct) in IDS]
    if len(devices) != 1:
        sys.exit(f"STOP: found {len(devices)} matching USB devices. Connect only the target.")
    dev = devices[0]
    try:
        product = (dev.product or "").strip()
        print(f"{dev.idVendor:04X}:{dev.idProduct:04X} {product}")
        dev.get_active_configuration()
        if stage == "sdp":
            if (dev.idVendor, dev.idProduct) != (0x1FC9, 0x0135) or product != "FR Blank RT Family":
                sys.exit("STOP: FR status not confirmed.")
        elif (dev.idVendor, dev.idProduct) != (0x15A2, 0x0073):
            sys.exit("STOP: flashloader not detected.")
        print("Check passed.")
    finally:
        usb.util.dispose_resources(dev)


if __name__ == "__main__":
    if sys.argv[1:] not in (["sdp"], ["loader"]):
        sys.exit("Expected sdp or loader")
    check(sys.argv[1])
