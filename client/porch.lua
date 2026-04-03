-- ============================================================
-- HBS Petty Crime - Porch Pirate (Package Theft)
-- ============================================================

if not Config.Porch.enabled then return end

local spawnedProps = {}

local function stealPackage(locationIdx)
    local locationId = ('porch_%d'):format(locationIdx)

    if IsOnCooldown(locationId) then
        return NotifyCooldown(GetCooldownRemaining(locationId))
    end

    -- Quick grab minigame
    local success = PlayMinigame('quickgrab', {sequenceLength = 6, timeLimit = 5000})

    if not success then
        lib.notify({title = 'Failed', description = 'You fumbled the grab.', type = 'error', duration = 3000})
        return
    end

    -- Progress bar
    if lib.progressBar({
        duration = Config.Porch.progressBar.duration,
        label = Config.Porch.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.Porch.progressBar.animation.dict,
            clip = Config.Porch.progressBar.animation.anim,
        },
    }) then
        local amount = math.random(Config.Porch.reward.min, Config.Porch.reward.max)
        local success = lib.callback.await('hbs-pettycrime:server:giveLoot', false, Config.Porch.reward.item, amount, 'porch', locationId, Config.Porch.cooldown)

        if success then
            lib.notify({title = 'Porch Pirate', description = 'You grabbed the package.', type = 'success', duration = 3000})

            -- Remove the prop visually
            if spawnedProps[locationIdx] and DoesEntityExist(spawnedProps[locationIdx]) then
                DeleteEntity(spawnedProps[locationIdx])
                spawnedProps[locationIdx] = nil
            end
        end

        SetCooldown(locationId, Config.Porch.cooldown)
        TriggerPoliceAlert('porch', Config.Porch.policeAlertChance, Config.Porch.dispatchMessage, Config.Porch.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You walked away.', type = 'error', duration = 2000})
    end
end

-- Spawn package props and register targets
CreateThread(function()
    for i, loc in ipairs(Config.Porch.locations) do
        local model = Config.Porch.propModel
        lib.requestModel(model)

        local prop = CreateObject(model, loc.x, loc.y, loc.z, false, true, false)
        SetEntityHeading(prop, loc.w)
        PlaceObjectOnGroundProperly(prop)
        FreezeEntityPosition(prop, true)
        SetEntityInvincible(prop, true)
        spawnedProps[i] = prop

        exports.ox_target:addSphereZone({
            coords = vec3(loc.x, loc.y, loc.z),
            radius = 1.5,
            options = {
                {
                    name = ('hbs_porch_%d'):format(i),
                    icon = 'fas fa-box',
                    label = 'Steal Package',
                    onSelect = function()
                        stealPackage(i)
                    end,
                    distance = 2.0,
                },
            },
        })
    end
end)

-- Cleanup props on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for _, prop in pairs(spawnedProps) do
        if DoesEntityExist(prop) then
            DeleteEntity(prop)
        end
    end
end)
