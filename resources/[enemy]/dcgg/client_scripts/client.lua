local isVisible = true

-- Evento para mostrar/ocultar o banner
RegisterNetEvent('discord-banner:toggle')
AddEventHandler('discord-banner:toggle', function()
    isVisible = not isVisible
    SetNuiFocus(false, false)
    
    if isVisible then
        SendNUIMessage({
            type = 'show'
        })
    else
        SendNUIMessage({
            type = 'hide'
        })
    end
end)

-- Comando para alternar visibilidade (opcional)
RegisterCommand('togglediscord', function()
    TriggerEvent('discord-banner:toggle')
end, false)

-- Mostrar banner ao inicializar
Citizen.CreateThread(function()
    Citizen.Wait(1000) -- Aguarda 1 segundo para garantir que tudo carregou
    SendNUIMessage({
        type = 'show'
    })
end)

-- Função para outros resources controlarem o banner
exports('showBanner', function()
    isVisible = true
    SendNUIMessage({
        type = 'show'
    })
end)

exports('hideBanner', function()
    isVisible = false
    SendNUIMessage({
        type = 'hide'
    })
end)

exports('toggleBanner', function()
    TriggerEvent('discord-banner:toggle')
end)