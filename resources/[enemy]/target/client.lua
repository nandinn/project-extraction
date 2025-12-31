local safezones = {
    { coords = vector3(1369.89, -578.45, 74.37), radius = 200.0, nome = "Samir" },
    { coords = vector3(1444.54, 6546.84, 15.37), radius = 300.0, nome = "Paleto" },
    { coords = vector3(-1636.97,-995.7,13.01), radius = 200.0, nome = "Pier" },
    { coords = vector3(3056.81,-4715.49,15.27), radius = 250.0, nome = "Plataforma" }
}

-- Mapeamento fixo: zona atual -> próxima zona
local nextZone = {
    ["Samir"] = "paleto",
    ["Paleto"] = "plataforma",
    ["Plataforma"] = "Pier",
    ["Pier"] = "samir"
}

local isInsideZone = false
local currentZone = nil

CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local inside = false
        local zoneFound = nil

        for _, zone in ipairs(safezones) do
            -- distância só no XY (ignora altura)
            local dist = #(vector2(playerCoords.x, playerCoords.y) - vector2(zone.coords.x, zone.coords.y))
            if dist <= zone.radius then
                inside = true
                zoneFound = zone
                break
            end
        end

        if inside then
            -- Entrou numa nova safezone ou trocou de safezone
            if not isInsideZone or (currentZone and currentZone.nome ~= zoneFound.nome) then
                isInsideZone = true
                currentZone = zoneFound

                -- Define o comando conforme o ciclo fixo
                local commandText = "/" .. (nextZone[currentZone.nome] or "safezone")

                print("Player entrou na safezone: " .. currentZone.nome .. " - Comando: " .. commandText)
                
                SendNUIMessage({ 
                    action = "show",
                    currentZone = currentZone.nome,  -- Nome da zona atual
                    commandText = commandText
                })
                SetNuiFocus(false, false)
            end
        elseif not inside and isInsideZone then
            -- Saiu da safezone - inicia o timer de invulnerabilidade
            print("Player saiu da safezone: " .. (currentZone and currentZone.nome or "Desconhecida") .. " - Iniciando timer de invulnerabilidade")
            
            isInsideZone = false
            currentZone = nil
            
            -- Esconde a barra da safezone e inicia o timer
            SendNUIMessage({ action = "hide" })
        end

        Wait(100) -- verifica 10x por segundo
    end
end)