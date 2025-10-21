local QBCore = exports['qb-core']:GetCoreObject()
local config = lib.load('data')

local function loadReputation(player)
    return player.PlayerData.metadata['elreputation'] or 0
end

local function saveReputation(player, reputation)
    player.Functions.SetMetaData('elreputation', reputation)
end

local function increaseReputation(player, amount)
    local currentReputation = loadReputation(player)
    local newReputation = currentReputation + amount
    saveReputation(player, newReputation)
end

local function getRewardBasedOnReputation(reputation)
    for _, rewardData in ipairs(config.rewards) do
        if reputation >= rewardData.reputation then
            return rewardData.reward
        end
    end
end

RegisterNetEvent('eletriker:jobDone', function()
    local src = source
    local player = QBCore.Functions.GetPlayer(src)
    
    if player then
        local reputation = loadReputation(player)
        local reward = getRewardBasedOnReputation(reputation)

        exports.ox_inventory:AddItem(src, 'money', reward)

    end
end)

RegisterNetEvent('eletriker:requestReputation', function()
    local src = source
    local player = QBCore.Functions.GetPlayer(src)
    
    if player then
        local reputation = loadReputation(player)
        TriggerClientEvent('eletriker:setReputation', src, reputation)
    end
end)

RegisterNetEvent('eletriker:saveReputation', function(playerId, amount)
    local player = QBCore.Functions.GetPlayer(playerId)

    if player then
        increaseReputation(player, amount)
    end
end)

RegisterNetEvent('eletriker:increaseReputation', function(amount)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)

    if player then
        increaseReputation(player, amount)
    end
end)
