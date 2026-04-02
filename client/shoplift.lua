-- ============================================================
-- HBS Petty Crime - Shoplifting
-- ============================================================

if not Config.Shoplift.enabled then return end

local function shopliftItem(entity)
    local entityId = ('shoplift_%s'):format(GetEntityCoords(entity))

    if IsOnCooldown(entityId) then
        return NotifyCooldown(GetCooldownRemaining(entityId))
    end

    -- Skillcheck
    local success = lib.skillCheck(Config.Shoplift.skillcheck.difficulty, Config.Shoplift.skillcheck.input)

    if not success then
        lib.notify({title = 'Failed', description = 'You fumbled and put it back.', type = 'error', duration = 3000})
        return
    end

    -- Progress bar
    if lib.progressBar({
        duration = Config.Shoplift.progressBar.duration,
        label = Config.Shoplift.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.Shoplift.progressBar.animation.dict,
            clip = Config.Shoplift.progressBar.animation.anim,
        },
    }) then
        local loot = RollLoot(Config.Shoplift.lootTable)

        if loot then
            if loot.item == 'money' then
                local success = lib.callback.await('hbs-pettycrime:server:giveMoney', false, loot.amount, 'shoplift', entityId, Config.Shoplift.cooldown)
                if success then
                    lib.notify({title = 'Shoplifting', description = ('Pocketed $%d.'):format(loot.amount), type = 'success', duration = 3000})
                end
            else
                local success = lib.callback.await('hbs-pettycrime:server:giveLoot', false, loot.item, loot.amount, 'shoplift', entityId, Config.Shoplift.cooldown)
                if success then
                    lib.notify({title = 'Shoplifting', description = ('Grabbed %dx %s.'):format(loot.amount, loot.item:gsub('_', ' ')), type = 'success', duration = 3000})
                end
            end
        else
            lib.notify({title = 'Shoplifting', description = 'Nothing worth taking.', type = 'inform', duration = 3000})
        end

        SetCooldown(entityId, Config.Shoplift.cooldown)
        TriggerPoliceAlert('shoplift', Config.Shoplift.policeAlertChance, Config.Shoplift.dispatchMessage, Config.Shoplift.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You put it back.', type = 'error', duration = 2000})
    end
end

-- Register ox_target on store shelf models
exports.ox_target:addModel(Config.Shoplift.models, {
    {
        name = 'hbs_shoplift',
        icon = 'fas fa-shopping-bag',
        label = 'Pocket Item',
        onSelect = function(data)
            shopliftItem(data.entity)
        end,
        distance = 2.0,
    },
})
