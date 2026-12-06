# No Fast Forward MP

An unofficial Project Zomboid Build 42 mod that caps multiplayer time acceleration at normal speed, including when all players sleep. Single player is unchanged.

**Mod ID:** `NoFastForwardMP`

**Status:** logic tested with mock APIs; live multiplayer and compatibility across Build 42 releases remain unverified.

## Install locally

1. Download this repository as a ZIP, extract it, and rename `pz-mod-no-fw-main` to `NoFastForwardMP`.
2. Copy that folder into `%UserProfile%/Zomboid/mods/` on Windows or `~/Zomboid/mods/` on Linux. Install the same copy on the server and every client.
3. Check the folder layout:

```text
Zomboid/mods/NoFastForwardMP/
├── mod.info
├── common/
└── 42/
    ├── mod.info
    └── media/lua/shared/NoFastForwardMP.lua
```

For a hosted game, enable **No Fast Forward MP** in the server's Mods settings. For a dedicated server, append its ID to the active server profile's `Mods=` list. Keep existing IDs, separated by semicolons:

```ini
Mods=ExistingMod;NoFastForwardMP
```

With no other mods, use `Mods=NoFastForwardMP`. Restart the server and reconnect all players.

This mod is not published on Steam Workshop and has no Workshop ID. Local installation does not automatically download the mod to players.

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
