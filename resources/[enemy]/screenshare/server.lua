local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

CreativeTelagem = {}
Tunnel.bindInterface("telagem",CreativeTelagem)

local playersInTelagem = {}
local telagemCooldowns = {}
local JSON_FILE = "telagem_data.json"

function LoadTelagemData()
    local file = LoadResourceFile(GetCurrentResourceName(), JSON_FILE)
    if file then
        playersInTelagem = json.decode(file) or {}
        
        local currentTime = os.time()
        local changed = false
        
        for targetPassport, data in pairs(playersInTelagem) do
            local elapsed = currentTime - data.startTime
            if elapsed >= data.duration then
                playersInTelagem[targetPassport] = nil
                changed = true
            end
        end
        
        if changed then
            SaveTelagemData()
        end
        
        print("[TELAGEM] Dados carregados: " .. CountPlayersInTelagem() .. " jogadores em telagem")
    else
        print("[TELAGEM] Arquivo de dados não encontrado, criando novo...")
        SaveTelagemData()
    end
end


function SaveTelagemData()
    SaveResourceFile(GetCurrentResourceName(), JSON_FILE, json.encode(playersInTelagem), -1)
end

function CountPlayersInTelagem()
    local count = 0
    for _ in pairs(playersInTelagem) do
        count = count + 1
    end
    return count
end

Citizen.CreateThread(function()
    Wait(5000) 
    LoadTelagemData()
    

    for targetPassport, data in pairs(playersInTelagem) do
        local targetSource = vRP.Source({targetPassport})
        if targetSource then
            local elapsed = os.time() - data.startTime
            local remaining = math.max(0, data.duration - elapsed)
            
            if remaining > 0 then
                TriggerClientEvent("telagem:toggleTelagem", targetSource, true, remaining)
                print("[TELAGEM] Telagem restaurada para "..targetPassport.." - "..remaining.."s restantes")
            else
                playersInTelagem[targetPassport] = nil
            end
        end
    end
    
    SaveTelagemData()
end)

function CreativeTelagem.toggleTelagem(targetId, tempoLimite)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return false
    end
    
    local targetPassport = targetId
    local targetSource = vRP.Source({targetPassport})
    
    if not targetSource then
        TriggerClientEvent("Notify", source, "vermelho", "Jogador não encontrado ou offline.", 5000)
        return false
    end
    
    if playersInTelagem[targetPassport] then
        playersInTelagem[targetPassport] = nil
        SaveTelagemData()
        
        TriggerClientEvent("telagem:toggleTelagem", targetSource, false, 0)
        TriggerClientEvent("Notify", targetSource, "verde", "Telagem removida por um administrador.", 5000)
        TriggerClientEvent("Notify", source, "verde", "Telagem removida do ID "..targetPassport, 5000)
        
        print("[TELAGEM] Admin "..Passport.." removeu telagem do jogador "..targetPassport)
    else
        if telagemCooldowns[targetPassport] and os.time() < telagemCooldowns[targetPassport] then
            TriggerClientEvent("Notify", source, "vermelho", "Este jogador está em cooldown de telagem.", 5000)
            return false
        end
        
        local tempo = tempoLimite or 300
        playersInTelagem[targetPassport] = {
            admin = Passport,
            startTime = os.time(),
            duration = tempo,
            targetSource = targetSource
        }
        
        telagemCooldowns[targetPassport] = os.time() + 60
        SaveTelagemData()
        
        TriggerClientEvent("telagem:toggleTelagem", targetSource, true, tempo)
        TriggerClientEvent("Notify", source, "verde", "Telagem aplicada no ID "..targetPassport.. " por "..tempo.." segundos", 5000)
        
        local adminIdentity = vRP.Identity(Passport)
        local targetIdentity = vRP.Identity(targetPassport)
        
        if adminIdentity and targetIdentity then
            print("[TELAGEM] Admin "..adminIdentity.name.." "..adminIdentity.name2.." colocou "..targetIdentity.name.." "..targetIdentity.name2.." em telagem por "..tempo.." segundos")
        end
    end
    
    return true
end

function CreativeTelagem.getTelagemStatus(targetId)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        return {}
    end
    
    local targetPassport = targetId
    local telagemData = playersInTelagem[targetPassport]
    
    if telagemData then
        local elapsed = os.time() - telagemData.startTime
        local remaining = math.max(0, telagemData.duration - elapsed)
        
        return {
            inTelagem = true,
            timeLeft = remaining,
            adminId = telagemData.admin
        }
    end
    
    return {
        inTelagem = false,
        timeLeft = 0,
        adminId = 0
    }
end

function CreativeTelagem.autoRemoveTelagem()
    local source = source
    local Passport = vRP.Passport(source)
    
    if playersInTelagem[Passport] then
        playersInTelagem[Passport] = nil
        SaveTelagemData()
        TriggerClientEvent("Notify", source, "amarelo", "Telagem removida automaticamente.", 5000)
    end
end

RegisterCommand("telagem", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    local Keyboard = exports["keyboard"]:keyDouble("ID do jogador", "Tempo (segundos)")
    if not Keyboard then return end
    
    local targetId = tonumber(Keyboard[1])
    local tempo = tonumber(Keyboard[2]) or 300
    
    if not targetId then
        TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
        return
    end
    
    if tempo < 30 or tempo > 1800 then
        TriggerClientEvent("Notify", source, "negado", "Tempo deve ser entre 30 e 1800 segundos.", 5000)
        return
    end
    
    CreativeTelagem.toggleTelagem(source, targetId, tempo)
end)

RegisterCommand("telagems", function(source)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    local count = 0
    local lista = ""
    
    for targetPassport, data in pairs(playersInTelagem) do
        local elapsed = os.time() - data.startTime
        local remaining = math.max(0, data.duration - elapsed)
        local minutos = math.floor(remaining / 60)
        local segundos = math.floor(remaining % 60)
        
        local targetIdentity = vRP.Identity(targetPassport)
        local targetName = targetIdentity and targetIdentity.name.." "..targetIdentity.name2 or "Desconhecido"
        
        if lista ~= "" then
            lista = lista .. "\n"
        end
        lista = lista .. "ID "..targetPassport.." - "..targetName.." - "..minutos.."m "..segundos.."s"
        count = count + 1
    end
    
    if count > 0 then
        TriggerClientEvent("Notify", source, "default", "Jogadores em telagem ("..count.."):\n"..lista, 10000)
    else
        TriggerClientEvent("Notify", source, "amarelo", "Nenhum jogador em telagem.", 5000)
    end
end)

RegisterCommand("telagememergencia", function(source)
    local Passport = vRP.Passport(source)
    
    if not Passport then return end
    
    if playersInTelagem[Passport] then
        playersInTelagem[Passport] = nil
        SaveTelagemData()
        TriggerClientEvent("telagem:toggleTelagem", source, false, 0)
        TriggerClientEvent("Notify", source, "verde", "Telagem removida por comando de emergência!", 5000)
        
        local identity = vRP.Identity(Passport)
        if identity then
            print("[TELAGEM] EMERGÊNCIA - Telagem removida para "..identity.name.." "..identity.name2)
        end
    else
        TriggerClientEvent("Notify", source, "amarelo", "Você não está em telagem.", 5000)
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        
        local currentTime = os.time()
        local changed = false
        
        for targetPassport, data in pairs(playersInTelagem) do
            local elapsed = currentTime - data.startTime
            
            if elapsed >= data.duration then
                if data.targetSource then
                    TriggerClientEvent("telagem:toggleTelagem", data.targetSource, false, 0)
                    TriggerClientEvent("Notify", data.targetSource, "verde", "Tempo de telagem expirado!", 5000)
                end
                
                playersInTelagem[targetPassport] = nil
                changed = true
                
                local targetIdentity = vRP.Identity(targetPassport)
                if targetIdentity then
                    print("[TELAGEM] Telagem expirada para "..targetIdentity.name.." "..targetIdentity.name2)
                end
            end
        end
        
        if changed then
            SaveTelagemData()
        end
        
        for targetPassport, cooldownTime in pairs(telagemCooldowns) do
            if currentTime >= cooldownTime then
                telagemCooldowns[targetPassport] = nil
            end
        end
    end
end)

AddEventHandler("vRP:playerSpawn", function(Passport, source, first_spawn)
    if first_spawn and playersInTelagem[Passport] then
        local data = playersInTelagem[Passport]
        local elapsed = os.time() - data.startTime
        local remaining = math.max(0, data.duration - elapsed)
        
        if remaining > 0 then
            Citizen.Wait(5000) 
            TriggerClientEvent("telagem:toggleTelagem", source, true, remaining)
            TriggerClientEvent("Notify", source, "amarelo", "Você ainda está em telagem! Tempo restante: "..remaining.."s", 5000)
            print("[TELAGEM] Telagem restaurada para "..Passport.." ao entrar no servidor")
        else
            playersInTelagem[Passport] = nil
            SaveTelagemData()
        end
    end
end)

AddEventHandler("vRP:playerLeave", function(Passport, source)
    if playersInTelagem[Passport] then
        print("[TELAGEM] Jogador "..Passport.." saiu do servidor enquanto estava em telagem")
    end
end)