# Cavern Duel

A two-player maze game for RISC OS, by Graeme and Stephen Scott (1994–2026).

![Two players exploring different parts of the Stonehenge cave, each with their own half of the screen](docs/images/game.png)

Cavern Duel puts you and your opponent in a labyrinth of cave tunnels. The
objective is simple: find and kill your opponent before they do the same to you.

**[Download the latest release](https://github.com/sassquad/cavern-duel/releases/latest)**
· [Website](https://www.sassquad.net/cavernduel)

## The game

The screen is split in two, with player 1 at the top and player 2 below. Each
half shows an overhead view of that player roaming the caves, collecting food,
weapons and armour. What you pick up improves your chances when you finally
meet in battle.

To the right of each half is a status panel. Your weapon is at the top, and
two bars show your energy and your armour. In the middle is a magic map
showing roughly where your opponent is.

Some weapons are better than others: they can be thrown, fired or brandished,
and it's up to you to find out which work best. Potion bottles are everywhere,
but not all of them help. Red bottles and food give you energy. Green bottles
and magic teleports take you somewhere random in the caves. Staircases take you
to fixed places, including areas you can't otherwise reach. You can't walk over
dead spaces, but you can fire across them.

![The main menu, with settings for food, teleports, weapons and shields](docs/images/menu.png)

Before a game, the main menu sets how much food, how many weapons, shields and
teleports are scattered through the caves, for an easier or harder game.

### Features

- Two players on one keyboard, or each on their own machine over a home
  network or the internet
- Many kinds of weapon
- Good (and bad) potions
- A map showing roughly where your opponent is
- Several caves to choose from, and an editor to make your own
- Settings for an easier or harder game
- Choose your own keys, kept for next time
- Plays in your desktop's own screen mode, without changing to mode 12

### Controls

| Player 1 (top) | Action | Player 2 (bottom) |
| :---: | :---: | :---: |
| Z | Left | B / Keypad 1 |
| X | Right | N / Keypad 2 |
| F | Up | K / Keypad 6 |
| C | Down | M / Keypad 3 |
| G | Fire | L / Keypad + |

These are the standard keys. To choose your own, click **Keys** on the main
menu, then **Change keys**: each player presses their five keys in turn, and
they're kept for next time. **Standard keys** puts these back.

![The Keys screen, with each player's keys and the Change keys, Standard keys and Back to menu buttons](docs/images/keys.png)

During a game, Q switches the sound off and on again (Quiet), Delete pauses
and Copy carries on. Tab returns to the main menu. It asks first, because the
game is lost when you leave it.

![The question Tab asks: Return to the menu? Y - Yes, N - No](docs/images/tab-question.png)

### Playing on two machines

Each player can use their own machine, on the same home network or anywhere on
the internet. One player clicks **Host**. They press H for a home network,
and their machine's address appears, or I for the internet, and a four-letter
room code appears. The other player clicks **Join** and types the address or
code. Games over the internet go through a small relay at relay.sassquad.net,
so there's nothing to set up on your router.

Both machines need the same version of the game, and the Internet module
(TCP/IP turned on in Configure). The ReadMe in the release explains more,
including playing in an emulator.

## The cave editor

![The cave editor: a screen being drawn with walls, items and a player, the Map window below it and the Game Icons window to the right](docs/images/editor.png)

`!CavernEd` is a multitasking desktop editor for making your own caves. A cave
is 32 screens, 8 across and 4 down, each a grid of 16 by 16 squares. Click a
screen in the Map window to edit it. Choose paths, walls, items, teleports and
the players' start positions from the Game Icons window. Select draws and
Adjust erases, and you can hold either button down to keep drawing. The
included caves are a good place to start. Load your cave into the game with
**Load cave** on the main menu, or drag it to the game's icon.

## Installing

Download from the [latest release](https://github.com/sassquad/cavern-duel/releases/latest):

- **`CavernDuel.zip`**: unpack it on RISC OS with SparkFS or InfoZip, then
  copy `!CavenDuel` and `!CavernEd` to your hard disc. Unpacking it on another
  computer first would lose the RISC OS file types.
- **`CavernDuel.adf`**: an 800K floppy disc image with the same files, for
  emulators such as RPCEmu and Arculator, or to write to a floppy disc.
  `CavernDuel-adf.zip` is the same image zipped.

Double-click `!CavenDuel`, then click its icon on the icon bar to play.
`!Help` inside it has the full instructions.

## Compatibility

Cavern Duel is written in BBC BASIC. It has been tested in RPCEmu on RISC OS
3.71, 5.27 and 5.30, but not yet on real hardware. It is 32-bit safe, so it
should run on a Raspberry Pi with RISC OS 5.

## History

Most of the game was written in 1994, with changes in 1997 and 1998 and minor
ones in 2007 and 2011. In November 2026 it was brought up to date:

- network play, on a home network or over the internet
- any desktop screen mode, with sharp pixels
- both apps moved to the latest Dr Wimp library, so the editor's windows no
  longer open off the screen
- a floppy disc image, and fixes for caves without a border

The version history is in `!Help`, and each release's notes are on the
[releases page](https://github.com/sassquad/cavern-duel/releases).

### Ideas for the future

- User-definable keys: WASD is now the standard
- Better graphics
- Players side by side rather than one above the other, with taller sprites

## Credits

By Graeme and Stephen Scott. The desktop front end uses
[Dr Wimp](https://drwimp.archivemag.co.uk/) 5.04.

The game is dedicated to Mary Scott (1944–2010), who always enjoyed playing
JCB Digger, Spectapede, Strike Force Harrier and many other games. A wonderful
mum, sadly missed.

## Developing

The source is BBC BASIC kept as plain text, built into the RISC OS apps with
Python tools, and tested in RPCEmu.
[docs/development.md](docs/development.md) explains the setup, the build and
the code.
