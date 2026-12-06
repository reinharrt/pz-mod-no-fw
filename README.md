# No Fast Forward MP

An unofficial Project Zomboid Build 42 mod that caps multiplayer time acceleration at normal speed, including when all players sleep. Single player is unchanged.

**Mod ID:** `NoFastForwardMP`

**Status:** logic tested with mock APIs; live multiplayer and compatibility across Build 42 releases remain unverified.

## Download and install

Download **[NoFastForwardMP-v0.1.0.zip](https://github.com/reinharrt/pz-mod-no-fw/releases/download/v0.1.0/NoFastForwardMP-v0.1.0.zip)** from [Releases](https://github.com/reinharrt/pz-mod-no-fw/releases). Use the named mod ZIP under **Assets**, rather than GitHub's automatically generated **Source code** archives.

This is an initial preview release. Live multiplayer testing is still needed.

### 1. Copy the mod folder

1. Extract `NoFastForwardMP-v0.1.0.zip`. It contains a folder already named `NoFastForwardMP`; no renaming is needed.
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

Compare clock speed while awake, while everyone sleeps, and after waking. It should not accelerate above the normal rate. If the mod is missing from the Mods list, check the folder layout, restart the game, and confirm that you are using Build 42.

The mod is not published on Steam Workshop and has **no Workshop ID**. Do not add its name or ID to `WorkshopItems=`. Every player must install it manually; the server will not download this local mod for them.

To update, stop the server/game and replace only the `NoFastForwardMP` folder with the new release on every machine. Leave other mods in place.

## How it works

On each multiplayer `OnTickEvenPaused` callback, the mod resets the base multiplier to 1, compares effective time speed against the FPS-adjusted normal rate, and compensates for acceleration above 1x. This accounts for the day-length factor used by sleep acceleration.

Your day-length setting still determines the normal duration of a day. Effective rates below 1x are not increased. The mod does not edit game files or persist server configuration changes.

## Limitations and conflicts

- Sleeping no longer skips the night quickly; players wait at the normal time rate.
- Other mods that change time multipliers may conflict. Use one time controller.
- This is not anti-cheat and cannot stop modified clients from ignoring the script.
- Speed changes after the callback may take one tick to correct.
- This package layout does not support Build 41.

## Testing

Run from the repository root using Lua 5.1 or LuaJIT:

```sh
luajit tests/speed_guard.lua
```

The test loads the actual mod file with mock game APIs. It covers single player, server/client registration, sleep/wake transitions, day length, FPS variation, an externally changed base multiplier, and zero delta. It does not establish network synchronisation or full engine behaviour.

For an in-game check, compare clock speed while awake, while all players sleep, and after waking. Repeat with your server's day-length setting. Verify that single-player fast forward still works.

## Uninstall

Disable the mod on the server, restart, then remove its folder from the server and clients if desired.

## License and modpack permission

Original code and documentation are under the [MIT License](LICENSE), copyright 2026 reinharrt. You may copy, modify, redistribute, and include this mod in public or unlisted modpacks while retaining the copyright and license notice. Credit **No Fast Forward MP — reinharrt** and link this repository in the modpack's mod list.

This permission covers only this repository's original work. Project Zomboid remains the property of The Indie Stone. Use and distribution as a game mod remain subject to the game's policies; this repository's license does not waive them. See [NOTICE.md](NOTICE.md) for attribution and policy references.

This is an unofficial community mod, not sponsored or endorsed by The Indie Stone.
