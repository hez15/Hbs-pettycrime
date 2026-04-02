-- ============================================================
-- HBS Petty Crime - Client Core
-- Shared utilities, cooldown system, police alert wrapper
-- ============================================================

local cooldowns = {}

--- Check if a location/entity is on cooldown
---@param id string|number unique identifier for the target
---@return boolean
function IsOnCooldown(id)
    local key = tostring(id)
    if not cooldowns[key] then return false end
    return (GetGameTimer() - cooldowns[key].started) < (cooldowns[key].duration * 1000)
end

--- Set a cooldown for a location/entity
---@param id string|number unique identifier
---@param duration number cooldown in seconds
function SetCooldown(id, duration)
    local key = tostring(id)
    cooldowns[key] = {started = GetGameTimer(), duration = duration}
end

--- Get remaining cooldown time in seconds
---@param id string|number
---@return number
function GetCooldownRemaining(id)
    local key = tostring(id)
    if not cooldowns[key] then return 0 end
    local elapsed = (GetGameTimer() - cooldowns[key].started) / 1000
    local remaining = cooldowns[key].duration - elapsed
    return remaining > 0 and math.ceil(remaining) or 0
end

--- Check if it's currently nighttime
---@return boolean
function IsNightTime()
    if not Config.NightBonus.enabled then return false end
    local hour = GetClockHours()
    if Config.NightBonus.startHour > Config.NightBonus.endHour then
        return hour >= Config.NightBonus.startHour or hour < Config.NightBonus.endHour
    else
        return hour >= Config.NightBonus.startHour and hour < Config.NightBonus.endHour
    end
end

--- Get adjusted police alert chance (accounts for night bonus)
---@param baseChance number base percentage chance
---@return number adjusted chance
function GetAlertChance(baseChance)
    if IsNightTime() then
        return math.max(0, baseChance - Config.NightBonus.alertReduction)
    end
    return baseChance
end

--- Attempt to trigger a police alert via ps-dispatch
---@param crimeType string identifier for the crime
---@param chance number percentage chance (0-100)
---@param message string dispatch message
---@param code string dispatch code
function TriggerPoliceAlert(crimeType, chance, message, code)
    local adjustedChance = GetAlertChance(chance)
    local roll = math.random(1, 100)

    if Config.Debug then
        print(('[hbs-pettycrime] Police alert roll: %d/%d for %s'):format(roll, adjustedChance, crimeType))
    end

    if roll <= adjustedChance then
        local coords = GetEntityCoords(cache.ped)
        exports['ps-dispatch']:CustomAlert({
            coords = coords,
            message = message,
            dispatchCode = code,
            description = message,
            radius = 0,
            sprite = 480,
            color = 1,
            scale = 1.0,
            length = 3,
        })
    end
end

--- Check if player has required item
---@param item string|nil item name
---@return boolean
function HasRequiredItem(item)
    if not item then return true end
    local count = exports.ox_inventory:Search('count', item)
    return count and count > 0
end

--- Show a cooldown notification
---@param remaining number seconds remaining
function NotifyCooldown(remaining)
    local minutes = math.floor(remaining / 60)
    local seconds = remaining % 60
    local timeStr = minutes > 0 and ('%dm %ds'):format(minutes, seconds) or ('%ds'):format(seconds)
    lib.notify({
        title = 'Too Soon',
        description = ('You need to wait %s before trying this again.'):format(timeStr),
        type = 'error',
        duration = 3000,
    })
end

--- Show a missing item notification
---@param item string item label
function NotifyMissingItem(item)
    lib.notify({
        title = 'Missing Tool',
        description = ('You need a %s to do this.'):format(item),
        type = 'error',
        duration = 3000,
    })
end

--- Roll loot from a loot table
---@param lootTable table array of {item, chance, min?, max?}
---@return table|nil {item = string, amount = number} or nil for nothing
function RollLoot(lootTable)
    local roll = math.random(1, 100)
    local cumulative = 0

    for _, entry in ipairs(lootTable) do
        cumulative = cumulative + entry.chance
        if roll <= cumulative then
            if entry.item == nil then
                return nil -- nothing
            end
            local amount = 1
            if entry.min and entry.max then
                amount = math.random(entry.min, entry.max)
            end
            return {item = entry.item, amount = amount}
        end
    end

    return nil
end
