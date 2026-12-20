#!/usr/bin/env python3
"""
Build the v4.4 image with the stock deadzone values.

Runs the upstream patch_v23.py (same folder) with the stock stick/trigger deadzones
(12.5% inner stick, 10% trigger rest) and then restores the two deadzone values the upstream
patcher always tightens (JoyEndDzMilli and TrPullDzMilli, 5.0% each). The finished image keeps
all four stock values, so the feel of the sticks and triggers is unchanged.

Usage:
    python patch_stock_dz.py v2.3-final.bin [output.bin] [--keep-service-changed] [--no-connect-only-adv]

Needs the unmodified wxl0055 v2.3-final.bin (checked by SHA-256 inside patch_v23.py).
"""
import argparse
import hashlib
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from patch_v23 import patch_firmware_bytes  # noqa: E402

STOCK_STICK_DZ = 12.5          # percent, stock inner stick deadzone
STOCK_TRIGGER_DZ = 10.0        # percent, stock trigger rest deadzone
PATCHED_OUTER_DZ_MILLI = 2000  # 2.0%, what patch_v23.py always writes
STOCK_OUTER_DZ_MILLI = 5000    # 5.0%, restored here
OUTER_DZ_OFFSETS = (0x0c40c8, 0x0c4008)  # JoyEndDzMilli (stick outer), TrPullDzMilli (trigger full pull)

# Reference outputs of this script (the prebuilt images in firmware/)
DEFAULT_OUT_SHA256 = "ab8f626cc4ada54f738aab232cdb1f0be6bd0d1e25e5070b7122557beac41491"
TESLA_OUT_SHA256 = "0878509cfc5ac45f1db8e9b2e0aa2a652a3c4b099b9bace409da9a8ad8666ab4"


def build(data, keep_service_changed, connect_only_adv):
    fw, _ = patch_firmware_bytes(
        data,
        stick_dz=STOCK_STICK_DZ,
        trigger_dz=STOCK_TRIGGER_DZ,
        connect_only_adv=connect_only_adv,
        suppress_service_changed=not keep_service_changed,
    )
    fw = bytearray(fw)
    for offset in OUTER_DZ_OFFSETS:
        actual = bytes(fw[offset:offset + 4])
        if actual != struct.pack("<I", PATCHED_OUTER_DZ_MILLI):
            raise RuntimeError(f"Unexpected bytes at 0x{offset:06x}: {actual.hex()}")
        fw[offset:offset + 4] = struct.pack("<I", STOCK_OUTER_DZ_MILLI)
    return bytes(fw)


def main():
    parser = argparse.ArgumentParser(
        description="Patch v2.3-final.bin into a v4.4 image that keeps the stock deadzones."
    )
    parser.add_argument("input", help="Path to unmodified v2.3-final.bin")
    parser.add_argument("output", nargs="?", default="v2.3-xbox-v4.4-mod.bin", help="Output .bin path")
    parser.add_argument("--keep-service-changed", action="store_true",
                        help="Keep GATT Service Changed indications (Tesla preset)")
    parser.add_argument("--no-connect-only-adv", action="store_true",
                        help="Disable the connect-only ADV fix")
    args = parser.parse_args()

    connect_only_adv = not args.no_connect_only_adv
    try:
        out_bytes = build(Path(args.input).read_bytes(), args.keep_service_changed, connect_only_adv)
    except Exception as exc:  # noqa: BLE001
        sys.exit(f"Error: {exc}")

    Path(args.output).write_bytes(out_bytes)
    out_sha = hashlib.sha256(out_bytes).hexdigest()
    print(f"Successfully patched: {args.output} ({len(out_bytes)} bytes)")
    print("  Deadzones              : stock (stick 12.5% / trigger 10.0%, outer 5.0%)")
    print(f"  Connect-only ADV fix   : {'ON' if connect_only_adv else 'OFF'}")
    print(f"  Suppress ServiceChanged: {'OFF (Tesla mode)' if args.keep_service_changed else 'ON (Android TV 12)'}")
    print(f"  Output SHA-256         : {out_sha}")
    if connect_only_adv and not args.keep_service_changed and DEFAULT_OUT_SHA256:
        assert out_sha == DEFAULT_OUT_SHA256, "Default output hash mismatch!"
        print("  Verified bit-exact match with the guide's stock-deadzone image!")
    elif connect_only_adv and args.keep_service_changed and TESLA_OUT_SHA256:
        assert out_sha == TESLA_OUT_SHA256, "Tesla output hash mismatch!"
        print("  Verified bit-exact match with the guide's Tesla preset!")


if __name__ == "__main__":
    main()
