local function enforceNormalSpeed()
    if isClient() or isServer() then
        return
    end

    local time = getGameTime()
    if getGameSpeed() > 1 or time:getTrueMultiplier() > 1 then
        setGameSpeed(1)
        time:setMultiplier(1)
    end
end

local function onGameStart()
    if isClient() or isServer() then
        return
    end

    -- Run after speed changes registered by other mods during Lua loading.
    Events.OnTick.Remove(enforceNormalSpeed)
    Events.OnTick.Add(enforceNormalSpeed)
    enforceNormalSpeed()
    print("[NoFastForwardSolo] v0.3.0 active: awake fast-forward blocked; native sleep allowed")
end

Events.OnTickEvenPaused.Add(enforceNormalSpeed)
Events.OnGameStart.Add(onGameStart)
