local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

CreativeDomination = {}
Tunnel.bindInterface("zones",CreativeDomination)

local zonas = {
    ["zona4"] = {
        coords = vector3(-1081.47, -261.28, 38.18),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Life Invader",
        tipo = "vermelha"
    },
    ["zona_verde6"] = {
        coords = vector3(9.08,-668.16,33.45),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Gas",
        tipo = "verde"
    },
    ["zona_verde7"] = {
        coords = vector3(429.45, -981.5, 30.7),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Dp Praca",
        tipo = "vermelha"
    },
    ["zona9"] = {
        coords = vector3(1985.04, 3042.45, 47.06),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Yellow jack",
        tipo = "vermelha"
    },
    ["zona10"] = {
        coords = vector3(323.64, -591.66, 43.29),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Hospital Sul",
        tipo = "vermelha"
    },
    ["zona11"] = {
        coords = vector3(1548.2, 3565.34, 35.1),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Motel",
        tipo = "vermelha"
    },
    ["zona13"] = {
        coords = vector3(-55.37, 342.26, 115.05),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Castelinho",
        tipo = "vermelha"
    },
    ["zona15"] = {
        coords = vector3(-346.98, -769.06, 36.51),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Vermelho",
        tipo = "vermelha"
    },
    ["zona18"] = {
        coords = vector3(976.03,-116.95,74.34),
        radius = 60.0,
        tempoDominar = 150,
        nome = "Mc Sul",
        tipo = "vermelha"
    },
    ["zona19"] = {
        coords = vector3(-1030.85,-1077.87,3.44),
        radius = 100.0,
        tempoDominar = 150,
        nome = "Veneza",
        tipo = "vermelha"
    },
    ["zona20"] = {
        coords = vector3(-104.9,6469.38,31.53),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Banco Paleto",
        tipo = "vermelha"
    },
    ["zona21"] = {
        coords = vector3(692.76,615.62,128.9),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Observatório",
        tipo = "vermelha"
    },
    ["zona22"] = {
        coords = vector3(3549.9,3723.97,37.36),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Nióbio",
        tipo = "vermelha"
    },
    ["zona23"] = {
        coords = vector3(-135.17,-1030.19,27.25),
        radius = 94.0,
        tempoDominar = 150,
        nome = "Construção praça",
        tipo = "vermelha"
    },
    ["zona24"] = {
        coords = vector3(-249.94,-306.4,21.6),
        radius = 94.0,
        tempoDominar = 150,
        nome = "Metro Shopping",
        tipo = "vermelha"
    },
    ["zona25"] = {
        coords = vector3(-456.44, -1702.93, 18.84),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Lixeiro",
        tipo = "vermelha"
    },
    ["zona26"] = {
        coords = vector3(-622.19, -231.0, 38.05),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Joalheria",
        tipo = "vermelha"
    },
    ["zona27"] = {
        coords = vector3(-1108.89, -509.23, 35.08),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Teatro",
        tipo = "vermelha"
    },
    ["zona28"] = {
        coords = vector3(-2243.19, 262.03, 174.61),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Universidade",
        tipo = "vermelha"
    },
    ["zona29"] = {
        coords = vector3(-1507.74, 134.38, 55.65),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Playboy",
        tipo = "vermelha"
    },
    ["zona30"] = {
        coords = vector3(-1802.42, 442.32, 128.5),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Mansão",
        tipo = "vermelha"
    },
    ["zona31"] = {
        coords = vector3(-2962.52, 483.0, 15.7),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Flecca Praia",
        tipo = "vermelha"
    },
    ["zona33"] = {
        coords = vector3(2444.0, 4979.79, 46.81),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Fazenda de Fogo",
        tipo = "vermelha"
    },
    ["zona34"] = {
        coords = vector3(245.07, 224.0, 106.29),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Banco Central",
        tipo = "verde"
    },
    ["zona35"] = {
        coords = vector3(1275.59, -1723.81, 54.63),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Crips",
        tipo = "vermelha"
    },
    ["zona36"] = {
        coords = vector3(104.37, -1292.2, 29.25),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Vanilla",
        tipo = "vermelha"
    },
    ["zona37"] = {
        coords = vector3(2747.95, 1518.26, 24.5),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Estação de Gás",
        tipo = "vermelha"
    },
    ["zona38"] = {
        coords = vector3(2341.89, 2564.29, 46.66),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Acampamento Hippie",
        tipo = "vermelha"
    },
    ["zona40"] = {
        coords = vector3(59.78, 3684.26, 39.83),
        radius = 80.0,
        tempoDominar = 150,
        nome = "MotoClub Norte",
        tipo = "vermelha"
    },
    ["zona41"] = {
        coords = vector3(1462.25, 1117.71, 114.33),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Fazenda",
        tipo = "vermelha"
    },
    ["zona42"] = {
        coords = vector3(183.91, 1163.32, 225.59),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Auditorio",
        tipo = "vermelha"
    },
    ["zona43"] = {
        coords = vector3(-183.41, -1618.39, 33.68),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Groove",
        tipo = "vermelha"
    },
    ["zona44"] = {
        coords = vector3(102.97, -1939.12, 20.79),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Ballas",
        tipo = "vermelha"
    },
    ["zona45"] = {
        coords = vector3(984.08, 2294.09, 49.57),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Rebel",
        tipo = "vermelha"
    },
    ["zona46"] = {
        coords = vector3(2519.44, -384.13, 93.13),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Prefeitura",
        tipo = "vermelha"
    },
    ["zona47"] = {
        coords = vector3(-570.01, 5336.56, 70.21),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Madeireira",
        tipo = "vermelha"
    },
    ["zona48"] = {
        coords = vector3(-446.57, 6012.91, 31.71),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Delegacia Paleto",
        tipo = "vermelha"
    },
    ["zona_verde1"] = {
        coords = vector3(-93.15, 6215.33, 31.02),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Galinheiro",
        tipo = "verde"                                                     
    },
    ["zona50"] = {
        coords = vector3(-3018.18, 85.38, 11.61),
        radius = 80.0,
        tempoDominar = 10,
        nome = "Resort",
        tipo = "vermelha"
    },
    ["zona51"] = {
        coords = vector3(5165.85,-5147.4,2.53),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Lixão Perico",
        tipo = "vermelha"
    },
    ["zona52"] = {
        coords = vector3(5015.48,-5758.49,16.28),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Casa Perico",
        tipo = "vermelha"
    },
    ["zona_verde3"] = {
        coords = vector3(3128.99,-4132.6,4.06),
        radius = 30.0,
        tempoDominar = 150,
        nome = "Plataforma 1",
        tipo = "verde"
    },
    ["zona_verde4"] = {
        coords = vector3(2369.98,-4132.7,4.06),
        radius = 30.0,
        tempoDominar = 150,
        nome = "Plataforma 2",
        tipo = "verde"
    },
    ["zona55"] = {
        coords = vector3(956.34,-204.68,72.2),
        radius = 30.0,
        tempoDominar = 150,
        nome = "Motel",
        tipo = "vermelha"
    },
    ["zona56"] = {
        coords = vector3(-956.04,-2996.54,13.93),
        radius = 80.0,
        tempoDominar = 150,
        nome = "Aeroporto",
        tipo = "vermelha"
    },
}

local zonasStatus = {}
local playersInZone = {}
local zoneTimers = {}
local dominationRewards = {
    ["vermelha"] = { xp = 100, score = 50 },
    ["verde"] = { xp = 200, score = 100 }
}

Citizen.CreateThread(function()
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS player_dominations (
            user_id INTEGER PRIMARY KEY,
            dominations INTEGER DEFAULT 0,
            domination_score INTEGER DEFAULT 0,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS gang_dominations (
            gang_name VARCHAR(50) PRIMARY KEY,
            zones_controlled INTEGER DEFAULT 0,
            total_score INTEGER DEFAULT 0,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    for zonaId, zona in pairs(zonas) do
        zonasStatus[zonaId] = {
            dominada = false,
            gangDominante = "",
            players = {},
            tempoRestante = 0,
            emCooldown = false
        }
    end
end)

vRP.Prepare("domination/get_player","SELECT * FROM player_dominations WHERE user_id = @user_id")
vRP.Prepare("domination/insert_player","INSERT INTO player_dominations (user_id, dominations, domination_score) VALUES (@user_id, @dominations, @score)")
vRP.Prepare("domination/update_player","UPDATE player_dominations SET dominations = dominations + 1, domination_score = domination_score + @score, updated_at = CURRENT_TIMESTAMP WHERE user_id = @user_id")
vRP.Prepare("domination/get_gang","SELECT * FROM gang_dominations WHERE gang_name = @gang_name")
vRP.Prepare("domination/insert_gang","INSERT INTO gang_dominations (gang_name, zones_controlled, total_score) VALUES (@gang_name, @zones, @score)")
vRP.Prepare("domination/update_gang","UPDATE gang_dominations SET zones_controlled = zones_controlled + 1, total_score = total_score + @score, updated_at = CURRENT_TIMESTAMP WHERE gang_name = @gang_name")

function AddPlayerDomination(Passport, zonaId)
    local zona = zonas[zonaId]
    if not zona then return false end
    
    local reward = dominationRewards[zona.tipo] or dominationRewards["vermelha"]
    
    local playerData = vRP.Query("domination/get_player", {user_id = Passport})
    if #playerData == 0 then
        vRP.Execute("domination/insert_player", {
            user_id = Passport,
            dominations = 1,
            score = reward.score
        })
    else
        vRP.Execute("domination/update_player", {
            user_id = Passport,
            score = reward.score
        })
    end
    
    local source = vRP.Source({Passport})
    if source then
        TriggerEvent("hud:addXP", source, reward.xp)
    end
    
    return true
end

function UpdateGangStats(gangName, zonaId)
    local zona = zonas[zonaId]
    if not zona then return false end
    
    local reward = dominationRewards[zona.tipo] or dominationRewards["vermelha"]
    
    local gangData = vRP.Query("domination/get_gang", {gang_name = gangName})
    if #gangData == 0 then
        vRP.Execute("domination/insert_gang", {
            gang_name = gangName,
            zones = 1,
            score = reward.score
        })
    else
        vRP.Execute("domination/update_gang", {
            gang_name = gangName,
            score = reward.score
        })
    end
    
    return true
end

function CreativeDomination.entrarZona(zonaId)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport or not zonas[zonaId] then return false end
    
    local gangName = ""
    local groups = vRP.Groups()
    for groupName, _ in pairs(groups) do
        if vRP.HasGroup(Passport, groupName) then
            gangName = groupName
            break
        end
    end
    
    if gangName == "" then
        TriggerClientEvent("Notify", source, "vermelho", "Você precisa estar em uma gangue para dominar zonas!", 5000)
        return false
    end
    
    if not playersInZone[zonaId] then
        playersInZone[zonaId] = {}
    end
    
    playersInZone[zonaId][Passport] = {
        source = source,
        gang = gangName
    }
    
    local status = zonasStatus[zonaId]
    if status.emCooldown then
        TriggerClientEvent("Notify", source, "amarelo", "Esta zona está em cooldown! Tempo restante: "..status.tempoRestante.."s", 5000)
        return false
    end
    
    if not zoneTimers[zonaId] and not status.dominada then
        StartDominationTimer(zonaId, gangName)
    elseif status.dominada and status.gangDominante == gangName then
        TriggerClientEvent("Notify", source, "verde", "Sua gangue já domina esta zona!", 5000)
    elseif status.dominada then
        TriggerClientEvent("Notify", source, "vermelho", "Esta zona está dominada por: "..status.gangDominante, 5000)
    end
    
    return true
end

function CreativeDomination.sairZona(zonaId)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport or not playersInZone[zonaId] then return false end
    
    playersInZone[zonaId][Passport] = nil
    
    if zoneTimers[zonaId] then
        CheckZoneDomination(zonaId)
    end
    
    return true
end

function StartDominationTimer(zonaId, gangName)
    local zona = zonas[zonaId]
    if not zona then return end
    
    zoneTimers[zonaId] = {
        gang = gangName,
        startTime = os.time(),
        duration = zona.tempoDominar
    }
    
    for _, playerData in pairs(playersInZone[zonaId] or {}) do
        if playerData.gang == gangName then
            TriggerClientEvent("Notify", playerData.source, "verde", "Iniciando dominação da zona! Tempo: "..zona.tempoDominar.."s", 5000)
        else
            TriggerClientEvent("Notify", playerData.source, "vermelho", gangName.. " está dominando a zona! Impedir em "..zona.tempoDominar.."s", 5000)
        end
    end
    
    Citizen.CreateThread(function()
        local timer = zoneTimers[zonaId]
        while zoneTimers[zonaId] and zoneTimers[zonaId].gang == gangName do
            Citizen.Wait(1000)
            
            local elapsed = os.time() - timer.startTime
            local remaining = timer.duration - elapsed
            
            if remaining <= 0 then
                CompleteDomination(zonaId, gangName)
                break
            end
            
            if remaining % 10 == 0 then
                for _, playerData in pairs(playersInZone[zonaId] or {}) do
                    if playerData.gang == gangName then
                        TriggerClientEvent("Notify", playerData.source, "verde", "Dominação em progresso: "..remaining.."s restantes", 3000)
                    end
                end
            end
        end
    end)
end

function CompleteDomination(zonaId, gangName)
    local zona = zonas[zonaId]
    if not zona then return end
    
    zonasStatus[zonaId] = {
        dominada = true,
        gangDominante = gangName,
        players = playersInZone[zonaId] or {},
        tempoRestante = 300,
        emCooldown = false
    }
    
    for Passport, playerData in pairs(playersInZone[zonaId] or {}) do
        if playerData.gang == gangName then
            AddPlayerDomination(Passport, zonaId)
            TriggerClientEvent("Notify", playerData.source, "sucesso", "Zona dominada! +"..dominationRewards[zona.tipo].xp.." XP", 5000)
        end
    end
    
    UpdateGangStats(gangName, zonaId)
    
    TriggerClientEvent("gangzone:updateBlip", -1, zonaId, false, 0, gangName)
    TriggerClientEvent("chatMessage", -1, "^4[DOMINAÇÃO]^0", {255, 255, 255}, "A zona ^2"..zona.nome.."^0 foi dominada por ^1"..gangName.."^0!")
    
    StartCooldown(zonaId)
    
    zoneTimers[zonaId] = nil
end

function CheckZoneDomination(zonaId)
    if not zoneTimers[zonaId] then return end
    
    local gangName = zoneTimers[zonaId].gang
    local gangPlayers = 0
    local enemyPlayers = 0
    
    for _, playerData in pairs(playersInZone[zonaId] or {}) do
        if playerData.gang == gangName then
            gangPlayers = gangPlayers + 1
        else
            enemyPlayers = enemyPlayers + 1
        end
    end
    
    if gangPlayers == 0 then
        CancelDomination(zonaId, gangName)
    end
    
    if enemyPlayers > 0 then
        for _, playerData in pairs(playersInZone[zonaId] or {}) do
            if playerData.gang == gangName then
                TriggerClientEvent("Notify", playerData.source, "amarelo", "Inimigos na zona! Dominação em risco.", 3000)
            end
        end
    end
end

function CancelDomination(zonaId, gangName)
    zoneTimers[zonaId] = nil
    
    for _, playerData in pairs(playersInZone[zonaId] or {}) do
        TriggerClientEvent("Notify", playerData.source, "vermelho", "Dominação cancelada!", 5000)
    end
    
    TriggerClientEvent("gangzone:updateBlip", -1, zonaId, false, 0, "")
end

function StartCooldown(zonaId)
    local zona = zonas[zonaId]
    if not zona then return end
    
    zonasStatus[zonaId].emCooldown = true
    zonasStatus[zonaId].tempoRestante = 300
    
    TriggerClientEvent("gangzone:setCooldown", -1, zonaId, true)
    TriggerClientEvent("gangzone:updateBlip", -1, zonaId, true, 300, "")
    
    Citizen.CreateThread(function()
        local cooldownTime = 300
        while cooldownTime > 0 do
            Citizen.Wait(1000)
            cooldownTime = cooldownTime - 1
            zonasStatus[zonaId].tempoRestante = cooldownTime
            
            if cooldownTime % 30 == 0 then
                TriggerClientEvent("gangzone:updateBlipCooldown", -1, zonaId, cooldownTime)
            end
        end
        
        zonasStatus[zonaId] = {
            dominada = false,
            gangDominante = "",
            players = playersInZone[zonaId] or {},
            tempoRestante = 0,
            emCooldown = false
        }
        
        TriggerClientEvent("gangzone:setCooldown", -1, zonaId, false)
        TriggerClientEvent("gangzone:updateBlip", -1, zonaId, false, 0, "")
        
        for _, playerData in pairs(playersInZone[zonaId] or {}) do
            TriggerClientEvent("Notify", playerData.source, "verde", "Zona liberada para dominação!", 5000)
        end
    end)
end

function CreativeDomination.getZoneStatus(zonaId)
    return zonasStatus[zonaId] or {}
end

function CreativeDomination.getZones()
    return zonas
end

RegisterCommand("zonas", function(source)
    local Passport = vRP.Passport(source)
    if not Passport then return end
    
    local message = "^4=== STATUS DAS ZONAS ===^0\n"
    for zonaId, status in pairs(zonasStatus) do
        local zona = zonas[zonaId]
        if zona then
            local statusText = status.dominada and "^1Dominada por "..status.gangDominante.."^0" or "^2Livre^0"
            if status.emCooldown then
                statusText = "^3Cooldown ("..status.tempoRestante.."s)^0"
            end
            message = message.."^4"..zona.nome.."^0: "..statusText.."\n"
        end
    end
    
    TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, message)
end)

RegisterCommand("resetzone", function(source, args)
    local Passport = vRP.Passport(source)
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", 5000)
        return
    end
    
    if #args < 1 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /resetzone [zona_id]", 5000)
        return
    end
    
    local zonaId = args[1]
    if not zonas[zonaId] then
        TriggerClientEvent("Notify", source, "negado", "Zona não encontrada.", 5000)
        return
    end
    
    zonasStatus[zonaId] = {
        dominada = false,
        gangDominante = "",
        players = {},
        tempoRestante = 0,
        emCooldown = false
    }
    
    zoneTimers[zonaId] = nil
    TriggerClientEvent("gangzone:updateBlip", -1, zonaId, false, 0, "")
    TriggerClientEvent("Notify", source, "sucesso", "Zona "..zonaId.." resetada.", 5000)
end)