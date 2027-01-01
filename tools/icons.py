#!/usr/bin/env python3
"""Writes the icon files of all synths into <synth>/app/icon/ from the drawings in <synth>/core/icon.blood.

Run it on Linux after ./build.sh, when a drawing changed, and commit the result. It asks each program for
its icon with --icon and packs the pixels for the desktops of Linux (PNG), macOS (icns) and Windows (a compiled resource). That
one is called icon.lib, because Blood gives the linker only libraries; the linker goes by what is inside.
"""
import os
import struct
import subprocess
import tempfile
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SYNTHS = ["synth-80", "juniper", "dexter", "minnow", "sibyl", "junebug", "weasel", "syrinx", "hecate", "terrapin"]
LINUX = [16, 24, 32, 48, 64, 128, 256, 512]
WINDOWS = [16, 20, 24, 32, 40, 48, 64, 256]
# The kinds of pictures in an icns file, and their size in pixels.
MAC = [(b"icp4", 16), (b"icp5", 32), (b"ic11", 32), (b"ic12", 64), (b"ic07", 128), (b"ic13", 256), (b"ic08", 256), (b"ic14", 512), (b"ic09", 512)]


def draw(synth, size):
    """The icon as rows of red, green, blue and opacity."""
    with tempfile.TemporaryDirectory() as folder:
        path = os.path.join(folder, "icon.rgba")
        subprocess.run([os.path.join(ROOT, "build", synth), "--icon", path, "--size", str(size)], check=True)
        with open(path, "rb") as f:
            data = f.read()
    assert len(data) == size * size * 4
    return [data[y * size * 4:(y + 1) * size * 4] for y in range(size)]


def with_margin(synth, size):
    """On a Mac, an icon fills 824 of 1024 parts of its place."""
    inner = round(size * 824 / 1024 / 2) * 2
    gap = (size - inner) // 2
    side = bytes(gap * 4)
    return [bytes(size * 4)] * gap + [side + row + side for row in draw(synth, inner)] + [bytes(size * 4)] * gap


def png(rows):
    """A PNG file. Each row uses the filter that leaves the smallest numbers."""
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    packed, above = bytearray(), bytes(len(rows[0]))
    for row in rows:
        left = bytes(4) + row[:-4]
        tries = [row, bytes((a - b) & 255 for a, b in zip(row, left)), bytes((a - b) & 255 for a, b in zip(row, above)),
                 bytes((a - (b + c) // 2) & 255 for a, b, c in zip(row, left, above))]
        best = min(range(4), key=lambda i: sum(min(v, 256 - v) for v in tries[i]))
        packed += bytes([best]) + tries[best]
        above = row
    head = struct.pack(">IIBBBBB", len(rows[0]) // 4, len(rows), 8, 6, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", head) + chunk(b"IDAT", zlib.compress(bytes(packed), 9)) + chunk(b"IEND", b"")


def icns(pictures):
    body = b"".join(kind + struct.pack(">I", len(data) + 8) + data for kind, data in pictures)
    return b"icns" + struct.pack(">I", len(body) + 8) + body


def bitmap(rows):
    """A picture as Windows wants the small ones: from the foot up, blue first, and an empty mask."""
    size = len(rows)
    pixels = b"".join(bytes(v for i in range(0, len(row), 4) for v in (row[i + 2], row[i + 1], row[i], row[i + 3])) for row in reversed(rows))
    mask = bytes((size + 31) // 32 * 4 * size)
    return struct.pack("<IiiHHIIiiII", 40, size, size * 2, 1, 32, 0, len(pixels) + len(mask), 0, 0, 0, 0) + pixels + mask


def ico(pictures):
    """An icon file: a list of the pictures, and then the pictures."""
    head, at = struct.pack("<HHH", 0, 1, len(pictures)), 6 + 16 * len(pictures)
    for size, data in pictures:
        head += struct.pack("<BBBBHHII", size & 255, size & 255, 0, 0, 1, 32, len(data), at)
        at += len(data)
    return head + b"".join(data for _, data in pictures)


def res(pictures):
    """A compiled resource file: each picture, and the group that names them. The first group is the icon of the program."""
    def entry(kind, number, data):
        head = struct.pack("<HHHHIHHII", 0xFFFF, kind, 0xFFFF, number, 0, 0x1010, 0x409, 0, 0)
        return struct.pack("<II", len(data), len(head) + 8) + head + data + bytes(-len(data) % 4)

    out = struct.pack("<II", 0, 32) + struct.pack("<HHHHIHHII", 0xFFFF, 0, 0xFFFF, 0, 0, 0, 0, 0, 0)
    group = struct.pack("<HHH", 0, 1, len(pictures))
    for i, (size, data) in enumerate(pictures, 1):
        out += entry(3, i, data)
        group += struct.pack("<BBBBHHIH", size & 255, size & 255, 0, 0, 1, 32, len(data), i)
    return out + entry(14, 1, group)


def side(wide, high):
    """The picture beside the first page of the installer for Windows: all icons on dark grey, as a BMP file."""
    ground = [bytearray(bytes((52 - 26 * y // high, 50 - 26 * y // high, 50 - 26 * y // high)) * wide) for y in range(high)]
    rows = (len(SYNTHS) + 1) // 2
    size = min(60, high // (rows + 1))
    gap, space = (wide - size * 2) // 3, (high - rows * size) // (rows + 1)
    for n, synth in enumerate(SYNTHS):
        left, top = gap + n % 2 * (size + gap), space + n // 2 * (size + space)
        for y, row in enumerate(draw(synth, size)):
            for x in range(size):
                red, green, blue, cover = row[x * 4:x * 4 + 4]
                at = (left + x) * 3
                for i, ink in enumerate((blue, green, red)):
                    ground[top + y][at + i] += (ink - ground[top + y][at + i]) * cover // 255
    pixels = b"".join(bytes(row) + bytes(-len(row) % 4) for row in reversed(ground))
    return struct.pack("<2sIHHI", b"BM", 54 + len(pixels), 0, 0, 54) + struct.pack("<IiiHHIIiiII", 40, wide, high, 1, 24, 0, len(pixels), 2835, 2835, 0, 0) + pixels


# The installer for Windows has the icon of the first synth, and all of them on its first page.
first = SYNTHS[0]
for name, data in [("icon.ico", ico([(n, png(draw(first, n)) if n == 256 else bitmap(draw(first, n))) for n in WINDOWS])), ("side.bmp", side(164, 314))]:
    with open(os.path.join(ROOT, "packaging", name), "wb") as f:
        f.write(data)

for synth in SYNTHS:
    folder = os.path.join(ROOT, synth, "app", "icon")
    os.makedirs(folder, exist_ok=True)

    def save(name, data):
        with open(os.path.join(folder, name), "wb") as f:
            f.write(data)

    for size in LINUX:
        save(f"{size}.png", png(draw(synth, size)))
    mac = {size: png(with_margin(synth, size)) for size in {size for _, size in MAC}}
    save("icon.icns", icns([(kind, mac[size]) for kind, size in MAC]))
    save("icon.lib", res([(size, png(draw(synth, size)) if size == 256 else bitmap(draw(synth, size))) for size in WINDOWS]))
    print(synth, sum(os.path.getsize(os.path.join(folder, n)) for n in os.listdir(folder)) // 1024, "KB")
