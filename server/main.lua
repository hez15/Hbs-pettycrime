-- ============================================================
-- HBS Petty Crime - Server Core
-- Callbacks, validation, cooldown sync, reward processing
-- ============================================================

local serverCooldowns = {}

--- Check and set server-side cooldown (prevents exploits)
---@param source number player server id
---@param crimeType string crime identifier
---@param locationId string unique location key
---@param duration number cooldown in seconds
---@return boolean true if action is allowed (not on cooldown)
local function checkServerCooldown(source, crimeType, locationId, duration)
    local key = ('%s_%s'):format(crimeType, locationId)
    local now = os.time()

    if serverCooldowns[key] and (now - serverCooldowns[key]) < duration then
        return false
    end

    serverCooldowns[key] = now
    return true
end

-- ============================================================
-- CALLBACKS
-- ============================================================

--- Give loot item to player
lib.callback.register('hbs-pettycrime:server:giveLoot', function(source, item, amount, crimeType, locationId, cooldown)
    if not item or not amount or amount <= 0 then return false end
    if not checkServerCooldown(source, crimeType, locationId, cooldown) then
        return false
    end

    local success = exports.ox_inventory:AddItem(source, item, amount)
    if success then
        if Config.Debug then
            print(('[hbs-pettycrime] Gave %dx %s to player %d'):format(amount, item, source))
        end
        return true
    end
    return false
end)

--- Give money to player
lib.callback.register('hbs-pettycrime:server:giveMoney', function(source, amount, crimeType, locationId, cooldown)
    if not amount or amount <= 0 then return false end
    if not checkServerCooldown(source, crimeType, locationId, cooldown) then
        return false
    end

    local player = exports.qbx_core:GetPlayer(source)
    if not player then return false end

    player.Functions.AddMoney('cash', amount, 'petty-crime-' .. crimeType)

    if Config.Debug then
        print(('[hbs-pettycrime] Gave $%d cash to player %d'):format(amount, source))
    end
    return true
end)

--- Remove item from player (e.g., consuming lockpick on fail)
lib.callback.register('hbs-pettycrime:server:removeItem', function(source, item, amount)
    if not item or not amount then return false end
    return exports.ox_inventory:RemoveItem(source, item, amount)
end)

--- Check if player has item (server-side validation)
lib.callback.register('hbs-pettycrime:server:hasItem', function(source, item)
    if not item then return true end
    local count = exports.ox_inventory:Search(source, 'count', item)
    return count and count > 0
end)

-- Clean up old cooldowns periodically (every 10 minutes)
CreateThread(function()
    while true do
        Wait(10 * 60 * 1000)
        local now = os.time()
        local cleaned = 0
        for key, timestamp in pairs(serverCooldowns) do
            if (now - timestamp) > 7200 then -- remove entries older than 2 hours
                serverCooldowns[key] = nil
                cleaned = cleaned + 1
            end
        end
        if Config.Debug and cleaned > 0 then
            print(('[hbs-pettycrime] Cleaned %d expired cooldowns'):format(cleaned))
        end
    end
end)
