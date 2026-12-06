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

local player = {}
function getPlayer() return player end
IsoPlayer = { allPlayersAsleep = function() return sleeping end }
local function button()
    return {
        visible = true,
        setVisible = function(self, value) self.visible = value end,
    }
end
local buttons = { button(), button(), button(), button(), button() }
local controls = {
    getControls = function()
        return {
            size = function() return #buttons end,
            get = function(_, index) return buttons[index + 1] end,
        }
    end,
}
UIManager = { getSpeedControls = function() return controls end }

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
        assert(buttons[1].visible and buttons[2].visible, "pause and play must remain visible")
        assert(not buttons[3].visible and not buttons[4].visible and not buttons[5].visible,
            activity .. ": fast-forward HUD buttons must be hidden while awake")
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
assert(buttons[3].visible and buttons[4].visible and buttons[5].visible,
    "sleeping restores fast-forward HUD buttons")
sleeping = false
Events.OnTickEvenPaused.trigger()
assert(speed == 1 and time:getMultiplier() == 1, "waking must return to normal speed")
assert(not buttons[3].visible and not buttons[4].visible and not buttons[5].visible,
    "waking hides fast-forward HUD buttons again")

local nativeButtons = buttons
buttons = { button(), button(), button(), button(), button(), button() }
Events.OnTickEvenPaused.trigger()
assert(buttons[1].visible and buttons[2].visible and buttons[3].visible,
    "debug step, pause, and play stay visible on the debug speed bar")
assert(not buttons[4].visible and not buttons[5].visible and not buttons[6].visible,
    "debug speed bar hides only fast-forward")
buttons = nativeButtons

local savedControls = controls
controls = nil
Events.OnTickEvenPaused.trigger()
controls = savedControls
player = nil
Events.OnTickEvenPaused.trigger()
player = {}

for _, mode in ipairs({"client", "server"}) do
    client, server = mode == "client", mode == "server"
    speed, time.multiplier, writes = 4, 40, 0
    Events.OnGameStart.trigger()
    Events.OnTickEvenPaused.trigger()
    Events.OnTick.trigger()
    assert(speed == 4 and time.multiplier == 40 and writes == 0, mode .. ": multiplayer must remain untouched")
end
for _, entry in ipairs(buttons) do entry.visible = true end
client, server = true, false
Events.OnTickEvenPaused.trigger()
for _, entry in ipairs(buttons) do
    assert(entry.visible, "multiplayer HUD must remain untouched")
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
print("PASS: actual solo script; awake HUD hidden; pause/play visible; sleep/wake HUD; debug HUD; speed guard; multiplayer unchanged")
