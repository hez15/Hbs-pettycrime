-- ============================================================
-- HBS Petty Crime - Pickpocketing NPCs (Zone-based)
-- ============================================================

if not Config.Pickpocket.enabled then return end

local spawnedPeds = {}

--- Handle NPC reaction when pickpocket fails
---@param ped number entity handle
local function triggerNpcReaction(ped)
    if not DoesEntityExist(ped) then return end

    if math.random(1, 100) <= Config.Pickpocket.failReaction.aggressiveChance then
        TaskCombatPed(ped, cache.ped, 0, 16)
        lib.notify({title = 'Caught!', description = 'They noticed and are fighting back!', type = 'error', duration = 3000})
    else
        TaskSmartFleePed(ped, cache.ped, 100.0, -1, false, false)
        lib.notify({title = 'Caught!', description = 'They noticed and ran away screaming!', type = 'error', duration = 3000})
    end
end

local function pickpocketNpc(locationIdx)
    local locationId = ('pickpocket_%d'):format(locationIdx)
    local ped = spawnedPeds[locationIdx]

    if not ped or not DoesEntityExist(ped) then
        lib.notify({title = 'Pickpocket', description = 'No one is here.', type = 'error', duration = 2000})
        return
    end

    if IsOnCooldown(locationId) then
        return NotifyCooldown(GetCooldownRemaining(locationId))
    end

    -- Pocket search minigame - fail triggers NPC reaction
    local success = PlayMinigame('pocketsearch', {rounds = 3, timeLimit = 10000})

    if not success then
        triggerNpcReaction(ped)
        SetCooldown(locationId, Config.Pickpocket.cooldown)
        TriggerPoliceAlert('pickpocket', Config.Pickpocket.policeAlertChance + 20, Config.Pickpocket.dispatchMessage, Config.Pickpocket.dispatchCode)
        return
    end

    -- Progress bar
    if lib.progressBar({
        duration = Config.Pickpocket.progressBar.duration,
        label = Config.Pickpocket.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.Pickpocket.progressBar.animation.dict,
            clip = Config.Pickpocket.progressBar.animation.anim,
        },
    }) then
        local loot = RollLoot(Config.Pickpocket.lootTable)

        if loot then
            if loot.item == 'money' then
                local moneySuccess = lib.callback.await('hbs-pettycrime:server:giveMoney', false, loot.amount, 'pickpocket', locationId, Config.Pickpocket.cooldown)
                if moneySuccess then
                    lib.notify({title = 'Pickpocket', description = ('Lifted $%d cash.'):format(loot.amount), type = 'success', duration = 3000})
                end
            else
                local lootSuccess = lib.callback.await('hbs-pettycrime:server:giveLoot', false, loot.item, loot.amount, 'pickpocket', locationId, Config.Pickpocket.cooldown)
                if lootSuccess then
                    lib.notify({title = 'Pickpocket', description = ('Swiped a %s.'):format(loot.item:gsub('_', ' ')), type = 'success', duration = 3000})
                end
            end
        else
            lib.notify({title = 'Pickpocket', description = 'Their pockets were empty.', type = 'inform', duration = 3000})
        end

        SetCooldown(locationId, Config.Pickpocket.cooldown)
        TriggerPoliceAlert('pickpocket', Config.Pickpocket.policeAlertChance, Config.Pickpocket.dispatchMessage, Config.Pickpocket.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You pulled your hand back.', type = 'error', duration = 2000})
    end
end

-- Spawn peds and register zone targets
CreateThread(function()
    for i, loc in ipairs(Config.Pickpocket.locations) do
        local model = joaat(loc.pedModel)
        lib.requestModel(model)

        local ped = CreatePed(4, model, loc.coords.x, loc.coords.y, loc.coords.z - 1.0, loc.coords.w, false, true)
        SetEntityHeading(ped, loc.coords.w)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        FreezeEntityPosition(ped, true)
        spawnedPeds[i] = ped

        exports.ox_target:addLocalEntity(ped, {
            {
                name = ('hbs_pickpocket_%d'):format(i),
                icon = 'fas fa-hand-lizard',
                label = 'Pickpocket',
                onSelect = function()
                    pickpocketNpc(i)
                end,
                distance = 1.8,
            },
        })
    end
end)

-- Cleanup peds on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for _, ped in pairs(spawnedPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
end)
