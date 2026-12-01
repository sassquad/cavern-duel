Cavern Duel
===========

A two-player maze game for RISC OS, by Graeme and Stephen Scott.
Website: https://www.sassquad.net/cavernduel

!CavenDuel is the game and !CavernEd is its cave editor. Icons is a
Draw file showing every item, weapon and square in the game. Double-click
!CavenDuel, then click its icon on the icon bar. Click !Help for the
full instructions.


Installing
----------

Unpack this zip file on RISC OS, using !SparkFS or !Infozip, and copy
!CavenDuel, !CavernEd and Icons to your hard disc. Unpacking it on another
computer first would lose the RISC OS file types.


Playing on two machines
-----------------------

Install the game on both machines. They can be on the same network, or
anywhere on the internet. Each machine plays one player, so each player
needs their own machine and keyboard.

1. On one machine, choose the settings and cave, then click Host.
   Press H to play on your home network: the machine's address appears
   along the bottom of the menu. Or press I to play over the internet:
   a four-letter room code appears instead.
2. On the other machine, click Join, type that address or room code
   and press Return.

The game starts on both machines with the host's settings and cave, and
a message on each says which player it plays. Tab cancels while
connecting. During a game, Tab asks first, and both machines pause
while that player decides.

If the game says the Internet module isn't loaded, turn on TCP/IP in
Configure's Network settings and restart the machine. On a home network
the game connects on TCP port 30123, so a firewall on the host needs to
allow it. Over the internet, both machines connect out to the Cavern
Duel relay, so there's nothing to set up on your router. A room closes
if nobody joins it within 15 minutes.


Playing in an emulator
----------------------

Over the internet, the game works in RPCEmu as it is. To host a game on
your home network in RPCEmu:

- In the emulator's Settings, under NAT Port Forwarding Rules, forward
  TCP port 30123 to port 30123.
- The other player types your computer's network address, not the one
  RISC OS has (the game says so instead of showing it).
- Allow RPCEmu through your computer's firewall when it asks.
