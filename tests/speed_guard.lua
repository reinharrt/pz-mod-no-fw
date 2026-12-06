local client, server = false, false
local callback
local time = { multiplier = 20, sleep = 1, fps = 1, writes = 0 }
function isClient() return client end
function isServer() return server end
function getGameTime() return time end
function time:setMultiplier(value)
    self.multiplier = value
    self.writes = self.writes + 1
end
function time:getTrueMultiplier() return self.multiplier end
function time:getMultiplier() return self.multiplier * self.sleep * self.fps * 0.8 end
Events = { OnTickEvenPaused = { Add = function(fn) callback = fn end } }

local function loadMod()
    assert(loadfile("42/media/lua/shared/NoFastForwardMP.lua"))()
end

loadMod()
assert(callback == nil, "single player must remain untouched")
assert(time.multiplier == 20 and time.writes == 0, "solo fast-forward must remain untouched")
for _, role in ipairs({"server", "client"}) do
    client, server = role == "client", role == "server"
    callback = nil
    loadMod()
    assert(callback, role .. " must register a callback")
    for _, fps in ipairs({0, 0.5, 1, 2}) do
        time.fps = fps
        for _, minutesPerDay in ipairs({15, 30, 60, 1440}) do
            local acceleration = 40 / (30 / minutesPerDay)
            for _, base in ipairs({0, 0.5, 1, 5, 20, 40}) do
                time.multiplier = base
                time.writes = 0
                for _, sleep in ipairs({1, acceleration, acceleration, 1, acceleration, 1}) do
                    time.sleep = sleep
                    callback()
                    local expected = math.min(base, 1)
                    assert(time.multiplier == expected, role .. ": cap base speed only")
                    assert(time.sleep == sleep, role .. ": native sleep factor must remain untouched")
                    assert(math.abs(time:getMultiplier() - expected * sleep * fps * 0.8) < 0.00001,
                        role .. ": preserve sleep acceleration and restore normal speed after waking")
                end
                assert(time.writes == (base > 1 and 1 or 0),
                    role .. ": avoid changing pause, slow motion, or an already normal multiplier")
            end
        end
    end
end
print("PASS: actual mod; solo; grinding cap; sleep/wake; pause; slow motion; day length; FPS")
