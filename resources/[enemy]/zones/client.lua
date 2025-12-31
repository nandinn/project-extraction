-- client.lua com suporte a zonas verdes (dobro XP)

local zonas = Config.Zonas
local dominando = {}
local blipsCriados = {}
local dentroDaZona = {}
local statusZonas = {}
local cooldowns = {}
local avisouCooldown = {}
local blockedVehicles = {}

-- Criar blips iniciais
Citizen.CreateThread(function()
    for zonaId, v in pairs(zonas) do
        statusZonas[zonaId] = {
            cooldownAtivo = false,
            gangName = "",
            tempo = 0,
            tipo = v.tipo or "vermelha"
        }

        -- 🟢 COR BASEADA NO TIPO DA ZONA
        local corBlip = 1 -- Vermelho padrão
        local nomeZona = v.nome .. " - Zona de Dominação"
        
        if v.tipo == "verde" then
            corBlip = 2 -- Verde
            nomeZona = v.nome .. " - Zona VERDE "
        end

        local iconBlip = AddBlipForCoord(v.coords.x, v.coords.y, v.coords.z)
        SetBlipSprite(iconBlip, 176)
        SetBlipColour(iconBlip, corBlip)
        SetBlipScale(iconBlip, 1.0)
        SetBlipAsShortRange(iconBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(nomeZona)
        EndTextCommandSetBlipName(iconBlip)

        local radiusBlip = AddBlipForRadius(v.coords.x, v.coords.y, v.coords.z, v.radius)
        SetBlipColour(radiusBlip, corBlip)
        SetBlipAlpha(radiusBlip, 120)

        blipsCriados[zonaId] = {
            icon = iconBlip,
            radius = radiusBlip
        }
    end
end)

-- Thread para deletar veículos vazios com delay de 5 segundos
Citizen.CreateThread(function()
    local vehicleTimers = {}
    
    while true do
        for zonaId, blocked in pairs(blockedVehicles) do
            if blocked then
                local zona = zonas[zonaId]
                if zona then
                    local vehicles = GetGamePool('CVehicle')
                    for i = 1, #vehicles do
                        local vehicle = vehicles[i]
                        if DoesEntityExist(vehicle) then
                            local vehicleCoords = GetEntityCoords(vehicle)
                            local distance = Vdist(vehicleCoords.x, vehicleCoords.y, vehicleCoords.z, zona.coords.x, zona.coords.y, zona.coords.z)
                            
                            if distance <= zona.radius then
                                local isEmpty = true
                                for seat = -1, GetVehicleMaxNumberOfPassengers(vehicle) - 1 do
                                    local ped = GetPedInVehicleSeat(vehicle, seat)
                                    if ped and ped ~= 0 then
                                        isEmpty = false
                                        break
                                    end
                                end
                                
                                if isEmpty then
                                    if not vehicleTimers[vehicle] then
                                        vehicleTimers[vehicle] = GetGameTimer() + 5000
                                    end
                                    
                                    if GetGameTimer() >= vehicleTimers[vehicle] then
                                        vehicleTimers[vehicle] = nil
                                        Citizen.SetTimeout(100, function()
                                            if DoesEntityExist(vehicle) then
                                                SetEntityAsMissionEntity(vehicle, true, true)
                                                DeleteVehicle(vehicle)
                                            end
                                        end)
                                    end
                                else
                                    if vehicleTimers[vehicle] then
                                        vehicleTimers[vehicle] = nil
                                    end
                                end
                            else
                                if vehicleTimers[vehicle] then
                                    vehicleTimers[vehicle] = nil
                                end
                            end
                        else
                            if vehicleTimers[vehicle] then
                                vehicleTimers[vehicle] = nil
                            end
                        end
                    end
                end
            end
        end
        
        for vehicle, timer in pairs(vehicleTimers) do
            if not DoesEntityExist(vehicle) then
                vehicleTimers[vehicle] = nil
            end
        end
        
        Wait(500)
    end
end)

-- Função para deletar veículos vazios imediatamente ao entrar
local function deletarVeiculosVaziosImediato(zonaId)
    local zona = zonas[zonaId]
    if not zona then return end
    
    local vehicles = GetGamePool('CVehicle')
    local deletados = 0
    
    for i = 1, #vehicles do
        local vehicle = vehicles[i]
        if DoesEntityExist(vehicle) then
            local vehicleCoords = GetEntityCoords(vehicle)
            local distance = Vdist(vehicleCoords.x, vehicleCoords.y, vehicleCoords.z, zona.coords.x, zona.coords.y, zona.coords.z)
            
            if distance <= zona.radius then
                local isEmpty = true
                for seat = -1, GetVehicleMaxNumberOfPassengers(vehicle) - 1 do
                    local ped = GetPedInVehicleSeat(vehicle, seat)
                    if ped and ped ~= 0 then
                        isEmpty = false
                        break
                    end
                end
                
                local playerPed = PlayerPedId()
                local playerVehicle = GetVehiclePedIsIn(playerPed, false)
                
                if isEmpty and vehicle ~= playerVehicle then
                    SetEntityAsMissionEntity(vehicle, true, true)
                    DeleteVehicle(vehicle)
                    deletados = deletados + 1
                end
            end
        end
    end
end

-- Thread principal de zona
Citizen.CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for k, v in pairs(zonas) do
            local distance = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, v.coords.x, v.coords.y, v.coords.z)

            if distance <= v.radius then
                -- 🟢 COR DO MARKER BASEADA NO TIPO
                local r, g, b = 255, 50, 50 -- Vermelho padrão
                if v.tipo == "verde" then
                    r, g, b = 50, 255, 50 -- Verde
                end
                
                DrawMarker(
                    1,
                    v.coords.x, v.coords.y, v.coords.z - 10.0,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    v.radius * 2.0, v.radius * 2.0, 200.0,
                    r, g, b, 50,
                    false, true, 2, false, nil, nil, false
                )
            end

            if distance <= v.radius then
                if not cooldowns[k] then 
                    if not dentroDaZona[k] then
                        deletarVeiculosVaziosImediato(k)
                        dentroDaZona[k] = true
                        blockedVehicles[k] = true
                        TriggerServerEvent("gangzone:entrarZona", k)
                    end
                    avisouCooldown[k] = false
                else
                    if not dentroDaZona[k] then
                        deletarVeiculosVaziosImediato(k)
                        dentroDaZona[k] = true
                        blockedVehicles[k] = true
                        if not avisouCooldown[k] then
                            TriggerEvent("Notify", "vermelho", v.nome .. " está em cooldown!", 5000)
                            avisouCooldown[k] = true
                        end
                    end
                end
            else
                if dentroDaZona[k] then
                    dentroDaZona[k] = false
                    blockedVehicles[k] = false
                    TriggerEvent("gangzone:mostrarMensagem",0)
                    TriggerServerEvent("gangzone:sairZona", k)
                    avisouCooldown[k] = false
                end
            end
        end

        Wait(1)
    end
end)

RegisterNetEvent("gangzone:setCooldown")
AddEventHandler("gangzone:setCooldown", function(zonaId, status)
    cooldowns[zonaId] = status
    
    if not status then
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local zona = zonas[zonaId]
        
        if zona then
            local distance = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, zona.coords.x, zona.coords.y, zona.coords.z)
            
            if distance <= zona.radius then
                Citizen.SetTimeout(500, function()
                    TriggerServerEvent("gangzone:entrarZona", zonaId)
                    avisouCooldown[zonaId] = false
                end)
            end
        end
    end
end)

RegisterNetEvent("gangNotify")
AddEventHandler("gangNotify", function(gangName, message)
    SetNotificationTextEntry("STRING")
    AddTextComponentString("["..gangName.."] "..message)
    DrawNotification(false, false)
end)

local function atualizarBlipSeguro(zonaId, cooldownAtivo, tempo, gangName)
    local zona = zonas[zonaId]
    if not zona then return end

    local antigo = blipsCriados[zonaId]
    if antigo then
        if antigo.icon and DoesBlipExist(antigo.icon) then RemoveBlip(antigo.icon) end
        if antigo.radius and DoesBlipExist(antigo.radius) then RemoveBlip(antigo.radius) end
    end

    -- 🟢 Define cor baseada no tipo
    local corPadrao = zona.tipo == "verde" and 2 or 1
    local sufixoNome = zona.tipo == "verde" and "  (Dobro XP)" or ""
    
    local nome = zona.nome .. " - Zona de Dominação" .. sufixoNome
    local blipSprite, areaColor = 176, corPadrao

    if cooldownAtivo then
        nome = zona.nome .. " - Em Cooldown" .. (tempo and (" ("..tempo.."s)") or "")
        blipSprite, areaColor = 42, 0
    elseif gangName and gangName ~= "" then
        nome = zona.nome .. " - Dominada por: " .. gangName .. sufixoNome
        blipSprite, areaColor = 161, corPadrao
    end

    local iconBlip = AddBlipForCoord(zona.coords.x, zona.coords.y, zona.coords.z)
    SetBlipSprite(iconBlip, blipSprite)
    SetBlipColour(iconBlip, areaColor)
    SetBlipScale(iconBlip, 1.0)
    SetBlipAsShortRange(iconBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(nome)
    EndTextCommandSetBlipName(iconBlip)

    local radiusBlip = AddBlipForRadius(zona.coords.x, zona.coords.y, zona.coords.z, zona.radius)
    SetBlipColour(radiusBlip, areaColor)
    SetBlipAlpha(radiusBlip, 120)

    blipsCriados[zonaId] = {
        icon = iconBlip,
        radius = radiusBlip
    }
end

RegisterNetEvent("gangzone:updateBlip")
AddEventHandler("gangzone:updateBlip", function(zonaId, cooldownAtivo, tempo, gangName)
    atualizarBlipSeguro(zonaId, cooldownAtivo, tempo, gangName)
end)

RegisterNetEvent("gangzone:updateBlipCooldown")
AddEventHandler("gangzone:updateBlipCooldown", function(zonaId, tempo)
    local zona = zonas[zonaId]
    if not zona then return end

    local nome = zona.nome .. " - Em Cooldown ("..tempo.."s restantes)"

    local antigo = blipsCriados[zonaId]
    if antigo then
        if antigo.icon and DoesBlipExist(antigo.icon) then RemoveBlip(antigo.icon) end
        if antigo.radius and DoesBlipExist(antigo.radius) then RemoveBlip(antigo.radius) end
    end

    local cooldownBlip = AddBlipForCoord(zona.coords.x, zona.coords.y, zona.coords.z)
    SetBlipSprite(cooldownBlip, 42)
    SetBlipColour(cooldownBlip, 0)
    SetBlipScale(cooldownBlip, 1.0)
    SetBlipAsShortRange(cooldownBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(nome)
    EndTextCommandSetBlipName(cooldownBlip)

    local radiusBlip = AddBlipForRadius(zona.coords.x, zona.coords.y, zona.coords.z, zona.radius)
    SetBlipColour(radiusBlip, 0)
    SetBlipAlpha(radiusBlip, 120)

    blipsCriados[zonaId] = {
        icon = cooldownBlip,
        radius = radiusBlip
    }
end)

-- Verificação periódica de blips
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(30000)
        for zonaId, status in pairs(statusZonas) do
            local blipData = blipsCriados[zonaId]
            if blipData and (blipData.icon and not DoesBlipExist(blipData.icon)) then
                atualizarBlipSeguro(zonaId, status.cooldownAtivo, status.tempo, status.gangName)
            end
        end
    end
end)

RegisterCommand('debugzone', function(source, args)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    for zonaId, zona in pairs(zonas) do
        local distance = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, zona.coords.x, zona.coords.y, zona.coords.z)
        local dentroZona = distance <= zona.radius
        local bloqueado = blockedVehicles[zonaId] or false
    end
end)