#!/usr/bin/env python3
"""Build Cavern Duel: keep src/*.bas and the HostFS app folder in step.

    build.py build    tokenise src/**/*.bas into app/**/*,ffb (libraries in
                      src/shared/ are copied into each app listed in SHARED)
    build.py pull     detokenise app/**/*,ffb back into src/ (after editing
                      BASIC inside RISC OS)
    build.py check    confirm every source tokenises and round-trips cleanly,
                      then lint each program against its libraries
    build.py deploy   build, then copy app/ into the HostFS folder named in
                      deploy.local.json ({"hostfs": "/path/to/rpcemu/hostfs/CavernDuel"})
    build.py release  build, then make dist/CavernDuel.zip to unpack on RISC OS,
                      and dist/CavernDuel.adf, an 800K floppy disc image with the
                      same files (and dist/CavernDuel-adf.zip, the image zipped)
"""
import json
import os
import shutil
import struct
import sys
import time
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import adfs  # noqa: E402
import bbcbasic  # noqa: E402
import lint  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src")
APP = os.path.join(ROOT, "app")

# Libraries kept once in src/shared/ and built into each of these apps. Each
# app's copy keeps only the routines that app's programs use (see trimmed())
SHARED = {
    "shared/DrWimp": ["!CavenDuel/DrWimp", "!CavernEd/DrWimp"],
}


# Programs and the libraries they load with LIBRARY, for lint
PROGRAMS = {
    "!CavenDuel/!RunImage": ["shared/DrWimp"],
    "!CavenDuel/Game": ["!CavenDuel/Net", "!CavenDuel/Screen"],
    "!CavernEd/!RunImage": ["shared/DrWimp"],
}

# What goes in the release zip and disc image: folders and files in app/
RELEASE = ["!CavenDuel", "!CavernEd", "Icons,aff"]
README = os.path.join(ROOT, "docs", "release-readme.txt")


def targets(rel):
    return [os.path.normpath(os.path.join(APP, t + ",ffb")) for t in SHARED.get(rel, [rel])]


def sources():
    for dirpath, _, files in os.walk(SRC):
        for name in sorted(files):
            if name.endswith(".bas"):
                path = os.path.join(dirpath, name)
                # With / on every system, to match SHARED and PROGRAMS
                rel = os.path.relpath(path, SRC)[:-len(".bas")].replace(os.sep, "/")
                yield path, targets(rel)


def trimmed(rel, out):
    """The source of shared library rel as built into the app copy at out:
    only the routines the app's programs call, and those they call in turn.
    Dr Wimp is 149K tokenised, mostly routines these apps never use, and
    trimming it is what lets the release fit on an 800K floppy. Comments and
    line numbers are kept, so an error's line matches src/shared."""
    lib = os.path.join(SRC, rel + ".bas")
    app = os.path.relpath(out, APP).replace(os.sep, "/").split("/")[0]
    users = [os.path.join(SRC, p + ".bas") for p, libs in PROGRAMS.items()
             if rel in libs and p.split("/")[0] == app]
    graph, live = {}, set()
    todo = [name for user in users for name, _, _ in lint.calls(user)]
    for name, _, caller in lint.calls(lib):
        if caller is None:
            todo.append(name)
        else:
            graph.setdefault(caller, set()).add(name)
    while todo:
        name = todo.pop()
        if name not in live:
            live.add(name)
            todo.extend(graph.get(name, ()))
    owner = {number: o for number, _, o in lint.owned_lines(lib)}
    kept = []
    for line in read_text(lib).splitlines():
        number = line.split(" ", 1)[0]
        o = owner.get(int(number)) if number.isdigit() else None
        if o is None or o[0] in live:
            kept.append(line)
    return "\n".join(kept) + "\n"


def read_text(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def read_bytes(path):
    with open(path, "rb") as f:
        return f.read()


def write_if_changed(path, data):
    if os.path.exists(path) and read_bytes(path) == data:
        return False
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(data)
    return True


def build():
    failed = False
    for src, outs in sources():
        rel = os.path.relpath(src, SRC)[:-len(".bas")].replace(os.sep, "/")
        for out in outs:
            try:
                text = trimmed(rel, out) if rel in SHARED else read_text(src)
                data = bbcbasic.tokenise(text)
            except bbcbasic.BasicError as e:
                # file:line: message, so VS Code's problem matcher can find it
                print(f"{os.path.relpath(src, ROOT)}: error: {e}")
                failed = True
                break
            if write_if_changed(out, data):
                print(f"built {os.path.relpath(out, ROOT)}")
    return 1 if failed else 0


def pull():
    shared_from = {t: rel for rel, ts in SHARED.items() for t in ts}
    pulled = {}  # source path -> (app copy, tokenised data)
    conflicts = set()
    for dirpath, _, files in os.walk(APP):
        for name in sorted(files):
            if not name.endswith(",ffb"):
                continue
            path = os.path.join(dirpath, name)
            rel = os.path.relpath(path, APP)[:-len(",ffb")].replace(os.sep, "/")
            out = os.path.normpath(os.path.join(SRC, shared_from.get(rel, rel) + ".bas"))
            data = read_bytes(path)
            if rel in shared_from:
                # The app's copy is trimmed, so pulling it would lose the rest
                if data != bbcbasic.tokenise(trimmed(shared_from[rel], path)):
                    print(f"{os.path.relpath(path, ROOT)}: error: changed in RISC OS, but "
                          f"it's a trimmed copy and can't be pulled; make the change "
                          f"in {os.path.relpath(out, ROOT)}")
                    conflicts.add(out)
                continue
            if out in pulled:
                # A shared library edited in one app but not the other
                if pulled[out][1] != data:
                    print(f"{os.path.relpath(out, ROOT)}: error: "
                          f"{os.path.relpath(pulled[out][0], ROOT)} and "
                          f"{os.path.relpath(path, ROOT)} differ; "
                          f"copy the one you edited over the other, then pull")
                    conflicts.add(out)
                continue
            pulled[out] = (path, data)
    for out, (path, data) in sorted(pulled.items()):
        if out in conflicts:
            continue
        text = bbcbasic.detokenise(data)
        if write_if_changed(out, text.encode("utf-8")):
            print(f"pulled {os.path.relpath(out, ROOT)}")
    return 1 if conflicts else 0


def check():
    failed = False
    for src, _ in sources():
        rel = os.path.relpath(src, ROOT)
        try:
            data = bbcbasic.tokenise(read_text(src))
            again = bbcbasic.tokenise(bbcbasic.detokenise(data))
        except bbcbasic.BasicError as e:
            print(f"{rel}: error: {e}")
            failed = True
            continue
        if again != data:
            print(f"{rel}: error: tokenised output does not round-trip")
            failed = True
        else:
            print(f"ok    {rel}")
    for program, libs in PROGRAMS.items():
        paths = [os.path.relpath(os.path.join(SRC, p + ".bas"), ROOT)
                 for p in [program] + libs]
        if lint.main(["lint.py"] + paths):
            failed = True
    return 1 if failed else 0


def deploy():
    if build():
        return 1
    config = os.path.join(ROOT, "deploy.local.json")
    if not os.path.exists(config):
        print("deploy.local.json not found; copy deploy.example.json and set "
              "\"hostfs\" to a folder inside RPCEmu's hostfs directory")
        return 1
    with open(config) as f:
        target = os.path.expanduser(json.load(f)["hostfs"])
    if os.path.realpath(target) == os.path.realpath(APP):
        print("hostfs points at app/ already (symlink); nothing to copy")
        return 0
    shutil.copytree(APP, target, dirs_exist_ok=True)
    print(f"deployed app/ to {target}")
    return 0


def add_to_zip(archive, path, name, filetype):
    """Add a file with the Acorn extra field that gives RISC OS its file type,
    date and access; the name in the zip has no ,xxx on the end."""
    mtime = int(os.path.getmtime(path))
    info = zipfile.ZipInfo(name, time.localtime(mtime)[:6])
    info.compress_type = zipfile.ZIP_DEFLATED
    info.create_system = 13  # Acorn
    stamp = (mtime + 2208988800) * 100  # centiseconds since 1900
    load = 0xFFF00000 | filetype << 8 | stamp >> 32
    info.extra = struct.pack("<HH4sIIII", 0x4341, 20, b"ARC0", load,
                             stamp & 0xFFFFFFFF, 0x33, 0)
    archive.writestr(info, read_bytes(path))


def release():
    if build():
        return 1
    out = os.path.join(ROOT, "dist", "CavernDuel.zip")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with zipfile.ZipFile(out, "w") as archive:
        add_to_zip(archive, README, "ReadMe", 0xFFF)
        for app in RELEASE:
            top = os.path.join(APP, app)
            paths = [top] if os.path.isfile(top) else []
            for dirpath, dirs, files in os.walk(top):
                dirs.sort()
                paths += [os.path.join(dirpath, f) for f in sorted(files)
                          if not f.startswith(".")]
            for path in paths:
                name, _, filetype = os.path.relpath(path, APP).rpartition(",")
                if not name:
                    print(f"{os.path.relpath(path, ROOT)}: error: no ,xxx file type")
                    return 1
                add_to_zip(archive, path, name, int(filetype, 16))
    print(f"made {os.path.relpath(out, ROOT)}")
    image = os.path.join(ROOT, "dist", "CavernDuel.adf")
    try:
        data = adfs.make("CavernDuel", [("ReadMe", README)] +
                         [(app.rpartition(",")[0] or app, os.path.join(APP, app))
                          for app in RELEASE])
    except (adfs.DiscFull, ValueError) as e:
        print(f"{os.path.relpath(image, ROOT)}: error: {e}")
        return 1
    with open(image, "wb") as f:
        f.write(data)
    print(f"made {os.path.relpath(image, ROOT)}")
    # For sites that only take zip files: a plain zip, to unzip on any computer
    zipped = os.path.join(ROOT, "dist", "CavernDuel-adf.zip")
    with zipfile.ZipFile(zipped, "w", zipfile.ZIP_DEFLATED) as archive:
        archive.write(image, "CavernDuel.adf")
    print(f"made {os.path.relpath(zipped, ROOT)}")
    return 0


def main(argv):
    commands = {"build": build, "pull": pull, "check": check, "deploy": deploy,
                "release": release}
    if len(argv) != 2 or argv[1] not in commands:
        print(__doc__, file=sys.stderr)
        return 2
    return commands[argv[1]]()


if __name__ == "__main__":
    sys.exit(main(sys.argv))
