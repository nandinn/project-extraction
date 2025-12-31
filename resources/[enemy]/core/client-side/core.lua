-----------------------------------------------------------------------------------------------------------------------------------------
-- kadu
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPS = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Enemy = {}
Tunnel.bindInterface("creative",Enemy)
vSERVER = Tunnel.getInterface("creative")
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPS
-----------------------------------------------------------------------------------------------------------------------------------------
local Blips = {
    { -1636.97,-995.7,13.01, 40, 0, "Lobby Pier", 0.7 },
    { 1447.14, 6548.68, 15.22, 40, 0, "Lobby Paleto", 0.7 },
    { 1369.9, -578.45, 74.37, 40, 0, "Lobby Samir", 0.7 }, 
    { 3056.81, -4715.49, 15.27, 40, 0, "Lobby Plataforma", 0.7 }
}


-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADTIMERS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        InvalidateIdleCam()
        InvalidateVehicleIdleCam()

        SetCreateRandomCops(false)
        CancelCurrentPoliceReport()
        SetCreateRandomCopsOnScenarios(false)
        SetCreateRandomCopsNotOnScenarios(false)

        SetPedInfiniteAmmoClip(PlayerPedId(),false)

        SetVehicleModelIsSuppressed(GetHashKey("jet"),true)
        SetVehicleModelIsSuppressed(GetHashKey("besra"),true)
        SetVehicleModelIsSuppressed(GetHashKey("luxor"),true)
        SetVehicleModelIsSuppressed(GetHashKey("blimp"),true)
		SetVehicleModelIsSuppressed(GetHashKey("blimp2"),true)
		SetVehicleModelIsSuppressed(GetHashKey("blimp3"),true)
        SetVehicleModelIsSuppressed(GetHashKey("polmav"),true)
        SetVehicleModelIsSuppressed(GetHashKey("buzzard2"),true)
        SetVehicleModelIsSuppressed(GetHashKey("mammatus"),true)
		SetVehicleModelIsSuppressed(GetHashKey("ambulance"),true)
        SetVehicleModelIsSuppressed(GetHashKey("firetruk"),true)
        SetPedModelIsSuppressed(GetHashKey("s_m_y_prismuscl_01"),true)
        SetPedModelIsSuppressed(GetHashKey("u_m_y_prisoner_01"),true)
        SetPedModelIsSuppressed(GetHashKey("s_m_y_prisoner_01"),true)

        Wait(2500)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADTIMERS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		SetWeaponDamageModifierThisFrame("WEAPON_BAT",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_KATANA",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_HAMMER",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_WRENCH",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_UNARMED",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_HATCHET",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_CROWBAR",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_MACHETE",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_POOLCUE",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_KNUCKLE",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_KARAMBIT",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_GOLFCLUB",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_BATTLEAXE",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_FLASHLIGHT",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_NIGHTSTICK",0.35)
		SetWeaponDamageModifierThisFrame("WEAPON_STONE_HATCHET",0.25)
		SetWeaponDamageModifierThisFrame("WEAPON_SMOKEGRENADE",0.0)
		SetWeaponDamageModifierThisFrame("WEAPON_RAYPISTOL",0.0)

		RemoveAllPickupsOfType("PICKUP_WEAPON_KNIFE")
		RemoveAllPickupsOfType("PICKUP_WEAPON_PISTOL")
		RemoveAllPickupsOfType("PICKUP_WEAPON_MINISMG")
		RemoveAllPickupsOfType("PICKUP_WEAPON_MICROSMG")
		RemoveAllPickupsOfType("PICKUP_WEAPON_PUMPSHOTGUN")
		RemoveAllPickupsOfType("PICKUP_WEAPON_CARBINERIFLE")
		RemoveAllPickupsOfType("PICKUP_WEAPON_SAWNOFFSHOTGUN")

		HideHudComponentThisFrame(1)
		HideHudComponentThisFrame(2)
		HideHudComponentThisFrame(3)
		HideHudComponentThisFrame(4)
		HideHudComponentThisFrame(5)
		HideHudComponentThisFrame(6)
		HideHudComponentThisFrame(7)
		HideHudComponentThisFrame(8)
		HideHudComponentThisFrame(9)
		HideHudComponentThisFrame(10)
		HideHudComponentThisFrame(11)
		HideHudComponentThisFrame(12)
		HideHudComponentThisFrame(13)
		HideHudComponentThisFrame(15)
		HideHudComponentThisFrame(17)
		HideHudComponentThisFrame(18)
		HideHudComponentThisFrame(19)
		HideHudComponentThisFrame(20)
		HideHudComponentThisFrame(21)
		HideHudComponentThisFrame(22)

		DisableControlAction(1,37,true)
		DisableControlAction(1,204,true)
		DisableControlAction(1,211,true)
		DisableControlAction(1,349,true)
		DisableControlAction(1,192,true)
		DisableControlAction(1,157,true)
		DisableControlAction(1,158,true)
		DisableControlAction(1,159,true)
		DisableControlAction(1,160,true)
		DisableControlAction(1,161,true)
		DisableControlAction(1,162,true)
		DisableControlAction(1,163,true)
		DisableControlAction(1,164,true)
		DisableControlAction(1,165,true)

		if IsPedArmed(PlayerPedId(),6) then
			DisableControlAction(1,140,true)
			DisableControlAction(1,141,true)
			DisableControlAction(1,142,true)
		end

		if GetPlayerWantedLevel(PlayerId()) ~= 0 then
			ClearPlayerWantedLevel(PlayerId())
		end

		DisablePlayerVehicleRewards(PlayerId())


		Wait(0)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- NAO CAIR DA MOTO
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        local Ped = PlayerPedId()
        SetPedCanBeKnockedOffVehicle(Ped, true)
        Wait(1000)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONSERTAR PNEUS FURADOS
-----------------------------------------------------------------------------------------------------------------------------------------
-- CreateThread(function()
--     while true do
--         local Ped = PlayerPedId()
--         if IsPedInAnyVehicle(Ped) then 
--             local Vehicle = GetVehiclePedIsIn(Ped)
--             for i = 0,4 do 
--                 SetVehicleTyreFixed(Vehicle, i)
--             end
--         end
--         Wait(5)
--     end
-- end)

-- Citizen.CreateThread(function()
--     while true do
--         Citizen.Wait(1000) -- Verifica a cada 1 segundo
--         local ped = PlayerPedId()
--         if IsPedInAnyVehicle(ped, false) then
--             local veh = GetVehiclePedIsIn(ped, false)
--             if DoesEntityExist(veh) and not IsThisModelABike(GetEntityModel(veh)) then
--                 SetVehicleTyresCanBurst(veh, false) -- Impede que os pneus estourem
--             end
--         end
--     end
-- end)



-- -----------------------------------------------------------------------------------------------------------------------------------------
-- -- NAO CAIR OCULOS NEM CHAPEU
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- Citizen.CreateThread(function()
--     while true do
--         Citizen.Wait(1000)
--         SetPedCanLosePropsOnDamage(PlayerPedId(), false, 0)
--     end
-- end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ALPHAS
-----------------------------------------------------------------------------------------------------------------------------------------
local Alphas = {
	{ vec3(-1636.97,-995.7,13.01), 250, 62, 200.0 },   --- LOBBY Praia
	{ vec3(1447.14, 6548.68, 15.22), 250, 62, 300.0 },   --- LOBBY paleto
	{ vec3(1369.9,-578.45,74.37), 250, 62, 200.0 },   --- LOBBY samir
	{ vec3(3056.81,-4715.49,15.27),  250, 62, 250.0 }    --- LOBBY Plataforma
}



CreateThread(function()
    while true do
        Wait(1000) -- A cada 1 segundo

        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            if vehicle and DoesEntityExist(vehicle) then
                SetEntityMaxSpeed(vehicle, 83.333)
            end
        end
    end
end)



-- Script simples para abrir portas do Pillbox Hill
CreateThread(function()
    -- Coordenadas aproximadas das portas
    local doorCoords = {
        vector3(345.0, -586.0, 28.8),
        vector3(346.5, -586.0, 28.8)
    }

    -- Hash do modelo das portas
    local doorHash = GetHashKey("v_ilev_gb_slidingdoor")

    -- Guarda as portas encontradas
    local doors = {}

    -- Procura as portas no mapa
    for _, coord in pairs(doorCoords) do
        local door = GetClosestObjectOfType(coord.x, coord.y, coord.z, 1.5, doorHash, false, false, false)
        if door ~= 0 then
            FreezeEntityPosition(door, false)
            table.insert(doors, door)
        end
    end

    -- Loop para abrir/fechar conforme proximidade
    while true do
        local playerPed = PlayerPedId()
        local playerPos = GetEntityCoords(playerPed)

        for _, door in pairs(doors) do
            if DoesEntityExist(door) then
                local doorPos = GetEntityCoords(door)
                local dist = #(playerPos - doorPos)

                if dist < 2.0 then
                    -- Abre a porta
                    SetEntityHeading(door, GetEntityHeading(door))
                    FreezeEntityPosition(door, false)
                else
                    -- Fecha a porta
                    FreezeEntityPosition(door, true)
                end
            end
        end

        Wait(300) -- Checa a cada 300ms (leve para o servidor)
    end
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSTART
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	for Number = 1,#Alphas do
		local Blip = AddBlipForRadius(Alphas[Number][1]["x"],Alphas[Number][1]["y"],Alphas[Number][1]["z"],Alphas[Number][4])
		SetBlipAlpha(Blip,Alphas[Number][2])
		SetBlipColour(Blip,Alphas[Number][3])
	end

	for Number = 1,#Blips do
		local Blip = AddBlipForCoord(Blips[Number][1],Blips[Number][2],Blips[Number][3])
		SetBlipSprite(Blip,Blips[Number][4])
		SetBlipDisplay(Blip,4)
		SetBlipHighDetail(Blip,true)
		SetBlipAsShortRange(Blip,true)
		SetBlipColour(Blip,Blips[Number][5])
		SetBlipScale(Blip,Blips[Number][7])
		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString(Blips[Number][6])
		EndTextCommandSetBlipName(Blip)
	end
end)

CreateThread(function()
    while true do
		SetVehicleDensityMultiplierThisFrame(0.0)
		SetRandomVehicleDensityMultiplierThisFrame(0.0)
		SetParkedVehicleDensityMultiplierThisFrame(0.0)
		SetScenarioPedDensityMultiplierThisFrame(0.0,0.0)
		SetPedDensityMultiplierThisFrame(0.0)
        Wait(0)
    end
end)

AddEventHandler("entityDamaged", function(victim, culprit, weapon, baseDamage)
    if victim == PlayerPedId() then
        local _, hitBone = GetPedLastDamageBone(victim)
        if hitBone == 31086 then
            local weaponType = GetWeapontypeGroup(weapon)
            if weapon ~= GetHashKey("WEAPON_UNARMED") and weapon ~= GetHashKey("WEAPON_STUNGUN") then
                ApplyDamageToPed(victim, 400)
            end
        end
    end
end)


function getEntityName(netId)
    local entity = NetworkGetEntityFromNetworkId(netId)

    if DoesEntityExist(entity) then
        return GetEntityArchetypeName(entity)
    end

    return nil
end

local blockedObjects = {
    [-205311355] = "SHARK-CRASH",     -- já estava
    [-1907340681] = "SHARK-CRASH",    -- novo
    [209113956] = "SHARK-CRASH",      -- novo
}
-- Anti crash
Citizen.CreateThread(function()
    while not LocalPlayer.state.spawned do
        Wait(50)
    end

    while true do
        Citizen.Wait(100)
        local objects = GetGamePool("CObject")
        local playerPed = PlayerPedId()
        for _, obj in ipairs(objects) do
            local objModel = GetEntityModel(obj)
            local owner = NetworkGetEntityOwner(obj)
            if blockedObjects[objModel] and owner ~= -1 then
                local objCoords = GetEntityCoords(obj)
                local dist = #(GetEntityCoords(playerPed) - objCoords)
                if dist <= 10.0 then
                    local ownerServerId = GetPlayerServerId(owner)
                    if ownerServerId ~= nil then
                        DropPlayer(ownerServerId, "crash attempt: " .. blockedObjects[objModel])
                    end
                end
            end
        end
    end
end) 