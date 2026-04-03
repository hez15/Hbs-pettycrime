-- ============================================================
-- HBS Petty Crime - Copper Wire Theft
-- ============================================================

if not Config.Copper.enabled then return end

local function stripCopper(entity)
    local entityId = ('copper_%s'):format(GetEntityCoords(entity))

    if IsOnCooldown(entityId) then
        return NotifyCooldown(GetCooldownRemaining(entityId))
    end

    if not HasRequiredItem(Config.Copper.requiredItem) then
        return NotifyMissingItem('Wire Cutters')
    end

    -- Wire cut minigame
    local success = PlayMinigame('wirecut', {wires = 4, timeLimit = 10000})

    if not success then
        lib.notify({title = 'Failed', description = 'You cut the wrong wire.', type = 'error', duration = 3000})
        return
    end

    -- Progress bar
    if lib.progressBar({
        duration = Config.Copper.progressBar.duration,
        label = Config.Copper.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.Copper.progressBar.animation.dict,
            clip = Config.Copper.progressBar.animation.anim,
        },
    }) then
        local amount = math.random(Config.Copper.reward.min, Config.Copper.reward.max)

        -- Night bonus
        if IsNightTime() and Config.NightBonus.lootBonus then
            amount = amount + Config.Copper.reward.nightBonusAmount
        end

        local success = lib.callback.await('hbs-pettycrime:server:giveLoot', false, Config.Copper.reward.item, amount, 'copper', entityId, Config.Copper.cooldown)
        if success then
            lib.notify({title = 'Copper', description = ('Stripped %dx copper wire.'):format(amount), type = 'success', duration = 3000})
        end

        SetCooldown(entityId, Config.Copper.cooldown)
        TriggerPoliceAlert('copper', Config.Copper.policeAlertChance, Config.Copper.dispatchMessage, Config.Copper.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You stopped stripping wire.', type = 'error', duration = 2000})
    end
end

-- Register ox_target on AC/electrical models
exports.ox_target:addModel(Config.Copper.models, {
    {
        name = 'hbs_strip_copper',
        icon = 'fas fa-bolt',
        label = 'Strip Copper Wire',
        onSelect = function(data)
            stripCopper(data.entity)
        end,
        distance = 2.0,
    },
})
