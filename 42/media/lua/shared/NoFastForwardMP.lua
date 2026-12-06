if not isServer() and not isClient() then
    return
end

local function enforceNormalSpeed()
    local time = getGameTime()
    -- Native sleep acceleration is separate from this base multiplier.
    if time:getTrueMultiplier() > 1 then
        time:setMultiplier(1)
    end
end

Events.OnTickEvenPaused.Add(enforceNormalSpeed)
