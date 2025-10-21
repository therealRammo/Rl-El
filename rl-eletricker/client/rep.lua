local QBCore = exports['qb-core']:GetCoreObject()

local function getReputation()
    local player = QBCore.Functions.GetPlayerData()
    if player and player.citizenid then
        TriggerServerEvent('eletriker:requestReputation', player.citizenid)
    end
end

RegisterNetEvent('eletriker:setReputation')
AddEventHandler('eletriker:setReputation', function(reputation)
    lib.notify({
        title = 'Din Erfaring',
        description = 'Du har ' .. reputation .. ' i erfaring.',
        type = 'info'
    })
end)

RegisterCommand('elrep', function()
    getReputation()
end, false)
