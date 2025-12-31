local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

CreativeSkins = {}
Tunnel.bindInterface("skins",CreativeSkins)

Citizen.CreateThread(function()
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS player_skins (
            user_id INTEGER,
            skin_name VARCHAR(100),
            category VARCHAR(50),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY(user_id, skin_name)
        )
    ]])
    
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS player_components (
            user_id INTEGER,
            component_name VARCHAR(100),
            base_weapon VARCHAR(100),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY(user_id, component_name)
        )
    ]])
end)

vRP.Prepare("skins/get_player_skins","SELECT skin_name FROM player_skins WHERE user_id = @user_id")
vRP.Prepare("skins/insert_skin","INSERT INTO player_skins (user_id, skin_name, category) VALUES (@user_id, @skin_name, @category)")
vRP.Prepare("skins/get_player_components","SELECT component_name FROM player_components WHERE user_id = @user_id")
vRP.Prepare("skins/insert_component","INSERT INTO player_components (user_id, component_name, base_weapon) VALUES (@user_id, @component_name, @base_weapon)")

function CreativeSkins.getSkins()
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then return {} end
    
    local playerSkins = vRP.Query("skins/get_player_skins", {user_id = Passport})
    local playerComponents = vRP.Query("skins/get_player_components", {user_id = Passport})
    
    local availableSkins = {}
    
    for _, skin in pairs(Config.skins) do
        local hasPermission = false
        
        -- DEBUG: Verificar permissões
        if not skin.perm then
            hasPermission = true
        else
            for _, perm in ipairs(skin.perm) do
                if vRP.HasGroup(Passport, perm) then
                    hasPermission = true
                    print("[DEBUG] Player "..Passport.." tem permissão: "..perm.." para skin: "..skin.name)
                    break
                end
            end
        end
        
        local hasSkin = false
        for _, playerSkin in ipairs(playerSkins) do
            if playerSkin.skin_name == skin.name then
                hasSkin = true
                break
            end
        end
        
        -- DEBUG: Log para verificar quais skins estão disponíveis
        if hasPermission or hasSkin then
            print("[DEBUG] Skin disponível: "..skin.name.." - Perm: "..tostring(hasPermission).." - Owned: "..tostring(hasSkin))
            table.insert(availableSkins, {
                name = skin.name,
                rarity = skin.rarity,
                category = skin.category,
                spawn = skin.spawn,
                image = skin.image,
                owned = hasSkin
            })
        end
    end
    
    return {
        skins = availableSkins,
        components = {}
    }
end

function CreativeSkins.equipSkin(skinName)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then return false end
    
    local skinData = nil
    for _, skin in pairs(Config.skins) do
        if skin.name == skinName then
            skinData = skin
            break
        end
    end
    
    if not skinData then return false end
    
    local hasPermission = false
    if not skinData.perm then
        hasPermission = true
    else
        for _, perm in ipairs(skinData.perm) do
            if vRP.HasGroup(Passport, perm) then
                hasPermission = true
                break
            end
        end
    end
    
    if not hasPermission then
        local playerSkins = vRP.Query("skins/get_player_skins", {user_id = Passport})
        local hasSkin = false
        
        for _, playerSkin in ipairs(playerSkins) do
            if playerSkin.skin_name == skinName then
                hasSkin = true
                break
            end
        end
        
        if not hasSkin then
            TriggerClientEvent("Notify", source, "vermelho", "Você não tem permissão para usar esta skin!", 5000)
            return false
        end
    end
    
    if not skinData.perm then
        vRP.Execute("skins/insert_skin", {
            user_id = Passport,
            skin_name = skinName,
            category = skinData.category
        })
    end
    
    local identity = vRP.Identity(Passport)
    if identity then
        print("[CREATIVE-SKINS] "..identity.name.." "..identity.name2.." equipou a skin: "..skinName)
    end
    
    return true
end

function CreativeSkins.equipComponent(componentName)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then return false end
    
    local componentData = nil
    for _, component in pairs(Config.components or {}) do
        if component.name == componentName then
            componentData = component
            break
        end
    end
    
    if not componentData then return false end
    
    local playerComponents = vRP.Query("skins/get_player_components", {user_id = Passport})
    local hasComponent = false
    
    for _, playerComponent in ipairs(playerComponents) do
        if playerComponent.component_name == componentName then
            hasComponent = true
            break
        end
    end
    
    if not hasComponent then
        vRP.Execute("skins/insert_component", {
            user_id = Passport,
            component_name = componentName,
            base_weapon = componentData.base
        })
    end
    
    return true
end

function CreativeSkins.giveSkin(targetId, skinName)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return false
    end
    
    local skinData = nil
    for _, skin in pairs(Config.skins) do
        if skin.name == skinName then
            skinData = skin
            break
        end
    end
    
    if not skinData then
        TriggerClientEvent("Notify", source, "vermelho", "Skin não encontrada.", 5000)
        return false
    end
    
    vRP.Execute("skins/insert_skin", {
        user_id = targetId,
        skin_name = skinName,
        category = skinData.category
    })
    
    local targetSource = vRP.getUserSource({targetId})
    if targetSource then
        TriggerClientEvent("Notify", targetSource, "verde", "Você recebeu a skin: "..skinName, 5000)
    end
    
    TriggerClientEvent("Notify", source, "verde", "Skin "..skinName.." dada para o ID "..targetId, 5000)
    
    return true
end

function CreativeSkins.removeSkin(targetId, skinName)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return false
    end
    
    vRP.Execute("DELETE FROM player_skins WHERE user_id = @user_id AND skin_name = @skin_name", {
        user_id = targetId,
        skin_name = skinName
    })
    
    local targetSource = vRP.getUserSource({targetId})
    if targetSource then
        TriggerClientEvent("Notify", targetSource, "amarelo", "A skin "..skinName.." foi removida.", 5000)
    end
    
    TriggerClientEvent("Notify", source, "verde", "Skin "..skinName.." removida do ID "..targetId, 5000)
    
    return true
end

function CreativeSkins.getPlayerSkins(targetId)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        return {}
    end
    
    local playerSkins = vRP.Query("skins/get_player_skins", {user_id = targetId})
    return playerSkins
end

RegisterCommand("darskin", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    if #args < 2 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /darskin [id] [nome_da_skin]", 5000)
        return
    end
    
    local targetId = tonumber(args[1])
    local skinName = table.concat(args, " ", 2)
    
    if not targetId then
        TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
        return
    end
    
    CreativeSkins.giveSkin(source, targetId, skinName)
end)

RegisterCommand("removerskin", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    if #args < 2 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /removerskin [id] [nome_da_skin]", 5000)
        return
    end
    
    local targetId = tonumber(args[1])
    local skinName = table.concat(args, " ", 2)
    
    if not targetId then
        TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
        return
    end
    
    CreativeSkins.removeSkin(source, targetId, skinName)
end)

RegisterCommand("verskins", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    local targetId = #args > 0 and tonumber(args[1]) or Passport
    
    if not targetId then
        TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
        return
    end
    
    local playerSkins = CreativeSkins.getPlayerSkins(source, targetId)
    
    if #playerSkins > 0 then
        local skinsList = ""
        for i, skin in ipairs(playerSkins) do
            if skinsList ~= "" then
                skinsList = skinsList .. ", "
            end
            skinsList = skinsList .. skin.skin_name
        end
        
        TriggerClientEvent("Notify", source, "default", "Skins do ID "..targetId..": "..skinsList, 10000)
    else
        TriggerClientEvent("Notify", source, "amarelo", "O jogador não possui skins.", 5000)
    end
end)

RegisterCommand("minhasskins", function(source)
    local Passport = vRP.Passport(source)
    
    if not Passport then return end
    
    local playerSkins = CreativeSkins.getPlayerSkins(source, Passport)
    
    if #playerSkins > 0 then
        local skinsList = ""
        for i, skin in ipairs(playerSkins) do
            if skinsList ~= "" then
                skinsList = skinsList .. ", "
            end
            skinsList = skinsList .. skin.skin_name
        end
        
        TriggerClientEvent("Notify", source, "default", "Suas skins: "..skinsList, 10000)
    else
        TriggerClientEvent("Notify", source, "amarelo", "Você não possui skins.", 5000)
    end
end)

RegisterCommand("limparskins", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    local days = tonumber(args[1]) or 30
    vRP.Execute("DELETE FROM player_skins WHERE created_at < DATE_SUB(NOW(), INTERVAL @days DAY)", {days = days})
    TriggerClientEvent("Notify", source, "sucesso", "Skins antigas limpas (mais de "..days.." dias).", 5000)
end)