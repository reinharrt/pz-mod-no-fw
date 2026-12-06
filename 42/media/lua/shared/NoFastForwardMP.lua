if not isServer() and not isClient() then
    return
end

local function enforceNormalSpeed()
    local time = getGameTime()
    time:setMultiplier(1)

    local normal = time:getMultiplierInMenu()
    if normal <= 0 then
        return
    end

    -- Sleep acceleration also divides by the configured day-length ratio.
    local speed = time:getMultiplier() / normal
    if speed > 1 then
        time:setMultiplier(1 / speed)
    end
end

Events.OnTickEvenPaused.Add(enforceNormalSpeed)
