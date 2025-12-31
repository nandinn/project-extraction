local inFFA = false
local afkTimer = 0
local lastPos = nil
local uiOpen = false

-- Configuração local COM AS COORDENADAS CORRETAS
local Config = {
    AllWeapons = {
        "weapon_pistol",
        "weapon_combatpistol", 
        "weapon_appistol",
        "weapon_pistol50",
        "weapon_smg",
        "weapon_assaultsmg",
        "weapon_machinepistol",
        "weapon_combatpdw",
        "weapon_microsmg",
        "weapon_minismg",
        "weapon_assaultrifle",
        "weapon_carbinerifle",
        "weapon_advancedrifle",
        "weapon_specialcarbine",
        "weapon_bullpuprifle",
        "weapon_compactrifle",
        "weapon_mg",
        "weapon_combatmg",
        "weapon_gusenberg",
        "weapon_sniperrifle",
        "weapon_heavysniper",
        "weapon_marksmanrifle",
        "weapon_pumpshotgun",
        "weapon_sawnoffshotgun",
        "weapon_assaultshotgun",
        "weapon_bullpupshotgun",
        "weapon_musket",
        "weapon_heavyshotgun",
        "weapon_dbshotgun",
        "weapon_autoshotgun"
    },
    FFAWeapon = "weapon_specialcarbine", -- Arma padrão do FFA
    Spawns = {
        vector3(142.28, -765.53, 1833.98),
        vector3(123.55, -776.42, 1836.58),
        vector3(123.33, -776.88, 1833.98),
        vector3(120.12, -752.7, 1833.98),
        vector3(134.84, -752.12, 1833.98),
        vector3(150.36, -750.63, 1833.98),
        vector3(159.04, -754.61, 1833.98),
        vector3(163.24, -767.16, 1833.98),
        vector3(161.81, -778.91, 1836.58),
        vector3(144.65, -778.97, 1833.98),
        vector3(133.18, -779.09, 1833.98),
        vector3(126.44, -767.31, 1833.98),
        vector3(135.09, -752.05, 1833.98)
    }
}

local function GetPlayerWeapons()
    local ped = PlayerPedId()
    local weapons = {}

    for _, weapon in ipairs(Config.AllWeapons) do
        local hash = GetHashKey(weapon)
        if HasPedGotWeapon(ped, hash, false) then
            local ammo = GetAmmoInPedWeapon(ped, hash)
            weapons[weapon] = { ammo = ammo }
        end
    end
    return weapons
end

RegisterNetEvent("ffa:requestWeapons", function()
    local weapons = GetPlayerWeapons()
    TriggerServerEvent("ffa:sendWeapons", weapons)
end)

RegisterNetEvent("ffa:startFFA", function()
    inFFA = true
    LocalPlayer.state:set("inFFA", true, true)

    -- REMOVER TODAS AS ARMAS PRIMEIRO
    RemoveAllPedWeapons(PlayerPedId(), true)
    
    -- ESPERAR UM POUCO PARA GARANTIR QUE AS ARMAS FORAM REMOVIDAS
    Citizen.Wait(500)
    
    -- DAR A ARMA DO FFA
    local weaponHash = GetHashKey(Config.FFAWeapon)
    GiveWeaponToPed(PlayerPedId(), weaponHash, 250, false, true)
    
    -- ESPERAR E EQUIPAR A ARMA
    Citizen.Wait(100)
    SetCurrentPedWeapon(PlayerPedId(), weaponHash, true)
    
    -- TELEPORTAR PARA O SPAWN CORRETO
    local spawn = Config.Spawns[math.random(#Config.Spawns)]
    SetEntityCoords(PlayerPedId(), spawn.x, spawn.y, spawn.z, false, false, false, false)
    
    -- DEBUG
    print("[FFA] Arma equipada: "..Config.FFAWeapon)
    print("[FFA] Spawn: "..spawn.x..", "..spawn.y..", "..spawn.z)
    TriggerEvent("Notify", "sucesso", "Você entrou no FFA! Local: "..math.floor(spawn.x)..", "..math.floor(spawn.y)..", "..math.floor(spawn.z), 5000)
end)

RegisterNetEvent("ffa:restorePlayer", function(data)
    inFFA = false
    LocalPlayer.state:set("inFFA", false, true)

    -- REMOVER TODAS AS ARMAS
    RemoveAllPedWeapons(PlayerPedId(), true)
    
    -- RESTAURAR ARMAS ANTIGAS
    if data.oldWeapons then
        Citizen.Wait(500) -- Esperar para garantir remoção
        for weapon, info in pairs(data.oldWeapons) do
            local weaponHash = GetHashKey(weapon)
            GiveWeaponToPed(PlayerPedId(), weaponHash, info.ammo or 0, false, true)
            print("[FFA] Arma restaurada: "..weapon.." com "..(info.ammo or 0).." munições")
        end
    end

    -- RESTAURAR POSIÇÃO
    if data.oldPos then
        SetEntityCoords(PlayerPedId(), data.oldPos.x, data.oldPos.y, data.oldPos.z, false, false, false, false)
    end
    
    print("[FFA] Player restaurado do FFA")
end)

RegisterNetEvent("ffa:handleDeath", function()
    if not LocalPlayer.state.inFFA then return end

    local ped = PlayerPedId()
    local spawn = Config.Spawns[math.random(#Config.Spawns)]

    -- TELEPORTAR PARA O SPAWN CORRETO
    SetEntityCoords(ped, spawn.x, spawn.y, spawn.z, false, false, false, false)
    
    -- RESTAURAR VIDA
    SetEntityHealth(ped, 200)
    SetPedArmour(ped, 100)

    -- DAR A ARMA NOVAMENTE
    local weaponHash = GetHashKey(Config.FFAWeapon)
    RemoveAllPedWeapons(ped, true)
    Citizen.Wait(100)
    GiveWeaponToPed(ped, weaponHash, 250, false, true)
    SetCurrentPedWeapon(ped, weaponHash, true)
    
    print("[FFA] Player respawned no FFA no spawn: "..spawn.x..", "..spawn.y..", "..spawn.z)
end)

------------------------------------------------------
-- 🧩 Abertura da UI com transparência e foco correto
------------------------------------------------------

RegisterNetEvent("ffa:openStats", function(stats)
    uiOpen = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    Wait(50)
    SetNuiFocusKeepInput(false)

    SendNUIMessage({
        action = "showStats",
        stats = stats
    })
end)

RegisterNetEvent("ffa:openRanking", function(ranking)
    uiOpen = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    Wait(50)
    SetNuiFocusKeepInput(false)

    SendNUIMessage({
        action = "showRanking",
        ranking = ranking
    })
end)

------------------------------------------------------
-- Callback da NUI para fechar a interface
------------------------------------------------------

RegisterNUICallback("closeUI", function(data, cb)
    SetNuiFocus(false, false)
    uiOpen = false
    cb("ok")
end)

------------------------------------------------------
-- Comando para alternar o FFA
------------------------------------------------------

RegisterCommand("ffa", function()
    TriggerServerEvent("ffa:toggle")
end)

------------------------------------------------------
-- Sistema AFK automático
------------------------------------------------------

CreateThread(function()
    while true do
        Wait(1000)
        if LocalPlayer.state.inFFA then
            local ped = PlayerPedId()
            local pos = GetEntityCoords(ped)

            if lastPos then
                local dist = #(pos - lastPos)
                if dist < 1.0 then
                    afkTimer = afkTimer + 1
                else
                    afkTimer = 0
                end
            end

            lastPos = pos

            if afkTimer >= 120 then
                TriggerEvent("Notify", "vermelho", "Você foi expulso do FFA por inatividade.", 6000)
                TriggerServerEvent("ffa:toggle")
                afkTimer = 0
                lastPos = nil
            end
        else
            afkTimer = 0
            lastPos = nil
        end
    end
end)

------------------------------------------------------
-- Fechar a UI com ESC
------------------------------------------------------

CreateThread(function()
    while true do
        Wait(0)
        if uiOpen then
            if IsControlJustPressed(0, 322) then -- ESC
                SetNuiFocus(false, false)
                uiOpen = false
                SendNUIMessage({ action = "close" })
            end
        end
    end
end)

-- DEBUG: Verificar spawns
CreateThread(function()
    -- Verificar se os spawns estão corretos
    print("[FFA] Total de spawns carregados: "..#Config.Spawns)
    for i, spawn in ipairs(Config.Spawns) do
        print("[FFA] Spawn "..i..": "..spawn.x..", "..spawn.y..", "..spawn.z)
    end
end)

-- DEBUG: Verificar se a arma está sendo equipada
CreateThread(function()
    while true do
        Wait(5000)
        if LocalPlayer.state.inFFA then
            local ped = PlayerPedId()
            local currentWeapon = GetSelectedPedWeapon(ped)
            local expectedWeapon = GetHashKey(Config.FFAWeapon)
            local currentCoords = GetEntityCoords(ped)
            
            print("[FFA DEBUG] Posição atual: "..currentCoords.x..", "..currentCoords.y..", "..currentCoords.z)
            
            if currentWeapon ~= expectedWeapon then
                print("[FFA DEBUG] Arma incorreta! Esperada: "..expectedWeapon.. ", Atual: "..currentWeapon)
                -- Tentar corrigir
                RemoveAllPedWeapons(ped, true)
                Citizen.Wait(100)
                GiveWeaponToPed(ped, expectedWeapon, 250, false, true)
                SetCurrentPedWeapon(ped, expectedWeapon, true)
            else
                print("[FFA DEBUG] Arma correta: "..currentWeapon)
            end
        end
    end
end)