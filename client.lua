-- Client-side script for taxi and welcome system with logo and swipe overlay animations
local taxiVehicle = nil
local isInTaxi = false
local isActive = false
local taxiDriver = nil
local taxiStandPed = nil
local inMenu = false
local currentDestination = nil
local skipCoords = nil
local taxiBlip = nil
local awaitingEntry = false
local Framework = nil
local paymentMethod = nil
local taxiType = nil
local welcomeCamera = nil
local isWelcomeActive = false
local hasSkipped = false

-- Initialize Framework
Citizen.CreateThread(function()
    while not Framework do
        if Config.Framework == "QBCore" or Config.Framework == "QBOX" then
            Framework = exports['qb-core'] and exports['qb-core']:GetCoreObject() or nil
        elseif Config.Framework == "ESX" then
            Framework = exports['es_extended'] and exports['es_extended']:getSharedObject() or nil
        end
        Citizen.Wait(0)
    end
end)

-- Load model with timeout
local function LoadModel(model)
    if not IsModelValid(model) then
        Notify("Invalid model: " .. tostring(model), "error")
        return false
    end
    RequestModel(model)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(model) and GetGameTimer() < timeout do
        Wait(1)
    end
    if not HasModelLoaded(model) then
        Notify("Failed to load model: " .. tostring(model), "error")
        return false
    end
    return true
end

-- Apply ped variations
local function ApplyPedVariations(ped, variations)
    if not DoesEntityExist(ped) or not variations then return end
    for _, v in ipairs(variations) do
        if v[1] ~= 2 then
            SetPedComponentVariation(ped, v[1], v[2], 0, 0)
        else
            SetPedComponentVariation(ped, v[1], v[2], 1, 1)
        end
    end
    for i = 0, 8 do
        ClearPedProp(ped, i)
    end
end

-- Set ped outfit
local function SetPedOutfit(ped, outfitType)
    if not DoesEntityExist(ped) then return end
    local outfit = Config.PedOutfits[outfitType] or Config.PedOutfits[0]
    ApplyPedVariations(ped, outfit)
end

-- Notification wrapper
local function Notify(message, type)
    type = type or 'primary'
    if Config.NotificationSystem == "qb" and Framework then
        Framework.Functions.Notify(message, type)
    elseif Config.NotificationSystem == "okok" and exports['okokNotify'] then
        exports['okokNotify']:Alert("Taxi", message, 5000, type)
    elseif Config.NotificationSystem == "ox" and exports.ox_lib then
        exports.ox_lib:notify({title = "Taxi", description = message, type = type})
    elseif Config.NotificationSystem == "esx" and Framework then
        Framework.ShowNotification(message)
    else
        BeginTextCommandThefeedPost("STRING")
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandThefeedPostTicker(true, false)
    end
end

-- Text UI wrapper
local function ShowTextUI(message)
    if Config.TextUISystem == "qb" then
        BeginTextCommandDisplayHelp("STRING")
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandDisplayHelp(0, false, true, -1)
    elseif Config.TextUISystem == "ox" and exports.ox_lib then
        exports.ox_lib:showTextUI(message)
    elseif Config.TextUISystem == "okok" and exports['okokTextUI'] then
        exports['okokTextUI']:Open(message, 'dark', 'right')
    elseif Config.TextUISystem == "esx" and Framework then
        Framework.ShowHelpNotification(message)
    else
        BeginTextCommandDisplayHelp("STRING")
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandDisplayHelp(0, false, true, -1)
    end
end

local function HideTextUI()
    if Config.TextUISystem == "qb" then
        ClearHelp(true)
    elseif Config.TextUISystem == "ox" and exports.ox_lib then
        exports.ox_lib:hideTextUI()
    elseif Config.TextUISystem == "okok" and exports['okokTextUI'] then
        exports['okokTextUI']:Close()
    elseif Config.TextUISystem == "esx" and Framework then
        ClearHelp(true)
    else
        ClearHelp(true)
    end
end

-- Set vehicle fuel
local function SetVehicleFuel(vehicle, level)
    if not DoesEntityExist(vehicle) then return end
    if Config.FuelSystem == "LegacyFuel" and exports['LegacyFuel'] then
        exports['LegacyFuel']:SetFuel(vehicle, level)
    elseif Config.FuelSystem == "ps-fuel" and exports['ps-fuel'] then
        exports['ps-fuel']:SetFuel(vehicle, level)
    elseif Config.FuelSystem == "cdn-fuel" and exports['cdn-fuel'] then
        exports['cdn-fuel']:SetFuel(vehicle, level)
    elseif Config.FuelSystem == "ox_fuel" and exports['ox_fuel'] then
        exports['ox_fuel']:SetFuel(vehicle, level)
    else
        SetVehicleFuelLevel(vehicle, level)
    end
end

-- Send mail notification
local function SendMailNotification(message)
    if Config.MailSystem == "qb" then
        TriggerServerEvent('qb-phone:server:sendNewMail', {
            sender = "Taxi Service",
            subject = "Taxi Notification",
            message = message,
            button = {}
        })
    elseif Config.MailSystem == "qs" and exports['qs-smartphone'] then
        exports['qs-smartphone']:SendMail({
            sender = "Taxi Service",
            subject = "Taxi Notification",
            message = message
        })
    elseif Config.MailSystem == "gks" and exports['gks-phone'] then
        exports['gks-phone']:SendMail({
            sender = "Taxi Service",
            subject = "Taxi Notification",
            message = message
        })
    end
end

-- Load animation dictionary
local function LoadAnimDict(dict)
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do
        Wait(1)
    end
    return HasAnimDictLoaded(dict)
end

-- Show NUI with logo, black screen, player spawn, welcome message, and camera orbit
local function ShowWelcomeNUI()
    local playerPed = PlayerPedId()
    if not DoesEntityExist(playerPed) then
        Notify("Player ped does not exist", "error")
        return
    end

    SetNuiFocus(true, false)
    SendNUIMessage({
        type = 'showLogo',
        serverName = Config.ServerName or "Unknown Server",
        logoUrl = Config.LogoUrl
    })

    Citizen.Wait(4800)

    ClearPedWetness(playerPed)
    SetEntityCoords(playerPed, Config.PlayerSpawn.location.x, Config.PlayerSpawn.location.y, Config.PlayerSpawn.location.z, false, false, false, true)
    SetEntityHeading(playerPed, Config.PlayerSpawn.location.w)
    DoScreenFadeIn(250)

    SendNUIMessage({
        type = 'showWelcome',
        serverName = Config.ServerName or "Unknown Server"
    })

    isWelcomeActive = true
    local animDict = "anim@mp_player_intcelebrationmale@wave"
    local animName = "wave"
    
    if LoadAnimDict(animDict) then
        TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 49, 0, false, false, false)
    end

    DisableControlAction(0, 0, true)
    FreezeEntityPosition(playerPed, true)

    welcomeCamera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    local playerCoords = GetEntityCoords(playerPed)
    local radius = 3.0
    local height = 1.0
    local playerHeading = Config.PlayerSpawn.location.w or 0.0
    local initialAngle = playerHeading + 180.0
    local angle = initialAngle
    local speed = 360.0 / 6000.0

    SetCamActive(welcomeCamera, true)
    SetCamFov(welcomeCamera, 70.0)
    RenderScriptCams(true, false, 0, true, false)
    PointCamAtEntity(welcomeCamera, playerPed, 0.0, 0.0, 0.3, true)
    ShakeCam(welcomeCamera, "HAND_SHAKE", 0.1)

    Citizen.CreateThread(function()
        local startTime = GetGameTimer()
        while isWelcomeActive and GetGameTimer() < startTime + 6000 do
            angle = initialAngle + (speed * (GetGameTimer() - startTime))
            local rad = math.rad(angle)
            local camX = playerCoords.x + radius * math.sin(rad)
            local camY = playerCoords.y + radius * math.cos(rad)
            local camZ = playerCoords.z + height
            SetCamCoord(welcomeCamera, camX, camY, camZ)
            Wait(0)
        end
        if isWelcomeActive then
            local rad = math.rad(playerHeading + 180.0)
            local camX = playerCoords.x + radius * math.sin(rad)
            local camY = playerCoords.y + radius * math.cos(rad)
            local camZ = playerCoords.z + height
            SetCamCoord(welcomeCamera, camX, camY, camZ)
        end
    end)
end

-- Stop welcome camera and animation
local function StopWelcomeCamera()
    if isWelcomeActive then
        isWelcomeActive = false
        local playerPed = PlayerPedId()
        
        StopAnimTask(playerPed, "anim@mp_player_intcelebrationmale@wave", "wave", -8.0)
        ClearPedTasksImmediately(playerPed)
        FreezeEntityPosition(playerPed, false)

        if DoesCamExist(welcomeCamera) and DoesEntityExist(playerPed) then
            local playerCoords = GetEntityCoords(playerPed)
            local playerHeading = Config.PlayerSpawn.location.w or 0.0
            local finalCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
            local camX = playerCoords.x + 1.8 * math.sin(math.rad(playerHeading + 180.0)) + 0.2
            local camY = playerCoords.y + 1.8 * math.cos(math.rad(playerHeading + 180.0))
            local camZ = playerCoords.z + 0.6
            local torsoZ = playerCoords.z + 0.9
            SetCamParams(finalCam, camX, camY, camZ, -5.0, 0.0, playerHeading, 85.0, 0, 0, 0)
            PointCamAtCoord(finalCam, playerCoords.x, playerCoords.y, torsoZ)
            SetCamActive(finalCam, true)
            SetCamActiveWithInterp(finalCam, welcomeCamera, 2500, 2, 2)
            
            Wait(2500)
            RenderScriptCams(false, true, 1250, true, false)
            SetFollowPedCamViewMode(1)
            ClearFocus()
            SetGameplayCamRelativeHeading(0.0)
            Wait(1250)
            
            DestroyCam(welcomeCamera, false)
            DestroyCam(finalCam, false)
            welcomeCamera = nil
        end
        
        EnableAllControlActions(0)
        SendNUIMessage({ type = 'hideAll' })
        SetNuiFocus(false, false)
    end
end

-- NUI callback
RegisterNUICallback('hideWelcome', function(data, cb)
    StopWelcomeCamera()
    cb('ok')
end)

-- Cutscene start event
RegisterNetEvent('dd:introCinematic:start')
AddEventHandler('dd:introCinematic:start', function()
    local playerPed = PlayerPedId()
    if not DoesEntityExist(playerPed) then
        Notify("Player ped not found for cutscene", "error")
        return
    end
    local isMale = IsPedModel(playerPed, GetHashKey(Config.PlayerModels.male))
    
    PrepareMusicEvent(Config.MusicEventStart)
    TriggerMusicEvent(Config.MusicEventStart)

    local cutsceneType = isMale and 31 or 103
    RequestCutsceneWithPlaybackList(Config.CutsceneName, cutsceneType, 8)
    while not HasCutsceneLoaded() do Wait(10) end
    
    local entityModel = GetEntityModel(playerPed)
    local cutsceneEntity = isMale and 'MP_Male_Character' or 'MP_Female_Character'
    
    RegisterEntityForCutscene(0, cutsceneEntity, 3, entityModel, 0)
    RegisterEntityForCutscene(playerPed, cutsceneEntity, 0, 0, 0)
    SetCutsceneEntityStreamingFlags(cutsceneEntity, 0, 1)
    
    local oppositeGenderEntity = RegisterEntityForCutscene(0, isMale and "MP_Female_Character" or "MP_Male_Character", 3, 0, 64)
    NetworkSetEntityInvisibleToNetwork(oppositeGenderEntity, true)

    local peds = {}
    for i = 0, 6 do
        local isFemale = (i % 2 == 1)
        local model = GetHashKey(isFemale and Config.PlayerModels.female or Config.PlayerModels.male)
        if LoadModel(model) then
            peds[i] = CreatePed(26, model, -1117.7778, -1557.6249, 3.3819, 0.0, false, false)
            SetEntityAsMissionEntity(peds[i], true, true)
            SetPedOutfit(peds[i], i)
            RegisterEntityForCutscene(peds[i], Config.PlanePassengers[i+1], 0, 0, 64)
        end
    end
    
    NewLoadSceneStartSphere(-1212.79, -1673.52, 7, 1000, 0)
    SetWeatherTypeNow(Config.WeatherType)
    StartCutscene(4)

    Wait(34520)

    for i = 0, 6 do
        if DoesEntityExist(peds[i]) then DeleteEntity(peds[i]) end
    end

    PrepareMusicEvent(Config.MusicEventStop)
    TriggerMusicEvent(Config.MusicEventStop)
    StopCutsceneImmediately()

    DoScreenFadeOut(250)
    Wait(2500)
    
    ShowWelcomeNUI()
    CreateTaxiStandPed()
end)

-- Create taxi stand ped
function CreateTaxiStandPed()
    if DoesEntityExist(taxiStandPed) then
        DeleteEntity(taxiStandPed)
        taxiStandPed = nil
    end

    local pedModel = GetHashKey(Config.TaxiStand.pedModel or "a_m_m_business_01")
    if not LoadModel(pedModel) then
        Notify("Failed to load taxi stand ped model!", "error")
        return
    end

    local spawnLoc = Config.TaxiStand.location or vector4(-1037.0, -2738.0, 20.0, 340.0)
    local groundZ = spawnLoc.z
    local foundGround, z = GetGroundZFor_3dCoord(spawnLoc.x, spawnLoc.y, spawnLoc.z, true)
    if foundGround then groundZ = z end

    taxiStandPed = CreatePed(4, pedModel, spawnLoc.x, spawnLoc.y, groundZ, spawnLoc.w, false, true)
    if not DoesEntityExist(taxiStandPed) then
        Notify("Failed to create taxi stand ped!", "error")
        SetModelAsNoLongerNeeded(pedModel)
        return
    end

    FreezeEntityPosition(taxiStandPed, true)
    SetBlockingOfNonTemporaryEvents(taxiStandPed, true)
    SetEntityInvincible(taxiStandPed, true)
    SetEntityAsMissionEntity(taxiStandPed, true, true)

    local pedAnimation = Config.TaxiStand.pedAnimation or "WORLD_HUMAN_STAND_IMPATIENT"
    if LoadAnimDict(pedAnimation) then
        TaskStartScenarioInPlace(taxiStandPed, pedAnimation, 0, true)
    end

    local targetAdded = false
    if Config.Framework == "QBCore" or Config.Framework == "QBOX" then
        if exports['qb-target'] then
            exports['qb-target']:AddTargetEntity(taxiStandPed, {
                options = {{type = "client", event = "dd:taxi:openMenu", icon = "fas fa-taxi", label = "Call a Taxi"}},
                distance = Config.TaxiStand.interactDistance or 2.5
            })
            targetAdded = true
        else
            Notify("qb-target system not available!", "error")
        end
    elseif Config.Framework == "ESX" then
        if exports['ox_target'] then
            exports['ox_target']:addLocalEntity(taxiStandPed, {
                {name = 'taxi_stand', event = "dd:taxi:openMenu", icon = "fas fa-taxi", label = "Call a Taxi", distance = Config.TaxiStand.interactDistance or 2.5}
            })
            targetAdded = true
        else
            Notify("ox_target system not available!", "error")
        end
    end

    if not targetAdded then
        Citizen.CreateThread(function()
            while DoesEntityExist(taxiStandPed) do
                local playerPed = PlayerPedId()
                local pedCoords = GetEntityCoords(taxiStandPed)
                local playerCoords = GetEntityCoords(playerPed)
                local distance = #(playerCoords - pedCoords)
                if distance <= (Config.TaxiStand.interactDistance or 2.5) then
                    ShowTextUI("Press ~INPUT_CONTEXT~ to call a taxi")
                    if IsControlJustPressed(0, Config.TaxiStand.interactControl or 38) then
                        TriggerEvent("dd:taxi:openMenu")
                    end
                else
                    HideTextUI()
                end
                Wait(0)
            end
        end)
    end

    local blip = AddBlipForEntity(taxiStandPed)
    SetBlipSprite(blip, Config.TaxiStand.blipSprite or 198)
    SetBlipColour(blip, Config.TaxiStand.blipColor or 5)
    SetBlipScale(blip, 0.8)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Taxi Stand")
    EndTextCommandSetBlipName(blip)

    SetModelAsNoLongerNeeded(pedModel)
end

-- Taxi menu
RegisterNetEvent('dd:taxi:openMenu')
AddEventHandler('dd:taxi:openMenu', function()
    if inMenu then return end
    inMenu = true
    
    if Config.MenuSystem == "qb" and exports['qb-menu'] then
        local menu = {{header = "Taxi Services", isMenuHeader = true}}
        for _, type in ipairs({ "free", "premium", "luxury" }) do
            local data = Config.Taxi.types[type]
            if data then
                table.insert(menu, {
                    header = data.label or type,
                    txt = "Cost: $" .. (data.cost or 0),
                    params = {event = "dd:taxi:selectPayment", args = {type = type, cost = data.cost or 0}}
                })
            end
        end
        table.insert(menu, {header = "Close Menu", params = {event = "qb-menu:closeMenu"}})
        exports['qb-menu']:openMenu(menu)
    elseif Config.MenuSystem == "ox" and exports.ox_lib then
        local options = {}
        for _, type in ipairs({ "free", "premium", "luxury" }) do
            local data = Config.Taxi.types[type]
            if data then
                table.insert(options, {
                    title = data.label or type,
                    description = "Cost: $" .. (data.cost or 0),
                    event = "dd:taxi:selectPayment",
                    args = {type = type, cost = data.cost or 0}
                })
            end
        end
        table.insert(options, {title = "Close Menu", onSelect = function() inMenu = false end})
        exports.ox_lib:registerContext({id = 'taxi_menu', title = 'Taxi Services', options = options})
        exports.ox_lib:showContext('taxi_menu')
    else
        inMenu = false
        Notify("Menu system not available!", "error")
    end
end)

-- Payment method selection menu
RegisterNetEvent('dd:taxi:selectPayment')
AddEventHandler('dd:taxi:selectPayment', function(data)
    inMenu = false
    taxiType = data.type
    local cost = data.cost or 0
    
    if Config.MenuSystem == "qb" and exports['qb-menu'] then
        local menu = {{header = "Select Payment Method", isMenuHeader = true}}
        if cost > 0 then
            table.insert(menu, {
                header = "Pay with Cash ($" .. cost .. ")",
                params = {event = "dd:taxi:processPayment", args = {type = taxiType, cost = cost, method = "cash"}}
            })
            table.insert(menu, {
                header = "Pay with Bank ($" .. cost .. ")",
                params = {event = "dd:taxi:processPayment", args = {type = taxiType, cost = cost, method = "bank"}}
            })
        else
            table.insert(menu, {
                header = "Free Ride",
                params = {event = "dd:taxi:processPayment", args = {type = taxiType, cost = cost, method = "none"}}
            })
        end
        table.insert(menu, {header = "Cancel", params = {event = "qb-menu:closeMenu"}})
        exports['qb-menu']:openMenu(menu)
    elseif Config.MenuSystem == "ox" and exports.ox_lib then
        local options = {}
        if cost > 0 then
            table.insert(options, {
                title = "Pay with Cash ($" .. cost .. ")",
                event = "dd:taxi:processPayment",
                args = {type = taxiType, cost = cost, method = "cash"}
            })
            table.insert(options, {
                title = "Pay with Bank ($" .. cost .. ")",
                event = "dd:taxi:processPayment",
                args = {type = taxiType, cost = cost, method = "bank"}
            })
        else
            table.insert(options, {
                title = "Free Ride",
                event = "dd:taxi:processPayment",
                args = {type = taxiType, cost = cost, method = "none"}
            })
        end
        table.insert(options, {title = "Cancel", onSelect = function() inMenu = false end})
        exports.ox_lib:registerContext({id = 'payment_menu', title = 'Select Payment Method', options = options})
        exports.ox_lib:showContext('payment_menu')
    else
        inMenu = false
        Notify("Menu system not available!", "error")
    end
end)

-- Process payment
RegisterNetEvent('dd:taxi:processPayment')
AddEventHandler('dd:taxi:processPayment', function(data)
    paymentMethod = data.method
    if data.cost == 0 or data.method == "none" then
        CreateTaxi(data.type, Config.Taxi.spawnLocation)
    else
        TriggerServerEvent('dd:taxi:pay', data.cost, data.method, data.type)
    end
end)

-- Payment result
RegisterNetEvent('dd:taxi:paymentResult')
AddEventHandler('dd:taxi:paymentResult', function(success)
    if not success then
        Notify("Insufficient funds in " .. (paymentMethod or "unknown") .. "!", "error")
    end
end)

-- Server-triggered taxi spawn
RegisterNetEvent('dd:taxi:spawnTaxi')
AddEventHandler('dd:taxi:spawnTaxi', function(taxiType)
    CreateTaxi(taxiType, Config.Taxi.spawnLocation)
end)

-- Create taxi vehicle and driver
function CreateTaxi(taxiType, spawnLocation)
    if DoesEntityExist(taxiVehicle) then return end
    
    local taxiData = Config.Taxi.types[taxiType]
    if not taxiData then
        Notify("Invalid taxi type!", "error")
        return
    end
    
    spawnLocation = spawnLocation or Config.Taxi.spawnLocation
    if not spawnLocation or not spawnLocation.x then
        Notify("Invalid spawn location!", "error")
        return
    end
    
    local model = GetHashKey(taxiData.model)
    if not LoadModel(model) then
        model = GetHashKey("adder")
        if not LoadModel(model) then
            Notify("Failed to load vehicle model!", "error")
            return
        end
    end

    taxiVehicle = CreateVehicle(model, spawnLocation.x, spawnLocation.y, spawnLocation.z, spawnLocation.w, true, false)
    if not DoesEntityExist(taxiVehicle) then
        Notify("Failed to create taxi vehicle!", "error")
        return
    end

    SetVehicleNumberPlateText(taxiVehicle, Config.Taxi.plateText or "TAXI")
    SetEntityAsMissionEntity(taxiVehicle, true, true)
    SetVehicleColours(taxiVehicle, taxiData.primaryColor or 0, taxiData.secondaryColor or 0)
    SetVehicleFuel(taxiVehicle, 100.0)
    
    local driverModel = GetHashKey(taxiData.driverModel or Config.Taxi.driverModel)
    if LoadModel(driverModel) then
        taxiDriver = CreatePedInsideVehicle(taxiVehicle, 26, driverModel, -1, true, false)
        if not DoesEntityExist(taxiDriver) then
            DeleteEntity(taxiVehicle)
            taxiVehicle = nil
            Notify("Failed to create taxi driver!", "error")
            return
        end
        SetAmbientVoiceName(taxiDriver, taxiData.driverVoice or Config.Taxi.driverVoice)
        SetBlockingOfNonTemporaryEvents(taxiDriver, true)
        SetEntityAsMissionEntity(taxiDriver, true, true)
        
        taxiBlip = AddBlipForEntity(taxiVehicle)
        SetBlipSprite(taxiBlip, taxiData.blipSprite or 198)
        SetBlipColour(taxiBlip, taxiData.blipColor or 5)
        SetBlipFlashes(taxiBlip, true)
        
        Notify(Config.Notifications.taxiCalled or "Your taxi has been dispatched!", "success")
        SendMailNotification(Config.Notifications.taxiCalled or "Your taxi has been dispatched!")
        
        awaitingEntry = true
        Citizen.CreateThread(function()
            while awaitingEntry do
                local playerPed = PlayerPedId()
                local distance = #(GetEntityCoords(playerPed) - GetEntityCoords(taxiVehicle))
                
                if distance <= Config.Taxi.enterDistance then
                    ShowTextUI("Press ~INPUT_CONTEXT~ to enter the taxi")
                    if IsControlJustPressed(0, Config.Taxi.enterControl) then
                        awaitingEntry = false
                        HideTextUI()
                        SetPedIntoVehicle(playerPed, taxiVehicle, 2)
                        Citizen.Wait(1000)
                        isInTaxi = true
                        OpenDestinationMenu(taxiType)
                    end
                else
                    HideTextUI()
                end
                Wait(0)
            end
        end)
    else
        DeleteEntity(taxiVehicle)
        taxiVehicle = nil
        Notify("Failed to load driver model!", "error")
    end
end

-- Destination menu
function OpenDestinationMenu(taxiType)
    inMenu = true
    Citizen.CreateThread(function()
        while isInTaxi and inMenu do
            if GetPedInVehicleSeat(taxiVehicle, 2) == PlayerPedId() then
                ShowTextUI("Press ~INPUT_CONTEXT~ to choose destination")
                if IsControlJustPressed(0, Config.Taxi.enterControl) then
                    HideTextUI()
                    if Config.MenuSystem == "qb" and exports['qb-menu'] then
                        local menu = {{header = Config.Notifications.chooseDestination or "Choose Destination", isMenuHeader = true}}
                        for i, dest in ipairs(Config.Taxi.destinations) do
                            table.insert(menu, {
                                header = dest.name,
                                params = {event = "dd:taxi:startDrive", args = {taxiType = taxiType, destination = dest.coords, skipCoords = dest.skipCoords}}
                            })
                        end
                        table.insert(menu, {header = "Cancel Ride", params = {event = "dd:taxi:cancel", args = {taxiType = taxiType}}})
                        exports['qb-menu']:openMenu(menu)
                    elseif Config.MenuSystem == "ox" and exports.ox_lib then
                        local options = {}
                        for i, dest in ipairs(Config.Taxi.destinations) do
                            table.insert(options, {
                                title = dest.name,
                                event = "dd:taxi:startDrive",
                                args = {taxiType = taxiType, destination = dest.coords, skipCoords = dest.skipCoords}
                            })
                        end
                        table.insert(options, {title = "Cancel Ride", event = "dd:taxi:cancel", args = {taxiType = taxiType}})
                        exports.ox_lib:registerContext({id = 'destination_menu', title = Config.Notifications.chooseDestination or "Choose Destination", options = options})
                        exports.ox_lib:showContext('destination_menu')
                    else
                        inMenu = false
                        Notify("Menu system not available!", "error")
                    end
                end
            else
                HideTextUI()
                inMenu = false
                isInTaxi = false
                break
            end
            Wait(0)
        end
    end)
end

-- Start taxi ride
RegisterNetEvent('dd:taxi:startDrive')
AddEventHandler('dd:taxi:startDrive', function(data)
    inMenu = false
    currentDestination = data.destination
    skipCoords = data.skipCoords
    hasSkipped = false
    
    if not DoesEntityExist(taxiVehicle) or not DoesEntityExist(taxiDriver) then
        Notify("Taxi vehicle or driver not found!", "error")
        return
    end
    
    SetVehicleEngineOn(taxiVehicle, true, true, false)
    SetVehicleDoorsLocked(taxiVehicle, 4)
    
    TaskVehicleDriveToCoord(taxiDriver, taxiVehicle, currentDestination.x, currentDestination.y, currentDestination.z, 20.0, 0, GetEntityModel(taxiVehicle), 786859, 5.0)
    SetPedKeepTask(taxiDriver, true)
    
    isActive = true
    isInTaxi = true
    TaxiRunning()
end)

-- Confirm skip ride
RegisterNetEvent('dd:taxi:confirmSkip')
AddEventHandler('dd:taxi:confirmSkip', function()
    inMenu = true
    if Config.MenuSystem == "qb" and exports['qb-menu'] then
        local menu = {{header = "Skip the ride?", isMenuHeader = true}}
        table.insert(menu, {
            header = "Skip",
            params = {event = "dd:taxi:performSkip"}
        })
        table.insert(menu, {
            header = "Cancel",
            params = {event = "dd:taxi:cancelSkip"}
        })
        exports['qb-menu']:openMenu(menu)
    elseif Config.MenuSystem == "ox" and exports.ox_lib then
        local options = {
            {title = "Skip", event = "dd:taxi:performSkip"},
            {title = "Cancel", event = "dd:taxi:cancelSkip"}
        }
        exports.ox_lib:registerContext({id = 'skip_confirm_menu', title = 'Skip the ride?', options = options})
        exports.ox_lib:showContext('skip_confirm_menu')
    else
        inMenu = false
        Notify("Menu system not available!", "error")
    end
end)

-- Perform skip
RegisterNetEvent('dd:taxi:performSkip')
AddEventHandler('dd:taxi:performSkip', function()
    inMenu = false
    local playerPed = PlayerPedId()
    if skipCoords and GetPedInVehicleSeat(taxiVehicle, 2) == playerPed then
        SetEntityCoords(taxiVehicle, skipCoords.x, skipCoords.y, skipCoords.z, false, false, false, true)
        SetEntityHeading(taxiVehicle, skipCoords.w)
        SetPedIntoVehicle(playerPed, taxiVehicle, 2)
        SetPedIntoVehicle(taxiDriver, taxiVehicle, -1)
        TaskVehicleDriveToCoord(taxiDriver, taxiVehicle, currentDestination.x, currentDestination.y, currentDestination.z, 20.0, 0, GetEntityModel(taxiVehicle), 786859, 5.0)
        SetPedKeepTask(taxiDriver, true)
        hasSkipped = true
        Notify(Config.Notifications.skipped or "Ride skipped successfully!", "success")
        SendMailNotification(Config.Notifications.skipped or "Ride skipped successfully!")
        HideTextUI()
    elseif not skipCoords then
        Notify("No skip coordinates available!", "error")
        HideTextUI()
    else
        Notify("You must be in the taxi to skip!", "error")
        HideTextUI()
    end
end)

-- Cancel skip
RegisterNetEvent('dd:taxi:cancelSkip')
AddEventHandler('dd:taxi:cancelSkip', function()
    inMenu = false
    Notify("Skip canceled, continuing ride.", "primary")
end)

-- Cancel taxi ride
RegisterNetEvent('dd:taxi:cancel')
AddEventHandler('dd:taxi:cancel', function(data)
    inMenu = false
    awaitingEntry = false
    
    local playerPed = PlayerPedId()
    if DoesEntityExist(taxiVehicle) and GetPedInVehicleSeat(taxiVehicle, 2) == playerPed then
        SetVehicleDoorsLocked(taxiVehicle, 1)
        TaskLeaveVehicle(playerPed, taxiVehicle, 0)
        Citizen.Wait(1000) -- Allow player to exit
    end
    
    local cost = Config.Taxi.types[data.taxiType].cost or 0
    if cost > 0 and paymentMethod and paymentMethod ~= "none" then
        TriggerServerEvent('dd:taxi:refund', cost, paymentMethod)
        Notify("Ride canceled: $" .. cost .. " refunded to " .. paymentMethod .. ".", "success")
        SendMailNotification("Ride canceled: $" .. cost .. " refunded to " .. paymentMethod .. ".")
    else
        Notify(Config.Notifications.canceled or "Ride canceled!", "primary")
        SendMailNotification(Config.Notifications.canceled or "Ride canceled!")
    end
    
    DeleteTaxi(taxiVehicle, taxiDriver)
    paymentMethod = nil
    taxiType = nil
    hasSkipped = false
    HideTextUI()
end)

-- Taxi running logic
function TaxiRunning()
    Citizen.CreateThread(function()
        while isActive do
            if isInTaxi and DoesEntityExist(taxiVehicle) and DoesEntityExist(taxiDriver) then
                local playerPed = PlayerPedId()
                local vehCoords = GetEntityCoords(taxiVehicle)
                local dist = #(vehCoords - vector3(currentDestination.x, currentDestination.y, currentDestination.z))
                
                if skipCoords and not hasSkipped and GetPedInVehicleSeat(taxiVehicle, 2) == playerPed then
                    ShowTextUI("Press ~INPUT_CONTEXT~ to skip the ride")
                    if IsControlJustPressed(0, Config.Taxi.enterControl) then
                        HideTextUI()
                        TriggerEvent('dd:taxi:confirmSkip')
                    end
                else
                    HideTextUI()
                end
                
                if dist <= 20 then
                    for i = 19, 6, -4 do
                        SetVehicleForwardSpeed(taxiVehicle, i)
                        Wait(200)
                    end
                    SetVehicleForwardSpeed(taxiVehicle, 0.0)
                    
                    Notify(Config.Notifications.arrived or "You have arrived at your destination!", "success")
                    SendMailNotification(Config.Notifications.arrived or "You have arrived at your destination!")
                    SetVehicleDoorsLocked(taxiVehicle, 1)
                    TaskLeaveVehicle(playerPed, taxiVehicle, 0)
                    
                    Wait(2500)
                    DeleteTaxi(taxiVehicle, taxiDriver)
                    isActive = false
                    isInTaxi = false
                    paymentMethod = nil
                    taxiType = nil
                    hasSkipped = false
                    HideTextUI()
                    break
                end
            else
                isActive = false
                isInTaxi = false
                DeleteTaxi(taxiVehicle, taxiDriver)
                paymentMethod = nil
                taxiType = nil
                hasSkipped = false
                HideTextUI()
                break
            end
            Wait(0)
        end
    end)
end

-- Cleanup taxi
function DeleteTaxi(vehicle, ped)
    if DoesEntityExist(vehicle) then
        if taxiBlip then
            RemoveBlip(taxiBlip)
            taxiBlip = nil
        end
        if DoesEntityExist(ped) then
            TaskVehicleDriveWander(ped, vehicle, 60.0, 786859)
            SetPedAsNoLongerNeeded(ped)
        end
        SetEntityAsNoLongerNeeded(vehicle)
        Citizen.Wait(5000)
        if DoesEntityExist(vehicle) then DeleteEntity(vehicle) end
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
    taxiVehicle = nil
    taxiDriver = nil
    currentDestination = nil
    skipCoords = nil
    awaitingEntry = false
    isInTaxi = false
    isActive = false
end

-- Resource cleanup
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if DoesEntityExist(taxiStandPed) then DeleteEntity(taxiStandPed) end
        DeleteTaxi(taxiVehicle, taxiDriver)
        if taxiBlip then
            RemoveBlip(taxiBlip)
            taxiBlip = nil
        end
        HideTextUI()
        StopWelcomeCamera()
        taxiStandPed = nil
        taxiVehicle = nil
        taxiDriver = nil
        currentDestination = nil
        skipCoords = nil
        awaitingEntry = false
        isInTaxi = false
        isActive = false
        paymentMethod = nil
        taxiType = nil
        hasSkipped = false
    end
end)

-- Test command
RegisterCommand('test_scene', function()
    TriggerEvent('dd:introCinematic:start')
end)