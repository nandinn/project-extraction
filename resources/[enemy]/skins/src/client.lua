Tunnel = module("vrp","lib/Tunnel")
Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vSERVER = Tunnel.getInterface(GetCurrentResourceName())

RegisterKeyMapping("skins", "Abrir menu de Skins", "keyboard", "F3")
RegisterCommand("skins", function()

    -- Primeiro busca as skins do servidor
    local playerSkins = vSERVER.getSkins()
    
    if playerSkins and playerSkins.skins then

        SendNUIMessage({ action = "open" })
        SetNuiFocus(true, true)
        
        -- Envia as skins para o NUI
        SendNUIMessage({ 
            action = "skinsupdate", 
            skins = playerSkins.skins 
        })
    else
        TriggerEvent("Notify", "vermelho", "Erro ao carregar skins!")
    end
end)

RegisterNUICallback("select_weapon", function(data, cb)
    
    local found = false
    local weaponName = data.weaponName
    
    if not weaponName then
        TriggerEvent("Notify", "vermelho", "Nome da arma inválido!")
        cb("ok")
        return
    end
    
    -- Procurar nas skins
    for k,v in pairs(Config.skins) do 
        if v.name == weaponName then 
            
            local class = ""
            if v.category == "pistol" then
                class = "Pistola"
            elseif v.category == "smg" then
                class = "Sub"
            elseif v.category == "rifle" then
                class = "Fuzil"
            elseif v.category == "knife" then
                class = "Faca"
            end

            TriggerEvent('weapon:spawn', class, v.spawn, v.image)
            TriggerServerEvent(GetCurrentResourceName()..":equipSkin", v.name)
            found = true
            break
        end
    end
    
    if not found then
        TriggerEvent("Notify", "vermelho", "Skin não encontrada!")
    end
    
    cb("ok")
end)


RegisterNUICallback("close_panel", function()
    SetNuiFocus(false,false)
end)

function HasWeapon(weaponHash)
    local ped = PlayerPedId()
    return HasPedGotWeapon(ped, GetHashKey(weaponHash), false)
end

function RemoveAllWeaponComponents(weaponHash)
    local ped = PlayerPedId()
    local weapon = GetHashKey(weaponHash)
    
    local commonComponents = {
        "COMPONENT_AT_SCOPE_MACRO",
        "COMPONENT_AT_SCOPE_SMALL",
        "COMPONENT_AT_SCOPE_MEDIUM",
        "COMPONENT_AT_SCOPE_LARGE",
        "COMPONENT_AT_AR_FLSH",
        "COMPONENT_AT_PI_FLSH",
        "COMPONENT_AT_AR_SUPP",
        "COMPONENT_AT_PI_SUPP",
        "COMPONENT_AT_AR_GRIP",
        "COMPONENT_AT_AR_AFGRIP"
    }
    
    for _, component in pairs(commonComponents) do
        if HasPedGotWeaponComponent(ped, weapon, GetHashKey(component)) then
            RemoveWeaponComponentFromPed(ped, weapon, GetHashKey(component))
        end
    end
end
