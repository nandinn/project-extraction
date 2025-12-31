local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

vSERVER = Tunnel.getInterface("rank")

local inMenu = false

CreateThread(function()
    SendNUIMessage({ action = "setVisible", data = false })
    SetNuiFocus(false, false)
end)

RegisterCommand("rankd", function()
    if not inMenu then
        inMenu = true

        SendNUIMessage({ action = "setVisible", data = true })
        Wait(200)
        SendNUIMessage({ action = "setTypeRank", data = "" })
        SendNUIMessage({
            action = "setRank",
            data = vSERVER.TopRankeds()
        })
        SendNUIMessage({
            action = "personRank",
            data = vSERVER.TopRankeds2()
        })

        SetNuiFocus(true, true)
    else
        SendNUIMessage({ action = "setVisible", data = false })
        SetNuiFocus(false, false)
        inMenu = false
    end
end)

 RegisterCommand("rank", function()
     if not inMenu then        inMenu = true

         SendNUIMessage({ action = "setVisible", data = true })
         Wait(200)
         SendNUIMessage({ action = "setTypeRank", data = "kill" })
         SendNUIMessage({
             action = "setRank",
             data = vSERVER.TopKills()
         })
         SendNUIMessage({
             action = "personRank",
             data = vSERVER.TopRankeds3()
        })

         SetNuiFocus(true, true)
     else
         SendNUIMessage({ action = "setVisible", data = false })
         SetNuiFocus(false, false)
         inMenu = false
     end
 end)

RegisterKeyMapping("rank", "Rank de Kills", "keyboard", "OEM_3")
RegisterKeyMapping("rankd","Rank de Dominações","keyboard","K")

RegisterNUICallback("removeFocus", function(data, cb)
    SendNUIMessage({ action = "setVisible", data = false })
    SetNuiFocus(false, false)
    inMenu = false
    cb("ok")
end)
