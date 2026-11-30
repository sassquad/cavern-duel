# Where the tools come from

The Python scripts in `tools/` were written for this project by Claude, an AI
assistant from Anthropic, working with Stephen Scott in Claude Code. Each
commit that includes its work says so with a `Co-Authored-By: Claude` line.

None of the scripts' code was copied from another project. Claude wrote each
one from published descriptions of the file formats and protocols involved,
recalled from what it learned in training rather than looked up while writing.
Each format was then checked against real RISC OS (3.71, 5.27 and 5.30 in
RPCEmu) or against files RISC OS made. The descriptions each script relies on
are listed below, so they can be checked.

## adfs.py and test_adfs.py

The disc image layout: "new map" FileCore discs and "new" (Nick) directories.

- **RISC OS Programmer's Reference Manuals**, FileCore chapter (Acorn, now
  published by RISC OS Open): the disc record, the map zones and fragments,
  and directory entries. `zone_check()` follows the PRM's `NewMapCheckSum`
  routine step by step, because the check byte has to match exactly.
- **Linux kernel, `fs/adfs/dir_f.c`** (GPL-2.0): how the directory check
  byte is worked out. `dir_check()` uses the same steps, written afresh in
  Python, as a check byte has to; no code was taken from the kernel.
- **RISC OS 5.30 itself**: where the PRMs leave details open (the zone spare,
  the sector offset in disc addresses, "Nick" or "Hugo"), the values come from
  a disc that RISC OS 5.30 formatted and filled, compared byte by byte.

## bbcbasic.py and test_bbcbasic.py

The tokenised format of BBC BASIC V programs (file type &FFB) and its keyword
tokens, as documented in the BBC BASIC Reference Manual (Acorn) and widely
described elsewhere. Checked by detokenising the original 1.271 release
(`reference/Cavern_v1271.zip`), tokenising it again, and running the built
programs on RISC OS.

## import_zip.py, unzip_acorn.py and build.py's release zip

The "ARC0" (0x4341) extra field that stores RISC OS file types, load and
execution addresses in a zip, from Info-ZIP's notes on zip extra fields
(`proginfo/extrafld.txt` in the Info-ZIP sources). Checked against zips
made on RISC OS, such as the original 1.271 release in `reference/`.

## setup_rpcemu.py and rpcemu.py

These download and set up, but don't include:

- RPCEmu Extended, https://github.com/andrewtimmins/rpcemu-extended
- The RPCEmu Easy Start bundles, http://www.marutan.net/rpcemu/easystart.html
- RISC OS 5.30 from RISC OS Open, https://www.riscosopen.org/content/downloads
  (under RISC OS Open's licences; see [rpcemu-setup.md](rpcemu-setup.md))

## lint.py, relay.py, netpeer.py, build.py and test_relay.py

No outside format or code. These use only Python's standard library, and
the network messages are this project's own, described in
[network-play.md](network-play.md).

## Not tools, but not ours either

`src/shared/DrWimp.bas` is the Dr Wimp 5.04 library, a third-party BASIC
library from https://drwimp.archivemag.co.uk/, kept as released apart from
the trimming `build.py` does when it builds each app.
