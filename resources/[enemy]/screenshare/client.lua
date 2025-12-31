local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

connection = {}
Tunnel.bindInterface(GetCurrentResourceName(), connection)
vSERVER = Tunnel.getInterface(GetCurrentResourceName())

local telagemAtiva = false
local posicaoOriginal = nil
local tempoRestante = 0
local timestampInicio = 0

-- Coordenadas de locais isolados para telagem
local locaisTelagem = {
    {x = 3000.0, y = 5000.0, z = 100.0}, -- Montanha isolada
    {x = -3000.0, y = -3000.0, z = 50.0}, -- Área deserta
    {x = 4000.0, y = -4000.0, z = 200.0}, -- Pico de montanha
    {x = -2500.0, y = 4500.0, z = 150.0}, -- Local remoto
    {x = 3500.0, y = 3500.0, z = 80.0}    -- Área isolada
}

-- Função para atualizar o timer no NUI
local function atualizarTimer()
    Citizen.CreateThread(function()
        while telagemAtiva and tempoRestante > 0 do
            local tempoAtual = GetGameTimer()
            local tempoDecorrido = (tempoAtual - timestampInicio) / 1000
            local tempoRestanteAtual = math.max(0, tempoRestante - tempoDecorrido)
            
            if tempoRestanteAtual <= 0 then
                SendNUIMessage({
                    type = "updateTimer",
                    timeLeft = 0,
                    expired = true
                })
                break
            else
                SendNUIMessage({
                    type = "updateTimer",
                    timeLeft = math.ceil(tempoRestanteAtual),
                    expired = false
                })
            end
            
            Citizen.Wait(1000)
        end
    end)
end

function connection.toggleTelagem(status, tempoLimite)
    telagemAtiva = status
    
    if telagemAtiva then
        -- Configurar timer (5 minutos)
        tempoRestante = tempoLimite or 120 -- 5 minutos em segundos
        timestampInicio = GetGameTimer()
        
        -- Salvar posição original do jogador
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        posicaoOriginal = {
            x = coords.x,
            y = coords.y,
            z = coords.z,
            heading = GetEntityHeading(ped)
        }
        
        -- Escolher local aleatório para telagem
        local localEscolhido = locaisTelagem[math.random(1, #locaisTelagem)]
        
        -- Teleportar jogador para local isolado
        SetEntityCoordsNoOffset(ped, localEscolhido.x, localEscolhido.y, localEscolhido.z, false, false, false)
        SetEntityHeading(ped, 0.0)
        
        -- Garantir que o jogador não caia
        Citizen.Wait(100)
        SetEntityCoordsNoOffset(ped, localEscolhido.x, localEscolhido.y, localEscolhido.z + 1.0, false, false, false)
        
        -- Congelar o jogador no local
        FreezeEntityPosition(ped, true)
        
        -- Ativar NUI com cursor habilitado e timer
        SetNuiFocus(true, true) -- Habilita foco e cursor para interação
        SendNUIMessage({
            type = "showTelagem",
            show = true,
            timeLeft = tempoRestante
        })
        
        -- Iniciar atualização do timer
        atualizarTimer()
        
        
        TriggerEvent('Notify', 'amarelo', 'Você foi colocado em tela de telagem por um administrador!', 8000)

        -- Enviar no chat com ícone e estilo customizado
        TriggerServerEvent("telagem:avisarTodos", GetPlayerServerId(PlayerId()))
    else
        -- Desativar telagem
        local ped = PlayerPedId()
        tempoRestante = 0
        timestampInicio = 0
        
        -- Descongelar jogador
        FreezeEntityPosition(ped, false)
        
        -- Teleportar de volta para posição original
        if posicaoOriginal then
            SetEntityCoordsNoOffset(ped, posicaoOriginal.x, posicaoOriginal.y, posicaoOriginal.z, false, false, false)
            SetEntityHeading(ped, posicaoOriginal.heading)
            posicaoOriginal = nil
        end
        
        -- Desativar NUI e cursor
        SetNuiFocus(false, false) -- Remove foco e cursor
        SendNUIMessage({
            type = "showTelagem",
            show = false
        })
        
        TriggerEvent('Notify', 'verde', 'Tela de telagem removida! Você foi retornado à sua posição original.', 5000)
    end
end

-- Callback para quando o botão Discord for clicado
RegisterNUICallback('openDiscord', function(data, cb)
    local discordLink = data.discordLink or "https://discord.gg/enemygg"
    
    -- Abrir link no navegador do sistema
    SendNUIMessage({
        type = "openURL",
        url = discordLink
    })
    
    -- Log para debug
    print("^3[TELAGEM]^0 Jogador tentou abrir Discord: " .. discordLink)
    
    -- Notificar o jogador
    TriggerEvent('Notify', 'azul', 'Abrindo Discord no seu navegador...', 3000)
    
    cb('ok')
end)

-- Comando para verificar status da telagem
RegisterCommand('telagemstatus', function()
    if telagemAtiva then
        local tempoAtual = GetGameTimer()
        local tempoDecorrido = (tempoAtual - timestampInicio) / 1000
        local tempoRestanteAtual = math.max(0, tempoRestante - tempoDecorrido)
        local minutos = math.floor(tempoRestanteAtual / 60)
        local segundos = math.floor(tempoRestanteAtual % 60)
        
        TriggerEvent('Notify', 'amarelo', string.format('Você está em telagem! Tempo restante: %02d:%02d', minutos, segundos), 5000)
    else
        TriggerEvent('Notify', 'verde', 'Você não está em tela de telagem!', 5000)
    end
end)

-- Thread principal para controles durante telagem
Citizen.CreateThread(function()
    while true do
        if telagemAtiva then
            local ped = PlayerPedId()
            
            -- Impedir saída de veículo
            if IsPedInAnyVehicle(ped, false) then
                DisableControlAction(0, 75, true) -- Disable exit vehicle
            end
            
            -- Impedir que o jogador seja movido por outros scripts
            SetEntityInvincible(ped, true)
            SetPlayerInvincible(PlayerId(), true)
            
            -- Garantir que o jogador permaneça congelado
            if not IsEntityPositionFrozen(ped) then
                FreezeEntityPosition(ped, true)
            end
            
        else
            local ped = PlayerPedId()
            -- Restaurar vulnerabilidade quando não estiver em telagem
            SetEntityInvincible(ped, false)
            SetPlayerInvincible(PlayerId(), false)
        end
        
        Citizen.Wait(1000) -- Verificar a cada segundo
    end
end)

-- Função para emergência - remover telagem se algo der errado
RegisterCommand('emergenciatelagem', function()
    if telagemAtiva then
        local ped = PlayerPedId()
        telagemAtiva = false
        tempoRestante = 0
        timestampInicio = 0
        FreezeEntityPosition(ped, false)
        SetEntityInvincible(ped, false)
        SetPlayerInvincible(PlayerId(), false)
        
        -- Desativar NUI e cursor
        SetNuiFocus(false, false)
        SendNUIMessage({
            type = "showTelagem",
            show = false
        })
        
        if not posicaoOriginal then
            SetEntityCoordsNoOffset(ped, 298.6, -584.4, 43.3, false, false, false) -- Hospital Central
        else
            SetEntityCoordsNoOffset(ped, posicaoOriginal.x, posicaoOriginal.y, posicaoOriginal.z, false, false, false)
            SetEntityHeading(ped, posicaoOriginal.heading)
        end
        
        TriggerEvent('Notify', 'verde', 'Telagem removida por comando de emergência!', 5000)
    end
end)

-- Prevenir que outros scripts movam o jogador durante telagem
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        exports('isPlayerInTelagem', function()
            return telagemAtiva
        end)
    end
end)