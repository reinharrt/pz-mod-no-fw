# No Fast Forward Solo

A Project Zomboid Build 42 single-player mod that blocks fast-forward whenever you are awake, including standing idle, reading, crafting, or waiting. Native sleep fast-forward still works. Pause and normal speed remain available. Multiplayer is unchanged.

**Mod ID:** `NoFastForwardSolo`

**Status:** preview. Regression tests pass with mock game APIs; a live single-player session has not been tested here.

## Download and install

1. Download **[NoFastForwardSolo-v0.3.0.zip](https://github.com/reinharrt/pz-mod-no-fw/releases/download/v0.3.0/NoFastForwardSolo-v0.3.0.zip)** from [Releases](https://github.com/reinharrt/pz-mod-no-fw/releases). Choose the named ZIP under **Assets**, not a Source code archive.
2. Extract it. The ZIP already contains a folder named **NoFastForwardSolo**.
3. On Windows, press **Win + R**, enter `%UserProfile%/Zomboid`, then open or create `mods`. On Linux, use `~/Zomboid/mods/`.
4. Copy the entire extracted **NoFastForwardSolo** folder into `mods`. Keep other mods in their own folders.
5. Restart the game. Enable **No Fast Forward Solo** in the main-menu Mods list.
6. For an existing save, open **Load**, select the save, open **More > Choose Mods**, enable **No Fast Forward Solo**, apply, and load the save. Labels may vary by build. Enabling a mod only in the main-menu list may not enable it for an existing save.

Expected layout:

```text
Zomboid/mods/NoFastForwardSolo/
├── mod.info
├── common/
└── 42/
    ├── mod.info
    └── media/lua/client/NoFastForwardSolo.lua
```

Keep both `mod.info` files where they are. Do not paste them into another mod's file. Keep the folder named `42`, and avoid an extra `NoFastForwardSolo/NoFastForwardSolo/` nesting level. Install into the Zomboid user-data folder, not the Steam game directory.

There is no Steam Workshop ID. This is a local single-player mod and needs no server configuration.

## Upgrading from the earlier MP releases

Versions 0.1.0 and 0.2.0 targeted multiplayer and deliberately skipped solo. They cannot enforce this single-player rule.

Disable **No Fast Forward MP** and remove its old `NoFastForwardMP` folder while the game is closed. Install the new `NoFastForwardSolo` folder and enable the new mod ID for your save. Do not merge the two folders. The GitHub repository URL stays the same.

## Behavior

- Awake: selecting any fast-forward level returns speed controls and the base time multiplier to normal on the next guard callback, even when no action is running.
- Sleeping: the game's native automatic sleep acceleration remains active. The mod does not modify sleep mechanics or day length.
- Waking: awake fast-forward is blocked again.
- Pause and slow motion: preserved when no acceleration is active.
- Multiplayer: left unchanged.

The guard runs in `OnTickEvenPaused` and at the end of the initially registered `OnTick` callbacks. It resets both the selected speed-control state and the time multiplier. This covers the standard speed selections made by the clock buttons, F4-F6, and the controller wheel; it does not hide those controls.

At save start, look for this line in `Zomboid/console.txt`:

```text
[NoFastForwardSolo] v0.3.0 active: awake fast-forward blocked; native sleep allowed
```

If the line is missing, confirm that the mod is enabled for that save and that the folder layout is correct. To check behavior, stand still and try every fast-forward level, repeat while reading or crafting, then sleep and wake up. Pause should still work.

## Compatibility and limits

Build 42 only. Disable other automatic time-control mods, or load this mod after them. A mod that replaces the game loop or registers later speed-changing callbacks can conflict. This is a gameplay restriction, not anti-cheat; it does not undo mods that directly shorten actions or change XP.

## Tests and research

Run from the repository root with Lua 5.1 or LuaJIT:

```sh
luajit tests/speed_guard.lua
```

Tests cover solo idle/action speed selections, mismatched control/multiplier state, a competing earlier tick callback, sleep/wake behavior, pause, slow motion, and unchanged multiplayer behavior. They load the actual mod file. The previous v0.2.0 script fails the solo regression.

[RESEARCH.md](RESEARCH.md) records the existing mods, official API references, and installed game code inspected for this revision. No code from another mod is included.

## Uninstall

Disable **No Fast Forward Solo** for the save, close the game, then remove its folder if desired.

## License and modpack permission

Original code and documentation use the [MIT License](LICENSE), copyright 2026 reinharrt. You may copy, modify, redistribute, and include this mod in public or unlisted modpacks while retaining the copyright and license notice. Credit **No Fast Forward Solo | reinharrt** and link this repository in the modpack's mod list.

Project Zomboid belongs to The Indie Stone. This license covers only this repository's original work and does not waive the game's policies. See [NOTICE.md](NOTICE.md).

This is an unofficial community mod, not sponsored or endorsed by The Indie Stone.
