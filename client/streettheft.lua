-- ============================================================
-- HBS Petty Crime - Street Theft (Newspaper Stands + Parking Meters)
-- ============================================================

if not Config.StreetTheft.enabled then return end

-- ============================================================
-- NEWSPAPER STANDS
-- ============================================================

if Config.StreetTheft.newspaper.enabled then
    local function grabNewspapers(entity)
        local cfg = Config.StreetTheft.newspaper
        local entityId = ('newspaper_%s'):format(GetEntityCoords(entity))

        if IsOnCooldown(entityId) then
            return NotifyCooldown(GetCooldownRemaining(entityId))
        end

        -- No skillcheck - just grab and go
        if lib.progressBar({
            duration = cfg.progressBar.duration,
            label = cfg.progressBar.label,
            useWhileDead = false,
            canCancel = true,
            disable = {move = true, car = true, combat = true},
            anim = {
                dict = cfg.progressBar.animation.dict,
                clip = cfg.progressBar.animation.anim,
            },
        }) then
            local amount = math.random(cfg.reward.min, cfg.reward.max)
            local success = lib.callback.await('hbs-pettycrime:server:giveLoot', false, cfg.reward.item, amount, 'newspaper', entityId, cfg.cooldown)

            if success then
                lib.notify({title = 'Newspaper Stand', description = ('Grabbed %dx newspapers.'):format(amount), type = 'success', duration = 3000})
            end

            SetCooldown(entityId, cfg.cooldown)
            TriggerPoliceAlert('newspaper', cfg.policeAlertChance, cfg.dispatchMessage, cfg.dispatchCode)
        else
            lib.notify({title = 'Cancelled', description = 'You walked away.', type = 'error', duration = 2000})
        end
    end

    exports.ox_target:addModel(Config.StreetTheft.newspaper.models, {
        {
            name = 'hbs_grab_newspaper',
            icon = 'fas fa-newspaper',
            label = 'Grab Newspapers',
            onSelect = function(data)
                grabNewspapers(data.entity)
            end,
            distance = 2.0,
        },
    })
end

-- ============================================================
-- PARKING METERS
-- ============================================================

if Config.StreetTheft.parkingMeter.enabled then
    local function pryMeter(entity)
        local cfg = Config.StreetTheft.parkingMeter
        local entityId = ('meter_%s'):format(GetEntityCoords(entity))

        if IsOnCooldown(entityId) then
            return NotifyCooldown(GetCooldownRemaining(entityId))
        end

        if not HasRequiredItem(cfg.requiredItem) then
            return NotifyMissingItem('Screwdriver')
        end

        -- Unscrew minigame
        local success = PlayMinigame('unscrew', {totalPresses = 16, timeLimit = 12000})

        if not success then
            lib.notify({title = 'Failed', description = 'You couldn\'t get it open.', type = 'error', duration = 3000})
            return
        end

        -- Progress bar
        if lib.progressBar({
            duration = cfg.progressBar.duration,
            label = cfg.progressBar.label,
            useWhileDead = false,
            canCancel = true,
            disable = {move = true, car = true, combat = true},
            anim = {
                dict = cfg.progressBar.animation.dict,
                clip = cfg.progressBar.animation.anim,
            },
        }) then
            local cashAmount = math.random(cfg.reward.min, cfg.reward.max)
            local moneySuccess = lib.callback.await('hbs-pettycrime:server:giveMoney', false, cashAmount, 'parking_meter', entityId, cfg.cooldown)

            if moneySuccess then
                lib.notify({title = 'Parking Meter', description = ('Pried out $%d in coins.'):format(cashAmount), type = 'success', duration = 3000})
            end

            SetCooldown(entityId, cfg.cooldown)
            TriggerPoliceAlert('parking_meter', cfg.policeAlertChance, cfg.dispatchMessage, cfg.dispatchCode)
        else
            lib.notify({title = 'Cancelled', description = 'You stopped.', type = 'error', duration = 2000})
        end
    end

    exports.ox_target:addModel(Config.StreetTheft.parkingMeter.models, {
        {
            name = 'hbs_pry_meter',
            icon = 'fas fa-screwdriver',
            label = 'Pry Open Meter',
            onSelect = function(data)
                pryMeter(data.entity)
            end,
            distance = 2.0,
        },
    })
end
