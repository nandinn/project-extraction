local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

Enemy = {}
Tunnel.bindInterface("Cars",Enemy)

function Enemy.setTable()
    return armas
end

function Enemy.getLevel()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local stats = vRP.Query("SELECT xp_total FROM hud_stats WHERE user_id = @user_id", {user_id = Passport})
        if #stats > 0 then
            return stats[1].xp_total
        end
    end
    return 0
end

function Enemy.createCar(vehicleName)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        TriggerClientEvent("Cars:spawnVehicle", source, vehicleName)
        return true
    end
    return false
end

RegisterCommand("fix", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport then
        TriggerClientEvent("Cars:fixVehicle", source)
    end
end)

RegisterCommand("dv", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport then
        TriggerClientEvent("Cars:deleteNearestVehicle", source)
    end
end)

RegisterCommand("dvall", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        TriggerClientEvent("Cars:deleteAllVehicles", -1)
    end
end)