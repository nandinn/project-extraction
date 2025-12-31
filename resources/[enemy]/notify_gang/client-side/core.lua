-----------------------------------------------------------------------------------------------------------------------------------------
-- NOTIFY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("NotifyGangue")
AddEventHandler("NotifyGangue", function(css, mensagem, timer)
    SendNUIMessage({
        notify = true,
        mensagem = mensagem,
        timer = timer or 5000 -- tempo padrão de 5 segundos
    })
end)