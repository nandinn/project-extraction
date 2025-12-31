-----------------------------------------------------------------------------------------------------------------------------------------
-- kadu
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPC = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Enemy = {}
Tunnel.bindInterface("admin2",Enemy)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVISIBLABLES
-----------------------------------------------------------------------------------------------------------------------------------------
LocalPlayer["state"]["Spectate"] = false
---------------------------------------------------------------------------------------------------------------------------------------
-- HS
-----------------------------------------------------------------------------------------------------------------------------------------
 Citizen.CreateThread(function()
    while true do
       Wait(4)
       SetPedSuffersCriticalHits(PlayerPedId(-1), true)
   end
 end)

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local vehicles = GetGamePool('CVehicle')
        for k,v in pairs(vehicles) do
            SetEntityNoCollisionEntity(v, ped, false)
            SetEntityNoCollisionEntity(ped, v, false)
        end
        Wait(1500)
    end
end)
---------------------------------------------------------------------------------------------------------------------------------------
-- COMPONENTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("setskin", function()
    local ped = PlayerPedId()
    local hashKey = GetHashKey("WEAPON_SPECIALCARBINE_MK2")
    GiveWeaponComponentToPed(ped, hashKey, GetHashKey("COMPONENT_G3_BATTLE"))
end)

--------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('adminClothes')
AddEventHandler('adminClothes', function(custom)
    local ped = PlayerPedId()
    if GetEntityHealth(ped) > 101 then
        local dataset = {
            pants = { item = custom[9], texture = custom[10] },
            arms = { item = custom[7], texture = custom[8] },
            tshirt = { item = custom[11], texture = custom[12] },
            torso = { item = custom[15], texture = custom[16] },
            vest = { item = custom[17], texture = custom[18] },
            shoes = { item = custom[13], texture = custom[14] },
            mask = { item = custom[1], texture = custom[2] },
            backpack = { item = custom[3], texture = custom[4] },
            hat = { item = custom[21], texture = custom[22] },
            glass = { item = custom[23], texture = custom[24] },
            ear = { item = custom[25], texture = custom[26] },
            watch = { item = custom[27], texture = custom[28] },
            bracelet = { item = custom[29], texture = custom[30] },
            accessory = { item = custom[19], texture = custom[20] },
            decals = { item = custom[5], texture = custom[6] }
        }

        TriggerEvent("skinshop:Apply", dataset, true)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- LIMPAREA
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.Limparea(Coords)
	ClearAreaOfPeds(Coords["x"], Coords["y"], Coords["z"], 100.0, 0)
	ClearAreaOfCops(Coords["x"], Coords["y"], Coords["z"], 100.0, 0)
	ClearAreaOfObjects(Coords["x"], Coords["y"], Coords["z"], 100.0, 0)
	ClearAreaOfProjectiles(Coords["x"], Coords["y"], Coords["z"], 100.0, 0)
	ClearAreaOfVehicles(Coords["x"], Coords["y"], Coords["z"], 100.0, false, false, false, false, false)
	ClearAreaLeaveVehicleHealth(Coords["x"], Coords["y"], Coords["z"], 100.0, false, false, false, false)
end

------cor

RegisterNetEvent("applyWeaponColor")
AddEventHandler("applyWeaponColor", function(weaponColor)
	local ped = PlayerPedId()
	local weapon = GetSelectedPedWeapon(ped)
	SetPedWeaponTintIndex(ped, weapon, weaponColor)
end)



-----------------------------------------------------------------------------------------------------------------------------------------
-- TELEPORTWAY
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.teleportWay()
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
		Ped = GetVehiclePedIsUsing(Ped)
    end

	local waypointBlip = GetFirstBlipInfoId(8)
	local x,y,z = table.unpack(GetBlipInfoIdCoord(waypointBlip,Citizen.ResultAsVector()))

	local ground
	local groundFound = false
	local groundCheckHeights = { 0.0,50.0,100.0,150.0,200.0,250.0,300.0,350.0,400.0,450.0,500.0,550.0,600.0,650.0,700.0,750.0,800.0,850.0,900.0,950.0,1000.0,1050.0,1100.0 }

	for i,height in ipairs(groundCheckHeights) do
		SetEntityCoordsNoOffset(Ped,x,y,height,false,false,false)

		RequestCollisionAtCoord(x,y,z)
		while not HasCollisionLoadedAroundEntity(Ped) do
			Wait(1)
		end

		Wait(20)

		ground,z = GetGroundZFor_3dCoord(x,y,height)
		if ground then
			z = z + 1.0
			groundFound = true
			break;
		end
	end

	if not groundFound then
		z = 1200
		GiveDelayedWeaponToPed(Ped,0xFBAB5776,1,0)
	end

	RequestCollisionAtCoord(x,y,z)
	while not HasCollisionLoadedAroundEntity(Ped) do
		Wait(1)
	end

	SetEntityCoordsNoOffset(Ped,x,y,z,false,false,false)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TELEPORTWAY
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.teleportLimbo()
	local Ped = PlayerPedId()
	local Coords = GetEntityCoords(Ped)
	local _,xCoords = GetNthClosestVehicleNode(Coords["x"],Coords["y"],Coords["z"],1,0,0,0)

	SetEntityCoordsNoOffset(Ped,xCoords["x"],xCoords["y"],xCoords["z"] + 1,false,false,false)
end
-- === tabelas de cores ===
--================================================================
-- CONFIGURAÇÃO DE CORES
--================================================================
local cores = {
    ["preto"]        = 0,
    ["pretometalico"] = 12,
    ["grafite"]      = 147,
    ["cinza"]        = 4,
    ["prata"]        = 111,
    ["branco"]       = 111,
    ["vermelho"]     = 27,
    ["vermelhot"]    = 28,
    ["azul"]         = 64,
    ["azulescuro"]   = 68,
    ["azulclaro"]    = 70,
    ["verde"]        = 92,
    ["verdeescuro"]  = 49,
    ["verdeclaro"]   = 128,
    ["amarelo"]      = 89,
    ["dourado"]      = 37,
    ["roxo"]         = 145,
    ["rosa"]         = 135,
    ["marrom"]       = 59,
    ["laranja"]      = 38,
    ["cromado"]      = 120
}

--================================================================
-- EVENTO: Aplicar cor no veículo
--================================================================
RegisterNetEvent("colorcar:apply")
AddEventHandler("colorcar:apply", function(args)
    local Ped = PlayerPedId()

    -- Verifica se o jogador está em um veículo
    if not IsPedInAnyVehicle(Ped) then
        TriggerEvent("chat:addMessage", {
            args = {"^1[CARRO]^0 Você precisa estar em um veículo!"}
        })
        return
    end

    local vehicle = GetVehiclePedIsUsing(Ped)
    local corPrimaria   = cores[args[1] or "preto"] or 0
    local corSecundaria = cores[args[2] or "preto"] or 0
    local perolado      = corSecundaria
    local rodas         = 0

    -- Aplica cores
    SetVehicleColours(vehicle, corPrimaria, corSecundaria)
    SetVehicleExtraColours(vehicle, perolado, rodas)

    -- Salva cores no servidor
    TriggerServerEvent("colorcar:saveColors", {corPrimaria, corSecundaria, perolado, rodas})

    -- Mensagem de confirmação
    TriggerEvent("chat:addMessage", {
        args = {"^2[CARRO]^0 Cor aplicada: Primária = "..(args[1] or "preto").." | Secundária = "..(args[2] or "preto")}
    })
end)

--================================================================
-- EVENTO: Tuning completo do veículo (admin)
--================================================================
RegisterNetEvent("admin:vehicleTuning")
AddEventHandler("admin:vehicleTuning", function()
    local Ped = PlayerPedId()

    if not IsPedInAnyVehicle(Ped) then return end

    local vehicle = GetVehiclePedIsUsing(Ped)
    SetVehicleModKit(vehicle, 0)

    -- Aplica mods básicos
    for i = 0, 49 do
        if i ~= 14 and i ~= 17 and i ~= 18 and i ~= 19 and i ~= 20 and i ~= 21 and i ~= 22 and i ~= 24 and i ~= 38 then
            if GetNumVehicleMods(vehicle, i) > 0 then
                SetVehicleMod(vehicle, i, GetNumVehicleMods(vehicle, i)-1, false)
            end
        end
    end

    -- Habilita alguns mods específicos
    ToggleVehicleMod(vehicle, 17, true)
    ToggleVehicleMod(vehicle, 18, true)
    ToggleVehicleMod(vehicle, 19, true)
    ToggleVehicleMod(vehicle, 20, true)
    ToggleVehicleMod(vehicle, 21, true)
    ToggleVehicleMod(vehicle, 22, true)
    SetVehicleMod(vehicle, 24, 1, false)
    SetVehicleMod(vehicle, 14, 16, false)
    SetVehicleMod(vehicle, 38, GetNumVehicleMods(vehicle, 38)-1, true)

    -- Aplica vidro tintado
    SetVehicleWindowTint(vehicle, 1)

    -- Solicita cores salvas
    TriggerServerEvent("colorcar:getColors")
end)

--================================================================
-- EVENTO: Carregar cores salvas
--================================================================
RegisterNetEvent("colorcar:loadColors")
AddEventHandler("colorcar:loadColors", function(colors)
    local Ped = PlayerPedId()

    if not IsPedInAnyVehicle(Ped) then return end

    local vehicle = GetVehiclePedIsUsing(Ped)
    local corPrimaria, corSecundaria, perolado, rodas = table.unpack(colors)

    SetVehicleColours(vehicle, corPrimaria, corSecundaria)
    SetVehicleExtraColours(vehicle, perolado, rodas)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- pneu blindado
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("pneu:blindado")
AddEventHandler("pneu:blindado", function()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)

    if vehicle and vehicle ~= 0 then
        SetVehicleTyresCanBurst(vehicle, false)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUTTONCOORDS
-----------------------------------------------------------------------------------------------------------------------------------------
-- CreateThread(function()
-- 	while true do
-- 		if IsControlJustPressed(1,38) then
-- 			vSERVER.buttonTxt()
-- 		end
-- 		Wait(1)
-- 	end
-- end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUTTONMAKERACE
-----------------------------------------------------------------------------------------------------------------------------------------
-- CreateThread(function()
-- 	while true do
-- 		if IsControlJustPressed(1,38) then
-- 			local Ped = PlayerPedId()
-- 			local vehicle = GetVehiclePedIsUsing(Ped)
-- 			local vehCoords = GetEntityCoords(vehicle)
-- 			local leftCoords = GetOffsetFromEntityInWorldCoords(vehicle,5.0,0.0,0.0)
-- 			local rightCoords = GetOffsetFromEntityInWorldCoords(vehicle,-5.0,0.0,0.0)

-- 			vSERVER.raceCoords(vehCoords,leftCoords,rightCoords)
-- 		end

-- 		Wait(1)
-- 	end
-- end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN:INITSPECTATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("admin:initSpectate")
AddEventHandler("admin:initSpectate",function(source)
	if not NetworkIsInSpectatorMode() then
		local Pid = GetPlayerFromServerId(source)
		local Ped = GetPlayerPed(Pid)

		LocalPlayer["state"]["Spectate"] = true
		NetworkSetInSpectatorMode(true,Ped)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN:RESETSPECTATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("admin:resetSpectate")
AddEventHandler("admin:resetSpectate",function()
	if NetworkIsInSpectatorMode() then
		NetworkSetInSpectatorMode(false)
		LocalPlayer["state"]["Spectate"] = false
	end
end)
---------------------------------------------------------
----- colocar em client.lua
---------------------------------------------------------
function Enemy.GetPostions()
	local Ped = PlayerPedId()
	local coords = GetEntityCoords(Ped)
	return coords
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- STAFFS ONLINE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("admin:showStaffsOnline")
AddEventHandler("admin:showStaffsOnline", function(staffsList)
    if #staffsList == 0 then
        TriggerEvent('Notify', 'amarelo', 'Nenhum staff online no momento.', 5000)
        return
    end
    
    local message = "<b>STAFFS ONLINE:</b><br>"
    for i, staff in ipairs(staffsList) do
        message = message .. "[" .. staff.user_id .. "] " .. staff.name .. " (" .. staff.cargo .. ")<br>"
    end
    
    TriggerEvent('Notify', 'azul', message, 8000)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ENERGETICO
-----------------------------------------------------------------------------------------------------------------------------------------


-----------------------------------------------------------------------------------------------------------------------------------------
-- DRAWHITTEXT3D
-----------------------------------------------------------------------------------------------------------------------------------------
function DrawHitText3D(coords, text, r, g, b)
	local onScreen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
	if onScreen then
		SetTextOutline(1)
		SetTextScale(0.30, 0.30)
		SetTextFont(4)
		SetTextProportional(1)
		SetTextColour(r, g, b, 255)
		SetTextEntry("STRING")
		SetTextCentre(true)
		AddTextComponentString(text)
		DrawText(x, y)
	end
end



RegisterCommand("preset", function(source, args)
    local playerPed = PlayerPedId()
    local roupaPreset = {
        pants = { item = 54, texture = 0 },
        arms = { item = 0, texture = 0 },
        tshirt = { item = 15, texture = 0 },
        torso = { item = 3, texture = 0 },
        vest = { item = 0, texture = 0 },
        shoes = { item = 34, texture = 0 },
        mask = { item = 0, texture = 0 },
        backpack = { item = 0, texture = 0 },
        hat = { item = -1, texture = 0 },
        glass = { item = 0, texture = 0 },
        ear = { item = -1, texture = 0 },
        watch = { item = -1, texture = 0 },
        bracelet = { item = -1, texture = 0 },
        accessory = { item = 0, texture = 0 },
        decals = { item = 0, texture = 0 }
    }
    -- Componentes de roupas
    SetPedComponentVariation(playerPed, 3, roupaPreset.arms.item, roupaPreset.arms.texture, 2)        -- arms
    SetPedComponentVariation(playerPed, 4, roupaPreset.pants.item, roupaPreset.pants.texture, 2)      -- pants
    SetPedComponentVariation(playerPed, 6, roupaPreset.shoes.item, roupaPreset.shoes.texture, 2)      -- shoes
    SetPedComponentVariation(playerPed, 8, roupaPreset.tshirt.item, roupaPreset.tshirt.texture, 2)    -- tshirt
    SetPedComponentVariation(playerPed, 9, roupaPreset.vest.item, roupaPreset.vest.texture, 2)        -- vest
    SetPedComponentVariation(playerPed, 11, roupaPreset.torso.item, roupaPreset.torso.texture, 2)     -- torso
    SetPedComponentVariation(playerPed, 5, roupaPreset.backpack.item, roupaPreset.backpack.texture, 2) -- backpack
    SetPedComponentVariation(playerPed, 1, roupaPreset.mask.item, roupaPreset.mask.texture, 2)        -- mask
    SetPedComponentVariation(playerPed, 7, roupaPreset.accessory.item, roupaPreset.accessory.texture, 2) -- accessory
    SetPedComponentVariation(playerPed, 10, roupaPreset.decals.item, roupaPreset.decals.texture, 2)   -- decals
    -- Props (acessórios removíveis)
    if roupaPreset.hat.item == -1 then ClearPedProp(playerPed, 0) else SetPedPropIndex(playerPed, 0, roupaPreset.hat.item, roupaPreset. hat.texture, true) end
    if roupaPreset.glass.item == -1 then ClearPedProp(playerPed, 1) else SetPedPropIndex(playerPed, 1, roupaPreset.glass.item,  roupaPreset.glass.texture, true) end
    if roupaPreset.ear.item == -1 then ClearPedProp(playerPed, 2) else SetPedPropIndex(playerPed, 2, roupaPreset.ear.item, roupaPreset. ear.texture, true) end
    if roupaPreset.watch.item == -1 then ClearPedProp(playerPed, 6) else SetPedPropIndex(playerPed, 6, roupaPreset.watch.item,  roupaPreset.watch.texture, true) end
    if roupaPreset.bracelet.item == -1 then ClearPedProp(playerPed, 7) else SetPedPropIndex(playerPed, 7, roupaPreset.bracelet.item,    roupaPreset.bracelet.texture, true) end
end)



Citizen.CreateThread(function()
    while true do
        Citizen.Wait(10000)
        
        local playerPed = PlayerPedId()
        
        SetPedInfiniteAmmoClip(playerPed, true)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local biguos = {}
local ModoDominas = false
local distanciaAdm = 1500 
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMMAND
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('amreset2', function(source, args, rawCmd)
    players = {}
    ModoDominas = false
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISTANCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('amdistance',function(source, args, rawCmd)
    if args[1] then
        distanciaAdm = parseInt(args[1])
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATELIST
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.updateList(status)
    biguos = status 
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TOGGLEAM
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.ModoDominasAd()
    if ModoDominas then
       TriggerEvent('Notify', 'verde', 'Wall <b>desativado</b>.',5000)
        ModoDominas = false
        --vSERVER.reportLog("Desativado")
    else
       TriggerEvent('Notify', 'verde', 'Wall <b>ativado</b>.',5000)
        ModoDominas = true
        --vSERVER.reportLog("Ativado")
    end
end

local Armas = {
    [GetHashKey('WEAPON_UNARMED')] = "",
    [GetHashKey('WEAPON_KARAMBIT')] = "Knife",
    [GetHashKey('WEAPON_NIGHTSTICK')] = "Night Stick",
    [GetHashKey('WEAPON_HAMMER')] = "Hammer",
    [GetHashKey('WEAPON_BAT')] = "Bat",
    [GetHashKey('WEAPON_GOLFCLUB')] = "Golfclub",
    [GetHashKey('WEAPON_CROWBAR')] = "Crowbar",
    [GetHashKey('WEAPON_PISTOL')] = "Pistol",
    [GetHashKey('WEAPON_COMBATPISTOL')] = "Glock",
    [GetHashKey('WEAPON_APPISTOL')] = "Glock Rajada",
    [GetHashKey('WEAPON_PISTOL50')] = "Pistol .50",
    [GetHashKey('WEAPON_MICROSMG')] = "icro SMG",
    [GetHashKey('WEAPON_SMG')] = "MP5",
    [GetHashKey('WEAPON_ASSAULTSMG')] = "MTAR",
    [GetHashKey('WEAPON_ASSAULTRIFLE')] = "AK-103",
    [GetHashKey('WEAPON_CARBINERIFLE')] = "M4A1",
    [GetHashKey('WEAPON_ADVANCEDRIFLE')] = "ADVANCEDRIFLE",
    [GetHashKey('WEAPON_MG')] = "MG",
    [GetHashKey('WEAPON_COMBATMG')] = "COMBATMG",
    [GetHashKey('WEAPON_PUMPSHOTGUN')] = "PUMPSHOTGUN",
    [GetHashKey('WEAPON_SAWNOFFSHOTGUN')] = "SAWNOFFSHOTGUN",
    [GetHashKey('WEAPON_ASSAULTSHOTGUN')] = "ASSAULTSHOTGUN",
    [GetHashKey('WEAPON_BULLPUPSHOTGUN')] = "BULLPUPSHOTGUN",
    [GetHashKey('WEAPON_STUNGUN')] = "STUNGUN",
    [GetHashKey('WEAPON_SNIPERRIFLE')] = "SNIPERRIFLE",
    [GetHashKey('WEAPON_HEAVYSNIPER')] = "HEAVYSNIPER",
    [GetHashKey('WEAPON_GRENADELAUNCHER')] = "GRENADELAUNCHER",
    [GetHashKey('WEAPON_GRENADELAUNCHER_SMOKE')] = "SMOKE GRENADELAUNCHER",
    [GetHashKey('WEAPON_RPG')] = "RPG",
    [GetHashKey('WEAPON_MINIGUN')] = "MINIGUN",
    [GetHashKey('WEAPON_GRENADE')] = "GRENADE",
    [GetHashKey('WEAPON_STICKYBOMB')] = "STICKYBOMB",
    [GetHashKey('WEAPON_SMOKEGRENADE')] = "SMOKEGRENADE",
    [GetHashKey('WEAPON_BZGAS')] = "BZGAS",
    [GetHashKey('WEAPON_MOLOTOV')] = "MOLOTOV",
    [GetHashKey('WEAPON_FIREEXTINGUISHER')] = "FIREEXTINGUISHER",
    [GetHashKey('WEAPON_PETROLCAN')] = "PETROLCAN",
    [GetHashKey('WEAPON_FLARE')] = "FLARE",
    [GetHashKey('WEAPON_SNSPISTOL')] = "Fajuta",
    [GetHashKey('WEAPON_SPECIALCARBINE')] = "G36C",
    [GetHashKey('WEAPON_HEAVYPISTOL')] = "HEAVYPISTOL",
    [GetHashKey('WEAPON_BULLPUPRIFLE')] = "BULLPUPRIFLE",
    [GetHashKey('WEAPON_HOMINGLAUNCHER')] = "HOMINGLAUNCHER",
    [GetHashKey('WEAPON_PROXMINE')] = "PROXMINE",
    [GetHashKey('WEAPON_SNOWBALL')] = "SNOWBALL",
    [GetHashKey('WEAPON_VINTAGEPISTOL')] = "VINTAGEPISTOL",
    [GetHashKey('WEAPON_DAGGER')] = "DAGGER",
    [GetHashKey('WEAPON_FIREWORK')] = "FIREWORK",
    [GetHashKey('WEAPON_MUSKET')] = "MUSKET",
    [GetHashKey('WEAPON_MARKSMANRIFLE')] = "MARKSMANRIFLE",
    [GetHashKey('WEAPON_HEAVYSHOTGUN')] = "HEAVYSHOTGUN",
    [GetHashKey('WEAPON_GUSENBERG')] = "GUSENBERG",
    [GetHashKey('WEAPON_HATCHET')] = "HATCHET",
    [GetHashKey('WEAPON_RAILGUN')] = "RAILGUN",
    [GetHashKey('WEAPON_COMBATPDW')] = "COMBATPDW",
    [GetHashKey('WEAPON_KNUCKLE')] = "KNUCKLE",
    [GetHashKey('WEAPON_MARKSMANPISTOL')] = "MARKSMANPISTOL",
    [GetHashKey('WEAPON_FLASHLIGHT')] = "FLASHLIGHT",
    [GetHashKey('WEAPON_MACHETE')] = "MACHETE",
    [GetHashKey('WEAPON_MACHINEPISTOL')] = "MACHINEPISTOL",
    [GetHashKey('WEAPON_SWITCHBLADE')] = "SWITCHBLADE",
    [GetHashKey('WEAPON_REVOLVER')] = "REVOLVER",
    [GetHashKey('WEAPON_COMPACTRIFLE')] = "COMPACTRIFLE",
    [GetHashKey('WEAPON_DBSHOTGUN')] = "DBSHOTGUN",
    [GetHashKey('WEAPON_FLAREGUN')] = "FLAREGUN",
    [GetHashKey('WEAPON_AUTOSHOTGUN')] = "AUTOSHOTGUN",
    [GetHashKey('WEAPON_BATTLEAXE')] = "BATTLEAXE",
    [GetHashKey('WEAPON_COMPACTLAUNCHER')] = "COMPACTLAUNCHER",
    [GetHashKey('WEAPON_MINISMG')] = "MINISMG",
    [GetHashKey('WEAPON_PIPEBOMB')] = "PIPEBOMB",
    [GetHashKey('WEAPON_POOLCUE')] = "POOLCUE",
    [GetHashKey('WEAPON_SWEEPER')] = "SWEEPER",
    [GetHashKey('WEAPON_WRENCH')] = "WRENCH",
    [GetHashKey('WEAPON_PISTOL_MK2')] = "Five Seven",
    [GetHashKey('WEAPON_SNSPISTOL_MK2')] = "Fajuta mk2",
    [GetHashKey('WEAPON_REVOLVER_MK2')] = "REVOLVER  II",
    [GetHashKey('WEAPON_SMG_MK2')] = "EVO-9",
    [GetHashKey('WEAPON_PUMPSHOTGUN_MK2')] = "PUMPSHOTGUN  II",
    [GetHashKey('WEAPON_ASSAULTRIFLE_MK2')] = "AK-74",
    [GetHashKey('WEAPON_CARBINERIFLE_MK2')] = "M4A4",
    [GetHashKey('WEAPON_SPECIALCARBINE_MK2')] = "G36 MK2",
    [GetHashKey('WEAPON_BULLPUPRIFLE_MK2')] = "BULLPUPRIFLE  II",
    [GetHashKey('WEAPON_COMBATMG_MK2')] = "COMBATMG  II",
    [GetHashKey('WEAPON_HEAVYSNIPER_MK2')] = "HEAVYSNIPER  II",
    [GetHashKey('WEAPON_MARKSMANRIFLE_MK2')] = "MARKSMANRIFLE  II"
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- AM : THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        local timeDistance = 500
        if ModoDominas then
            timeDistance = 1
            local ped = PlayerPedId()
 
            for k, v in pairs(GetActivePlayers()) do 
                local nsource = GetPlayerServerId(v)
                local nped = GetPlayerPed(v)
                local ncoords = GetEntityCoords(nped)
                local weapon = Armas[GetSelectedPedWeapon(nped)] or ''  -- Obtém a arma equipada pelo jogador
                
                if ped ~= nped then
                    if biguos[nsource] and biguos[nsource] ~= nil and nped and nped ~= nil then
                        local data = biguos[nsource]
                        
                        local r, g, b, a = 255, 255, 255, 255
                        if not IsEntityVisibleToScript(nped) then
                            SetEntityLocallyVisible(nped, true)
                            SetEntityAlpha(nped, 150)
                            -- linha vermelha para invisíveis
                            DrawLine(GetEntityCoords(PlayerPedId()), ncoords, 255, 0, 0, 255)
                        else
                            SetEntityLocallyVisible(nped, false)
                            SetEntityAlpha(nped, 255)
                            -- sem linha para players normais (visíveis)
                        end
                        
                        if GetEntityHealth(nped) <= 101 then
                            -- Gangue + Nome quando morto
                            
                            if data.gangue and data.gangue ~= "" then
                                dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~y~(" .. data.gangue .. ")~w~ \n~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " ~r~(MORTO)~w~")
                            else
                                dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " ~r~(MORTO)~w~")
                            end
                        else
                            -- Jogador vivo - com gangue
                            if data.gangue and data.gangue ~= "" then
                                if data.job == '' then
                                    if data.gerente == '' then
                                        dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~y~(" .. data.gangue .. ")~w~ \n~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " \n~r~HP:~w~ " .. GetEntityHealth(nped) .. " \n~r~" .. weapon .. " ~w~")
                                    else
                                        dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~y~(" .. data.gangue .. ")~w~ \n~w~(~c~" .. data.gerente .. "~w~) \n~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " ~w~(~r~" .. GetEntityHealth(nped) .. "~w~) \n~r~" .. weapon .. " ~w~")
                                    end
                                else
                                    if data.gerente == '' then
                                        dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~y~(" .. data.gangue .. ")~w~ \n~w~(~r~" .. data.job .. "~w~) \n~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " ~w~(~r~" .. GetEntityHealth(nped) .. "~w~) \n~r~" .. weapon .. " ~w~")
                                    else
                                        dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~y~(" .. data.gangue .. ")~w~ \n~w~(~c~" .. data.gerente .. "~w~) \n~w~(~w~" .. data.job .. "~w~) \n~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " ~w~(~r~" .. GetEntityHealth(nped) .. "~w~) \n~r~" .. weapon .. " ~w~")
                                    end
                                end
                            else
                                -- Jogador sem gangue (código original)
                                if data.job == '' then
                                    if data.gerente == '' then
                                        dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " \n~r~HP:~w~ " .. GetEntityHealth(nped) .. " \n~r~" .. weapon .. " ~w~")
                                    else
                                        dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~w~(~c~" .. data.gerente .. "~w~) \n~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " ~w~(~r~" .. GetEntityHealth(nped) .. "~w~) \n~r~" .. weapon .. " ~w~")
                                    end
                                else
                                    if data.gerente == '' then
                                        dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~w~(~r~" .. data.job .. "~w~) \n~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " ~w~(~r~" .. GetEntityHealth(nped) .. "~w~) \n~r~" .. weapon .. " ~w~")
                                    else
                                        dwText(ncoords.x, ncoords.y, ncoords.z + 0.85, "~w~(~c~" .. data.gerente .. "~w~) \n~w~(~w~" .. data.job .. "~w~) \n~w~[~r~" .. data.user_id .. "~w~] " .. data.name .. " ~w~(~r~" .. GetEntityHealth(nped) .. "~w~) \n~r~" .. weapon .. " ~w~")
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        Wait(timeDistance) 
    end
end)

function dwText(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local dist = GetDistanceBetweenCoords(px, py, pz, x, y, z, 1)

    local scale = (1 / dist) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    local scale = scale * fov

    if onScreen then
        SetTextFont(4)
        SetTextProportional(1)
        SetTextScale(0.3, 0.3)
        SetTextColour(255, 255, 255, 255)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(1, 0, 0, 0, 150)
        SetTextDropshadow()
        SetTextOutline()
        SetTextEntry('STRING')
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end


-- Citizen.CreateThread(function()
--     while true do
--         Citizen.Wait(500)

--         local playerPed = PlayerPedId()
--         if IsEntityDead(playerPed) then
--             local killer = GetPedSourceOfDeath(playerPed)
--             local killerId = NetworkGetPlayerIndexFromPed(killer)
--             local killerServerId = GetPlayerServerId(killerId)

--             if killerServerId ~= nil and killerServerId ~= 0 then
--                 TriggerServerEvent("admin:autoSpectateKiller", killerServerId)
--             end

--             -- Evita múltiplos envios
--             Citizen.Wait(5000)
--         end
--     end
-- end)

-- CLIENT-SIDE
RegisterNetEvent("fadeScreen")
AddEventHandler("fadeScreen", function(time)
    DoScreenFadeOut(time or 500)
    Citizen.Wait(time or 500)
    DoScreenFadeIn(time or 500)
end)