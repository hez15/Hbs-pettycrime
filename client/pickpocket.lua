-- ============================================================
-- HBS Petty Crime - Pickpocketing NPCs
-- ============================================================

if not Config.Pickpocket.enabled then return end

--- Check if a ped is a valid pickpocket target (not cop, military, etc.)
---@param ped number entity handle
---@return boolean
local function isValidTarget(ped)
    if not DoesEntityExist(ped) then return false end
    if not IsPedHuman(ped) then return false end
    if IsPedAPlayer(ped) then return false end
    if IsPedDeadOrDying(ped, true) then return false end

    local pedType = GetPedType(ped)
    for _, excluded in ipairs(Config.Pickpocket.excludedPedTypes) do
        if pedType == excluded then
            return false
        end
    end

    return true
end

--- Handle NPC reaction when pickpocket fails
---@param ped number entity handle
local function triggerNpcReaction(ped)
    if not DoesEntityExist(ped) then return end

    if math.random(1, 100) <= Config.Pickpocket.failReaction.aggressiveChance then
        -- NPC fights back
        TaskCombatPed(ped, cache.ped, 0, 16)
        lib.notify({title = 'Caught!', description = 'They noticed and are fighting back!', type = 'error', duration = 3000})
    else
        -- NPC flees
        TaskSmartFleePed(ped, cache.ped, 100.0, -1, false, false)
        lib.notify({title = 'Caught!', description = 'They noticed and ran away screaming!', type = 'error', duration = 3000})
    end
end

local function pickpocketNpc(data)
    local ped = data.entity

    if not isValidTarget(ped) then
        lib.notify({title = 'Pickpocket', description = 'Not a good target.', type = 'error', duration = 2000})
        return
    end

    local entityId = ('pickpocket_%s'):format(GetEntityCoords(ped))

    if IsOnCooldown(entityId) then
        return NotifyCooldown(GetCooldownRemaining(entityId))
    end

    -- Skillcheck - fail triggers NPC reaction
    local success = lib.skillCheck(Config.Pickpocket.skillcheck.difficulty, Config.Pickpocket.skillcheck.input)

    if not success then
        triggerNpcReaction(ped)
        SetCooldown(entityId, Config.Pickpocket.cooldown)
        TriggerPoliceAlert('pickpocket', Config.Pickpocket.policeAlertChance + 20, Config.Pickpocket.dispatchMessage, Config.Pickpocket.dispatchCode)
        return
    end

    -- Progress bar
    local animDict = Config.Pickpocket.progressBar.animation.dict
    local animClip = Config.Pickpocket.progressBar.animation.anim

    -- Fallback animation if configured one doesn't exist
    if not DoesAnimDictExist(animDict) then
        animDict = 'mp_common'
        animClip = 'givetake1_a'
    end

    if lib.progressBar({
        duration = Config.Pickpocket.progressBar.duration,
        label = Config.Pickpocket.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = animDict,
            clip = animClip,
        },
    }) then
        local loot = RollLoot(Config.Pickpocket.lootTable)

        if loot then
            if loot.item == 'money' then
                local success = lib.callback.await('hbs-pettycrime:server:giveMoney', false, loot.amount, 'pickpocket', entityId, Config.Pickpocket.cooldown)
                if success then
                    lib.notify({title = 'Pickpocket', description = ('Lifted $%d cash.'):format(loot.amount), type = 'success', duration = 3000})
                end
            else
                local success = lib.callback.await('hbs-pettycrime:server:giveLoot', false, loot.item, loot.amount, 'pickpocket', entityId, Config.Pickpocket.cooldown)
                if success then
                    lib.notify({title = 'Pickpocket', description = ('Swiped a %s.'):format(loot.item:gsub('_', ' ')), type = 'success', duration = 3000})
                end
            end
        else
            lib.notify({title = 'Pickpocket', description = 'Their pockets were empty.', type = 'inform', duration = 3000})
        end

        SetCooldown(entityId, Config.Pickpocket.cooldown)
        TriggerPoliceAlert('pickpocket', Config.Pickpocket.policeAlertChance, Config.Pickpocket.dispatchMessage, Config.Pickpocket.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You pulled your hand back.', type = 'error', duration = 2000})
    end
end

-- Register ox_target globally on peds
exports.ox_target:addGlobalPed({
    {
        name = 'hbs_pickpocket',
        icon = 'fas fa-hand-lizard',
        label = 'Pickpocket',
        onSelect = pickpocketNpc,
        distance = 1.5,
    },
})
