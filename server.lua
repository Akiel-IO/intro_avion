
-- Server-side script for taxi payment and refund handling
local Framework = nil

-- Initialize Framework
if Config.Framework == "QBCore" or Config.Framework == "QBOX" then
    Framework = exports['qb-core']:GetCoreObject()
elseif Config.Framework == "ESX" then
    Framework = exports['es_extended']:getSharedObject()
end

-- Pay for taxi
RegisterServerEvent('dd:taxi:pay')
AddEventHandler('dd:taxi:pay', function(amount, method, taxiType)
    local src = source
    local Player = nil
    
    if Config.Framework == "QBCore" or Config.Framework == "QBOX" then
        Player = Framework.Functions.GetPlayer(src)
        if Player.PlayerData.money[method] >= amount then
            Player.Functions.RemoveMoney(method, amount, "Taxi Service")
            print("[DEBUG] Payment successful: Player=" .. src .. ", Amount=" .. amount .. ", Method=" .. method .. ", TaxiType=" .. taxiType)
            TriggerClientEvent('dd:taxi:spawnTaxi', src, taxiType)
        else
            print("[DEBUG] Payment failed: Player=" .. src .. ", Amount=" .. amount .. ", Method=" .. method .. ", Funds=" .. Player.PlayerData.money[method])
            TriggerClientEvent('dd:taxi:paymentResult', src, false)
        end
    elseif Config.Framework == "ESX" then
        Player = Framework.GetPlayerFromId(src)
        if Player.getAccount(method).money >= amount then
            Player.removeAccountMoney(method, amount)
            print("[DEBUG] Payment successful: Player=" .. src .. ", Amount=" .. amount .. ", Method=" .. method .. ", TaxiType=" .. taxiType)
            TriggerClientEvent('dd:taxi:spawnTaxi', src, taxiType)
        else
            print("[DEBUG] Payment failed: Player=" .. src .. ", Amount=" .. amount .. ", Method=" .. method .. ", Funds=" .. Player.getAccount(method).money)
            TriggerClientEvent('dd:taxi:paymentResult', src, false)
        end
    end
end)

-- Refund taxi
RegisterServerEvent('dd:taxi:refund')
AddEventHandler('dd:taxi:refund', function(amount, method)
    local src = source
    local Player = nil
    
    if Config.Framework == "QBCore" or Config.Framework == "QBOX" then
        Player = Framework.Functions.GetPlayer(src)
        Player.Functions.AddMoney(method, amount, "Taxi Refund")
        print("[DEBUG] Refund processed: Player=" .. src .. ", Amount=" .. amount .. ", Method=" .. method)
    elseif Config.Framework == "ESX" then
        Player = Framework.GetPlayerFromId(src)
        Player.addAccountMoney(method, amount)
        print("[DEBUG] Refund processed: Player=" .. src .. ", Amount=" .. amount .. ", Method=" .. method)
    end
end)