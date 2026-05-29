#!/usr/bin/env python3
"""
ExploreOS Build Verification Script
Checks that the OS image is structurally correct.
"""

import sys

def verify():
    errors = []

    # 1. Check boot.bin exists and size
    try:
        with open('boot.bin', 'rb') as f:
            boot = f.read()
    except FileNotFoundError:
        print("FAIL: boot.bin not found. Run build first.")
        sys.exit(1)

    if len(boot) != 512:
        errors.append(f"boot.bin size is {len(boot)}, expected 512 bytes")

    if boot[510:512] != b'\x55\xAA':
        sig = boot[510:512].hex()
        errors.append(f"Boot signature is 0x{sig}, expected 0x55AA")

    # 2. Check kernel.bin exists
    try:
        with open('kernel.bin', 'rb') as f:
            kernel = f.read()
    except FileNotFoundError:
        errors.append("kernel.bin not found. Run build first.")
        sys.exit(1)

    # 3. Check exploreos.img exists and is 1.44MB
    try:
        with open('exploreos.img', 'rb') as f:
            img = f.read()
        if len(img) != 1474560:
            errors.append(f"exploreos.img size is {len(img)}, expected 1474560 bytes (1.44MB floppy)")
        # Check first 512 bytes match boot.bin
        if img[:512] != boot:
            errors.append("exploreos.img first 512 bytes do not match boot.bin")
        # Check kernel is at offset 512
        if img[512:512+len(kernel)] != kernel:
            errors.append("exploreos.img kernel section does not match kernel.bin")
    except FileNotFoundError:
        errors.append("exploreos.img not found. Run build first.")

    # 4. Check strings across the whole image
    text = img.decode('ascii', errors='ignore')
    required_strings = [
        ('ExploreOS', 'OS title'),
        ('Hello World', 'hello message'),
        ('Welcome to ExploreOS', 'welcome message'),
    ]
    for s, desc in required_strings:
        if s not in text:
            errors.append(f"Missing {desc}: '{s}'")

    # Report
    if errors:
        print("Verification FAILED:")
        for e in errors:
            print(f"  - {e}")
        sys.exit(1)
    else:
        print("Verification PASSED!")
        print(f"  - boot.bin:   {len(boot)} bytes, signature 0x55AA OK")
        print(f"  - kernel.bin: {len(kernel)} bytes")
        print(f"  - exploreos.img: {len(img)} bytes (1.44MB floppy)")
        print(f"  - All required strings found")
        print("\nYou can now run the OS with:")
        print("  - QEMU:      bash run.sh")
        print("  - Online:    https://copy.sh/v86/ (upload exploreos.img)")

if __name__ == '__main__':
    verify()
