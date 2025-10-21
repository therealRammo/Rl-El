local config = lib.load("data")

local tasksCompleted = {}
local tasksToComplete = {}
local activeTargets = {}
local locationPool = {}
local zoneMapping = {}

local jobLocationPed = nil
local jobLocationCoords = config.Startjobnpc.jobLocationCoords


local options1 = {
    {
        name = 'startJobbet',
        event = 'eletriker:startJob',
        icon = 'fas fa-wrench',
        label = 'Start Elektriker Opgaver',
    }
}

local options2 = {
    {
        name = 'stopJobbet',
        event = 'eletriker:stopJob',
        icon = 'fas fa-ban',
        label = 'Stop Elektriker Opgaver',
    },
    {
        name = 'Lejbil',
        event = 'carRental:client:rentCar',
        icon = 'fas fa-car',
        label = 'Lej en bil (750kr)',
    },
    {
        name = 'Retunerebil',
        event = 'carRental:client:returnCar',
        icon = 'fas fa-car',
        label = 'Retunere bilen',
    }
}

for _, location in ipairs(config.jobLocations) do
    table.insert(locationPool, location)
end

local function createJobLocationBlip(coords)
    jobLocationBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(jobLocationBlip, 480)
    SetBlipColour(jobLocationBlip, 3)
    SetBlipScale(jobLocationBlip, 1.0)
    SetBlipAsShortRange(jobLocationBlip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName("Elektriker Job")
    EndTextCommandSetBlipName(jobLocationBlip)
end

local function jobLocation()
    local pedModel = `s_m_m_autoshop_01`
    lib.requestModel(pedModel)

    if not DoesEntityExist(jobLocationPed) then
        jobLocationPed = CreatePed(0, pedModel, jobLocationCoords.x, jobLocationCoords.y, jobLocationCoords.z - 1.0, 90.0, false, true)

        SetEntityInvincible(jobLocationPed, true)
        SetBlockingOfNonTemporaryEvents(jobLocationPed, true)
        FreezeEntityPosition(jobLocationPed, true)
        TaskStartScenarioInPlace(jobLocationPed, 'WORLD_HUMAN_STAND_IMPATIENT', 0, true)

        SetModelAsNoLongerNeeded(pedModel)   

        exports.ox_target:addLocalEntity(jobLocationPed, options1)
    end
end

local function unloadJobLocation()
    if DoesEntityExist(jobLocationPed) then
        DeleteEntity(jobLocationPed)
        jobLocationPed = nil
    end
end

local function createJobZone(location)
    local zoneId = 'fixSikring_' .. math.random(1000, 9999)

    if activeTargets[cache.ped] and activeTargets[cache.ped].zoneId then
        local oldZoneId = activeTargets[cache.ped].zoneId
        if lib.zones[oldZoneId] then
            lib.zones[oldZoneId]:remove()
        end
    end

    exports.ox_target:addSphereZone({
        coords = location,
        radius = 2.0,
        options = {
            {
                name = zoneId,
                event = 'eletriker:fixSikring',
                icon = 'fas fa-plug',
                label = 'Reparer El-Boks',
            }
        }
    })

    zoneMapping[zoneId] = location
    activeTargets[cache.ped] = {zoneId = zoneId, location = location}
end

local function getUnusedLocation()
    if #locationPool == 0 then
        locationPool = { table.unpack(config.jobLocations) }
    end

    local locationIndex = math.random(1, #locationPool)
    return table.remove(locationPool, locationIndex)
end


local function createJobBlip(location)
    if currentBlip then
        RemoveBlip(currentBlip)
    end

    Citizen.CreateThread(function()
        currentBlip = AddBlipForCoord(location.x, location.y, 0.0)
        SetBlipColour(currentBlip, 3)
        SetBlipRoute(currentBlip, true)
        SetBlipRouteColour(currentBlip, 3)
    end)
end

local function removeJobBlip()
    if currentBlip then
        RemoveBlip(currentBlip)
        currentBlip = nil
    end
end

local function isPlayerInVehicle()
    local ped = cache.ped
    return ped and IsPedInAnyVehicle(ped, false)
end


RegisterNetEvent('eletriker:startJob', function()
    if cache.ped then
        tasksCompleted[cache.ped] = tasksCompleted[cache.ped] or 0
        tasksToComplete[cache.ped] = tasksToComplete[cache.ped] or math.random(config.taskConfig.minTasks, config.taskConfig.maxTasks)

        local location = getUnusedLocation()
        createJobBlip(location)

        exports.ox_target:removeLocalEntity(jobLocationPed) 

        exports.ox_target:addLocalEntity(jobLocationPed, options2)     

        lib.notify({
            title = 'Elektriker Job',
            description = 'Kør hen til lokationen og fix det',
            type = 'success'
        })

        createJobZone(location)
    end
end)

RegisterNetEvent('eletriker:stopJob', function()
    if cache.ped and tasksCompleted[cache.ped] then
        tasksCompleted[cache.ped] = nil
        tasksToComplete[cache.ped] = nil

        removeJobBlip()
        if activeTargets[cache.ped] and activeTargets[cache.ped].zoneId then
            local zoneId = activeTargets[cache.ped].zoneId
            if lib.zones[zoneId] then
                lib.zones[zoneId]:remove()
            end
            activeTargets[cache.ped] = nil
        end

        lib.notify({
            title = 'Job Afsluttet',
            description = 'Du har stoppet dit elektriker job.',
            
            type = 'error'
        })

        exports.ox_target:removeLocalEntity(jobLocationPed)

        exports.ox_target:addLocalEntity(jobLocationPed, options1)
    end
end)

RegisterNetEvent('eletriker:fixSikring', function()
    if cache.ped then
        if isPlayerInVehicle() then
            lib.notify({
                title = 'Du kan glemme det',
                description = 'Du er ikke den første som prøver på dette.',
                type = 'error'
            })
            return
        end


        local playerLocation = GetEntityCoords(cache.ped)
        local currentZoneId = activeTargets[cache.ped] and activeTargets[cache.ped].zoneId
        local expectedLocation = zoneMapping[currentZoneId]

        if not expectedLocation or #(playerLocation - expectedLocation) > 5.0 then
            lib.notify({
                title = 'Du skal videre',
                description = 'Godt forsøgt makker',
                type = 'info'
            })
            return
        end

        ExecuteCommand('e mechanic %s')
        exports.ox_target:disableTargeting(true)
        Citizen.Wait(3000)

        local result = exports['CircuitBreakerMinigame']:runDefaultRandom(2)
        exports.ox_target:disableTargeting(false)

        if result == 1 then
            ClearPedTasks(cache.ped)
            tasksCompleted[cache.ped] = (tasksCompleted[cache.ped] or 0) + 1
            local remainingTasks = tasksToComplete[cache.ped] - tasksCompleted[cache.ped]

            TriggerServerEvent('eletriker:increaseReputation', 1)
            TriggerServerEvent('eletriker:saveReputation', cache.ped, 1)

            if remainingTasks > 0 then
                lib.notify({
                    title = 'Opgave Fuldført',
                    description = 'Du har repareret El-Boksen. ' .. remainingTasks .. ' opgaver tilbage.',
                    type = 'success'
                })

                local location = getUnusedLocation()
                createJobBlip(location)
                createJobZone(location)
            else
                TriggerServerEvent('eletriker:jobDone')
                tasksCompleted[cache.ped] = nil
                tasksToComplete[cache.ped] = nil
                removeJobBlip()
                lib.notify({
                    title = 'Opgave Fuldført',
                    description = 'Du har afsluttet alle opgaver og modtaget betaling.',
                    type = 'success'
                })
            end
        elseif result == -1 then
            local currentHealth = GetEntityHealth(cache.ped)

            lib.notify({
                title = 'Opgave Fejl',
                description = 'Du fejlede opgaven. Prøv igen!',
                type = 'error'
            })

            Citizen.Wait(500) -- så musikken forhåbligt ikke sætter sig fast (Fra minigamet)

            ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", 0.25)
            SetEntityHealth(cache.ped, currentHealth - 10)
            SetPedToRagdoll(cache.ped, 2000, 2000, 0, 0, 0, 0)
        end
    end
end)


local function onEnter(self)
    jobLocation()
end
 
local function onExit(self)
    unloadJobLocation()
end


local sphere = lib.zones.sphere({
    coords = vec3(-509.38, -1001.78, 23.55),
    radius = 20,
    debug = false,
    onEnter = onEnter,
    onExit = onExit
})

CreateThread(function()
    createJobLocationBlip(jobLocationCoords)
end)
