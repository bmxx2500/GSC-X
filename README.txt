GSC KIT: WWII, WITH GUIDES FOR OTHER CALL OF DUTY GAMES

GSCStudio.exe   The script editor and compiler, for every game below.
loader          version.dll, the WWII loader (2.2). Works with WWII 2.20 only.
scripts         The compiled Synergy menus, for WWII multiplayer and zombies.
source          The source of both menus.
examples        A hello world script for each game that can load scripts.
licences        Credits and licences.


WHICH GAME CAN DO WHAT

Game                  Compile   Decompile   Getting a script into the game
WWII                  yes       yes         The loader in this kit      (guide 1)
Black Ops III         yes       yes         Official Mod Tools          (guide 2)
IW4x (MW2)            check     MW3 format  Plain .gsc in a folder      (guide 3)
Black Ops 4           yes       yes         Shield client, experimental (guide 4)
MWIII 8A              yes       yes         No way that we know of      (guide 5)
MWIII 8B, Cold War,
Black Ops 6 and 7     yes       no          No way that we know of      (guide 5)

A script only works in the game it was written for. The Synergy menus and
version.dll are for WWII: do not put them in another game's folder.

Tested in a real game so far: WWII hello world, in a private multiplayer match.
Guides 2 to 4 follow each game's usual modding steps. The examples compile,
but have not been run in those games.


WRITING A SCRIPT (THE SAME FOR EVERY GAME)

1. Open GSCStudio.exe.
2. Choose the game first. Each game has its own functions and file format.
3. Press Ctrl+N for a new script, or Ctrl+O to open one from "examples".
4. Mistakes are marked while you type.
5. Press Ctrl+S to save, then F7 to compile. Choose .gscbin (.gscc for some
   games) or .gsc: both hold the same compiled script.
6. The result goes into a folder called "compiled": next to the script, or in
   the project folder if you have one open.


----------------------------------------------------------------------
GUIDE 1: CALL OF DUTY WWII
----------------------------------------------------------------------

Install the Synergy menus
1. Close WWII.
2. Copy version.dll from "loader" into the WWII folder:
   C:\Program Files (x86)\Steam\steamapps\common\Call of Duty WWII
3. Copy the .gscbin files from "scripts" into GSCLoader\scripts in that
   folder. Make the folder if it is not there. If a .gsc with the same name
   is already in it, delete that one: the loader picks the .gsc first.
4. Start the game from Steam and open a private match lobby.
5. Wait for READY in GSCLoader.log (in the WWII folder), then start the match.

Add your own script
1. Write it in GSC Studio with WWII chosen. It needs init() or main().
   examples\wwii\hello_world.gsc is a good start.
2. Press F7 to check it.
3. Copy the .gsc or the .gscbin into GSCLoader\scripts.
4. In the lobby, wait for a new READY line, then start the match.

Words in GSCLoader.log
READY     The script was added and starts with the next match.
LOADED    The game has read it.
WAITING   It needs game scripts that this mode has not loaded. This is normal
          for the zombies menu in multiplayer.
FAILED    Something is wrong. The reason is on the same line.

Synergy controls
Open: aim + melee.  Move: aim / fire.  Select: use.  Back: melee.
Sliders: grenade buttons.

Other players (multiplayer)
The menu runs on the host's game. The host can give a player a smaller menu:
All Players > the player's name > Guest Menu. They install nothing.

Remove it
Close the game, then delete version.dll, GSCLoader.log and the GSCLoader folder.


----------------------------------------------------------------------
GUIDE 2: BLACK OPS III (STEAM, WITH YOUR OWN MAP)
----------------------------------------------------------------------

The Mod Tools compile the script themselves, so you give them the .gsc source.
GSC Studio is for writing and checking it.

1. In Steam, open Library > Tools and install "Call of Duty: Black Ops III -
   Mod Tools". You need the game too.
2. Start the Mod Tools launcher and create a zombies map, or use one you have.
   Below, "zm_mymap" stands for its name.
3. Copy examples\bo3\hello_world.gsc into this folder in the Black Ops III
   folder:
   usermaps\zm_mymap\scripts\zm
4. Open usermaps\zm_mymap\zone_source\zm_mymap.zone in a text editor and add
   this line below the other scriptparsetree lines:
   scriptparsetree,scripts/zm/hello_world.gsc
5. Open usermaps\zm_mymap\scripts\zm\zm_mymap.gsc and add this line below the
   other #using lines at the top:
   #using scripts\zm\hello_world;
6. In the launcher, tick your map, then Compile, Light and Link, and press
   Build. After that, a script change only needs Link.
7. Tick Run to start the map. "Hello World!" shows after you spawn.

If it does not work, read the red lines in the launcher's output first.
If GSC Studio cannot find a file such as scripts\shared\shared.gsh, the Mod
Tools are not fully installed: those files are in share\raw.


----------------------------------------------------------------------
GUIDE 3: MODERN WARFARE 2 WITH IW4X
----------------------------------------------------------------------

IW4x reads plain .gsc files. Do not give it a compiled file.

1. Install IW4x, using your own copy of Modern Warfare 2 (2009).
2. In the IW4x folder, make this folder if it is not there:
   userraw\scripts
3. Copy examples\iw4x\hello_world.gsc into it.
4. Start IW4x and host a private match. You must be the host.
5. "Hello World!" shows after you spawn.

IW4x is experimental in GSC Studio. It checks against Modern Warfare 3, which
is close but not the same, so a function it accepts may be missing in IW4x.


----------------------------------------------------------------------
GUIDE 4: BLACK OPS 4 WITH SHIELD (EXPERIMENTAL)
----------------------------------------------------------------------

The normal game does not load scripts. The Shield client can. Its guide is at
https://shield-bo4.gitbook.io/document/modding

1. Install Shield by following its own guide, with your own copy of the game.
2. In the Black Ops 4 folder, make this folder if it is not there:
   project-bo4\mods
3. Copy the whole folder examples\bo4\hello_world into it. You should get:
   project-bo4\mods\hello_world\metadata.json
   project-bo4\mods\hello_world\hello_world.gsc
4. Start the game through Shield and play a zombies match.
   If it was already open, type reload_mods in its console from the main menu.

To change it
1. Open examples\bo4\hello_world_source.gsc in GSC Studio with Black Ops 4
   chosen, edit it and press F7.
2. Copy the compiled file (it ends in .gscc) into the mod folder and rename it
   to hello_world.gsc, replacing the old one.

Note: in this mod, hello_world.gsc is the COMPILED script. Shield also uses its
own format, GSIC, which GSC Studio cannot make. If Shield does not accept our
file, compile the source with Atian Tools instead:
https://github.com/ate47/atian-cod-tools


----------------------------------------------------------------------
GUIDE 5: COLD WAR, MWIII, BLACK OPS 6 AND BLACK OPS 7
----------------------------------------------------------------------

There is no install guide, because these games have no mod tools and we know of
no safe way to load your own scripts in them. They are also online games with
active anti-cheat, so do not try the WWII loader or an injector on them.

What you can do
1. Choose the game in GSC Studio, then write a script and press F7 to compile.
2. MWIII 8A only: use "Decompile file" to turn a compiled script into source.


----------------------------------------------------------------------
PLEASE READ
----------------------------------------------------------------------

Private or local matches only. Changing a running game carries a ban risk even
there. Remove version.dll before you play WWII online.
Only play modded matches with people who know they are modded.
Scripts run on the host's game, so they do nothing when you join someone else.
The Synergy menus have not been fully tested in the real game.

CREDITS
Synergy is by SyndiShanX, licensed under the GNU GPL v3:
https://github.com/SyndiShanX/Synergy-GSC-Menu
These are modified versions, not the author's own. If you share them, keep
the "source" and "licences" folders with them.
