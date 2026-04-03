-- ============================================================
-- HBS Petty Crime - NUI Minigame Bridge
-- ============================================================

local minigameResult = nil
local minigameActive = false

--- Start a NUI minigame and wait for result
---@param game string minigame type (lockpick, wirecut, quickgrab, steadycut, tumbler, memoryhack, timingbar, quicksnatch, unscrew, pocketsearch)
---@param config table? optional config overrides for the minigame
---@return boolean success
function PlayMinigame(game, config)
    if minigameActive then return false end

    minigameActive = true
    minigameResult = nil

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'startMinigame',
        game = game,
        config = config or {},
    })

    -- Wait for result
    while minigameResult == nil do
        Wait(50)
    end

    SetNuiFocus(false, false)
    minigameActive = false

    return minigameResult
end

RegisterNUICallback('minigameResult', function(data, cb)
    minigameResult = data.success == true
    cb('ok')
end)

-- Close minigame on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    if minigameActive then
        SetNuiFocus(false, false)
        SendNUIMessage({action = 'closeMinigame'})
        minigameActive = false
    end
end)
