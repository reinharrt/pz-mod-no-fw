# No Fast Forward MP

An unofficial Project Zomboid Build 42 mod that blocks base time acceleration used to speed up multiplayer grinding, while preserving native sleep fast-forward. Reading, crafting, and other awake activities run at the normal base rate. Single player is unchanged.

**Mod ID:** `NoFastForwardMP`

**Status:** logic tested with mock APIs; live multiplayer and compatibility across Build 42 releases remain unverified.

## Download and install

Download **[NoFastForwardMP-v0.2.0.zip](https://github.com/reinharrt/pz-mod-no-fw/releases/download/v0.2.0/NoFastForwardMP-v0.2.0.zip)** from [Releases](https://github.com/reinharrt/pz-mod-no-fw/releases). Use the named mod ZIP under **Assets**, rather than GitHub's automatically generated **Source code** archives.

This is a preview release. Live multiplayer testing is still needed. Version 0.2.0 restores native sleep fast-forward; version 0.1.0 also suppressed sleep acceleration. Upgrade the server and every client together.

### 1. Copy the mod folder

1. Extract `NoFastForwardMP-v0.2.0.zip`. It contains a folder already named `NoFastForwardMP`; no renaming is needed.
2. On Windows, press **Win + R**, enter `%UserProfile%/Zomboid`, then open or create `mods`. On Linux, use `~/Zomboid/mods/`.
3. Copy the entire extracted `NoFastForwardMP` folder into `mods` on the host/server and every player's computer. Use the same release everywhere.

The final layout must be:

```text
Zomboid/
└── mods/
    ├── SomeOtherMod/
    │   └── ...
    └── NoFastForwardMP/
        ├── mod.info
        ├── common/
        └── 42/
            ├── mod.info
            └── media/lua/shared/NoFastForwardMP.lua
```

Keep both `mod.info` files in their original locations. Do not paste their contents into another mod's `mod.info`. Keep the folder named `42`: it selects the Build 42 files. Avoid an extra nested `NoFastForwardMP/NoFastForwardMP/` folder.

Use the player's/server's **Zomboid user-data folder**, not the Steam game installation folder.

### 2. Enable it on the server

**Hosting from the game:** stop the server, open **Host**, select your server profile, then open **Manage Settings > Edit Selected Settings > Mods**. Add **No Fast Forward MP**, save, and start the server again. Menu labels may vary by build.

**Dedicated server:** stop the server and edit `Zomboid/Server/<server-name>.ini` for the profile you actually start. Add the mod ID to the existing `Mods=` line, separated by a semicolon:

```ini
Mods=SomeOtherMod;NoFastForwardMP
```

If there are no other mods:

```ini
Mods=NoFastForwardMP
```

Edit the existing line instead of adding a second `Mods=` line. Start the server again and reconnect all players.

### 3. Check the installation

Check that reading or crafting while awake does not accelerate the base time rate. When everyone sleeps, native sleep fast-forward should still work if enabled in the server settings. After waking, awake activities should run at the normal base rate. If the mod is missing from the Mods list, check the folder layout, restart the game, and confirm that you are using Build 42.

The mod is not published on Steam Workshop and has **no Workshop ID**. Do not add its name or ID to `WorkshopItems=`. Every player must install it manually; the server will not download this local mod for them.

To update, stop the server/game and replace only the `NoFastForwardMP` folder with the new release on every machine. Leave other mods in place.

## How it works

On each multiplayer `OnTickEvenPaused` callback, the mod checks `getTrueMultiplier()` and resets values above 1 to 1. It leaves pause, slow motion, and an already normal base multiplier alone.

The engine applies native sleep acceleration separately, so the mod leaves that factor intact. Sleep remains controlled by the server's sleep settings and `FastForwardMultiplier`; the mod does not enable sleeping or force acceleration when its native conditions are not met. Day length still follows the server settings.

The mod does not edit game files or persist server configuration changes.

## Limitations and conflicts

- This caps base time acceleration, not XP rates or the duration of individual timed actions. It does not block instant-action cheats or mods that accelerate actions without changing the base time multiplier.
- It preserves the engine's native sleep acceleration only. A third-party sleep mod that uses the base multiplier can still conflict.
- Other mods that change time multipliers may conflict. Use one time controller.
- This is not anti-cheat and cannot stop modified clients from ignoring the script.
- Speed changes after the callback may take one tick to correct.
- This package layout does not support Build 41.

## Testing

Run from the repository root using Lua 5.1 or LuaJIT:

```sh
luajit tests/speed_guard.lua
```

The test loads the actual mod file with mock game APIs. It covers single player, server/client registration, blocked grinding acceleration, preserved sleep acceleration and sleep/wake transitions, pause, slow motion, day length, and FPS variation including zero. It does not establish network synchronisation or full engine behaviour.

For an in-game check, test reading or crafting while awake, native fast-forward while everyone sleeps, and normal awake speed after waking. Repeat with your server's day-length setting. Verify that single-player fast forward still works.

## Uninstall

Disable the mod on the server, restart, then remove its folder from the server and clients if desired.

## License and modpack permission

Original code and documentation are under the [MIT License](LICENSE), copyright 2026 reinharrt. You may copy, modify, redistribute, and include this mod in public or unlisted modpacks while retaining the copyright and license notice. Credit **No Fast Forward MP | reinharrt** and link this repository in the modpack's mod list.

This permission covers only this repository's original work. Project Zomboid remains the property of The Indie Stone. Use and distribution as a game mod remain subject to the game's policies; this repository's license does not waive them. See [NOTICE.md](NOTICE.md) for attribution and policy references.

This is an unofficial community mod, not sponsored or endorsed by The Indie Stone.
