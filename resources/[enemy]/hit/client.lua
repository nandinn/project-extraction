e-----------------------------------------------------------------------------------------------------------------------------------------
-- EXIT - HIT DAMAGE | CLIENT - VERSÃO SEM ERRO
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

local Exit_HIT = {}
Tunnel.bindInterface("hit", Exit_HIT)

local hitEnabled = true
local entityHealths = {}
local lastDamageTime = {}

-- Comando para ativar/desativar hitmarker
RegisterCommand("hit", function()
    hitEnabled = not hitEnabled
    local message = hitEnabled and "Hitmarker ativado" or "Hitmarker desativado"
    TriggerEvent("Notify", "verde", message, 5000)
end, false)

-- Evento para mostrar o dano na tela
RegisterNetEvent("hitmaker")
AddEventHandler("hitmaker", function(damage, coords, isHeadshot)
    if not hitEnabled then return end

    local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(coords.x, coords.y, coords.z + 0.5)
    if onScreen then
        SendNUIMessage({
            action = "hit",
            mouseX = screenX,
            mouseY = screenY,
            damage = damage,
            headshot = isHeadshot
        })
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DETECÇÃO DE DANO COM SUAS ARMAS
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("gameEventTriggered", function(eventName, eventData)
    if not hitEnabled then return end
    
    if eventName == "CEventNetworkEntityDamage" then
        local victim = eventData[1]
        local attacker = eventData[2]
        local weaponHash = eventData[3]
        local damageComponent = eventData[5]
        
        if attacker == PlayerPedId() and victim ~= attacker then
            if not DoesEntityExist(victim) then return end

            -- ✅ Evita hit em veículos, objetos e NPCs (só mostra em players)
            if not IsPedAPlayer(victim) then
                return
            end
            
            local currentTime = GetGameTimer()
            local victimId = victim
            
            -- Anti-spam
            if lastDamageTime[victimId] and (currentTime - lastDamageTime[victimId]) < 50 then
                return
            end
            
            local currentHealth = GetEntityHealth(victim)
            local maxHealth = GetEntityMaxHealth(victim)
            
            -- 🔥 CORREÇÃO: Ajusta para base que usa 100 como morto
            local currentRealHealth = math.max(0, currentHealth - 100)
            
            -- Inicializa vida da entidade
            if not entityHealths[victimId] then 
                entityHealths[victimId] = currentRealHealth
            end
            
            local previousRealHealth = entityHealths[victimId]
            
            -- Calcula o dano real baseado na vida ajustada
            local realDamage = math.max(0, previousRealHealth - currentRealHealth)
            
            -- Dano baseado na arma se não conseguir pegar o real
            local damage = realDamage
            if damage <= 0 then
                -- FUZIS - Dano alto
                if weaponHash == GetHashKey("WEAPON_SPECIALCARBINE") or -- G36
                   weaponHash == GetHashKey("WEAPON_SPECIALCARBINE_MK2") or -- G36 MK2
                   weaponHash == GetHashKey("WEAPON_FNFAL") or -- PARAFAL
                   weaponHash == GetHashKey("WEAPON_ASSAULTRIFLE_MK2") or -- AK 74
                   weaponHash == GetHashKey("WEAPON_CARBINERIFLE") or -- M4A1
                   weaponHash == GetHashKey("WEAPON_CARBINERIFLE_MK2") or -- M4A4
                   weaponHash == GetHashKey("WEAPON_COMPACTRIFLE") or -- AK COMPACT
                   weaponHash == GetHashKey("WEAPON_BULLPUPRIFLE") or -- QBZ
                   -- Armas customizadas
                   weaponHash == GetHashKey("WEAPON_PL_G3_PAPELAO") or
                   weaponHash == GetHashKey("WEAPON_PL_G3_TOXIC_WHIITE") or
                   weaponHash == GetHashKey("WEAPON_PL_PENHASHOP_G3_ANIME") or
                   weaponHash == GetHashKey("PL_PENHASHOP_G3_WOLF") or
                   weaponHash == GetHashKey("WEAPON_PL_G3_DE_AGUA") or
                   weaponHash == GetHashKey("WEAPON_PL_G3_MK2_TOXIC") or
                   weaponHash == GetHashKey("EO_G36_02") or
                   weaponHash == GetHashKey("WEAPON_ONI") or
                   weaponHash == GetHashKey("WEAPON_G3HELLFIRE") or
                   weaponHash == GetHashKey("WEAPON_PL_G3_LEVELUP_G") or
                   weaponHash == GetHashKey("WEAPON_PL_PENHASHOP_G3_NATAL") or
                   weaponHash == GetHashKey("WEAPON_PL_PENHASHOP_G3_CAVEIRA") or
                   weaponHash == GetHashKey("WEAPON_PL_PENHASHOP_M4_FADE") or
                   weaponHash == GetHashKey("EO_G36_01") or
                   weaponHash == GetHashKey("PL_G3_GAME") or
                   weaponHash == GetHashKey("WEAPON_PL_AK_AGUA") or
                   weaponHash == GetHashKey("PL_AK_CRAFT") or
                   weaponHash == GetHashKey("PL_AK_GAME") or
                   weaponHash == GetHashKey("WEAPON_PL_AK_MK2_PUDDIN_PASCOA") or
                   weaponHash == GetHashKey("WEAPON_PL_AK_MK2_WOLF") or
                   weaponHash == GetHashKey("WEAPON_PL_AK_TOXIC_V3") or
                   weaponHash == GetHashKey("WEAPON_PL_AK_UNI") or
                   weaponHash == GetHashKey("WEAPON_PL_M4_ANIME") or
                   weaponHash == GetHashKey("PL_M4_GAME") then
                    damage = 45
                
                -- SUBS - Dano médio
                elseif weaponHash == GetHashKey("WEAPON_SMG_MK2") or -- EVO
                       weaponHash == GetHashKey("WEAPON_ASSAULTSMG") or -- MTAR
                       weaponHash == GetHashKey("WEAPON_VERAOMTAR") then -- MTAR VERÃO
                    damage = 35
                
                -- PISTOLAS - Dano baixo/médio
                elseif weaponHash == GetHashKey("WEAPON_APPISTOL") or -- GLOCK RAJADA
                       weaponHash == GetHashKey("WEAPON_PISTOL_MK2") or -- FIVE FN
                       weaponHash == GetHashKey("WEAPON_COMBATPISTOL") or -- GLOCK
                       weaponHash == GetHashKey("WEAPON_RAIJIN") or -- AP WHITE FIRE
                       weaponHash == GetHashKey("WEAPON_GLOCK_RAJADA_ANIME") or
                       weaponHash == GetHashKey("WEAPON_GLOCK_RAJADA_GRAFITE") then
                    damage = 30
                else
                    damage = 25 -- Padrão
                end
            end
            
            if damage > 0 then
                local coords = GetEntityCoords(victim)
                
                -- Detecção de headshot
                local isHeadshot = false
                if damageComponent and damageComponent == 0 then
                    isHeadshot = true
                elseif HasEntityBeenDamagedByAnyPed(victim) then
                    local boneHit = GetPedLastDamageBone(victim)
                    if boneHit == 31086 then
                        isHeadshot = true
                    end
                end
                
                -- 🔥 HEADSHOT QUE MATA = 100 DE DANO
                if isHeadshot and currentHealth <= 100 then
                    damage = 100
                else
                    -- Para todos os outros casos, usa o dano real ou fixo da arma
                    if realDamage > 0 then
                        damage = realDamage
                    end
                    -- Se for headshot mas não matou, e não tem dano real, multiplica o dano fixo
                    if isHeadshot and realDamage <= 0 then
                        damage = math.floor(damage * 1.5)
                    end
                end
                
                TriggerServerEvent("hit:showDamage", damage, coords, isHeadshot)
                
                entityHealths[victimId] = currentRealHealth
                lastDamageTime[victimId] = currentTime
                
                if currentHealth <= 100 then
                    entityHealths[victimId] = nil
                    lastDamageTime[victimId] = nil
                end
            end
        end
    end
end)

-- Limpeza automática
CreateThread(function()
    while true do
        Wait(10000)
        
        for entityId, _ in pairs(entityHealths) do
            if not DoesEntityExist(entityId) or GetEntityHealth(entityId) <= 100 then
                entityHealths[entityId] = nil
                lastDamageTime[entityId] = nil
            end
        end
    end
end)