-- ============================================================
-- HBS Petty Crime - Fence System (NPC + Dead Drops)
-- ============================================================

if not Config.Fence.enabled then return end

local fencePed = nil

-- ============================================================
-- FENCE NPC
-- ============================================================

local function openFenceMenu()
    local options = {}
    local prices = Config.Fence.npc.prices

    for item, priceRange in pairs(prices) do
        local count = exports.ox_inventory:Search('count', item)
        if count and count > 0 then
            local price = math.random(priceRange.min, priceRange.max)
            options[#options + 1] = {
                title = ('%s (x%d)'):format(item:gsub('_', ' '):gsub('^%l', string.upper), count),
                description = ('Sell 1 for $%d'):format(price),
                icon = 'fas fa-dollar-sign',
                onSelect = function()
                    local success = lib.callback.await('hbs-pettycrime:server:sellToFence', false, item, 1, price)
                    if success then
                        lib.notify({title = 'Fence', description = ('Sold for $%d.'):format(price), type = 'success', duration = 3000})
                    else
                        lib.notify({title = 'Fence', description = 'Transaction failed.', type = 'error', duration = 3000})
                    end
                end,
            }
        end
    end

    if #options == 0 then
        lib.notify({title = 'Fence', description = 'You have nothing to sell.', type = 'inform', duration = 3000})
        return
    end

    lib.registerContext({
        id = 'hbs_fence_menu',
        title = 'Fence - Sell Stolen Goods',
        options = options,
    })

    lib.showContext('hbs_fence_menu')
end

-- Spawn fence NPC
if Config.Fence.npc.enabled then
    CreateThread(function()
        local loc = Config.Fence.npc.coords
        local model = joaat(Config.Fence.npc.model)
        lib.requestModel(model)

        fencePed = CreatePed(4, model, loc.x, loc.y, loc.z - 1.0, loc.w, false, true)
        SetEntityInvincible(fencePed, true)
        SetBlockingOfNonTemporaryEvents(fencePed, true)
        FreezeEntityPosition(fencePed, true)
        SetEntityHeading(fencePed, loc.w)

        exports.ox_target:addLocalEntity(fencePed, {
            {
                name = 'hbs_fence_sell',
                icon = 'fas fa-hand-holding-usd',
                label = 'Sell Stolen Goods',
                onSelect = function()
                    openFenceMenu()
                end,
                distance = 2.5,
            },
        })

        -- Blip
        if Config.Fence.npc.blip.enabled then
            local blip = AddBlipForCoord(loc.x, loc.y, loc.z)
            SetBlipSprite(blip, Config.Fence.npc.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, Config.Fence.npc.blip.scale)
            SetBlipColour(blip, Config.Fence.npc.blip.color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(Config.Fence.npc.blip.label)
            EndTextCommandSetBlipName(blip)
        end
    end)
end

-- ============================================================
-- DEAD DROP SYSTEM
-- ============================================================

local function openDeadDropMenu(locationIdx)
    local options = {}
    local prices = Config.Fence.npc.prices

    for item, priceRange in pairs(prices) do
        local count = exports.ox_inventory:Search('count', item)
        if count and count > 0 then
            local basePrice = math.random(priceRange.min, priceRange.max)
            local boostedPrice = math.floor(basePrice * Config.Fence.deadDrop.payoutMultiplier)
            options[#options + 1] = {
                title = ('%s (x%d)'):format(item:gsub('_', ' '):gsub('^%l', string.upper), count),
                description = ('Drop 1 for ~$%d (delayed payout)'):format(boostedPrice),
                icon = 'fas fa-box',
                onSelect = function()
                    local success = lib.callback.await('hbs-pettycrime:server:deadDrop', false, item, 1, boostedPrice, locationIdx)
                    if success then
                        lib.notify({title = 'Dead Drop', description = 'Package left. Payment will arrive later.', type = 'success', duration = 4000})
                    else
                        lib.notify({title = 'Dead Drop', description = 'Failed to leave package.', type = 'error', duration = 3000})
                    end
                end,
            }
        end
    end

    if #options == 0 then
        lib.notify({title = 'Dead Drop', description = 'You have nothing to drop off.', type = 'inform', duration = 3000})
        return
    end

    lib.registerContext({
        id = 'hbs_deaddrop_menu',
        title = 'Dead Drop - Leave Package',
        options = options,
    })

    lib.showContext('hbs_deaddrop_menu')
end

-- Register dead drop locations
if Config.Fence.deadDrop.enabled then
    CreateThread(function()
        for i, loc in ipairs(Config.Fence.deadDrop.locations) do
            exports.ox_target:addSphereZone({
                coords = loc.coords,
                radius = loc.radius,
                options = {
                    {
                        name = ('hbs_deaddrop_%d'):format(i),
                        icon = 'fas fa-dumpster',
                        label = 'Leave Package',
                        onSelect = function()
                            openDeadDropMenu(i)
                        end,
                        distance = 2.0,
                    },
                },
            })

            -- Blip
            if Config.Fence.deadDrop.blip.enabled then
                local blip = AddBlipForCoord(loc.coords.x, loc.coords.y, loc.coords.z)
                SetBlipSprite(blip, Config.Fence.deadDrop.blip.sprite)
                SetBlipDisplay(blip, 4)
                SetBlipScale(blip, Config.Fence.deadDrop.blip.scale)
                SetBlipColour(blip, Config.Fence.deadDrop.blip.color)
                SetBlipAsShortRange(blip, true)
                BeginTextCommandSetBlipName('STRING')
                AddTextComponentSubstringPlayerName(loc.label or Config.Fence.deadDrop.blip.label)
                EndTextCommandSetBlipName(blip)
            end
        end
    end)
end

-- Cleanup fence ped on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    if fencePed and DoesEntityExist(fencePed) then
        DeleteEntity(fencePed)
    end
end)
