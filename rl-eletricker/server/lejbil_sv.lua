local inventory = exports.ox_inventory
local function GetNearestSpawnPoint(index)
    local spawnPoints = {
        vector3(-520.39, -1005.94, 23.55)
    }

    if spawnPoints[index] then
        return spawnPoints[index]
    else
        return nil
    end
end

local function CreateSelectedVehicle(veh_data, index, numberplate, src)
    local spawn_point = GetNearestSpawnPoint(index)

    if not spawn_point then 
        TriggerClientEvent('ox_lib:notify', src, {description = 'Der er ingen ledige p-pladser!', type = 'error'})
        return 
    end

    TriggerClientEvent('carRental:client:spawnCar', src, veh_data, numberplate, spawn_point)
end

RegisterNetEvent('carRental:server:rentCar', function(rentPrice)

    local currentBalance = inventory:GetItemCount(source, "money")

    if currentBalance <= rentPrice then
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Argh makker!",
            description = "Du har ikke nok kontanter til at leje bilen.",
            type = 'error'
        })
    elseif inventory:RemoveItem(source, "money", rentPrice) then
        local plate = "ELEC" .. math.random(1111, 9999)
        local vehicleModel = 'burrito'

        local index = 1
        local veh_data = { model = vehicleModel }
        CreateSelectedVehicle(veh_data, index, plate, source)
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Bil udlejning",
            description = "Du lejede en bil for kr " .. rentPrice,
            type = 'success'
        })
    end
end)

RegisterNetEvent('carRental:server:returnCar', function(rentPrice)

    inventory:AddItem(source, "money", rentPrice)
    TriggerClientEvent('ox_lib:notify', source, {
        title = "Bil udlejning",
        description = "Du returnerede bilen og fik kr " .. rentPrice .. " tilbage.",
        type = 'success'
    })
end)
