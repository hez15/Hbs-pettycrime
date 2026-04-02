-- ============================================================
-- HBS Petty Crime - Mailbox Robbery
-- ============================================================

if not Config.Mailbox.enabled then return end

local function robMailbox(entity)
    local entityId = ('mailbox_%s'):format(GetEntityCoords(entity))

    if IsOnCooldown(entityId) then
        return NotifyCooldown(GetCooldownRemaining(entityId))
    end

    if not HasRequiredItem(Config.Mailbox.requiredItem) then
        return NotifyMissingItem('Lockpick')
    end

    -- Skillcheck
    local success = lib.skillCheck(Config.Mailbox.skillcheck.difficulty, Config.Mailbox.skillcheck.input)

    if not success then
        if Config.Mailbox.consumeOnFail then
            lib.callback.await('hbs-pettycrime:server:removeItem', false, Config.Mailbox.requiredItem, 1)
            lib.notify({title = 'Failed', description = 'You broke your lockpick.', type = 'error', duration = 3000})
        else
            lib.notify({title = 'Failed', description = 'You failed to pick the lock.', type = 'error', duration = 3000})
        end
        return
    end

    -- Progress bar
    if lib.progressBar({
        duration = Config.Mailbox.progressBar.duration,
        label = Config.Mailbox.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.Mailbox.progressBar.animation.dict,
            clip = Config.Mailbox.progressBar.animation.anim,
        },
    }) then
        -- Roll loot
        local loot = RollLoot(Config.Mailbox.lootTable)

        if loot then
            if loot.item == 'money' then
                local success = lib.callback.await('hbs-pettycrime:server:giveMoney', false, loot.amount, 'mailbox', entityId, Config.Mailbox.cooldown)
                if success then
                    lib.notify({title = 'Mailbox', description = ('Found $%d cash.'):format(loot.amount), type = 'success', duration = 3000})
                end
            else
                local success = lib.callback.await('hbs-pettycrime:server:giveLoot', false, loot.item, loot.amount, 'mailbox', entityId, Config.Mailbox.cooldown)
                if success then
                    lib.notify({title = 'Mailbox', description = ('Found %dx %s.'):format(loot.amount, loot.item), type = 'success', duration = 3000})
                end
            end
        else
            lib.notify({title = 'Mailbox', description = 'Nothing useful inside.', type = 'inform', duration = 3000})
        end

        SetCooldown(entityId, Config.Mailbox.cooldown)
        TriggerPoliceAlert('mailbox', Config.Mailbox.policeAlertChance, Config.Mailbox.dispatchMessage, Config.Mailbox.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You stopped searching.', type = 'error', duration = 2000})
    end
end

-- Register ox_target on mailbox models
exports.ox_target:addModel(Config.Mailbox.models, {
    {
        name = 'hbs_rob_mailbox',
        icon = 'fas fa-envelope-open',
        label = 'Check Mailbox',
        onSelect = function(data)
            robMailbox(data.entity)
        end,
        distance = 2.0,
    },
})
