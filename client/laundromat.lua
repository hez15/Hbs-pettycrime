-- ============================================================
-- HBS Petty Crime - Laundromat Coin Machine Robbery
-- ============================================================

if not Config.Laundromat.enabled then return end

local function robCoinMachine(locationIdx)
    local locationId = ('laundromat_%d'):format(locationIdx)

    if IsOnCooldown(locationId) then
        return NotifyCooldown(GetCooldownRemaining(locationId))
    end

    if not HasRequiredItem(Config.Laundromat.requiredItem) then
        return NotifyMissingItem('Screwdriver')
    end

    -- Skillcheck
    local success = lib.skillCheck(Config.Laundromat.skillcheck.difficulty, Config.Laundromat.skillcheck.input)

    if not success then
        lib.notify({title = 'Failed', description = 'You couldn\'t pry it open.', type = 'error', duration = 3000})
        return
    end

    -- Progress bar
    if lib.progressBar({
        duration = Config.Laundromat.progressBar.duration,
        label = Config.Laundromat.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.Laundromat.progressBar.animation.dict,
            clip = Config.Laundromat.progressBar.animation.anim,
        },
    }) then
        local amount = math.random(Config.Laundromat.reward.min, Config.Laundromat.reward.max)

        local success = lib.callback.await('hbs-pettycrime:server:giveMoney', false, amount, 'laundromat', locationId, Config.Laundromat.cooldown)
        if success then
            lib.notify({title = 'Coin Machine', description = ('Grabbed $%d in coins.'):format(amount), type = 'success', duration = 3000})
        end

        SetCooldown(locationId, Config.Laundromat.cooldown)
        TriggerPoliceAlert('laundromat', Config.Laundromat.policeAlertChance, Config.Laundromat.dispatchMessage, Config.Laundromat.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You stopped.', type = 'error', duration = 2000})
    end
end

-- Register sphere zone targets at laundromat locations
CreateThread(function()
    for i, loc in ipairs(Config.Laundromat.locations) do
        exports.ox_target:addSphereZone({
            coords = vec3(loc.x, loc.y, loc.z),
            radius = 1.0,
            options = {
                {
                    name = ('hbs_laundromat_%d'):format(i),
                    icon = 'fas fa-coins',
                    label = 'Pry Open Coin Machine',
                    onSelect = function()
                        robCoinMachine(i)
                    end,
                    distance = 2.0,
                },
            },
        })
    end
end)
