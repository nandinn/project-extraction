local function SendNotify(message, type, timer, customId)
    type = type or "sucess"
    timer = timer or 5000
    
    if type == "azul" then
        PlaySoundFrontend(-1, "DELETE", "HUD_DEATHMATCH_SOUNDSET", 1)
    end

    SendNUIMessage({
        action = "Notify",
        message = message,
        type = type,
        timer = timer,
        customId = customId
    })
end

RegisterNetEvent('Notify')
AddEventHandler('Notify', function(type, message, timer, customId)
    SendNotify(message, type, timer, customId)
end)

function ShowSuccess(message, timer)
    SendNotify(message, "success", timer)
end

function ShowError(message, timer)
    SendNotify(message, "error", timer)
end

function ShowWarning(message, timer)
    SendNotify(message, "warning", timer)
end

function ShowInfo(message, timer)
    SendNotify(message, "info", timer)
end

exports('success', ShowSuccess)
exports('error', ShowError)
exports('warning', ShowWarning)
exports('info', ShowInfo)