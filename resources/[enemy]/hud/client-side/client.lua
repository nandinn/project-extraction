-----------------------------------------------------------------------------------------------------------------------------------------
-- Hud
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vClient = {}
Tunnel.bindInterface("hud",vClient)
vSERVER = Tunnel.getInterface("hud")

---
local baseXP = 100
local fator = 2.0
local maxLevel = 200
local xpBase = 0
local totalPlayers = 0
local abates = 0
local active = false
local hudInitialized = false

local hotbar = {
    { id = 1, icon = nil },
    { id = 2, icon = nil },
    { id = 3, icon = nil },
    { id = 4, icon = "knife.png" },
}

local categoriaParaSlot = {
    Fuzil = 1,
    Sub = 2,
    Pistola = 3,
    Faca = 4
}

-- Sistema de controle de arma equipada
local armaAtualEquipada = {
    categoria = nil,
    slot = nil,
    arma = nil
}

function getXPToNextLevel(level)
    return math.floor(baseXP * (level ^ fator))
end

function getLevelFromXP(totalXP)
    local level = 1
    local xpAcumulado = 0

    if not totalXP then
        totalXP = 0
    end

    while true do
        local xpParaLevel = getXPToNextLevel(level)
        if totalXP < xpAcumulado + xpParaLevel or level >= maxLevel then
            break
        end
        xpAcumulado = xpAcumulado + xpParaLevel
        level = level + 1
    end

    local xpAtual = totalXP - xpAcumulado
    local xpProximo = getXPToNextLevel(level)
    local xpFalta = xpProximo - xpAtual

    return level, xpAtual, xpProximo, xpFalta
end
--

local nome = ""
local gang = ""
local id = 1

-- Função para inicializar a HUD
function InitializeHUD()
    if hudInitialized then return end
    
    local success, nome2, gang2, id2 = pcall(function()
        return vSERVER.getInf()
    end)
    
    if success and nome2 and gang2 and id2 then
        nome = nome2
        gang = gang2
        id = id2
        
        -- Obter XP e players
        xpBase = vSERVER.getLevel() or 0
        totalPlayers = vSERVER.totalPlayers() or 0
        
        CreateThread(function()
            Wait(500)
            SendNUIMessage({ action = "setVisible", data = true })
            active = true
            hudInitialized = true

            SendNUIMessage({
                action = "setHotbar",
                data = hotbar
            })

            -- Carregar avatar
            vSERVER.getAvatar()

            -- Loop principal da HUD
            while true do 
                local ped = PlayerPedId()
                local health = GetEntityHealth(ped)
                local healthPercent = math.floor(((health - 100) / 100) * 100)
                healthPercent = math.max(0, math.min(healthPercent, 100))
                
                SendNUIMessage({ action = "health", data = healthPercent })
                SendNUIMessage({ action = "kill", data = abates })

                SendNUIMessage({ action = "setGang", data = gang })
                SendNUIMessage({ action = "setName", data = nome })
                SendNUIMessage({ action = "setId", data = id })
                
                local level, xpAtualNoNivel, xpParaProximo = getLevelFromXP(xpBase)
                SendNUIMessage({ action = "level", data = level })
                SendNUIMessage({ action = "ui:setXp", data = {
                    xp = xpAtualNoNivel,
                    xpMax = xpParaProximo,
                } })

                SendNUIMessage({ action = "players", data = totalPlayers })

                Wait(1000) -- Atualiza a cada segundo (em vez de 0ms para melhor performance)
            end
        end)
        
        print("[HUD] HUD inicializada com sucesso para: "..nome)
    else
        print("[HUD] Falha ao obter informações do jogador, tentando novamente...")
        -- Tentar novamente após 5 segundos
        Citizen.SetTimeout(5000, InitializeHUD)
    end
end

-- Comando para forçar inicialização da HUD
RegisterCommand("hud", function()
    if not hudInitialized then
        print("[HUD] Inicializando HUD via comando...")
        InitializeHUD()
    else
        print("[HUD] HUD já está inicializada")
    end
end)

-- Evento para quando o personagem spawna
RegisterNetEvent("vRP:characterChosen", function()
    print("[HUD] Personagem escolhido, inicializando HUD...")
    Citizen.Wait(3000) -- Esperar 3 segundos após spawn
    InitializeHUD()
end)

-- Evento quando o jogador entra no servidor
AddEventHandler("onClientResourceStart", function(resourceName)
    if GetCurrentResourceName() == resourceName then
        print("[HUD] Recurso iniciado, aguardando personagem...")
        -- Não inicializar imediatamente, esperar pelo evento de spawn
    end
end)

vClient.avatar = function(url)
    SendNUIMessage({ action = "setAvatar", data = url })
end

vClient.getInfos = function()
    xpBase = vSERVER.getLevel() or 0
    totalPlayers = vSERVER.totalPlayers() or 0
end

-- Atualizar informações periodicamente
CreateThread(function()
    while true do
        if hudInitialized then
            local success, nome2, gang2, id2 = pcall(function()
                return vSERVER.getInf()
            end)
            
            if success then
                totalPlayers = vSERVER.totalPlayers() or 0
                if nome2 and gang2 then
                    gang = gang2
                    -- Não atualizar nome e ID a cada minuto, apenas gang e players
                end
            end
        end
        Wait(30000) -- Atualiza a cada 30 segundos
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- Kill
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Kill")
AddEventHandler("Kill", function(name, xp)
    xpBase = xpBase + xp
    abates = abates + 1
    SendNUIMessage({
        action = "kill2",
        data = {
            name = name,
            xp = xp
        }
    })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- Kill 2
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Kill2")
AddEventHandler("Kill2", function(nameattacker, namevictim,idattacker,idvictim)
    SendNUIMessage({
        action = "addKillNotification",
        data = {
            name1 = nameattacker,
            name2 = namevictim,
            id1 = idattacker,
            id2 = idvictim
        }
    })
end)

RegisterNetEvent("survival")
AddEventHandler("survival", function(bool)
    SendNUIMessage({ action = "hover", data = bool })
end)

local contagemAtiva = false
local tempoAtual = 0

RegisterNetEvent("gangzone:mostrarMensagem")
AddEventHandler("gangzone:mostrarMensagem", function(time)
    if time == 0 then
        tempoAtual = 0
    end

    if contagemAtiva then return end

    contagemAtiva = true

    Citizen.CreateThread(function()
        tempoAtual = time
        while tempoAtual > 0 do
            SendNUIMessage({ action = "temp", data = tempoAtual })
            Citizen.Wait(1000)
            tempoAtual = tempoAtual - 1
        end

        SendNUIMessage({ action = "temp", data = 0 })
        contagemAtiva = false
    end)
end)

RegisterNetEvent("hud:updateGang")
AddEventHandler("hud:updateGang", function(newGang)
    gang = newGang
end)

vClient.updateGang = function(newGang)
    gang = newGang
end

-- Inicialização automática com fallback
CreateThread(function()
    -- Esperar um tempo para garantir que o vRP está carregado
    Wait(10000)
    
    if not hudInitialized then
        print("[HUD] Inicialização automática da HUD...")
        InitializeHUD()
    end
end)

RegisterNetEvent("hud:updateXP")
AddEventHandler("hud:updateXP", function(newXP)
    xpBase = newXP
end)

RegisterNetEvent("hud:updateSlotArma")
AddEventHandler("hud:updateSlotArma", function(categoria, arma)
    local slot = categoriaParaSlot[categoria]
    if slot then
        hotbar[slot].icon = arma
        
        armaAtualEquipada = {
            categoria = categoria,
            slot = slot,
            arma = arma
        }
        
        SendNUIMessage({
            action = "setHotbar",
            data = hotbar
        })
    end
end)

-- Função para reinicializar a HUD (útil para debug)
function ReinitializeHUD()
    hudInitialized = false
    active = false
    print("[HUD] Reinicializando HUD...")
    InitializeHUD()
end

-- Comando para debug da HUD
RegisterCommand("huddebug", function()
    print("=== HUD DEBUG ===")
    print("HUD Inicializada: "..tostring(hudInitialized))
    print("HUD Ativa: "..tostring(active))
    print("Nome: "..tostring(nome))
    print("Gang: "..tostring(gang))
    print("ID: "..tostring(id))
    print("XP Base: "..tostring(xpBase))
    print("Total Players: "..tostring(totalPlayers))
end)