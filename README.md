<p align="center"><img src="images/banner.png" alt="GSC-X: write, compile and decompile Call of Duty scripts"></p>

GSC-X is a Windows toolkit for Call of Duty's GSC scripts. It has an editor with its own compiler and decompiler, a script loader for Call of Duty: WWII, and two ready-made WWII menus.

> [!WARNING]
> For **private and local matches only**. The WWII loader changes the running game, so there is a ban risk even there. Remove `version.dll` before you play online.

![GSC Studio with a compiled WWII script](images/editor.png)

## What's inside

| File or folder | What it is |
| --- | --- |
| `GSCStudio.exe` | The editor, compiler and decompiler. Nothing to install |
| `loader/version.dll` | The script loader for WWII 2.20 (Steam) |
| `scripts` | The Synergy menus for WWII multiplayer and zombies, compiled |
| `source` | The source of both menus |
| `examples` | A hello world script for each game that can load one |
| `licences` | Credits and licences |

## Features

- Syntax highlighting, tabs, project folders, find and replace
- Mistakes marked while you type
- Compile one script with **F7**, or a whole folder with **Ctrl+F7**
- Decompile scripts back into readable source
- Unpack scripts from WWII's unsigned campaign fastfiles
- The editor only works on files. It never touches a running game

### Mistakes are marked while you type

![An error marked in the editor](images/errors.png)

### Compiled scripts open as source

![A decompiled WWII script](images/decompile.png)

### Switch between games

![A Black Ops III script](images/black-ops-3.png)

## Supported games

| Game | Compile | Decompile | Loading scripts into the game |
| --- | :---: | :---: | --- |
| **WWII** | ✅ | ✅ | The loader in this repo |
| **Black Ops III** | ✅ | ✅ | Official Mod Tools |
| **Black Ops 4** | ✅ | ✅ | Shield client (experimental) |
| **MWIII** (8A) | ✅ | ✅ | None known |
| **MWIII** (8B) | ✅ | ❌ | None known |
| **Cold War** | ✅ | ❌ | None known |
| **Black Ops 6** | ✅ | ❌ | None known |
| **Black Ops 7** | ✅ | ❌ | None known |
| **MW2 (IW4x)** | Experimental | MW3 format | Plain `.gsc` files |

**Tested in a real game so far:** a WWII hello world script in a private multiplayer match. The Synergy menus still need full testing in the game, and the other games' examples compile but have not been run there.

## Get started

1. Click **Code > Download ZIP** and extract it.
2. Open `GSCStudio.exe`. Windows may show a warning, because the program is not signed.
3. Choose your game on the right.
4. Open a script from `examples`, or press **Ctrl+N** for a new one.
5. Press **F7** to compile, and choose the file ending: `.gscbin` (`.gscc` for some games) or `.gsc`. Both hold the same compiled script. It is saved in a folder called `compiled`.

## Load scripts in WWII

1. Close WWII.
2. Copy `loader/version.dll` into the WWII folder, usually
   `C:\Program Files (x86)\Steam\steamapps\common\Call of Duty WWII`
3. In that folder, make a folder called `GSCLoader\scripts` and copy the `.gscbin` files from `scripts` into it. Your own `.gsc` files work too.
4. Start the game from Steam and open a private match lobby.
5. Wait for `READY` in `GSCLoader.log`, then start the match.

| `GSCLoader.log` says | Meaning |
| --- | --- |
| `READY` | The script starts with the next match |
| `LOADED` | The game has read it |
| `WAITING` | It needs something this mode has not loaded, such as the zombies menu in multiplayer |
| `FAILED` | Something is wrong. The reason is on the same line |

**To remove it,** close the game and delete `version.dll`, `GSCLoader.log` and the `GSCLoader` folder.

### Menu controls

| Action | Button |
| --- | --- |
| Open | Aim + melee |
| Move | Aim / fire |
| Select | Use |
| Back | Melee |
| Sliders | Grenade buttons |

Scripts run on the host's game, so the menus work in matches you host. In multiplayer, the host can give other players a smaller menu: **All Players > their name > Guest Menu**.

## Guides for other games

[README.txt](README.txt) has step-by-step guides for Black Ops III, IW4x and Black Ops 4.

## Your first WWII script

```c
init()
{
    level thread welcome();
}

welcome()
{
    while ( true )
    {
        level waittill( "connected", player );
        player thread on_spawn();
    }
}

on_spawn()
{
    self endon( "disconnect" );

    while ( true )
    {
        self waittill( "spawned_player" );
        wait 1;
        self iprintlnbold( "My first script!" );
    }
}
```

## Credits and licences

- **Synergy** is by [SyndiShanX](https://github.com/SyndiShanX/Synergy-GSC-Menu), under the **GPL-3.0**. The menus here are modified versions and not the author's own work, so please don't report their problems to SyndiShanX. If you share them, include the `source` and `licences` folders.
- **Dear ImGui** by Omar Cornut (MIT) draws the interface.
- **[Atian Tools](https://github.com/ate47/atian-cod-tools)** and **[gsc-tool](https://github.com/xensik/gsc-tool)** were the references for the script formats.
- The MIT [LICENSE](LICENSE) does not cover the Synergy menus. Details are in [licences](licences).

This is a fan project. It is not affiliated with or endorsed by Activision or its studios.
