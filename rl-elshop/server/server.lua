local inventory = exports.ox_inventory
local QBCore = exports['qb-core']:GetCoreObject()
local function loadReputation(player)
    return player.PlayerData.metadata['elreputation'] or 0
end

RegisterNetEvent('reputation_shop:attemptPurchase', function(itemName, price, reputationRequired)
    local player = QBCore.Functions.GetPlayer(source)
    if player then
        local reputation = loadReputation(player)
        
        if reputation >= reputationRequired then
            if inventory:RemoveItem(source, "money", price) then
                inventory:AddItem(source, itemName, 1)
            else
                TriggerClientEvent('ox_lib:notify', source, {
                    description = "Du har ikke nok penge",
                    
                    type = 'error'
                })
            end
        else
            TriggerClientEvent('ox_lib:notify', source, {
                description = "Du har ikke nok erfaring, køre nogen flere ture",
                
                type = 'error'
            })
        end
    end
end)
