#!/usr/bin/env python3
"""Unit tests for adfs.py: python3 tools/test_adfs.py

They read each image back with a reader written from the format description
rather than from adfs.py's own code, apart from the two check bytes."""
import os
import struct
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import adfs  # noqa: E402


def fragments(zone):
    """{object: [(disc address, length)]} and the free fragments, from a map zone."""
    bit = lambda n: zone[n >> 3] >> (n & 7) & 1  # noqa: E731
    objs, at, ends = {}, adfs.FIRST_BIT, {}
    while at < adfs.HEADER_BITS + adfs.ZONE_BITS - adfs.ZONE_SPARE:
        obj = sum(bit(at + i) << i for i in range(adfs.IDLEN))
        end = at + adfs.IDLEN
        while not bit(end):
            end += 1
        ends[at] = (obj, end + 1)
        at = end + 1
    free, link = set(), struct.unpack_from("<H", zone, 1)[0] & 0x7FFF
    at = 8 + link if link else None
    while at is not None:
        free.add(at)
        nxt = ends[at][0]
        at = at + nxt if nxt else None
    for start, (obj, end) in ends.items():
        if start not in free:
            objs.setdefault(obj, []).append(((start - adfs.FIRST_BIT) * adfs.BPMB,
                                             (end - start) * adfs.BPMB))
    return objs, [(s - adfs.FIRST_BIT) * adfs.BPMB for s in free]


def read_dir(img, objs, addr, where):
    d = img[addr:addr + adfs.DIR_SIZE]
    assert d[1:5] == b"Nick" and d[-5:-1] == b"Nick", f"{where}: not a directory"
    entries, at = [], 5
    while d[at]:
        raw = d[at:at + 10]
        name = raw.split(b"\r")[0].rstrip(b"\0").decode("latin-1")
        load, exe, length = struct.unpack_from("<III", d, at + 10)
        ind = int.from_bytes(d[at + 22:at + 25], "little")
        entries.append((name, load, exe, length, ind, d[at + 25]))
        at += 26
    assert d[-1] == adfs.dir_check(d, at), f"{where}: bad check byte"
    return entries, int.from_bytes(d[-38:-35], "little")


def address(objs, ind):
    (addr, length), = objs[ind >> 8]
    return addr + max(0, (ind & 0xFF) - 1) * adfs.SECTOR


class Image(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = self.tmp.name
        os.makedirs(os.path.join(self.root, "!App", "Sub"))
        self.files = {
            "!App/!Run,feb": b"Run <Obey$Dir>.!RunImage\n",
            "!App/!RunImage,ffb": bytes(range(256)) * 20,
            "!App/Sub/Empty,ffd": b"",
            "!App/Sub/Big,ffd": os.urandom(70000),
        }
        for name, data in self.files.items():
            with open(os.path.join(self.root, name), "wb") as f:
                f.write(data)
        self.readme = os.path.join(self.root, "readme.txt")
        with open(self.readme, "wb") as f:
            f.write(b"Hello\n")
        self.img = adfs.make("TestDisc", [("!App", os.path.join(self.root, "!App")),
                                          ("ReadMe", self.readme)])

    def tearDown(self):
        self.tmp.cleanup()

    def test_size_and_map_copies(self):
        self.assertEqual(len(self.img), 819200)
        self.assertEqual(self.img[:1024], self.img[1024:2048])

    def test_map_check_and_record(self):
        zone = self.img[:1024]
        self.assertEqual(zone[0], adfs.zone_check(zone))
        self.assertEqual(zone[3], 0xFF)
        self.assertEqual(zone[4:16], bytes([10, 5, 2, 2, 15, 7, 1, 0, 0, 1, 0x20, 5]))
        self.assertEqual(zone[864:], bytes(160))  # the zone spare
        self.assertEqual(struct.unpack_from("<II", zone, 16), (0x203, 819200))
        self.assertEqual(zone[26:36], b"TestDisc  ")

    def test_fragments_cover_the_disc(self):
        objs, free = fragments(self.img[:1024])
        self.assertEqual(objs[2], [(0, 4096)])
        self.assertNotIn(1, objs)
        self.assertEqual(len(free), 1)
        used = sorted(f for o, fs in objs.items() if o != 1 for f in fs)
        at = 0
        for addr, length in used:
            self.assertEqual(addr, at)
            self.assertEqual(addr % 1024, 0)
            at += length
        self.assertEqual(free[0], at)

    def test_own_fragments_have_offset_0(self):
        objs, _ = fragments(self.img[:1024])
        root, _ = read_dir(self.img, objs, 2048, "$")
        self.assertTrue(all(e[4] & 0xFF == 0 for e in root))

    def test_files_read_back(self):
        objs, _ = fragments(self.img[:1024])
        root, parent = read_dir(self.img, objs, 2048, "$")
        self.assertEqual(parent, 0x203)
        self.assertEqual([e[0] for e in root], ["!App", "ReadMe"])
        found = {}

        def walk(entries, prefix, me):
            for name, load, exe, length, ind, attr in entries:
                if attr & 8:
                    sub, parent = read_dir(self.img, objs, address(objs, ind), prefix + name)
                    self.assertEqual(parent, me)
                    walk(sub, prefix + name + "/", ind)
                else:
                    a = address(objs, ind)
                    found[f"{prefix}{name},{load >> 8 & 0xFFF:03x}"] = self.img[a:a + length]
        walk(root, "", 0x203)
        self.assertEqual(found.pop("ReadMe,fff"), b"Hello\n")
        self.assertEqual(found, self.files)

    def test_entries_sorted(self):
        objs, _ = fragments(self.img[:1024])
        root, _ = read_dir(self.img, objs, 2048, "$")
        app, _ = read_dir(self.img, objs, address(objs, root[0][4]), "!App")
        names = [e[0] for e in app]
        self.assertEqual(names, sorted(names, key=str.lower))

    def test_too_big(self):
        with open(os.path.join(self.root, "huge"), "wb") as f:
            f.write(bytes(900000))
        with self.assertRaises(adfs.DiscFull):
            adfs.make("Full", [("Huge", os.path.join(self.root, "huge"))])

    def test_long_name(self):
        with self.assertRaises(ValueError):
            adfs.make("Bad", [("ElevenChars", self.readme)])


class Checks(unittest.TestCase):
    def test_empty_directory_check(self):
        d = adfs.directory([], 0x203, "$")
        self.assertEqual(d[-1], adfs.dir_check(d, 5))

    def test_zone_check_changes(self):
        zone = bytearray(1024)
        a = adfs.zone_check(zone)
        zone[500] = 1
        self.assertNotEqual(a, adfs.zone_check(zone))


if __name__ == "__main__":
    unittest.main()
