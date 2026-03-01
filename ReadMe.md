# Digital Dudes Intro Cutscene Start with AI Taxi | Standalone

# For Support Contact us at: 
# https://discord.gg/6pNM2S98Hv

1. Event to Trigger the cutscene 
```lua 
TriggerEvent('dd:introCinematic:start')
```

# for illenium-appearance
```lua
function InitializeCharacter(gender, onSubmit, onCancel)
    SetInitialClothes(Config.InitialPlayerClothes[gender])
    local config = getNewCharacterConfig()
    TriggerServerEvent("illenium-appearance:server:ChangeRoutingBucket")
    client.startPlayerCustomization(function(appearance)
        if (appearance) then
          TriggerEvent('dd:introCinematic:start')
            TriggerServerEvent("illenium-appearance:server:saveAppearance", appearance)
            if onSubmit then
                onSubmit()
            end
        elseif onCancel then
            onCancel()
        end
        Framework.CachePed()
        TriggerServerEvent("illenium-appearance:server:ResetRoutingBucket")
    end, config)
end 
```

# for qb-clothing

# Open the main.lua file in the qb-clothing/client folder.

# Insert the following code above or below the line local creatingCharacter = false (around line 3):
```lua
local CreateFirstCharacter = false
Replace the event RegisterNetEvent('qb-clothes:client:CreateFirstCharacter') with the code below:


RegisterNetEvent('qb-clothes:client:CreateFirstCharacter')
AddEventHandler('qb-clothes:client:CreateFirstCharacter', function()
    CreateFirstCharacter = true
    QBCore.Functions.GetPlayerData(function(pData)
        local skin = "mp_m_freemode_01"
        openMenu({
            {menu = "character", label = "Character", selected = true},
            {menu = "clothing", label = "Features", selected = false},
            {menu = "accessoires", label = "Accessories", selected = false}
        })

        if pData.charinfo.gender == 1 then
            skin = "mp_f_freemode_01"
        end

        ChangeToSkinNoUpdate(skin)
        SendNUIMessage({
            action = "ResetValues",
        })
    end)
end)
```
# Replace RegisterNUICallback 'close', function(_, cb) with the following code:

```lua
RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    if CreateFirstCharacter then 
        TriggerEvent('dd:introCinematic:start')
    end
    CreateFirstCharacter = false
    creatingCharacter = false
    disableCam()
    FreezeEntityPosition(PlayerPedId(), false)
end)
```


### It’s not a plug-and-play script. You’ll need to make it compatible with your server based on your needs, whether that’s integrating it with clothing, multicharacter, or a specific location. This script will work with any server
