#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Check standalone FFmpeg tools and redistribution files before APK packaging."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shlex
import subprocess

ABIS = {
    'arm64-v8a': ('ELF64', 'AArch64', 'aarch64-linux-android'),
    'armeabi-v7a': ('ELF32', 'ARM', 'armv7a-linux-androideabi'),
    'x86_64': ('ELF64', 'Advanced Micro Devices X86-64', 'x86_64-linux-android'),
}
API = 24
NDK = '28.2.13676358'
PAGE_SIZE = 16384
SYSTEM_LIBRARIES = {'libc.so', 'libdl.so', 'libm.so'}
TOOLS = {'bin/ffmpeg', 'bin/ffprobe'}
RECIPE = Path(__file__).resolve().parent


def verify_elf(path, elf_class, machine, config, readelf):
    info = subprocess.check_output(
        [readelf, '-hldW', '--hex-dump=.note.android.ident', path],
        env={**os.environ, 'LC_ALL': 'C'}, text=True,
    )
    for name, value in {'Class': elf_class, 'Machine': machine, 'Type': r'DYN\b.*'}.items():
        if not re.search(rf'^\s*{name}:\s+{value}\s*$', info, re.MULTILINE):
            raise ValueError(f'{path}: unexpected ELF {name.lower()}')
    linker = '/system/bin/linker64' if elf_class == 'ELF64' else '/system/bin/linker'
    if f'Requesting program interpreter: {linker}]' not in info or not re.search(r'\(FLAGS_1\).*\bPIE\b', info):
        raise ValueError(f'{path}: expected an Android PIE executable')
    needed = set(re.findall(r'\(NEEDED\).*\[([^]]+)\]', info))
    if 'libc.so' not in needed or needed - SYSTEM_LIBRARIES or re.search(r'\b(?:RPATH|RUNPATH|TEXTREL)\b', info):
        raise ValueError(f'{path}: unexpected ELF dynamic dependencies: {sorted(needed)}')
    loads = re.findall(r'^\s*LOAD\s+(0x[0-9a-f]+)\s+(0x[0-9a-f]+).*?(0x[0-9a-f]+)\s*$', info, re.MULTILINE | re.IGNORECASE)
    if not loads or any(int(align, 16) < PAGE_SIZE or (int(offset, 16) - int(address, 16)) % PAGE_SIZE
                        for offset, address, align in loads):
        raise ValueError(f'{path}: ELF segments require {PAGE_SIZE}-byte alignment')
    # .note.android.ident holds the API word and NDK release/build strings from the linker's CRT.
    note = re.findall(r'^\s*0x[0-9a-f]+ ((?:[0-9a-f]{8} ?){1,4})', info, re.MULTILINE)
    ident = bytes.fromhex(' '.join(note))
    if ident[12:20] != b'Android\0' or int.from_bytes(ident[20:24], 'little') != API or NDK.rsplit('.', 1)[-1].encode() not in ident[24:]:
        raise ValueError(f'{path}: expected Android API {API} and NDK {NDK} ELF note')
    if config not in path.read_bytes() or not path.stat().st_mode & 0o111:
        raise ValueError(f'{path}: executable mode or embedded build configuration mismatch')


def verify(abi, root, readelf):
    elf_class, machine, compiler = ABIS[abi]
    version = (RECIPE / 'VERSION').read_text().strip()
    notices = {f'licenses/{path.name}': path for path in (
        *(RECIPE / 'licenses').glob('*'), *(RECIPE / 'redistribution/android').glob('*.txt'),
        RECIPE / 'redistribution/IJG.txt',
    )}
    paths = TOOLS | notices.keys() | {'SOURCE.txt', 'buildconf.txt', 'toolchain.txt'}
    actual = {}
    for path in root.rglob('*'):
        if path.is_symlink() or not (path.is_file() or path.is_dir()):
            raise ValueError(f'Unexpected FFmpeg payload entry: {path}')
        if path.is_file():
            actual[path.relative_to(root).as_posix()] = hashlib.sha256(path.read_bytes()).hexdigest()
    if actual.keys() != paths | {'SHA256SUMS'}:
        raise ValueError('FFmpeg payload files do not match the redistribution recipe')
    sums = (root / 'SHA256SUMS').read_text().splitlines()
    if sorted(sums) != sorted(f'{actual[name]}  {name}' for name in paths):
        raise ValueError('FFmpeg payload checksum mismatch')
    for name, recipe_file in {**notices, 'SOURCE.txt': RECIPE / 'SOURCE.txt'}.items():
        if actual[name] != hashlib.sha256(recipe_file.read_bytes()).hexdigest():
            raise ValueError(f'{name}: differs from the redistribution recipe')
    config = (root / 'buildconf.txt').read_bytes().strip()
    flags = set(shlex.split(config.decode('utf-8')))
    required = {'--target-os=android', f'--cc={compiler}{API}-clang', f'--extra-version={version.split("-", 1)[1]}',
                '--enable-gpl', '--enable-version3', '--disable-shared', '--enable-static', '--enable-libx264',
                '--enable-libmp3lame', '--enable-libopus', '--enable-libvorbis', '--enable-zlib'}
    if required - flags or '--enable-nonfree' in flags:
        raise ValueError('Unexpected Android FFmpeg build configuration')
    toolchain = (root / 'toolchain.txt').read_text().splitlines()
    if not {f'Target: android-{abi}', f'Pkg.Revision = {NDK}', f'Android API: {API}'}.issubset(toolchain):
        raise ValueError('Unexpected Android FFmpeg toolchain record')
    for name in sorted(TOOLS):
        verify_elf(root / name, elf_class, machine, config, readelf)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('abi', choices=ABIS)
    parser.add_argument('directory', type=Path)
    parser.add_argument('--readelf', default='readelf')
    args = parser.parse_args()
    try:
        verify(args.abi, args.directory, args.readelf)
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        parser.exit(1, f'{error}\n')
    print(f'{args.abi}: checksums, source and licenses, API {API}, 16 KiB Android PIE and system-only dependencies passed')


if __name__ == '__main__':
    main()
