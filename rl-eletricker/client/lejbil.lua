local config = lib.load("data")
local rentedCar = nil
local rentPrice = config.carRental.rentPrice


RegisterNetEvent('carRental:client:rentCar', function()
    if rentedCar ~= nil then
        lib.notify({
            description = "Du har allerede lejet en bil.",
            type = 'error'
        })
        return
    end

    local alert = lib.alertDialog({
        header = 'Leje af Bil',
        content = string.format('Er du sikker på, at du vil leje bilen for %d kr?', rentPrice),
        centered = true,
        cancel = true
    })

    if alert == 'confirm' then
        TriggerServerEvent('carRental:server:rentCar', rentPrice)
    else

    end
end)

RegisterNetEvent('carRental:client:returnCar', function()
    if rentedCar == nil then
        lib.notify({
            description = "Du har ingen lejebil at retunere.",
            type = 'error'
        })
        return
    end

    DeleteVehicle(rentedCar)
    rentedCar = nil

    lib.notify({
        description = "Du har retuneret bilen.",
        type = 'success'
    })

    TriggerServerEvent('carRental:server:returnCar', rentPrice)
end)

RegisterNetEvent('carRental:client:spawnCar', function(veh_data, plate, spawn_point)
    RequestModel(veh_data.model)
    while not HasModelLoaded(veh_data.model) do
        Wait(0)
    end

    local created_vehicle = CreateVehicle(veh_data.model, spawn_point, true, false)
    
    if created_vehicle then
        rentedCar = created_vehicle
        Entity(created_vehicle).state.fuel = 100.0
        SetVehicleNumberPlateText(created_vehicle, plate)
        SetModelAsNoLongerNeeded(veh_data.model)

        Wait(50)

        TriggerServerEvent('qb-vehiclekeys:server:AcquireVehicleKeys', plate)

        lib.notify({
            description = "Du har modtaget nøglerne til bilen!",
            type = 'success'
        })  
    end
end)