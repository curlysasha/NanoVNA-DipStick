#!/usr/bin/env python3
"""Собирает zip-набор для Windows: установщик, прошивка и dfu-util.

  python make_kit.py <папка с dfu-util.exe, libusb-1.0.dll, dfu-util-COPYING.txt> <прошивка .bin> <выход .zip> [zadig.exe]

dfu-util брать без изменений из официального dfu-util-0.11-binaries.tar.xz (win64),
SHA-256 архива 6450de30a7dcd8d8c1273f43f0b153f054fd24d85f7f38296b1ad8edbd2ddb25.
"""
import os
import sys
import zipfile

KIT = os.path.dirname(os.path.abspath(__file__))
TOP = 'DipStick-Lite-RU-Windows'


def main():
    dfu_dir, fw, out = sys.argv[1], sys.argv[2], sys.argv[3]
    files = [
        (os.path.join(KIT, 'install.bat'), 'install.bat'),
        (os.path.join(KIT, 'restore.bat'), 'restore.bat'),
        (os.path.join(KIT, 'README.txt'), 'README.txt'),
        (fw, os.path.basename(fw)),
    ]
    for name in ('common.ps1', 'install.ps1', 'restore.ps1'):
        files.append((os.path.join(KIT, 'tools', name), 'tools/' + name))
    for name in ('dfu-util.exe', 'libusb-1.0.dll', 'dfu-util-COPYING.txt'):
        files.append((os.path.join(dfu_dir, name), 'tools/' + name))
    if len(sys.argv) > 4:                       # Zadig (zadig-2.9.exe, signed by Akeo Consulting)
        files.append((sys.argv[4], 'tools/zadig.exe'))
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for src, arc in files:
            z.write(src, f'{TOP}/{arc}')
        z.writestr(f'{TOP}/backup/', '')          # бэкапы будут здесь
    print(f'{out}: {len(files)} files, {os.path.getsize(out)} bytes')


if __name__ == '__main__':
    main()
