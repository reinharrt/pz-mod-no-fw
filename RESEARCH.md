# Solo fast-forward restriction research

Reviewed 2026-12-06 for v0.3.1.

## Findings and decisions

- The reported target is single player. The v0.2.0 entry guard returned immediately in solo, so no speed restriction could run there. This is the primary defect, not evidence of a multiplayer bypass.
- The installed `media/lua/client/ISUI/SpeedControlsHandler.lua` sets both a selected speed and a GameTime multiplier for the normal fast-forward keybindings. `ISUI/ISBackButtonWheel.lua` calls the same Java speed controls for controller commands.
- Inspection of the installed `zombie.ui.SpeedControls` confirms that a selected speed and the GameTime multiplier are separate state. Reset both, rather than changing the multiplier alone.
- Inspection of the installed `zombie.GameTime.getMultiplier()` confirms that native solo sleep acceleration takes a separate path when all local players are asleep. Resetting manual speed selection does not remove this native sleep path.
- `OnTickEvenPaused` occurs before the normal update; `OnTick` callbacks occur later. Enforce at both points and attach the late guard at save start, after callbacks registered during Lua loading.
- Existing automatic fast-forward mods can select speed during actions. This informed a competing-callback regression test. No third-party source is copied or redistributed.

## HUD correction in v0.3.1

- The user confirmed that speed blocking already worked and requested the HUD change only.
- The installed `SpeedControls` constructor adds pause/play before its three fast-forward buttons; the optional debug step button precedes them. `UIElement.getControls()` exposes these native children, and `setVisible(boolean)` controls each button's visibility.
- Hide only the last three native speed-bar buttons while awake, restore them when all local players are asleep, and leave pause/play and the parent HUD alone. The speed restriction is unchanged.
- The HUD test rejects v0.3.0, verifies the normal and debug button layouts, and checks sleep/wake transitions plus a missing or replaced HUD.

## Sources

- [Official GameTime API](https://projectzomboid.com/modding/zombie/GameTime.html)
- [Official SpeedControls API](https://projectzomboid.com/modding/zombie/ui/SpeedControls.html)
- [OnTick event](https://pzwiki.net/wiki/OnTick)
- [Automatic Fast Forward, single-player variant and controls](https://steamcommunity.com/sharedfiles/filedetails/?id=3762198517)
- [ZomboidFixesB42 fast-forward implementation](https://github.com/tieeeeen1994/Zomboid-ZomboidFixesB42/blob/master/Contents/mods/ZomboidFixesB42/42.20/media/lua/server/ZomboidFixesB42_FastForward.lua), reviewed before the scope was corrected to solo. Its multiplayer vote implementation is not used here.

## Verification limits

The actual Lua script is tested with LuaJIT and mock APIs, including a HUD regression that rejects v0.3.0. The installed keyboard handler is also exercised where available. Bytecode inspection verifies API behavior but does not replace a live play session. In-game keyboard, mouse, controller, sleep, and wake flows remain unverified here.
