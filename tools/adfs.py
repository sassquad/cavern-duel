#!/usr/bin/env python3
"""Make an 800K ADFS E-format floppy disc image (.adf) from files on this
computer, for RISC OS machines and emulators.

    adfs.py <image.adf> <disc name> <path> [<path> ...]

Each folder or file is copied onto the disc's root, folders with their
contents. A file's RISC OS type comes from the ,xxx on the end of its name,
as in this project's app/ folder; a file without one is typed Text.

The format follows the RISC OS PRMs (FileCore, "new map" discs with "new"
directories), with the details of the directory check byte as Linux's
fs/adfs reads them:

- The disc is 80 tracks of 2 sides of 5 sectors of 1024 bytes, kept in the
  image in disc address order.
- The map is one zone of 1024 bytes, stored twice (sectors 0 and 1). It
  starts with a 4-byte header and the 60-byte disc record; after that each
  bit stands for 128 bytes of disc, up to the end of the disc, and the last
  1312 bits (the "zone spare") are unused. Every object (file or directory)
  is a fragment of bits: a 15-bit object number, zeros, and a 1 on its last
  bit.
- Object 2 is the map and root directory together, from the start of the
  disc. Free space is a chain of fragments starting from the header's free
  link.
- A directory is 2048 bytes: "Nick", up to 77 entries of 26 bytes, sorted
  by name, and a tail with the parent, the name and a check byte.
- An object's disc address is its object number times 256, plus a sector
  offset: 0 for an object with a fragment of its own, as here; 1 or more
  only for objects sharing one, as the root does object 2.

Each file has a fragment of its own, rounded up to a whole sector and at
least 2048 bytes (the shortest a fragment can be), so nothing is shared.
These details match a disc RISC OS 5.30 formats and fills itself.
"""
import os
import struct
import sys
import time

SECTOR = 1024
DISC_SIZE = 80 * 2 * 5 * SECTOR  # 819200
BPMB = 128  # bytes per map bit
IDLEN = 15
ZONE_BITS = SECTOR * 8
ZONE_SPARE = 0x520  # unused bits at the end of the zone, as RISC OS formats it
HEADER_BITS = 32
DISC_RECORD_BITS = 60 * 8
FIRST_BIT = HEADER_BITS + DISC_RECORD_BITS  # map bit for disc address 0
DIR_SIZE = 2048
MAX_ENTRIES = 77
ROOT = 0x203  # object 2, third sector: the root directory, after the two map copies
NAME_LEN = 10


class DiscFull(Exception):
    pass


def bits_for(length):
    """Map bits for an object of length bytes: whole sectors, at least
    IDLEN+1 bits."""
    sectors = max(1, -(-length // SECTOR))
    return max(IDLEN + 1, sectors * SECTOR // BPMB)


def stamp(mtime):
    """RISC OS time: centiseconds since 1900, 40 bits."""
    return (int(mtime) + 2208988800) * 100


def check_name(name):
    if not 0 < len(name) <= NAME_LEN:
        raise ValueError(f"{name}: ADFS names are 1 to {NAME_LEN} characters")
    if any(c in name for c in ' .:*#$&@^%\\"|') or not name.isascii():
        raise ValueError(f"{name}: not a valid ADFS name")


class Image:
    def __init__(self, name):
        self.data = bytearray(DISC_SIZE)
        self.map = bytearray(SECTOR)
        self.name = name
        self.next_id = 3
        # Object 2: two copies of the map, then the root directory
        self.next_bit = FIRST_BIT
        self.fragment(2, 2 * SECTOR + DIR_SIZE)

    def set_bit(self, bit):
        self.map[bit >> 3] |= 1 << (bit & 7)

    def put_id(self, bit, value):
        for i in range(IDLEN):
            if value >> i & 1:
                self.set_bit(bit + i)

    def fragment(self, obj, length):
        """Give object obj the next length bytes of disc; its disc address."""
        n = bits_for(length)
        if self.next_bit + n > FIRST_BIT + DISC_SIZE // BPMB:
            raise DiscFull(f"the disc is full ({DISC_SIZE // 1024}K)")
        start = self.next_bit
        self.put_id(start, obj)
        self.set_bit(start + n - 1)
        self.next_bit += n
        return (start - FIRST_BIT) * BPMB

    def add_file(self, contents):
        """Store contents; its indirect disc address."""
        obj = self.next_id
        self.next_id += 1
        addr = self.fragment(obj, len(contents))
        self.data[addr:addr + len(contents)] = contents
        return obj << 8

    def add(self, name, path, parent):
        """Store a file or folder as name in a directory whose indirect disc
        address is parent; its directory entry."""
        check_name(name)
        t = stamp(os.path.getmtime(path))
        if os.path.isdir(path):
            return (name, 0xFFFFFD00 | t >> 32, t & 0xFFFFFFFF, DIR_SIZE,
                    self.add_dir(path, parent, name), 0x08)
        ftype = os.path.basename(path).rpartition(",")[2] if "," in os.path.basename(path) else "fff"
        with open(path, "rb") as f:
            contents = f.read()
        return (name, 0xFFF00000 | int(ftype, 16) << 8 | t >> 32, t & 0xFFFFFFFF,
                len(contents), self.add_file(contents), 0x13)

    def add_dir(self, folder, parent, name):
        """Store a folder and everything in it as a directory; its indirect
        disc address."""
        indirect = self.next_id << 8
        self.next_id += 1
        addr = self.fragment(indirect >> 8, DIR_SIZE)
        items = [(n.rpartition(",")[0] or n, os.path.join(folder, n))
                 for n in sorted(os.listdir(folder)) if not n.startswith(".")]
        self.write_dir(addr, [self.add(n, p, indirect) for n, p in items], parent, name, folder)
        return indirect

    def write_dir(self, addr, entries, parent, name, where):
        if len(entries) > MAX_ENTRIES:
            raise ValueError(f"{where}: more than {MAX_ENTRIES} entries")
        names = [e[0].lower() for e in entries]
        if len(set(names)) != len(names):
            raise ValueError(f"{where}: two names the same apart from case")
        entries.sort(key=lambda e: e[0].lower())
        self.data[addr:addr + DIR_SIZE] = directory(entries, parent, name)

    def finish(self, items):
        self.write_dir(2 * SECTOR, [self.add(n, p, ROOT) for n, p in items], ROOT, "$", "$")
        self.close_map()
        self.data[0:SECTOR] = self.map
        self.data[SECTOR:2 * SECTOR] = self.map
        return bytes(self.data)

    def close_map(self):
        end = FIRST_BIT + DISC_SIZE // BPMB
        free = self.next_bit
        if end - free >= IDLEN + 1:
            # One free fragment: no next one (0), ending at the disc's end
            self.set_bit(end - 1)
            self.map[1:3] = struct.pack("<H", 0x8000 | (free - 8))
        else:
            # Too little left for a fragment: give it to the last object
            self.map[1:3] = struct.pack("<H", 0x8000)
            if free < end:
                self.map[(free - 1) >> 3] &= ~(1 << ((free - 1) & 7))
                self.set_bit(end - 1)
        assert end == HEADER_BITS + ZONE_BITS - ZONE_SPARE
        self.map[4:64] = disc_record(self.name)
        self.map[3] = 0xFF  # cross check: the only zone
        self.map[0] = zone_check(self.map)


def disc_record(name):
    rec = bytearray(60)
    rec[0:12] = bytes([10, 5, 2, 2, IDLEN, 7, 1, 0, 0, 1]) + struct.pack("<H", ZONE_SPARE)
    struct.pack_into("<II", rec, 12, ROOT, DISC_SIZE)
    struct.pack_into("<H", rec, 20, int(time.time()) & 0xFFFF)
    rec[22:32] = name.encode("latin-1")[:10].ljust(10, b" ")
    return rec


def zone_check(m):
    """The map zone's check byte (PRM 2, FileCore: NewMapCheckSum)."""
    s0 = s1 = s2 = s3 = 0
    for rover in range(len(m) - 4, 0, -4):
        s0 += m[rover] + (s3 >> 8)
        s3 &= 0xFF
        s1 += m[rover + 1] + (s0 >> 8)
        s0 &= 0xFF
        s2 += m[rover + 2] + (s1 >> 8)
        s1 &= 0xFF
        s3 += m[rover + 3] + (s2 >> 8)
        s2 &= 0xFF
    s0 += s3 >> 8
    s1 += m[1] + (s0 >> 8)
    s2 += m[2] + (s1 >> 8)
    s3 += m[3] + (s2 >> 8)
    return (s0 ^ s1 ^ s2 ^ s3) & 0xFF


def pack_name(name):
    raw = name.encode("latin-1")
    return raw + b"\r" + bytes(NAME_LEN - len(raw) - 1) if len(raw) < NAME_LEN else raw


def directory(entries, parent, name):
    d = bytearray(DIR_SIZE)
    d[0] = 0
    d[1:5] = b"Nick"
    at = 5
    for ename, load, exe, length, addr, attr in entries:
        d[at:at + NAME_LEN] = pack_name(ename)
        struct.pack_into("<III", d, at + 10, load, exe, length)
        d[at + 22:at + 25] = addr.to_bytes(3, "little")
        d[at + 25] = attr
        at += 26
    tail = DIR_SIZE - 41
    d[tail + 3:tail + 6] = parent.to_bytes(3, "little")
    d[tail + 6:tail + 25] = (name.encode("latin-1") + b"\r").ljust(19, b"\0")[:19]
    d[tail + 25:tail + 35] = pack_name(name)
    d[tail + 35] = 0
    d[tail + 36:tail + 40] = b"Nick"
    d[DIR_SIZE - 1] = dir_check(d, 5 + 26 * len(entries))
    return d


def ror13(v):
    return ((v >> 13) | (v << 19)) & 0xFFFFFFFF


def dir_check(d, end):
    """The directory's check byte, over its entries (not the zero after
    them) and the tail from byte 2008, as Linux's fs/adfs/dir_f.c does."""
    acc = 0
    i = 0
    while i < end & ~3:
        acc = struct.unpack_from("<I", d, i)[0] ^ ror13(acc)
        i += 4
    while i < end:
        acc = d[i] ^ ror13(acc)
        i += 1
    for i in range(2008, 2044, 4):
        acc = struct.unpack_from("<I", d, i)[0] ^ ror13(acc)
    return (acc ^ acc >> 8 ^ acc >> 16 ^ acc >> 24) & 0xFF


def make(name, items):
    """An 800K E-format image named name, with each (name, path) in items on
    its root: a folder with its contents, or a file."""
    return Image(name).finish(items)


def main(argv):
    if len(argv) < 4:
        print(__doc__, file=sys.stderr)
        return 2
    try:
        data = make(argv[2], [(os.path.basename(os.path.normpath(p)).rpartition(",")[0]
                              or os.path.basename(os.path.normpath(p)), p) for p in argv[3:]])
    except (DiscFull, ValueError) as e:
        print(f"error: {e}", file=sys.stderr)
        return 1
    with open(argv[1], "wb") as f:
        f.write(data)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
