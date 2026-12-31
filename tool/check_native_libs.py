#!/usr/bin/env python3
"""Fails when a native library in an AAB or APK does not support 16 KB pages.

Google Play requires this for devices with a 64-bit processor.
"""
import struct
import sys
import zipfile

PAGE = 16 * 1024
bad = []
count = 0
with zipfile.ZipFile(sys.argv[1]) as archive:
    for name in archive.namelist():
        if not name.endswith(".so") or not ("arm64-v8a" in name or "x86_64" in name):
            continue
        data = archive.read(name)
        count += 1
        offset, = struct.unpack_from("<Q", data, 32)
        size, number = struct.unpack_from("<HH", data, 54)
        for i in range(number):
            header = offset + i * size
            kind, = struct.unpack_from("<I", data, header)
            align, = struct.unpack_from("<Q", data, header + 48)
            if kind == 1 and align < PAGE:  # PT_LOAD
                bad.append(f"{name}: aligned to {align}")
                break
if bad or not count:
    sys.exit("\n".join(bad) or "no 64-bit libraries found")
print(f"{count} native libraries support 16 KB pages")
