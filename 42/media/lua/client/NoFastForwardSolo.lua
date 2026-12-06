local function updateFastForwardHud()
    local controls = UIManager.getSpeedControls()
    if not controls then
        return
    end

    local buttons = controls:getControls()
    local count = buttons:size()
    if count < 5 then
        return
    end

    local visible = getPlayer() ~= nil and IsoPlayer.allPlayersAsleep()
    -- The native speed bar ends with the three fast-forward buttons.
    for index = count - 3, count - 1 do
        buttons:get(index):setVisible(visible)
    end
end

local function enforceNormalSpeed()
    if isClient() or isServer() then
        return
    end

    updateFastForwardHud()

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
    print("[NoFastForwardSolo] v0.3.1 active: awake fast-forward buttons hidden; native sleep allowed")
end

Events.OnTickEvenPaused.Add(enforceNormalSpeed)
Events.OnGameStart.Add(onGameStart)
