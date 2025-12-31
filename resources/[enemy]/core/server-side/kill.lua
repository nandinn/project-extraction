-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Enemy = {}
Tunnel.bindInterface("killfeed",Enemy)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DATABASE
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS killfeed_stats (
            user_id INTEGER PRIMARY KEY,
            kills INTEGER DEFAULT 0,
            deaths INTEGER DEFAULT 0,
            xp_total INTEGER DEFAULT 0,
            last_kill TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PREPARES
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("killfeed/get_stats","SELECT * FROM killfeed_stats WHERE user_id = @user_id")
vRP.Prepare("killfeed/insert_stats","INSERT INTO killfeed_stats (user_id, kills, deaths, xp_total) VALUES (@user_id, @kills, @deaths, @xp_total)")
vRP.Prepare("killfeed/update_kills","UPDATE killfeed_stats SET kills = kills + 1, xp_total = xp_total + @xp, last_kill = CURRENT_TIMESTAMP WHERE user_id = @user_id")
vRP.Prepare("killfeed/update_deaths","UPDATE killfeed_stats SET deaths = deaths + 1 WHERE user_id = @user_id")
vRP.Prepare("killfeed/leaderboard","SELECT user_id, kills, deaths, xp_total FROM killfeed_stats ORDER BY kills DESC LIMIT 10")
vRP.Prepare("killfeed/reset_stats","DELETE FROM killfeed_stats WHERE user_id = @user_id")

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
local webhookKillfeed = "https://discord.com/api/webhooks/SEU_WEBHOOK_AQUI"

function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local killCooldown = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- KILL SYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("killfeed:registerKill")
AddEventHandler("killfeed:registerKill", function(killerId, victimId, xpGained)
    local source = source
    local killerPassport = vRP.Passport(source)
    local victimPassport = vRP.Passport(victimId)
    
    if not killerPassport or not victimPassport then
        return
    end

    -- Anti-cheat
    if killerPassport == victimPassport then
        return
    end

    if killCooldown[killerPassport] then
        return
    end

    if xpGained < 100 or xpGained > 150 then
        return
    end

    killCooldown[killerPassport] = 5

    local killerIdentity = vRP.Identity(killerPassport)
    local victimIdentity = vRP.Identity(victimPassport)

    if killerIdentity and victimIdentity then
        local killerName = killerIdentity.name.." "..killerIdentity.name2
        local victimName = victimIdentity.name.." "..victimIdentity.name2

        -- Atualizar stats do killer
        local killerStats = vRP.Query("killfeed/get_stats", { user_id = killerPassport })
        if #killerStats > 0 then
            vRP.Execute("killfeed/update_kills", { user_id = killerPassport, xp = xpGained })
        else
            vRP.Execute("killfeed/insert_stats", { user_id = killerPassport, kills = 1, deaths = 0, xp_total = xpGained })
        end

        -- Atualizar stats da vítima
        local victimStats = vRP.Query("killfeed/get_stats", { user_id = victimPassport })
        if #victimStats > 0 then
            vRP.Execute("killfeed/update_deaths", { user_id = victimPassport })
        else
            vRP.Execute("killfeed/insert_stats", { user_id = victimPassport, kills = 0, deaths = 1, xp_total = 0 })
        end

        -- Enviar killfeed
        TriggerClientEvent("killfeed:showKill", -1, victimName, xpGained)

        -- Logs
        SendWebhookMessage(webhookKillfeed, "```prolog\n[KILL]: "..killerPassport.." "..killerName.." matou "..victimPassport.." "..victimName.."\n[XP]: "..xpGained..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
        
        print("[KILLFEED] "..killerName.." → "..victimName.." (+"..xpGained.." XP)")
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GET PLAYER STATS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.getPlayerStats()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local stats = vRP.Query("killfeed/get_stats", { user_id = Passport })
        if #stats > 0 then
            local kd = 0.0
            if stats[1].deaths > 0 then
                kd = stats[1].kills / stats[1].deaths
            elseif stats[1].kills > 0 then
                kd = stats[1].kills
            end
            
            return {
                kills = stats[1].kills,
                deaths = stats[1].deaths,
                kd = math.floor(kd * 100) / 100,
                xp_total = stats[1].xp_total
            }
        else
            return { kills = 0, deaths = 0, kd = 0.0, xp_total = 0 }
        end
    end
    return nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- GET LEADERBOARD
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.getLeaderboard()
    local source = source
    local leaderboard = vRP.Query("killfeed/leaderboard")
    local formatted = {}
    
    for i, data in ipairs(leaderboard) do
        local identity = vRP.Identity(data.user_id)
        if identity then
            local kd = 0.0
            if data.deaths > 0 then
                kd = data.kills / data.deaths
            elseif data.kills > 0 then
                kd = data.kills
            end
            
            table.insert(formatted, {
                position = i,
                name = identity.name.." "..identity.name2,
                kills = data.kills,
                deaths = data.deaths,
                kd = math.floor(kd * 100) / 100,
                xp = data.xp_total
            })
        end
    end
    
    return formatted
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- RESET STATS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.resetStats()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        vRP.Execute("killfeed/reset_stats", { user_id = Passport })
        SendWebhookMessage(webhookKillfeed, "```prolog\n[RESET STATS]: "..Passport..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
        return true
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMMANDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kills", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport then
        local stats = Enemy.getPlayerStats(source)
        if stats then
            TriggerClientEvent("Notify", source, "azul", 
                "<b>ESTATÍSTICAS PVP</b><br>"..
                "Kills: <b>"..stats.kills.."</b><br>"..
                "Deaths: <b>"..stats.deaths.."</b><br>"..
                "K/D Ratio: <b>"..stats.kd.."</b><br>"..
                "XP Total: <b>"..stats.xp_total.."</b>", 
            10000)
        end
    end
end)

RegisterCommand("killtop", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport then
        local leaderboard = Enemy.getLeaderboard(source)
        if #leaderboard > 0 then
            local message = "<b>🏆 TOP 10 KILLS 🏆</b><br>"
            for k, v in ipairs(leaderboard) do
                message = message..v.position.."º "..v.name.." - "..v.kills.." kills (K/D: "..v.kd..")<br>"
            end
            TriggerClientEvent("Notify", source, "amarelo", message, 15000)
        else
            TriggerClientEvent("Notify", source, "amarelo", "Nenhum dado no leaderboard.", 5000)
        end
    end
end)

RegisterCommand("resetkills", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport then
        if Enemy.resetStats(source) then
            TriggerClientEvent("Notify", source, "verde", "Estatísticas de PVP resetadas.", 5000)
        end
    end
end)

RegisterCommand("testkill", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        local testName = "PlayerTest"
        local testXP = math.random(100, 150)
        TriggerClientEvent("killfeed:showKill", -1, testName, testXP)
        TriggerClientEvent("Notify", source, "verde", "Killfeed de teste enviado.", 5000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COOLDOWN CLEANER
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        for k,v in pairs(killCooldown) do
            if v > 0 then
                killCooldown[k] = v - 1
            else
                killCooldown[k] = nil
            end
        end
        Wait(1000)
    end
end)

print("[KILLFEED] Sistema carregado com sucesso!")