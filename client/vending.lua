-- ============================================================
-- HBS Petty Crime - Vending Machine Break-in
-- ============================================================

if not Config.Vending.enabled then return end

local function breakIntoVending(entity)
    local entityId = ('vending_%s'):format(GetEntityCoords(entity))

    if IsOnCooldown(entityId) then
        return NotifyCooldown(GetCooldownRemaining(entityId))
    end

    if not HasRequiredItem(Config.Vending.requiredItem) then
        return NotifyMissingItem('Screwdriver')
    end

    -- Skillcheck
    local success = lib.skillCheck(Config.Vending.skillcheck.difficulty, Config.Vending.skillcheck.input)

    if not success then
        lib.notify({title = 'Failed', description = 'You couldn\'t get it open.', type = 'error', duration = 3000})
        return
    end

    -- Progress bar
    if lib.progressBar({
        duration = Config.Vending.progressBar.duration,
        label = Config.Vending.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.Vending.progressBar.animation.dict,
            clip = Config.Vending.progressBar.animation.anim,
        },
    }) then
        -- Cash reward
        local cashAmount = math.random(Config.Vending.reward.money.min, Config.Vending.reward.money.max)
        local moneySuccess = lib.callback.await('hbs-pettycrime:server:giveMoney', false, cashAmount, 'vending', entityId, Config.Vending.cooldown)

        if moneySuccess then
            lib.notify({title = 'Vending Machine', description = ('Grabbed $%d from the machine.'):format(cashAmount), type = 'success', duration = 3000})
        end

        -- Chance for bonus soda
        if math.random(1, 100) <= Config.Vending.reward.sodaChance then
            lib.callback.await('hbs-pettycrime:server:giveLoot', false, Config.Vending.reward.sodaItem, 1, 'vending_soda', entityId, 0)
            lib.notify({title = 'Bonus', description = 'Grabbed a drink too.', type = 'inform', duration = 2000})
        end

        SetCooldown(entityId, Config.Vending.cooldown)
        TriggerPoliceAlert('vending', Config.Vending.policeAlertChance, Config.Vending.dispatchMessage, Config.Vending.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You stopped.', type = 'error', duration = 2000})
    end
end

-- Register ox_target on vending machine models
exports.ox_target:addModel(Config.Vending.models, {
    {
        name = 'hbs_break_vending',
        icon = 'fas fa-screwdriver',
        label = 'Break Into Machine',
        onSelect = function(data)
            breakIntoVending(data.entity)
        end,
        distance = 2.0,
    },
})
