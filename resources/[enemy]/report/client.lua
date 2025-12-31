
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

connection = {}
Tunnel.bindInterface(GetCurrentResourceName(), connection)
vSERVER = Tunnel.getInterface(GetCurrentResourceName())

local reportOpen = false

-- Comando para abrir o sistema de report
RegisterCommand('report', function()
    if not reportOpen then
        openReportSystem()
    end
end, false)

-- Função para abrir o sistema
function openReportSystem()
    reportOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "openReport"
    })
end

-- Função para fechar o sistema
function closeReportSystem()
    reportOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        type = "closeReport"
    })
end

-- Callback da NUI quando o report for enviado
RegisterNUICallback('submitReport', function(data, cb)

    vSERVER.submitReport(data.playerId, data.reason)
    
    -- Fechar a NUI
    closeReportSystem()
    
    cb('ok')
end)

-- Callback para fechar a NUI
RegisterNUICallback('closeReport', function(data, cb)
    closeReportSystem()
    cb('ok')
end)

-- Fechar com ESC
RegisterNUICallback('escape', function(data, cb)
    closeReportSystem()
    cb('ok')
end)