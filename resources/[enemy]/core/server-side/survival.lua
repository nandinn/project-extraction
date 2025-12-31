-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Enemy = {}
Tunnel.bindInterface("survival",Enemy)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REVIVE PLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.Revive(Health, Arena)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        -- Atualiza a vida do jogador no servidor
        vRP.UpgradeThirst(Passport, 100)
        vRP.UpgradeHunger(Passport, 100)
        vRP.DowngradeStress(Passport, 100)
        
        return true
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- GET REVIVE TIME
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.GetReviveTime()
    return 5000 -- 5 segundos para reviver
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- REVIVE OTHER PLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("survival:Revive")
AddEventHandler("survival:Revive", function(targetId)
    local source = source
    local Passport = vRP.Passport(source)
    local targetPassport = vRP.Passport(targetId)
    
    if Passport and targetPassport then
        -- Revive o jogador alvo
        vRP.Revive(targetId, 200)
        TriggerClientEvent("survival:Revive", targetId, 200, false)
        
        -- Atualiza necessidades do alvo
        vRP.UpgradeThirst(targetPassport, 100)
        vRP.UpgradeHunger(targetPassport, 100)
        vRP.DowngradeStress(targetPassport, 100)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER DIED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("playerDied")
AddEventHandler("playerDied", function()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        print("[SURVIVAL] Jogador "..Passport.." morreu")
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE FRIENDS LIST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("survival:updateFriends")
AddEventHandler("survival:updateFriends", function(friendsList)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
    end
end)