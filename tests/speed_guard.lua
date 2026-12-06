local client, server = false, false
local callback
local time = { multiplier = 1, sleep = 1, fps = 1 }
function isClient() return client end
function isServer() return server end
function getGameTime() return time end
function time:setMultiplier(value) self.multiplier = value end
function time:getMultiplierInMenu() return self.fps * 0.8 end
function time:getMultiplier() return self.multiplier * self.sleep * self.fps * 0.8 end
Events = { OnTickEvenPaused = { Add = function(fn) callback = fn end } }

local function loadMod()
    assert(loadfile("42/media/lua/shared/NoFastForwardMP.lua"))()
end

loadMod()
assert(callback == nil, "single player must remain untouched")
assert(time.multiplier == 1, "single player multiplier must remain untouched")
for _, role in ipairs({"server", "client"}) do
    client, server = role == "client", role == "server"
    callback = nil
    loadMod()
    assert(callback, role .. " must register a callback")
    for _, fps in ipairs({0.5, 1, 2}) do
        time.fps = fps
        for _, minutesPerDay in ipairs({15, 30, 60, 1440}) do
            local acceleration = 40 / (30 / minutesPerDay)
            time.multiplier = 20
            for _, sleep in ipairs({1, acceleration, acceleration, 1, acceleration, 1, 0.5}) do
                time.sleep = sleep
                callback()
                local effective = time:getMultiplier() / time:getMultiplierInMenu()
                assert(math.abs(effective - math.min(1, sleep)) < 0.00001,
                    role .. ": speed must be capped, including after waking")
            end
        end
    end
    time.fps = 0
    callback()
    assert(time.multiplier == 1, "zero delta must not divide by zero")
end
print("PASS: actual mod file; solo; server/client; sleep/wake; day length; FPS; zero delta")
