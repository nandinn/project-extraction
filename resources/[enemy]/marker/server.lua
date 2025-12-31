local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

Enemy = {}
Tunnel.bindInterface("marker",Enemy)

RegisterServerEvent("gfx-marker:CreateMarker")
AddEventHandler("gfx-marker:CreateMarker", function(_, coords, entity, markerType)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        TriggerClientEvent("marker:CreateMarker", -1, _, coords, entity, source, markerType)
    end
end)

-- Comandos de teleporte para lobbies
RegisterCommand("samir", function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        SetEntityCoords(GetPlayerPed(source), 1369.9, -578.45, 74.37, false, false, false, true)
        TriggerClientEvent("Notify", source, "sucesso", "Você foi teleportado para o <b>Lobby Samir</b>.")
    end
end)

RegisterCommand("bloods", function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        SetEntityCoords(GetPlayerPed(source), -1636.97, -995.7, 13.01, false, false, false, true)
        TriggerClientEvent("Notify", source, "sucesso", "Você foi teleportado para o <b>Lobby Bloods</b>.")
    end
end)

RegisterCommand("paleto", function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        SetEntityCoords(GetPlayerPed(source), 1444.54, 6546.84, 15.37, false, false, false, true)
        TriggerClientEvent("Notify", source, "sucesso", "Você foi teleportado para o <b>Lobby Paleto</b>.")
    end
end)

RegisterCommand("plataforma", function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        SetEntityCoords(GetPlayerPed(source), 3056.81, -4715.49, 15.27, false, false, false, true)
        TriggerClientEvent("Notify", source, "sucesso", "Você foi teleportado para o <b>Lobby Plataforma</b>.")
    end
end)