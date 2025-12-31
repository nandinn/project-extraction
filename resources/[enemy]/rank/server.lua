local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

CreativeRank = {}
Tunnel.bindInterface("rank",CreativeRank)

vRP.Prepare("rank/top_kills","SELECT user_id, kills FROM hud_stats ORDER BY kills DESC LIMIT 10")
vRP.Prepare("rank/get_player_kills","SELECT kills, deaths FROM hud_stats WHERE user_id = @user_id")
vRP.Prepare("rank/top_dominations","SELECT user_id, dominations, domination_score FROM player_dominations ORDER BY dominations DESC LIMIT 10")
vRP.Prepare("rank/get_player_dominations","SELECT dominations, domination_score FROM player_dominations WHERE user_id = @user_id")
vRP.Prepare("rank/top_gangs","SELECT gang_name, zones_controlled, total_score FROM gang_dominations ORDER BY total_score DESC LIMIT 10")

function CreativeRank.TopKills()
    local source = source
    local Passport = vRP.Passport(source)
    local topPlayers = {}
    
    if Passport then
        local result = vRP.Query("rank/top_kills",{})
        
        for i, row in ipairs(result) do
            local identity = vRP.Identity(row.user_id)
            if identity then
                local dominationsData = vRP.Query("rank/get_player_dominations",{user_id = row.user_id})
                local dominations = 0
                local dominationScore = 0
                
                if #dominationsData > 0 then
                    dominations = dominationsData[1].dominations or 0
                    dominationScore = dominationsData[1].domination_score or 0
                end
                
                table.insert(topPlayers, {
                    position = i,
                    name = identity.name.." "..identity.name2,
                    kills = row.kills or 0,
                    deaths = 0,
                    dominations = dominations,
                    score = row.kills + dominationScore
                })
            end
        end
    end
    
    return topPlayers
end

function CreativeRank.TopRankeds()
    local source = source
    local Passport = vRP.Passport(source)
    local topPlayers = {}
    
    if Passport then
        local result = vRP.Query("rank/top_dominations",{})
        
        for i, row in ipairs(result) do
            local identity = vRP.Identity(row.user_id)
            if identity then
                local killsData = vRP.Query("rank/get_player_kills",{user_id = row.user_id})
                local kills = 0
                if #killsData > 0 then
                    kills = killsData[1].kills or 0
                end
                
                table.insert(topPlayers, {
                    position = i,
                    name = identity.name.." "..identity.name2,
                    kills = kills,
                    deaths = 0,
                    dominations = row.dominations or 0,
                    score = row.domination_score or 0
                })
            end
        end
    end
    
    return topPlayers
end

function CreativeRank.TopGangs()
    local source = source
    local Passport = vRP.Passport(source)
    local topGangs = {}
    
    if Passport then
        local result = vRP.Query("rank/top_gangs",{})
        
        for i, row in ipairs(result) do
            table.insert(topGangs, {
                position = i,
                name = row.gang_name,
                zones = row.zones_controlled or 0,
                score = row.total_score or 0
            })
        end
    end
    
    return topGangs
end

function CreativeRank.TopRankeds3()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local killsData = vRP.Query("rank/get_player_kills",{user_id = Passport})
        local dominationsData = vRP.Query("rank/get_player_dominations",{user_id = Passport})
        local identity = vRP.Identity(Passport)
        
        local kills = 0
        local deaths = 0
        local dominations = 0
        local dominationScore = 0
        
        if #killsData > 0 then
            kills = killsData[1].kills or 0
            deaths = killsData[1].deaths or 0
        end
        
        if #dominationsData > 0 then
            dominations = dominationsData[1].dominations or 0
            dominationScore = dominationsData[1].domination_score or 0
        end
        
        if identity then
            return {
                name = identity.name.." "..identity.name2,
                kills = kills,
                deaths = deaths,
                dominations = dominations,
                score = kills + dominationScore
            }
        end
    end
    
    return {
        name = "Jogador",
        kills = 0,
        deaths = 0,
        dominations = 0,
        score = 0
    }
end

function CreativeRank.TopRankeds2()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local killsData = vRP.Query("rank/get_player_kills",{user_id = Passport})
        local dominationsData = vRP.Query("rank/get_player_dominations",{user_id = Passport})
        local identity = vRP.Identity(Passport)
        
        local kills = 0
        local dominations = 0
        local dominationScore = 0
        
        if #killsData > 0 then
            kills = killsData[1].kills or 0
        end
        
        if #dominationsData > 0 then
            dominations = dominationsData[1].dominations or 0
            dominationScore = dominationsData[1].domination_score or 0
        end
        
        if identity then
            return {
                name = identity.name.." "..identity.name2,
                kills = kills,
                deaths = 0,
                dominations = dominations,
                score = dominationScore
            }
        end
    end
    
    return {
        name = "Jogador",
        kills = 0,
        deaths = 0,
        dominations = 0,
        score = 0
    }
end

function CreativeRank.MyGangStats()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local gangName = ""
        local groups = vRP.Groups()
        for groupName, _ in pairs(groups) do
            if vRP.HasGroup(Passport, groupName) then
                gangName = groupName
                break
            end
        end
        
        if gangName ~= "" then
            local gangData = vRP.Query("SELECT * FROM gang_dominations WHERE gang_name = @gang_name", {gang_name = gangName})
            if #gangData > 0 then
                return {
                    gangName = gangName,
                    zonesControlled = gangData[1].zones_controlled or 0,
                    totalScore = gangData[1].total_score or 0
                }
            end
        end
    end
    
    return {
        gangName = "Sem Gangue",
        zonesControlled = 0,
        totalScore = 0
    }
end

RegisterCommand("debugrank", function(source)
    local Passport = vRP.Passport(source)
    
    if Passport then
        local killsData = vRP.Query("rank/get_player_kills",{user_id = Passport})
        local dominationsData = vRP.Query("rank/get_player_dominations",{user_id = Passport})
        
        local kills = #killsData > 0 and killsData[1].kills or 0
        local dominations = #dominationsData > 0 and dominationsData[1].dominations or 0
        local dominationScore = #dominationsData > 0 and dominationsData[1].domination_score or 0
        
        TriggerClientEvent("Notify", source, "debug", 
            "Kills: "..kills.." | Dominações: "..dominations..
            " | Score Dominação: "..dominationScore..
            " | Score Total: "..(kills + dominationScore)
        )
    end
end)