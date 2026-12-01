# Developing Cavern Duel

This repository is set up for development in VS Code on a Mac or a Windows 11
PC, testing under RPCEmu and on real RISC OS 5 hardware. For the game itself,
see the [README](../README.md).

## Layout

```
src/                    BBC BASIC as plain text – edit these
  !CavenDuel/!RunImage.bas
  !CavenDuel/Game.bas
  !CavenDuel/Net.bas    network play, loaded by Game
  !CavenDuel/Screen.bas the screen: shows the game in any desktop mode
  !CavernEd/!RunImage.bas
  shared/DrWimp.bas     Dr Wimp 5.04 library (third-party), built into
                        both !CavenDuel and !CavernEd, trimmed for each
app/                    the RISC OS applications, in HostFS format
  !CavenDuel/           the game
  !CavernEd/            the cave editor
  Icons,aff             Draw file of the game's items, weapons and squares,
                        in the release beside the two apps
tools/
  bbcbasic.py           tokeniser / detokeniser for BBC BASIC V
  build.py              build, pull, check, deploy, release
  adfs.py               makes the release's 800K floppy disc image
  test_adfs.py          disc image tests
  lint.py               finds calls to missing routines and variable
                        clashes with libraries (run by check)
  import_zip.py         unpacks a RISC OS zip into app/ + src/
  test_bbcbasic.py      tokeniser tests
  netpeer.py            pretend player and relay for testing network play
  relay.py              pairs players by room code, for games over the internet
  test_relay.py         relay tests
  cavernduel-relay.service  runs relay.py as a service on a Linux server
  setup_rpcemu.py       installs RPCEmu Extended and the three machines
  rpcemu.py             starts a machine on RISC OS 5.27, 5.30 or 3.71
docs/development.md     this guide
docs/images/            screenshots for the README
docs/rpcemu-setup.md    RPCEmu Extended installation guide
docs/network-play.md    network play: how it works and how to test it
docs/relay-server.md    setting up the internet relay on a server
docs/sources.md         who wrote the tools, and the formats each follows
reference/              the original v1.271 release zip
```

Files in `app/` carry their RISC OS file type as a suffix, which is what
RPCEmu's HostFS expects: `,ffb` BASIC, `,feb` Obey, `,ff9` Sprite, `,ffa`
Module, `,fec` Template, `,022` Cavern Duel cave file. The `,ffb` files are
built from `src/` and are not committed.

The application folder really is called `!CavenDuel` (no "r"); `!Run` and
`!Boot` depend on that name, so it has been left alone.

## One-time setup

1. Install Python 3, Git and VS Code. On a Mac, the Xcode command line tools'
   `python3` is fine. On Windows, install Python from python.org (or
   `winget install Python.Python.3.13`), which gives the `py` command the VS
   Code tasks use there. Optionally add a BBC BASIC syntax extension from the
   Marketplace.
2. Install [RPCEmu Extended](https://github.com/andrewtimmins/rpcemu-extended)
   with RISC OS 5.27, 5.30 and 3.71 machines, each of which sees `app/` as
   its **Shared** disc. On a Mac:

   ```bash
   python3 tools/setup_rpcemu.py
   ```

   On Windows, in the project folder:

   ```
   py -3 tools\setup_rpcemu.py
   ```

   [docs/rpcemu-setup.md](rpcemu-setup.md) explains each step and
   troubleshooting.
3. Run the **Build** task once (⇧⌘B on a Mac, Ctrl+Shift+B on Windows) to
   create the `,ffb` files.

## Everyday workflow

1. Edit `src/**/*.bas` in VS Code.
2. Run the **Build** task. Errors such as an over-long line appear in the
   Problems panel.
3. Run the **Run on RISC OS 5** (or **5.30** or **3.71**) task, or start RPCEmu with
   `python3 tools/rpcemu.py direct` (`py -3` on Windows). Open the **Shared**
   disc from the icon bar and double-click `!CavenDuel`.

If you edit BASIC inside RISC OS (with StrongED, Zap or `EDIT`), run
**Pull BASIC from app** to bring the changes back into `src/` before
committing.

To give the game to someone, run the **Make release** task. It builds:

- `dist/CavernDuel.zip`, with `docs/release-readme.txt` as its ReadMe. Unpack
  it on RISC OS, where the zip's file types are restored.
- `dist/CavernDuel.adf`, an 800K ADFS E-format floppy disc image with the same
  files, for emulators (RPCEmu, Arculator and others) or a floppy disc. A
  disc image keeps the file types wherever it's copied.
- `dist/CavernDuel-adf.zip`, the disc image zipped, for sites that only take
  zip files. Unzip it on any computer.

`tools/adfs.py` writes the image itself, laid out as RISC OS 5.30 lays out a
disc it formats and fills. RISC OS 3.71, 5.27 and 5.30 all read it, and
*CheckMap finds its map good. **Test disc image** runs its tests.

[docs/sources.md](sources.md) says who wrote the tools in `tools/` and
which published format descriptions each one follows.

Other tasks: **Check sources** and **Test tokeniser**. **Check sources**
confirms every file round-trips, then lints each program against the
libraries it loads. BASIC only reports a call to a missing routine, or a
misspelt one, when that line runs, so this catches them before you do.
Warnings (an identical duplicate routine, or a missing routine called only
from dead code) don't fail the check.

Dr Wimp is kept once, in `src/shared/`, and built into both apps. Each app's
copy keeps only the routines that app calls, and the routines those call:
46K instead of 149K for the game, which is what lets the release fit on an
800K floppy. Comments and line numbers are kept, so an error's line number
matches `src/shared/DrWimp.bas`. Make changes to Dr Wimp there, not inside
RISC OS: **Pull** won't bring back a trimmed copy, and says so if one has
changed.

### Source format

One BASIC line per text line: `<line number> <statement>`. Everything after
the single space following the number is kept exactly, so indentation
survives. A line with no number is numbered one more than the line before
it, which makes inserting lines easy; `RENUMBER` inside RISC OS and a
**Pull** tidies them up. Characters are Latin-1, which is what RISC OS uses.

## Testing on real hardware

A Raspberry Pi 4 (or 3B+/400) running RISC OS 5 is the best check, as
screen modes and speed differ from the emulator. Copy `app/` across on a USB
stick, or mount a Mac or Windows file share on the Pi with LanMan98.

## Porting notes

The code is 32-bit safe and has no ARM assembler, and the sound modules in
`Sounds/` (Voice Generator 2.05) are flagged 32-bit compatible.

- **Screen mode.** The game is drawn as MODE 12 (16 colours, 640×256), but
  doesn't change to it. `Screen` draws it into a MODE 12 sprite and shows that
  in the middle of the desktop's own mode, at the largest whole multiple of its
  pixels that fits (RISC OS scales sprites by repeating pixels, so any other
  size draws some pixels bigger than others; `CavernDuel$Screen` set to `Fill`
  makes it as big as fits anyway), with the game's
  palette in the colour table it is shown with; fades show it darker. The
  game's sprites and coordinates are unchanged. Setting `CavernDuel$Screen`
  to `MODE12` changes to MODE 12 instead, with screen banks (OS_Byte 112/113)
  and the palette set there, as it always did; so does RISC OS before 3.5, or a
  screen too slow to show the sprite in half a frame.
- **Timing.** Frames start every 5 centiseconds by `TIME` (`Game` line 646),
  so speed only varies on a machine too slow to draw a frame in that time.
- **Dr Wimp.** Both apps use Dr Wimp 5.04, the latest release. The
  launcher moved from 4.70 with one change; `!CavernEd`, which had its own
  1995 desktop code, was rewritten onto Dr Wimp.
