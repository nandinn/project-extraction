local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

Enemy = {}
Tunnel.bindInterface("hit",Enemy)

RegisterServerEvent("hit:showDamage")
AddEventHandler("hit:showDamage", function(damage, coords, isHeadshot)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        TriggerClientEvent("hitmaker", -1, damage, coords, isHeadshot)
    end
end)