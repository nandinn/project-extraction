local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

Enemy = {}
Tunnel.bindInterface("ffa",Enemy)
vCLIENT = Tunnel.getInterface("ffa")

local webhookFFA = ""

function SendWebhookMessage(webhook,message)
	if webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

Citizen.CreateThread(function()
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS ffa_stats (
            user_id INTEGER PRIMARY KEY,
            kills INTEGER DEFAULT 0,
            deaths INTEGER DEFAULT 0,
            kd_ratio DECIMAL(5,2) DEFAULT 0.0,
            matches INTEGER DEFAULT 0,
            total_time INTEGER DEFAULT 0,
            last_match TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

vRP.Prepare("ffa/get_stats","SELECT * FROM ffa_stats WHERE user_id = @user_id")
vRP.Prepare("ffa/insert_stats","INSERT INTO ffa_stats (user_id, kills, deaths, kd_ratio, matches, total_time) VALUES (@user_id, @kills, @deaths, @kd_ratio, @matches, @total_time)")
vRP.Prepare("ffa/update_stats","UPDATE ffa_stats SET kills = kills + @kills, deaths = deaths + @deaths, kd_ratio = @kd_ratio, matches = matches + 1, total_time = total_time + @total_time, last_match = CURRENT_TIMESTAMP WHERE user_id = @user_id")
vRP.Prepare("ffa/leaderboard","SELECT user_id, kills, deaths, kd_ratio FROM ffa_stats ORDER BY kills DESC LIMIT 10")
vRP.Prepare("ffa/reset_stats","DELETE FROM ffa_stats WHERE user_id = @user_id")

local playersInFFA = {}
local ffaWeapons = {}
local ffaStartTime = {}

-- CONFIGURAÇÃO DA ARMA DO FFA
local FFAConfig = {
    weapon = "weapon_specialcarbine", -- ARMA QUE SERÁ USADA NO FFA
    ammo = 250
}

RegisterServerEvent("ffa:toggle")
AddEventHandler("ffa:toggle", function()
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then return end

    if playersInFFA[Passport] then
        LeaveFFA(source, Passport)
    else
        EnterFFA(source, Passport)
    end
end)

function EnterFFA(source, Passport)
    -- SALVAR ARMAS ATUAIS
    TriggerClientEvent("ffa:requestWeapons", source)
    
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    
    playersInFFA[Passport] = {
        source = source,
        oldPos = {x = coords.x, y = coords.y, z = coords.z},
        startTime = os.time()
    }
    
    -- MUDAR PARA BUCKET DO FFA
    SetPlayerRoutingBucket(source, 2025)
    
    -- INICIAR FFA NO CLIENT
    TriggerClientEvent("ffa:startFFA", source)
    
    local identity = vRP.Identity(Passport)
    if identity then
        SendWebhookMessage(webhookFFA, "```prolog\n[FFA ENTER]: "..Passport.." "..identity.name.." "..identity.name2..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
    end
    
    TriggerClientEvent("Notify", source, "verde", "Você entrou no FFA! Arma: "..FFAConfig.weapon, 5000)
    print("[FFA] Player "..Passport.." entrou no FFA com arma: "..FFAConfig.weapon)
end

function LeaveFFA(source, Passport)
    local playerData = playersInFFA[Passport]
    if not playerData then return end
    
    local timeInFFA = os.time() - playerData.startTime
    
    local restoreData = {
        oldWeapons = ffaWeapons[Passport],
        oldPos = playerData.oldPos
    }
    
    TriggerClientEvent("ffa:restorePlayer", source, restoreData)
    SetPlayerRoutingBucket(source, 0)
    
    playersInFFA[Passport] = nil
    ffaWeapons[Passport] = nil
    
    UpdatePlayerStats(Passport, 0, 0, timeInFFA)
    
    local identity = vRP.Identity(Passport)
    if identity then
        SendWebhookMessage(webhookFFA, "```prolog\n[FFA LEAVE]: "..Passport.." "..identity.name.." "..identity.name2.."\n[TIME]: "..timeInFFA.." segundos"..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
    end
    
    TriggerClientEvent("Notify", source, "amarelo", "Você saiu do FFA.", 5000)
    print("[FFA] Player "..Passport.." saiu do FFA")
end

RegisterServerEvent("ffa:sendWeapons")
AddEventHandler("ffa:sendWeapons", function(weapons)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        ffaWeapons[Passport] = weapons
        print("[FFA] Armas salvas para player "..Passport..": "..json.encode(weapons))
    end
end)

RegisterServerEvent("ffa:playerDied")
AddEventHandler("ffa:playerDied", function(killerId)
    local source = source
    local Passport = vRP.Passport(source)
    local killerPassport = vRP.Passport(killerId)
    
    if Passport and playersInFFA[Passport] then
        UpdatePlayerStats(Passport, 0, 1, 0)
        
        if killerPassport and killerPassport ~= Passport and playersInFFA[killerPassport] then
            UpdatePlayerStats(killerPassport, 1, 0, 0)
            
            local victimIdentity = vRP.Identity(Passport)
            local killerIdentity = vRP.Identity(killerPassport)
            
            if victimIdentity and killerIdentity then
                SendWebhookMessage(webhookFFA, "```prolog\n[FFA KILL]: "..killerPassport.." "..killerIdentity.name.." matou "..Passport.." "..victimIdentity.name..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
            end
        end
        
        TriggerClientEvent("ffa:handleDeath", source)
    end
end)

function UpdatePlayerStats(Passport, kills, deaths, time)
    local stats = vRP.Query("ffa/get_stats", {user_id = Passport})
    
    if #stats > 0 then
        local currentKills = stats[1].kills + kills
        local currentDeaths = stats[1].deaths + deaths
        local kd = currentDeaths > 0 and (currentKills / currentDeaths) or currentKills
        
        vRP.Execute("ffa/update_stats", {
            user_id = Passport,
            kills = kills,
            deaths = deaths,
            kd_ratio = kd,
            total_time = time
        })
    else
        local kd = deaths > 0 and (kills / deaths) or kills
        
        vRP.Execute("ffa/insert_stats", {
            user_id = Passport,
            kills = kills,
            deaths = deaths,
            kd_ratio = kd,
            matches = 1,
            total_time = time
        })
    end
end

function Enemy.getPlayerStats()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local stats = vRP.Query("ffa/get_stats", {user_id = Passport})
        if #stats > 0 then
            return {
                kills = stats[1].kills,
                deaths = stats[1].deaths,
                kd_ratio = math.floor(stats[1].kd_ratio * 100) / 100,
                matches = stats[1].matches,
                total_time = stats[1].total_time
            }
        else
            return {kills = 0, deaths = 0, kd_ratio = 0.0, matches = 0, total_time = 0}
        end
    end
    return nil
end

function Enemy.getLeaderboard()
    local source = source
    local leaderboard = vRP.Query("ffa/leaderboard")
    local formatted = {}
    
    for i, data in ipairs(leaderboard) do
        local identity = vRP.Identity(data.user_id)
        if identity then
            table.insert(formatted, {
                position = i,
                name = identity.name.." "..identity.name2,
                kills = data.kills,
                deaths = data.deaths,
                kd_ratio = math.floor(data.kd_ratio * 100) / 100
            })
        end
    end
    
    return formatted
end

RegisterServerEvent("ffa:openStats")
AddEventHandler("ffa:openStats", function()
    local source = source
    local stats = Enemy.getPlayerStats(source)
    
    if stats then
        TriggerClientEvent("ffa:openStats", source, stats)
    end
end)

RegisterServerEvent("ffa:openRanking")
AddEventHandler("ffa:openRanking", function()
    local source = source
    local ranking = Enemy.getLeaderboard(source)
    
    if ranking then
        TriggerClientEvent("ffa:openRanking", source, ranking)
    end
end)

RegisterCommand("ffastats", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport then
        TriggerEvent("ffa:openStats", source)
    end
end)

RegisterCommand("ffatop", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport then
        TriggerEvent("ffa:openRanking", source)
    end
end)

RegisterCommand("ffaadmin", function(source, args, rawCommand)
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        if args[1] == "kick" and args[2] then
            local targetPassport = parseInt(args[2])
            if playersInFFA[targetPassport] then
                local targetSource = playersInFFA[targetPassport].source
                LeaveFFA(targetSource, targetPassport)
                TriggerClientEvent("Notify", source, "verde", "Jogador removido do FFA.", 5000)
            end
        elseif args[1] == "count" then
            local count = 0
            for _ in pairs(playersInFFA) do count = count + 1 end
            TriggerClientEvent("Notify", source, "azul", "Jogadores no FFA: "..count, 5000)
        end
    end
end)

AddEventHandler("Disconnect", function(Passport)
    if playersInFFA[Passport] then
        local source = playersInFFA[Passport].source
        LeaveFFA(source, Passport)
    end
end)

Citizen.CreateThread(function()
    while true do
        for passport, data in pairs(playersInFFA) do
            local timeInFFA = os.time() - data.startTime
            if timeInFFA > 7200 then
                LeaveFFA(data.source, passport)
                TriggerClientEvent("Notify", data.source, "vermelho", "Você foi removido do FFA por tempo excessivo.", 5000)
            end
        end
        
        Citizen.Wait(60000)
    end
end)