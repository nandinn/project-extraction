local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
src = {}
Tunnel.bindInterface("painel", src)
local vSERVER = Tunnel.getInterface("painel")


function toggleNuiFrame(status)
    SetNuiFocus(status, status)
    SendNUIMessage({
        action = 'setVisibility',
        data = status
    })
end

RegisterNetEvent('painel:open', function()
    toggleNuiFrame(true)
    Wait(100)
    SendNUIMessage({
        action = 'gangue:name',
        data = vSERVER.GetGangUserDB()
    })
    SendNUIMessage({
        action = 'gangue:manager',
        data = vSERVER.canManage() -- MUDANÇA AQUI: usar canManage() em vez de getOwner()
    })
    SendNUIMessage({
        action = 'gangue:owner',
        data = vSERVER.getOwner()
    })
    SendNUIMessage({
        action = 'gangue:gang',
        data = vSERVER.getOrganizationData()
    })
end)



RegisterNUICallback('removeFocus', function(data, callback)
    toggleNuiFrame(false)
    callback({})
end)

RegisterNUICallback('gangue:remove', function(data, callback)
    local playerToDemote = data
    local demoted = vSERVER.demotePlayer(playerToDemote)
    Wait(100)
    SendNUIMessage({
        action = 'gangue:gang',
        data = vSERVER.getOrganizationData()
    })
    callback({})
end)

RegisterNUICallback('gangue:invite', function(data, callback)
    local playerToInvite = data
    local accepted = vSERVER.invitePlayer(playerToInvite)

    Wait(100)
    SendNUIMessage({
        action = 'gangue:gang',
        data = vSERVER.getOrganizationData()
    })
    callback({})
end)

RegisterNUICallback('gangue:leave', function(data, callback)
    if data == "delete" then
        vSERVER.deleteGangue()
    else
        vSERVER.leaveGangue()
    end

    toggleNuiFrame(false)
    callback({})
end)