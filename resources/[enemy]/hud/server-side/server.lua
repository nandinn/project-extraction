local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

Enemy = {}
Tunnel.bindInterface("hud",Enemy)

Citizen.CreateThread(function()
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS hud_stats (
            user_id INTEGER PRIMARY KEY,
            xp_total INTEGER DEFAULT 0,
            kills INTEGER DEFAULT 0,
            level INTEGER DEFAULT 1,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

vRP.Prepare("hud/get_stats","SELECT * FROM hud_stats WHERE user_id = @user_id")
vRP.Prepare("hud/insert_stats","INSERT INTO hud_stats (user_id, xp_total, kills, level) VALUES (@user_id, @xp_total, @kills, @level)")
vRP.Prepare("hud/update_stats","UPDATE hud_stats SET xp_total = @xp_total, kills = @kills, level = @level, updated_at = CURRENT_TIMESTAMP WHERE user_id = @user_id")

function Enemy.getInf()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local identity = vRP.Identity(Passport)
        if identity then
            local gang = ""
            local groups = vRP.Groups()
            for groupName, _ in pairs(groups) do
                if vRP.HasGroup(Passport, groupName) then
                    gang = groupName
                    break
                end
            end
            
            return identity.name.." "..identity.name2, gang, Passport
        end
    end
    return "Indigente", "", 0
end

function Enemy.getLevel()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local stats = vRP.Query("hud/get_stats", {user_id = Passport})
        if #stats > 0 then
            return stats[1].xp_total
        else
            vRP.Execute("hud/insert_stats", {user_id = Passport, xp_total = 0, kills = 0, level = 1})
            return 0
        end
    end
    return 0
end

function Enemy.totalPlayers()
    return GetNumPlayerIndices()
end

function Enemy.getAvatar()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local identity = vRP.Identity(Passport)
        if identity then
            -- TriggerClientEvent("hud:avatar", source, "https://i.imgur.com/"..identity.avatar..".png")
        end
    end
end

RegisterServerEvent("hud:addXP")
AddEventHandler("hud:addXP", function(xp)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local stats = vRP.Query("hud/get_stats", {user_id = Passport})
        local currentXP = 0
        local currentKills = 0
        
        if #stats > 0 then
            currentXP = stats[1].xp_total
            currentKills = stats[1].kills
        end
        
        local newXP = currentXP + xp
        local newKills = currentKills + 1
        
        local level = 1
        local baseXP = 100
        local fator = 2.0
        local xpAcumulado = 0
        
        while true do
            local xpParaLevel = math.floor(baseXP * (level ^ fator))
            if newXP < xpAcumulado + xpParaLevel or level >= 200 then
                break
            end
            xpAcumulado = xpAcumulado + xpParaLevel
            level = level + 1
        end
        
        if #stats > 0 then
            vRP.Execute("hud/update_stats", {
                user_id = Passport,
                xp_total = newXP,
                kills = newKills,
                level = level
            })
        else
            vRP.Execute("hud/insert_stats", {
                user_id = Passport,
                xp_total = newXP,
                kills = newKills,
                level = level
            })
        end
        
        TriggerClientEvent("hud:updateXP", source, newXP)
    end
end)

RegisterServerEvent("hud:updateGang")
AddEventHandler("hud:updateGang", function(newGang)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        TriggerClientEvent("hud:updateGang", source, newGang)
    end
end)

RegisterServerEvent("Kill")
AddEventHandler("Kill", function(victimName, xp)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        TriggerEvent("hud:addXP", source, xp)
        
        local identity = vRP.Identity(Passport)
        if identity then
            TriggerClientEvent("Kill", source, victimName, xp)
        end
    end
end)

RegisterServerEvent("Kill2")
AddEventHandler("Kill2", function(victimId)
    local source = source
    local killerPassport = vRP.Passport(source)
    local victimPassport = vRP.Passport(victimId)
    
    if killerPassport and victimPassport then
        local killerIdentity = vRP.Identity(killerPassport)
        local victimIdentity = vRP.Identity(victimPassport)
        
        if killerIdentity and victimIdentity then
            TriggerClientEvent("Kill2", -1, 
                killerIdentity.name.." "..killerIdentity.name2,
                victimIdentity.name.." "..victimIdentity.name2,
                killerPassport,
                victimPassport
            )
        end
    end
end)

AddEventHandler("playerJoining", function()
    local source = source
    Citizen.SetTimeout(5000, function()
        TriggerClientEvent("hud:getInfos", source)
    end)
end)