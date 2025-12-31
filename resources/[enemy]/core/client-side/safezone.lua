-----------------------------------------------------------------------------------------------------------------------------------------
-- kadu - OPTIMIZED VERSION
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Enemy = {}
Tunnel.bindInterface("safezone",Enemy)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Active = false
local Safezone = {
	["4"] = {
		["PolyZone"] = CircleZone:Create(vector3(-1636.97,-995.7,13.01), 200.0, {
			name = "CircleZone4",
			useZ = true,
			debugPoly = false
		})
	}, ---base praia
	["5"] = {
		["PolyZone"] = CircleZone:Create(vector3(1447.14, 6548.68, 15.22), 300.0, {
			name = "CircleZone5",
			useZ = true,
			debugPoly = false 
		})
	},----base paleto
	["6"] = {
		["PolyZone"] = CircleZone:Create(vector3(1369.9,-578.45,74.37), 200.0, {
			name = "CircleZone6",
			useZ = true,
			debugPoly = false
		})
	}, ----samir
	["7"] = {
		["PolyZone"] = CircleZone:Create(vector3(3056.81,-4715.49,15.27), 275.0, {
			name = "CircleZone7",
			useZ = true,
			debugPoly = false
		})
	},
}

-- VEHICLE DELETE SYSTEM VARIABLES
local lastVehicle = nil
local wasInVehicle = false
local wasInSafezone = false

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------

-- Função para verificar se uma coordenada está em safezone
function IsInSafezone(coords)
    for _, zone in pairs(Safezone) do
        if zone.PolyZone:isPointInside(coords) then
            return true
        end
    end
    return false
end

-- Função para deletar veículo abandonado
function DeleteAbandonedVehicle(vehicle)
    if DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle) then
        local vehCoords = GetEntityCoords(vehicle)
        
        -- Verifica se o veículo está em safezone
        if IsInSafezone(vehCoords) then
            -- Verifica se não há ninguém no veículo
            local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle)
            local isEmpty = true
            
            -- Verifica motorista
            if not IsVehicleSeatFree(vehicle, -1) then
                isEmpty = false
            end
            
            -- Verifica passageiros
            if isEmpty then
                for i = 0, maxSeats - 1 do
                    if not IsVehicleSeatFree(vehicle, i) then
                        isEmpty = false
                        break
                    end
                end
            end
            
            -- Se estiver vazio e em safezone, deletar
            if isEmpty then
                DeleteEntity(vehicle)
                return true
            end
        end
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADS OTIMIZADAS
-----------------------------------------------------------------------------------------------------------------------------------------

-- THREAD PARA DESENHAR MARCADORES (OTIMIZADA)
CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local shouldDraw = false

        -- Só desenha se estiver perto de alguma zona
        for k, v in pairs(Safezone) do
            local zoneCenter = v.PolyZone.center
            local distance = #(playerCoords - zoneCenter)

            if distance <= (v.PolyZone.radius + 50.0) then -- +50m de margem
                shouldDraw = true
                DrawMarker(1, zoneCenter.x, zoneCenter.y, zoneCenter.z - 10.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
                    v.PolyZone.radius * 2.0, v.PolyZone.radius * 2.0, 200.0, 255, 255, 255, 80, 0, 0, 0, 0)
            end
        end

        Wait(shouldDraw and 0 or 1000) -- Se não precisa desenhar, espera mais
    end
end)

-- THREAD PRINCIPAL SAFEZONE (OTIMIZADA)
local cooldownActive = false
CreateThread(function()
    while true do
        local Ped = PlayerPedId()
        local Coords = GetEntityCoords(Ped)
        local insideAnyZone = false

        for Index, v in pairs(Safezone) do
            if v["PolyZone"]:isPointInside(Coords) then
                insideAnyZone = true
                if not Active then
                    Active = Index
                    cooldownActive = false
                    NetworkSetFriendlyFireOption(false)
                    LocalPlayer["state"]:set("Safezone", Active, true)
                    LocalPlayer["state"]:set("InLobby", Active, true)

                    if IsPedArmed(Ped, 7) then
                        --TriggerEvent("inventory:CleanWeapons", true)
                    end
                end
                break -- Sai do loop quando encontra a zona
            end
        end

        if not insideAnyZone and Active and not cooldownActive then
            cooldownActive = true

            CreateThread(function()
                Wait(10000) -- 10 segundos
                
                local Ped = PlayerPedId()
                local Coords = GetEntityCoords(Ped)
                local stillOutside = true
                
                for _, v in pairs(Safezone) do
                    if v["PolyZone"]:isPointInside(Coords) then
                        stillOutside = false
                        break
                    end
                end

                if stillOutside then
                    Active = false
                    SetEntityInvincible(Ped, false)
                    NetworkSetFriendlyFireOption(true)
                    LocalPlayer["state"]:set("Safezone", false, true)
                    LocalPlayer["state"]:set("InLobby", false, true)
                    LocalPlayer["state"]:set("Invincible", false, false)
                end

                cooldownActive = false
            end)
        end

        Wait(Active and 500 or 2000) -- Menos frequência quando não está ativo
    end
end)

-- THREAD DE EFEITOS SAFEZONE + VEHICLE MONITOR (OTIMIZADA)
CreateThread(function()
    while true do
        local waitTime = 500 -- Default wait time

        if Active then
            waitTime = 10
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local currentVehicle = GetVehiclePedIsIn(playerPed, false)

            -- VEHICLE DELETE SYSTEM
            if wasInVehicle and currentVehicle == 0 and lastVehicle ~= nil then
                Wait(1000) -- Aguarda para garantir que saiu
                if DoesEntityExist(lastVehicle) then
                    DeleteAbandonedVehicle(lastVehicle)
                end
                lastVehicle = nil
                wasInVehicle = false
            end

            if currentVehicle ~= 0 then
                lastVehicle = currentVehicle
                wasInVehicle = true
            end

            -- SAFEZONE EFFECTS
            local isInside = Safezone[Active] and Safezone[Active]["PolyZone"]:isPointInside(playerCoords)

            -- Detecta se saiu da safezone
            if wasInSafezone and not isInside then
                TriggerEvent("gangzone:mostrarMensagem", 10)
            end
            wasInSafezone = isInside

            -- Player effects
            SetEntityAlpha(playerPed, 255, false)
            SetEntityInvincible(playerPed, true)
            SetLocalPlayerAsGhost(true)

            -- Outros players (otimizado)
            local players = GetActivePlayers()
            for _, player in ipairs(players) do
                local targetPed = GetPlayerPed(player)
                if targetPed ~= playerPed then
                    local targetCoords = GetEntityCoords(targetPed)
                    local dist = #(playerCoords - targetCoords)

                    if dist < 100.0 then
                        if Safezone[Active] and Safezone[Active]["PolyZone"]:isPointInside(targetCoords) then
                            SetEntityAlpha(targetPed, 150, false)
                            SetEntityNoCollisionEntity(playerPed, targetPed, true)
                            SetEntityNoCollisionEntity(targetPed, playerPed, true)
                        else
                            SetEntityAlpha(targetPed, 255, false)
                        end
                    end
                end
            end

            -- Veículos (otimizado)
            local vehicles = GetGamePool("CVehicle")
            for _, veh in ipairs(vehicles) do
                if DoesEntityExist(veh) then
                    local vehCoords = GetEntityCoords(veh)
                    local dist = #(playerCoords - vehCoords)

                    if dist < 100.0 then
                        if Safezone[Active] and Safezone[Active]["PolyZone"]:isPointInside(vehCoords) then
                            SetEntityAlpha(veh, 150, false)
                            SetEntityInvincible(veh, true)
                            SetNetworkVehicleAsGhost(veh, true)
                        else
                            SetEntityAlpha(veh, 255, false)
                            SetEntityInvincible(veh, false)
                            SetNetworkVehicleAsGhost(veh, false)
                        end
                    end
                end
            end
        else
            -- Reset fora da Safezone
            local playerPed = PlayerPedId()
            SetEntityAlpha(playerPed, 255, false)
            SetEntityInvincible(playerPed, false)
            SetLocalPlayerAsGhost(false)
            wasInSafezone = false
            
            -- Reset vehicle monitoring
            if not wasInVehicle then
                lastVehicle = nil
            end
        end

        Wait(waitTime)
    end
end)

-- BLOQUEIO DE AÇÕES DENTRO DA SAFEZONE (OTIMIZADA)
CreateThread(function()
    while true do
        local TimeDistance = Active and 1 or 999
        
        if Active then
            DisableControlAction(0,24,true)  -- Attack
            DisableControlAction(0,25,true)  -- Aim
            DisableControlAction(0,68,true)  -- Vehicle Aim
            DisableControlAction(0,69,true)  -- Vehicle Attack
            DisableControlAction(0,70,true)  -- Vehicle Attack 2
            DisableControlAction(0,91,true)  -- Vehicle Passengers Attack
            DisableControlAction(0,92,true)  -- Vehicle Passengers Attack
            DisableControlAction(0,140,true) -- Melee Attack Light
            DisableControlAction(0,142,true) -- Melee Attack Heavy
            DisableControlAction(0,257,true) -- Attack 2

            local Ped = PlayerPedId()
            DisablePlayerFiring(Ped,true)
        end

        Wait(TimeDistance)
    end
end)

-- THREAD DE LIMPEZA GERAL DE VEÍCULOS (NOVA)
CreateThread(function()
    while true do
        Wait(30000) -- Verifica a cada 30 segundos
        
        local vehicles = GetGamePool('CVehicle')
        
        for i = 1, #vehicles do
            local vehicle = vehicles[i]
            
            if DoesEntityExist(vehicle) then
                local vehCoords = GetEntityCoords(vehicle)
                
                -- Se estiver em safezone
                if IsInSafezone(vehCoords) then
                    local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle)
                    local isEmpty = true
                    
                    -- Verifica se está vazio
                    if not IsVehicleSeatFree(vehicle, -1) then
                        isEmpty = false
                    end
                    
                    if isEmpty then
                        for j = 0, maxSeats - 1 do
                            if not IsVehicleSeatFree(vehicle, j) then
                                isEmpty = false
                                break
                            end
                        end
                    end
                    
                    -- Se estiver vazio, deletar
                    if isEmpty then
                        DeleteEntity(vehicle)
                    end
                end
            end
        end
    end
end)