-- ============================================================
-- HBS Petty Crime - Catalytic Converter Theft
-- ============================================================

if not Config.Catalytic.enabled then return end

local spawnedVehicles = {}

local function cutCatalyticConverter(locationIdx)
    local locationId = ('catalytic_%d'):format(locationIdx)

    if IsOnCooldown(locationId) then
        return NotifyCooldown(GetCooldownRemaining(locationId))
    end

    if not HasRequiredItem(Config.Catalytic.requiredItem) then
        return NotifyMissingItem('Angle Grinder')
    end

    -- Steady cut minigame
    local minigameSuccess = PlayMinigame('steadycut', {timeLimit = 15000, zoneWidth = 18, zoneSpeed = 0.35})

    if not minigameSuccess then
        lib.notify({title = 'Failed', description = 'Your hand slipped.', type = 'error', duration = 3000})
        return
    end

    -- Progress bar (crouching animation)
    if lib.progressBar({
        duration = Config.Catalytic.progressBar.duration,
        label = Config.Catalytic.progressBar.label,
        useWhileDead = false,
        canCancel = true,
        disable = {move = true, car = true, combat = true},
        anim = {
            dict = Config.Catalytic.progressBar.animation.dict,
            clip = Config.Catalytic.progressBar.animation.anim,
            flag = 1, -- loop
        },
        prop = {
            model = `prop_tool_adjspanner`,
            bone = 57005,
            pos = vec3(0.12, 0.04, -0.01),
            rot = vec3(90.0, 0.0, 0.0),
        },
    }) then
        local amount = math.random(Config.Catalytic.reward.min, Config.Catalytic.reward.max)
        local success = lib.callback.await('hbs-pettycrime:server:giveLoot', false, Config.Catalytic.reward.item, amount, 'catalytic', locationId, Config.Catalytic.cooldown)

        if success then
            lib.notify({title = 'Catalytic Converter', description = 'You cut out the catalytic converter.', type = 'success', duration = 3000})
        end

        SetCooldown(locationId, Config.Catalytic.cooldown)
        TriggerPoliceAlert('catalytic', Config.Catalytic.policeAlertChance, Config.Catalytic.dispatchMessage, Config.Catalytic.dispatchCode)
    else
        lib.notify({title = 'Cancelled', description = 'You stopped cutting.', type = 'error', duration = 2000})
    end
end

-- Spawn parked vehicles and register targets
CreateThread(function()
    for i, loc in ipairs(Config.Catalytic.locations) do
        local model = joaat(loc.vehicleModel)
        lib.requestModel(model)

        local vehicle = CreateVehicle(model, loc.coords.x, loc.coords.y, loc.coords.z, loc.heading, false, true)
        Wait(100) -- allow entity to register before ground snap
        SetVehicleOnGroundProperly(vehicle)
        Wait(0)
        -- Fallback: use ground Z from raycast if still floating
        local _, groundZ = GetGroundZFor_3dCoord(loc.coords.x, loc.coords.y, loc.coords.z + 5.0, true)
        if groundZ and groundZ > 0.0 then
            SetEntityCoords(vehicle, loc.coords.x, loc.coords.y, groundZ, false, false, false, false)
        end
        SetEntityHeading(vehicle, loc.heading)
        SetEntityInvincible(vehicle, true)
        SetVehicleDoorsLocked(vehicle, 2)
        FreezeEntityPosition(vehicle, true)
        SetVehicleNumberPlateText(vehicle, 'PARKED')
        spawnedVehicles[i] = vehicle

        local vehCoords = GetEntityCoords(vehicle)
        exports.ox_target:addSphereZone({
            coords = vec3(vehCoords.x - 1.5, vehCoords.y, vehCoords.z - 0.5),
            radius = loc.radius,
            options = {
                {
                    name = ('hbs_catalytic_%d'):format(i),
                    icon = 'fas fa-car',
                    label = 'Cut Catalytic Converter',
                    onSelect = function()
                        cutCatalyticConverter(i)
                    end,
                    distance = 2.5,
                },
            },
        })
    end
end)

-- Cleanup vehicles on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for _, vehicle in pairs(spawnedVehicles) do
        if DoesEntityExist(vehicle) then
            DeleteEntity(vehicle)
        end
    end
end)
