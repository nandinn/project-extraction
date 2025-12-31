-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vSERVER = Tunnel.getInterface("killfeed")

-----------------------------------------------------------------------------------------------------------------------------------------
-- KILLFEED CLIENT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("baseevents:onPlayerKilled", function(killerId, killerData)
    local playerId = PlayerId()
    local source = GetPlayerServerId(playerId)
    local xpGained = math.random(100, 150)

    if killerId ~= -1 and killerId ~= playerId then
        local killerServerId = GetPlayerServerId(killerId)
        vSERVER.registerKill(killerServerId, source, xpGained)
    end
end)

RegisterNetEvent("killfeed:showKill")
AddEventHandler("killfeed:showKill", function(victim, xp)
    SendNUIMessage({
        type = "killfeed",
        victim = victim,
        xp = xp
    })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- NUI CALLBACK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("killfeedClosed", function(data, cb)
    cb("ok")
end)