-----------------------------------------------------------------------------------------------------------------------------------------
-- kadu
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vCLIENT = {}
Tunnel.bindInterface("Cars", vCLIENT)
vSERVER3 = Tunnel.getInterface("Cars")
vSERVER2 = Tunnel.getInterface("hud")
local zonas = {
    { coords = vector3(-1081.47, -261.28, 38.18) },
    { coords = vector3(9.08, -668.16, 33.45) },
    { coords = vector3(429.45, -981.5, 30.7) },
    { coords = vector3(1985.04, 3042.45, 47.06) },
    { coords = vector3(323.64, -591.66, 43.29) },
    { coords = vector3(1548.2, 3565.34, 35.1) },
    { coords = vector3(-55.37, 342.26, 115.05) },
    { coords = vector3(-346.98, -769.06, 36.51) },
    { coords = vector3(976.03, -116.95, 74.34) },
    { coords = vector3(-1030.85, -1077.87, 3.44) },
    { coords = vector3(-104.9, 6469.38, 31.53) },
    { coords = vector3(692.76, 615.62, 128.9) },
    { coords = vector3(3549.9, 3723.97, 37.36) },
    { coords = vector3(-135.17, -1030.19, 27.25) },
    { coords = vector3(-249.94, -306.4, 21.6) },
    { coords = vector3(-456.44, -1702.93, 18.84) },
    { coords = vector3(-622.19, -231.0, 38.05) },
    { coords = vector3(-1108.89, -509.23, 35.08) },
    { coords = vector3(-2243.19, 262.03, 174.61) },
    { coords = vector3(-1507.74, 134.38, 55.65) },
    { coords = vector3(-1802.42, 442.32, 128.5) },
    { coords = vector3(-2962.52, 483.0, 15.7) },
    { coords = vector3(2444.0, 4979.79, 46.81) },
    { coords = vector3(245.07, 224.0, 106.29) },
    { coords = vector3(1275.59, -1723.81, 54.63) },
    { coords = vector3(104.37, -1292.2, 29.25) },
    { coords = vector3(2747.95, 1518.26, 24.5) },
    { coords = vector3(2341.89, 2564.29, 46.66) },
    { coords = vector3(59.78, 3684.26, 39.83) },
    { coords = vector3(1462.25, 1117.71, 114.33) },
    { coords = vector3(183.91, 1163.32, 225.59) },
    { coords = vector3(-183.41, -1618.39, 33.68) },
    { coords = vector3(102.97, -1939.12, 20.79) },
    { coords = vector3(984.08, 2294.09, 49.57) },
    { coords = vector3(2519.44, -384.13, 93.13) },
    { coords = vector3(-570.01, 5336.56, 70.21) },
    { coords = vector3(-446.57, 6012.91, 31.71) },
    { coords = vector3(-93.15, 6215.33, 31.02) },
    { coords = vector3(-3018.18, 85.38, 11.61) },
    { coords = vector3(5165.85, -5147.4, 2.53) },
    { coords = vector3(5015.48, -5758.49, 16.28) },
    { coords = vector3(3128.99, -4132.6, 4.06) },
    { coords = vector3(2369.98, -4132.7, 4.06) },
}

local function estaEmZona(coords)
    for _, zona in pairs(zonas) do
        local dist = #(coords - zona.coords)
        if dist < 80.0 then -- raio de bloqueio
            return true
        end
    end
    return false
end

-- FUNÇÃO ÚNICA PARA VERIFICAR PLATAFORMA (CORRIGIDA)
function estaNaPlataforma()
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local plataformaCoords = vector3(3062.44, -4651.68, 6.07)
    local radius = 300.0 -- Aumentei o raio para ter certeza
    
    -- Calcula distância apenas em X e Y (ignora altura Z)
    local dx = pos.x - plataformaCoords.x
    local dy = pos.y - plataformaCoords.y
    local dist = math.sqrt(dx * dx + dy * dy)
    
    -- Debug para ver sua posição atual
    print("=== DEBUG PLATAFORMA ===")
    print("Sua posição:", pos.x, pos.y, pos.z)
    print("Posição plataforma:", plataformaCoords.x, plataformaCoords.y, plataformaCoords.z)
    print("Distância XY:", dist)
    print("Raio permitido:", radius)
    print("Está na plataforma:", dist <= radius)
    print("========================")
    
    return dist <= radius
end

local baseXP = 100
local fator = 2.0
local maxLevel = 200

function getXPToNextLevel(level)
    return math.floor(baseXP * (level ^ fator))
end

function getLevelFromXP(totalXP)
    local level = 1
    local xpAcumulado = 0

    if not totalXP then
        totalXP = 0
    end

    while true do
        local xpParaLevel = getXPToNextLevel(level)
        if totalXP < xpAcumulado + xpParaLevel or level >= maxLevel then
            break
        end
        xpAcumulado = xpAcumulado + xpParaLevel
        level = level + 1
    end

    local xpAtual = totalXP - xpAcumulado
    local xpProximo = getXPToNextLevel(level)
    local xpFalta = xpProximo - xpAtual

    return level
end

RegisterCommand("abrirMenuCarros", function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    -- checar zonas antes de abrir o menu
    if estaEmZona(coords) then
        TriggerEvent("Notify", "vermelho", "Você não pode spawnar veículos nesta área.")
        return
    end
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "setVisible", data = true })
    SendNUIMessage({ action = "setTitle", data = "VEICULOS" })
    local level = getLevelFromXP(vSERVER.getLevel())
    Wait(100)
    SendNUIMessage({ action = "setLevel", data = level })
end)

-- FUNÇÃO selectItem COM VERIFICAÇÃO PARA SEASHARK (CORRIGIDA)
RegisterNUICallback("selectItem", function(data, cb)
    local title = data["title"]
    if title ~= "VEICULOS" then
        cb("ok")
        return
    end

    local spawnVehicle = data["item"]["spawn"]
    
    -- Verificação específica para Seashark
    if spawnVehicle == "seashark3" then
        if not estaNaPlataforma() then
            TriggerEvent("Notify", "vermelho", "O Seashark só pode ser puxado na plataforma!", 5000)
            cb("ok")
            return
        end
    end

    vSERVER3.createCar(spawnVehicle)
    cb("ok")
end)

local spawnedVehicleName = nil
local combatCooldown = 2
local lastCombatTime = 0

Citizen.CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if IsPedShooting(ped) then
            lastCombatTime = GetGameTimer()
        end
        Wait(100)
    end
end)

RegisterCommand("respawnCar", function()
    local ped = PlayerPedId()
    local currentTime = GetGameTimer()
    local timeSinceCombat = (currentTime - lastCombatTime) / 1000

    if timeSinceCombat < combatCooldown then
        TriggerEvent("Notify", "vermelho", "Você está em combate, aguarde alguns segundos.")
        return
    end

    if GetEntityHealth(ped) <= 101 or IsPedInAnyVehicle(ped, false) then
        return
    end

    local coords = GetEntityCoords(ped)
    if estaEmZona(coords) then
        TriggerEvent("Notify", "vermelho", "Você não pode respawnar veículos nesta área.")
        return
    end

    if spawnedVehicleName then
        vSERVER3.createCar(spawnedVehicleName)
    else
        TriggerEvent("Notify", "vermelho", "Nenhum veículo registrado para respawn.")
    end
end)

RegisterKeyMapping("respawnCar", "Respawn Car", "keyboard", "G")
RegisterKeyMapping("abrirMenuCarros", "Abrir menu de armas", "keyboard", "F2")

RegisterNUICallback("getItens", function(data, cb)
    local weapons = {}
    local armas = vSERVER3.setTable(armas)

    if data.title ~= "VEICULOS" then
        cb({})
        return
    end

    if data.category == "Todos" then
        weapons = armas
    else
        for k, v in pairs(armas) do
            if data.category == v.category then
                table.insert(weapons, v)
            end
        end
    end

    cb(weapons)
end)

RegisterNUICallback("removeFocus", function(_, cb)
    SetNuiFocus(false, false)
    cb("ok")
end)

local spawnedVehicle = nil
local spawnedVehicles = {} -- Tabela para armazenar todos os veículos spawnados

-----------------------------------------------------------------------------------------------------------------------------------------
-- SPAWN VEÍCULO ÚNICO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('Cars:spawnVehicle')
AddEventHandler('Cars:spawnVehicle', function(modelName)
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)
    spawnedVehicleName = modelName
    local model = GetHashKey(modelName)

    -- 🔹 Deleta o veículo antigo se existir
    if spawnedVehicle and DoesEntityExist(spawnedVehicle) then
        DeleteEntity(spawnedVehicle)
        spawnedVehicle = nil
    end

    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(100)
    end

    local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, heading, true, false)
    SetVehicleFuelLevel(vehicle, 100.0)
    SetVehicleBodyHealth(vehicle, 1000.0)
    SetVehicleOnGroundProperly(vehicle)
    SetVehicleFixed(vehicle)
    SetVehicleNumberPlateText(vehicle, "ENEMY")
    TaskWarpPedIntoVehicle(playerPed, vehicle, -1)

    -- 🔹 Sempre atualiza para o último spawnado
    spawnedVehicle = vehicle  

    ExecuteCommand("tuning")
    ExecuteCommand("tyres")
end)


RegisterNetEvent('Cars:cleanEmptyVehicles')
AddEventHandler('Cars:cleanEmptyVehicles', function()
    for i = #spawnedVehicles, 1, -1 do
        local veh = spawnedVehicles[i]
        if DoesEntityExist(veh) then
            if GetVehicleNumberOfPassengers(veh) == 0 and not IsPedInVehicle(PlayerPedId(), veh, true) then
                print("cleanEmptyVehicles")
                DeleteEntity(veh)
                table.remove(spawnedVehicles, i)
            end
        else
            table.remove(spawnedVehicles, i)
        end
    end
end)

RegisterNetEvent("Cars:fixVehicle")
AddEventHandler("Cars:fixVehicle", function()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)

    if vehicle and vehicle ~= 0 then
        SetVehicleFixed(vehicle)
        SetVehicleDeformationFixed(vehicle)
        SetVehicleUndriveable(vehicle, false)
        SetVehicleEngineOn(vehicle, true, true, false)
        TriggerEvent("Notify", "Verde", "Veículo reparado.")
    else
        TriggerEvent("Notify", "Vermelho", "Você não está em um veículo.")
    end
end)

RegisterNetEvent('Cars:deleteNearestVehicle')
AddEventHandler('Cars:deleteNearestVehicle', function()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local icon = "🚗"

    local vehicle = nil

    if IsPedInAnyVehicle(playerPed, false) then
        vehicle = GetVehiclePedIsIn(playerPed, false)
    else
        vehicle = GetClosestVehicle(playerCoords.x, playerCoords.y, playerCoords.z, 7.0, 0, 0)
    end

    if vehicle and DoesEntityExist(vehicle) then
        local vehCoords = GetEntityCoords(vehicle)
        local dist = #(playerCoords - vehCoords)

        if dist <= 5.0 or IsPedInVehicle(playerPed, vehicle, false) then
            -- Pega controle da entidade
            if not NetworkHasControlOfEntity(vehicle) then
                NetworkRequestControlOfEntity(vehicle)
                local timeout = 2000
                local start = GetGameTimer()
                while not NetworkHasControlOfEntity(vehicle) and (GetGameTimer() - start < timeout) do
                    Wait(0)
                    NetworkRequestControlOfEntity(vehicle)
                end
            end

            DeleteVehicle(vehicle)
            TriggerEvent('chatMessage2', icon, "Sistema", "Veículo deletado.", { 83, 138, 244 })
        else
            TriggerEvent('chatMessage2', icon, "Sistema", "Nenhum veículo próximo dentro de 5 metros.", { 83, 138, 244 })
        end
    else
        TriggerEvent('chatMessage2', icon, "Sistema", "Nenhum veículo próximo encontrado.", { 83, 138, 244 })
    end
end)

RegisterNetEvent("Cars:deleteAllVehicles")
AddEventHandler("Cars:deleteAllVehicles", function()
    local vehicle, attempt = nil, 0

    for vehicle in EnumerateVehicles() do
        if DoesEntityExist(vehicle) then
            SetEntityAsMissionEntity(vehicle, false, true)
            DeleteVehicle(vehicle)
        end
    end
end)

function EnumerateVehicles()
    return coroutine.wrap(function()
        local handle, veh = FindFirstVehicle()
        if not handle or handle == -1 then return end

        local success
        repeat
            coroutine.yield(veh)
            success, veh = FindNextVehicle(handle)
        until not success

        EndFindVehicle(handle)
    end)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- SPAWN SEASHARK (TECLA O) - CORRIGIDO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("spawnSeashark", function()
    if estaNaPlataforma() then
        local ped = PlayerPedId()
        local platformPos = vector3(2993.56,-4497.15,-0.03) -- coordenadas da plataforma
        local heading = GetEntityHeading(ped)

        local model = GetHashKey("seashark3")
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(100)
        end

        local vehicle = CreateVehicle(model, platformPos.x, platformPos.y, platformPos.z + 1.0, heading, true, false)
        SetVehicleOnGroundProperly(vehicle)
        SetVehicleFuelLevel(vehicle, 100.0)
        TaskWarpPedIntoVehicle(ped, vehicle, -1)
        SetVehicleNumberPlateText(vehicle, "SEASHARK")
        TriggerEvent("Notify", "Verde", "Seashark spawnado com sucesso!")
        spawnedVehicle = vehicle
    else
        TriggerEvent("Notify", "vermelho", "O Seashark só pode ser spawnado na plataforma!", 5000)
    end
end)