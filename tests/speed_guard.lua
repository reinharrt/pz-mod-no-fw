local client, server = false, false
local sleeping = false
local speed = 1
local writes = 0
local time = { multiplier = 1 }
function isClient() return client end
function isServer() return server end
function getGameTime() return time end
function getGameSpeed() return speed end
function setGameSpeed(value)
    speed = value
    time.multiplier = 1
    writes = writes + 1
end
function time:setMultiplier(value) self.multiplier = value end
function time:getTrueMultiplier() return self.multiplier end
function time:getMultiplier()
    if sleeping and not client and not server then return 200 end
    return self.multiplier
end

local function event()
    local callbacks = {}
    return {
        Add = function(callback) table.insert(callbacks, callback) end,
        Remove = function(callback)
            for index = #callbacks, 1, -1 do
                if callbacks[index] == callback then table.remove(callbacks, index) end
            end
        end,
        trigger = function()
            for _, callback in ipairs(callbacks) do callback() end
        end,
    }
end
Events = { OnTickEvenPaused = event(), OnTick = event(), OnGameStart = event() }

assert(loadfile(arg and arg[1] or "42/media/lua/client/NoFastForwardSolo.lua"))()

-- Simulate an auto-speed mod loaded after this script, before the save starts.
local autoSpeed = false
Events.OnTick.Add(function()
    if autoSpeed then
        speed = 4
        time.multiplier = 40
    end
end)
Events.OnGameStart.trigger()

for _, activity in ipairs({"idle", "reading", "crafting", "waiting"}) do
    for _, selection in ipairs({{2, 5}, {3, 20}, {4, 40}, {1, 40}, {4, 1}}) do
        speed, time.multiplier = selection[1], selection[2]
        Events.OnTickEvenPaused.trigger()
        assert(speed == 1 and time.multiplier == 1, activity .. ": awake fast-forward must stop")
    end
end

for _, state in ipairs({{0, 1}, {1, 1}, {1, 0.5}}) do
    speed, time.multiplier, writes = state[1], state[2], 0
    Events.OnTickEvenPaused.trigger()
    Events.OnTick.trigger()
    assert(speed == state[1] and time.multiplier == state[2], "preserve pause, normal speed, and slow motion")
    assert(writes == 0, "do not reset controls when no acceleration is active")
end

for _ = 1, 3 do
    autoSpeed = true
    Events.OnTick.trigger()
    assert(speed == 1 and time.multiplier == 1, "late tick enforcement must beat an earlier auto-speed callback")
end
autoSpeed = false

sleeping = true
speed, time.multiplier = 4, 40
Events.OnTickEvenPaused.trigger()
assert(time:getMultiplier() == 200, "native sleep acceleration must remain active")
sleeping = false
Events.OnTickEvenPaused.trigger()
assert(speed == 1 and time:getMultiplier() == 1, "waking must return to normal speed")

for _, mode in ipairs({"client", "server"}) do
    client, server = mode == "client", mode == "server"
    speed, time.multiplier, writes = 4, 40, 0
    Events.OnGameStart.trigger()
    Events.OnTickEvenPaused.trigger()
    Events.OnTick.trigger()
    assert(speed == 4 and time.multiplier == 40 and writes == 0, mode .. ": multiplayer must remain untouched")
end
local gameDir = os.getenv("PZ_GAME_DIR")
if gameDir then
    client, server = false, false
    MainScreen = { instance = { inGame = true, getIsVisible = function() return false end } }
    Keyboard = { KEY_ESCAPE = 1 }
    KeybindId = {
        PAUSE = "Pause", NORMAL_SPEED = "Normal Speed",
        FAST_FORWARD_X1 = "Fast Forward x1", FAST_FORWARD_X2 = "Fast Forward x2",
        FAST_FORWARD_X3 = "Fast Forward x3",
    }
    function getCore()
        return { isKey = function(_, binding, key) return binding == key end }
    end
    Events.OnKeyPressed = event()
    assert(loadfile(gameDir .. "/media/lua/client/ISUI/SpeedControlsHandler.lua"))()
    for _, binding in ipairs({KeybindId.FAST_FORWARD_X1, KeybindId.FAST_FORWARD_X2, KeybindId.FAST_FORWARD_X3}) do
        SpeedControlsHandler.onKeyPressed(binding)
        assert(speed > 1 and time.multiplier > 1, "vanilla keybinding must request fast-forward")
        Events.OnTickEvenPaused.trigger()
        assert(speed == 1 and time.multiplier == 1, "guard must cancel vanilla fast-forward")
    end
    SpeedControlsHandler.onKeyPressed(KeybindId.PAUSE)
    Events.OnTickEvenPaused.trigger()
    assert(speed == 0, "vanilla pause key must remain usable")
    SpeedControlsHandler.onKeyPressed(KeybindId.PAUSE)
    assert(speed == 1, "vanilla resume must remain usable")
    print("PASS: installed vanilla F4-F6 handler and pause/resume")
end
print("PASS: actual solo script; idle/actions; speed controls; late tick; sleep/wake; pause; multiplayer unchanged")
