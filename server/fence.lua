-- ============================================================
-- HBS Petty Crime - Server Fence System
-- Sell processing, dead drop timers, payouts
-- ============================================================

if not Config.Fence.enabled then return end

-- ============================================================
-- FENCE NPC - Instant Sell
-- ============================================================

lib.callback.register('hbs-pettycrime:server:sellToFence', function(source, item, amount, price)
    if not item or not amount or amount <= 0 or not price or price <= 0 then return false end

    -- Validate price is within configured range
    local priceRange = Config.Fence.npc.prices[item]
    if not priceRange then return false end
    if price < priceRange.min or price > priceRange.max then return false end

    -- Check player has item
    local count = exports.ox_inventory:Search(source, 'count', item)
    if not count or count < amount then return false end

    -- Remove item
    local removed = exports.ox_inventory:RemoveItem(source, item, amount)
    if not removed then return false end

    -- Give cash
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return false end

    player.Functions.AddMoney('cash', price * amount, 'fence-sell-' .. item)

    if Config.Debug then
        print(('[hbs-pettycrime] Player %d sold %dx %s to fence for $%d'):format(source, amount, item, price * amount))
    end

    return true
end)

-- ============================================================
-- DEAD DROP - Delayed Payout
-- ============================================================

lib.callback.register('hbs-pettycrime:server:deadDrop', function(source, item, amount, price, locationIdx)
    if not item or not amount or amount <= 0 or not price or price <= 0 then return false end

    -- Validate the item is sellable
    local priceRange = Config.Fence.npc.prices[item]
    if not priceRange then return false end

    -- Check player has item
    local count = exports.ox_inventory:Search(source, 'count', item)
    if not count or count < amount then return false end

    -- Remove item
    local removed = exports.ox_inventory:RemoveItem(source, item, amount)
    if not removed then return false end

    local playerId = source
    local totalPrice = price * amount

    if Config.Debug then
        print(('[hbs-pettycrime] Player %d dropped %dx %s at dead drop #%d, payout $%d pending'):format(source, amount, item, locationIdx, totalPrice))
    end

    -- Schedule delayed payout
    local delay = math.random(Config.Fence.deadDrop.delayMin, Config.Fence.deadDrop.delayMax) * 1000

    SetTimeout(delay, function()
        local player = exports.qbx_core:GetPlayer(playerId)
        if player then
            player.Functions.AddMoney('bank', totalPrice, 'dead-drop-' .. item)
            TriggerClientEvent('ox_lib:notify', playerId, {
                title = 'Dead Drop',
                description = ('$%d has been deposited into your bank.'):format(totalPrice),
                type = 'success',
                duration = 5000,
            })

            if Config.Debug then
                print(('[hbs-pettycrime] Dead drop payout: $%d to player %d (bank)'):format(totalPrice, playerId))
            end
        else
            if Config.Debug then
                print(('[hbs-pettycrime] Dead drop payout failed: player %d offline'):format(playerId))
            end
        end
    end)

    return true
end)
