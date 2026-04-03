-- ============================================================
-- HBS Petty Crime - Tip Jar Theft
-- ============================================================

if not Config.TipJar.enabled then return end

local function stealTipJar(locationIdx)
    local locationId = ('tipjar_%d'):format(locationIdx)

    if IsOnCooldown(locationId) then
        return NotifyCooldown(GetCooldownRemaining(locationId))
    end

    -- Quick snatch minigame
    local success = PlayMinigame('quicksnatch', {timeLimit = 4000, speed = 3, tolerance = 25})

    if not success then
        lib.notify({title = 'Failed', description = 'You missed your chance.', type = 'error', duration = 3000})
        return
    end

    -- Progress bar
    if lib.progressBar({
        duration = Config.TipJar.progressBar.duration,
        label = Config.TipJar.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.TipJar.progressBar.animation.dict,
            clip = Config.TipJar.progressBar.animation.anim,
        },
    }) then
        local amount = math.random(Config.TipJar.reward.min, Config.TipJar.reward.max)
        local success = lib.callback.await('hbs-pettycrime:server:giveMoney', false, amount, 'tipjar', locationId, Config.TipJar.cooldown)

        if success then
            lib.notify({title = 'Tip Jar', description = ('Swiped $%d from the jar.'):format(amount), type = 'success', duration = 3000})
        end

        SetCooldown(locationId, Config.TipJar.cooldown)
        TriggerPoliceAlert('tipjar', Config.TipJar.policeAlertChance, Config.TipJar.dispatchMessage, Config.TipJar.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You walked away.', type = 'error', duration = 2000})
    end
end

-- Register sphere zone targets at each location
CreateThread(function()
    for i, loc in ipairs(Config.TipJar.locations) do
        exports.ox_target:addSphereZone({
            coords = vec3(loc.x, loc.y, loc.z),
            radius = 1.0,
            options = {
                {
                    name = ('hbs_tipjar_%d'):format(i),
                    icon = 'fas fa-coins',
                    label = 'Steal Tip Jar',
                    onSelect = function()
                        stealTipJar(i)
                    end,
                    distance = 2.0,
                },
            },
        })
    end
end)
