local QBCore = exports['qb-core']:GetCoreObject()
local config = lib.load("data")

local Elshop = config.shoplocations.Elshop

RegisterNetEvent('reputation_shop:openShopMenu', function()
    QBCore.Functions.GetPlayerData(function(playerData)
        local reputation = playerData.metadata['elreputation'] or 0

        local options = {
            {
                title = 'Din Erfaring',
                description = 'Du har ' .. reputation .. ' Erfaring',
                icon = 'info',
            }
        }

        for _, item in ipairs(config.shopitems) do
            table.insert(options, {
                title = item.title,
                description = item.price .. ' kr - Nødvendig Erfaring: ' .. item.reputationRequired,
                icon = item.icon,
                onSelect = function()
                    TriggerEvent("reputation_shop:purchaseItem", { itemName = item.itemName, price = item.price, reputationRequired = item.reputationRequired })
                end,
                metadata = {
                    { label = 'Pris', value = item.price },
                    { label = 'Nødvendig Erfaring', value = item.reputationRequired }
                }
            })
        end

        lib.registerContext({
            id = 'reputation_shop',
            title = 'Elektriker Butik',
            options = options
        })
        lib.showContext('reputation_shop')
    end)
end)

RegisterNetEvent('reputation_shop:purchaseItem', function(data)
    local itemName = data.itemName
    local price = data.price
    local reputationRequired = data.reputationRequired




        local alert = lib.alertDialog({
          header = 'Køb item',
          content = string.format('Er du sikker på, at du vil købe '.. itemName ..' for %d kr?', price),
          centered = true,
          cancel = true
      })

        if alert == 'confirm' then
        TriggerServerEvent('reputation_shop:attemptPurchase', itemName, price, reputationRequired)
        else

    end
end)

local function spawnShopKeeper()
    local pedModel = `s_m_m_autoshop_01`
    RequestModel(pedModel)
    while not HasModelLoaded(pedModel) do
        Wait(0)
    end

    local shopKeeper = CreatePed(0, pedModel, Elshop.x, Elshop.y, Elshop.z - 1.0, Elshop.w, false, true)
    SetEntityInvincible(shopKeeper, true)
    SetBlockingOfNonTemporaryEvents(shopKeeper, true)
    FreezeEntityPosition(shopKeeper, true)
    TaskStartScenarioInPlace(shopKeeper, 'WORLD_HUMAN_STAND_IMPATIENT', 0, true)

    exports.ox_target:addLocalEntity(shopKeeper, {
        {
            name = 'reputation_shop',
            label = 'Hvad har du til salg?',
            icon = 'fas fa-shopping-bag',
            onSelect = function()
                TriggerEvent('reputation_shop:openShopMenu')
            end
        }
    })
end


CreateThread(function()
    spawnShopKeeper()
end)
