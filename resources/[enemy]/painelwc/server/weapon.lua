local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

CreativeWeapon = {}
Tunnel.bindInterface("painelwc", CreativeWeapon)

-- Tabela de armas do shared.lua
local armas2 = {
    { id = 1,  name = "G36",       image = "weapons/g36c.png",   category = "Fuzil", spawn = "weapon_specialcarbine",        level = "1" },
    { id = 2,  name = "G36 MK2",   image = "weapons/g3mk2.png",  category = "Fuzil", spawn = "weapon_specialcarbine_mk2",    level = "1" },
    { id = 3,  name = "AK COMPACT",image = "weapons/akcompact.png",category = "Fuzil",spawn = "WEAPON_COMPACTRIFLE",         level = "20" },
    { id = 4,  name = "AK 74",     image = "weapons/ak74.png",   category = "Fuzil", spawn = "weapon_assaultrifle_mk2",      level = "30" },
    { id = 5,  name = "M4A1",      image = "weapons/m4a1.png",   category = "Fuzil", spawn = "weapon_carbinerifle",          level = "30" },
    { id = 6,  name = "M4A4",      image = "weapons/m4a4.png",   category = "Fuzil", spawn = "weapon_carbinerifle_mk2",      level = "35" },
    { id = 7,  name = "MTAR",      image = "weapons/mtar.png",   category = "Sub",   spawn = "weapon_assaultsmg",           level = "1" },
    { id = 8,  name = "TEC-9",     image = "weapons/tec.png",    category = "Sub",   spawn = "weapon_machinepistol",        level = "1" },
    { id = 9,  name = "EVO",       image = "weapons/evo.png",    category = "Sub",   spawn = "weapon_smg_mk2",              level = "30" },
    { id = 10, name = "FIVE FN",   image = "weapons/five.png",   category = "Pistola", spawn = "weapon_pistol_mk2",        level = "1" },
    { id = 11, name = "GLOCK",     image = "weapons/glock.png",  category = "Pistola", spawn = "weapon_combatpistol",      level = "1" },
    { id = 12, name = "GLOCK RAJADA",  image = "weapons/glockrajada.png",category = "Pistola", spawn = "weapon_appistol", level = "10" }
}

-- Zonas de armas do shared.lua
local zonasArmas = {
    { coords = vector3(1369.9, -578.45, 74.37),   radius = 200.0 },
    { coords = vector3(1444.54, 6546.84, 15.37),  radius = 300.0 },
    { coords = vector3(-1636.97,-995.7,13.01),    radius = 200.0 },
    { coords = vector3(3056.81, -4715.49, 15.27), radius = 250.0 }
}

-- Criar tabela para armas dos jogadores
Citizen.CreateThread(function()
    vRP._Execute([[
        CREATE TABLE IF NOT EXISTS player_weapons (
            user_id INTEGER PRIMARY KEY,
            fuzil VARCHAR(100) DEFAULT NULL,
            smg VARCHAR(100) DEFAULT NULL,
            pistola VARCHAR(100) DEFAULT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

-- Preparar queries
vRP._Prepare("weapon/get_weapons", "SELECT * FROM player_weapons WHERE user_id = @user_id")
vRP._Prepare("weapon/insert_weapons", "INSERT INTO player_weapons (user_id, fuzil, smg, pistola) VALUES (@user_id, @fuzil, @smg, @pistola)")
vRP._Prepare("weapon/update_fuzil", "UPDATE player_weapons SET fuzil = @weapon, updated_at = CURRENT_TIMESTAMP WHERE user_id = @user_id")
vRP._Prepare("weapon/update_smg", "UPDATE player_weapons SET smg = @weapon, updated_at = CURRENT_TIMESTAMP WHERE user_id = @user_id")
vRP._Prepare("weapon/update_pistola", "UPDATE player_weapons SET pistola = @weapon, updated_at = CURRENT_TIMESTAMP WHERE user_id = @user_id")

-- Função para fornecer a tabela de armas
function CreativeWeapon.setTable()
    return armas2
end

-- Função para verificar se está em zona de armas
function CreativeWeapon.isInWeaponZone()
    local source = source
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    
    for _, zona in ipairs(zonasArmas) do
        local dist = #(coords - zona.coords)
        if dist <= zona.radius then
            return true
        end
    end
    
    return false
end

-- Função para obter o nível do jogador (SEMPRE retorna pelo menos nível 1)
function CreativeWeapon.getPlayerLevel()
    local source = source
    local user_id = vRP.Passport(source)  -- CORREÇÃO: removi as chaves {}
    
    if user_id then
        -- Tentar buscar XP da tabela hud_stats
        local success, stats = pcall(function()
            return vRP.Query("hud/get_stats", {user_id = user_id})
        end)
        
        local currentXP = 0
        
        if success and stats and #stats > 0 and stats[1].xp_total then
            currentXP = stats[1].xp_total
        end
        
        -- Se não tiver XP ou tabela não existir, retorna nível 1
        if currentXP <= 0 then
            return 1
        end
        
        -- Calcular nível baseado no XP
        local level = 1
        local baseXP = 100
        local fator = 2.0
        local xpAcumulado = 0
        
        while true do
            local xpParaLevel = math.floor(baseXP * (level ^ fator))
            if currentXP < xpAcumulado + xpParaLevel or level >= 200 then
                break
            end
            xpAcumulado = xpAcumulado + xpParaLevel
            level = level + 1
        end
        
        return math.max(1, level)  -- Garante que nunca seja menor que 1
    end
    
    return 1  -- Retorna nível 1 como padrão
end

-- Função para verificar se pode usar a arma (CORRIGIDA)
function CreativeWeapon.canUseWeapon(weaponLevel)
    local source = source
    local user_id = vRP.Passport(source)  -- CORREÇÃO: removi as chaves {}
    
    if user_id then
        -- Verificar permissões especiais primeiro
        if weaponLevel == "VIP" then
            return vRP.HasGroup(user_id, "VIP")
        elseif weaponLevel == "BOOSTER" then
            return vRP.HasGroup(user_id, "Booster")
        else
            -- Para níveis numéricos
            local playerLevel = CreativeWeapon.getPlayerLevel()
            local requiredLevel = tonumber(weaponLevel) or 0
            
            -- Se o jogador não tem nível suficiente, retorna nível atual
            if playerLevel < requiredLevel then
                TriggerClientEvent("Notify", source, "negado", "Nível necessário: "..requiredLevel.." | Seu nível: "..playerLevel, 5000)
                return false
            end
            
            return true
        end
    end
    
    return false
end

-- Função para salvar arma no slot (CORRIGIDA)
function CreativeWeapon.saveWeapon(categoria, arma)
    local source = source
    local user_id = vRP.Passport(source)  -- CORREÇÃO: removi as chaves {}
    
    if user_id then
        -- Verificar se o jogador já tem registro
        local weapons = vRP.Query("weapon/get_weapons", {user_id = user_id})  -- CORREÇÃO: user_id em vez de Passport
        
        if #weapons == 0 then
            -- Criar registro inicial
            local initialData = {user_id = user_id, fuzil = nil, smg = nil, pistola = nil}
            if categoria == "Fuzil" then
                initialData.fuzil = arma
            elseif categoria == "Sub" then
                initialData.smg = arma
            elseif categoria == "Pistola" then
                initialData.pistola = arma
            end
            
            vRP.Execute("weapon/insert_weapons", initialData)
        else
            -- Atualizar slot específico
            if categoria == "Fuzil" then
                vRP.Execute("weapon/update_fuzil", {user_id = user_id, weapon = arma})
            elseif categoria == "Sub" then
                vRP.Execute("weapon/update_smg", {user_id = user_id, weapon = arma})
            elseif categoria == "Pistola" then
                vRP.Execute("weapon/update_pistola", {user_id = user_id, weapon = arma})
            end
        end
        return true
    end
    
    return false
end

-- Função para carregar armas do jogador (CORRIGIDA)
function CreativeWeapon.loadWeapons()
    local source = source
    local user_id = vRP.Passport(source)  -- CORREÇÃO: removi as chaves {}
    
    if user_id then
        local weapons = vRP.Query("weapon/get_weapons", {user_id = user_id})  -- CORREÇÃO: user_id em vez de Passport
        
        if #weapons > 0 then
            TriggerClientEvent("weapon:loadWeapons", source, weapons[1])
            return weapons[1]
        else
            -- Criar registro vazio
            vRP.Execute("weapon/insert_weapons", {
                user_id = user_id,
                fuzil = nil,
                smg = nil,
                pistola = nil
            })
            local emptyWeapons = {fuzil = nil, smg = nil, pistola = nil}
            TriggerClientEvent("weapon:loadWeapons", source, emptyWeapons)
            return emptyWeapons
        end
    end
    return nil
end

-- Evento quando jogador spawna (CORRIGIDO)
AddEventHandler("vRP:playerSpawn", function(user_id, source, first_spawn)
    if first_spawn then
        Citizen.Wait(5000)
        CreativeWeapon.loadWeapons()
    end
end)