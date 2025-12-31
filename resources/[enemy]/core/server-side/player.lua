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
Tunnel.bindInterface("player",Enemy)
vCLIENT = Tunnel.getInterface("player")
vSKINSHOP = Tunnel.getInterface("skinshop")
vKEYBOARD = Tunnel.getInterface("keyboard")

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
local webhookPlayer = "https://discord.com/api/webhooks/SEU_WEBHOOK_AQUI"

function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECK ROUPAS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.checkRoupas(ped)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        -- Verifica se o jogador pode trocar de roupa (não está em serviço policial, etc)
        if vRP.HasService(Passport, "Police") or vRP.HasService(Passport, "Paramedic") then
            TriggerClientEvent("Notify", source, "vermelho", "Você não pode trocar de roupa em serviço.", 5000)
            return false
        end
        
        -- Verifica se está em uma área permitida para trocar roupa
        local coords = GetEntityCoords(GetPlayerPed(source))
        -- Adicione verificações de coordenadas específicas se necessário
        
        return true
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CARRY PLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
local playerCarry = {}

function Enemy.CarryPlayer()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        if vRP.HasService(Passport, "Paramedic") or vRP.HasService(Passport, "Police") or vRP.HasGroup(Passport, "Admin", 1) then
            if not vRP.InsideVehicle(source) then
                if playerCarry[Passport] then
                    -- Parar de carregar
                    TriggerClientEvent("player:playerCarry", playerCarry[Passport], source, "stop")
                    TriggerClientEvent("player:Commands", playerCarry[Passport], false)
                    playerCarry[Passport] = nil
                    
                    SendWebhookMessage(webhookPlayer, "```prolog\n[STOP CARRY]: "..Passport.." parou de carregar"..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                else
                    -- Começar a carregar
                    local ClosestPed = vRPC.ClosestPed(source, 2)
                    if ClosestPed then
                        local TargetPassport = vRP.Passport(ClosestPed)
                        if TargetPassport then
                            playerCarry[Passport] = ClosestPed
                            
                            TriggerClientEvent("player:playerCarry", ClosestPed, source, "carry")
                            TriggerClientEvent("player:Commands", ClosestPed, true)
                            
                            SendWebhookMessage(webhookPlayer, "```prolog\n[START CARRY]: "..Passport.." carregando "..TargetPassport..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                        end
                    else
                        TriggerClientEvent("Notify", source, "vermelho", "Nenhuma pessoa próxima.", 5000)
                    end
                end
            else
                TriggerClientEvent("Notify", source, "vermelho", "Não pode carregar dentro do veículo.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "vermelho", "Você não tem permissão para isso.", 5000)
        end
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ROPE CARRY
-----------------------------------------------------------------------------------------------------------------------------------------
local ropeCarry = {}

function Enemy.ropeCarry()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        if vRP.HasService(Passport, "Police") or vRP.HasGroup(Passport, "Admin", 1) then
            if not vRP.InsideVehicle(source) then
                if ropeCarry[Passport] then
                    -- Parar arrastar com corda
                    TriggerClientEvent("player:ropeCarry", ropeCarry[Passport], source)
                    ropeCarry[Passport] = nil
                    
                    SendWebhookMessage(webhookPlayer, "```prolog\n[STOP ROPE]: "..Passport.." parou de arrastar"..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                else
                    -- Começar a arrastar com corda
                    local ClosestPed = vRPC.ClosestPed(source, 2)
                    if ClosestPed then
                        local TargetPassport = vRP.Passport(ClosestPed)
                        if TargetPassport then
                            ropeCarry[Passport] = ClosestPed
                            
                            TriggerClientEvent("player:ropeCarry", ClosestPed, source)
                            
                            SendWebhookMessage(webhookPlayer, "```prolog\n[START ROPE]: "..Passport.." arrastando "..TargetPassport..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                        end
                    else
                        TriggerClientEvent("Notify", source, "vermelho", "Nenhuma pessoa próxima.", 5000)
                    end
                end
            else
                TriggerClientEvent("Notify", source, "vermelho", "Não pode arrastar dentro do veículo.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "vermelho", "Você não tem permissão para isso.", 5000)
        end
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- HANDCUFF SYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
local handcuffedPlayers = {}

function Enemy.toggleHandcuff()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        if vRP.HasService(Passport, "Police") or vRP.HasGroup(Passport, "Admin", 1) then
            local ClosestPed = vRPC.ClosestPed(source, 2)
            if ClosestPed then
                local TargetPassport = vRP.Passport(ClosestPed)
                if TargetPassport then
                    if handcuffedPlayers[TargetPassport] then
                        -- Remover algemas
                        handcuffedPlayers[TargetPassport] = nil
                        TriggerClientEvent("player:Handcuff", ClosestPed, false)
                        TriggerClientEvent("Notify", source, "verde", "Algemas removidas.", 5000)
                        TriggerClientEvent("Notify", ClosestPed, "verde", "Algemas removidas.", 5000)
                        
                        SendWebhookMessage(webhookPlayer, "```prolog\n[REMOVE CUFFS]: "..Passport.." removeu algemas de "..TargetPassport..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                    else
                        -- Colocar algemas
                        handcuffedPlayers[TargetPassport] = true
                        TriggerClientEvent("player:Handcuff", ClosestPed, true)
                        TriggerClientEvent("Notify", source, "verde", "Algemas aplicadas.", 5000)
                        TriggerClientEvent("Notify", ClosestPed, "vermelho", "Você foi algemado.", 5000)
                        
                        SendWebhookMessage(webhookPlayer, "```prolog\n[APPLY CUFFS]: "..Passport.." algemou "..TargetPassport..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                    end
                end
            else
                TriggerClientEvent("Notify", source, "vermelho", "Nenhuma pessoa próxima.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "vermelho", "Você não tem permissão para isso.", 5000)
        end
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECK HANDCUFF STATUS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.isHandcuffed()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        return handcuffedPlayers[Passport] or false
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHICLE FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.putInVehicle()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        if vRP.HasService(Passport, "Police") or vRP.HasGroup(Passport, "Admin", 1) then
            local ClosestPed = vRPC.ClosestPed(source, 2)
            if ClosestPed then
                local Vehicle, Network = vRPC.VehicleList(source, 5)
                if Vehicle then
                    TriggerClientEvent("player:putInVehicle", ClosestPed, Network)
                    
                    local TargetPassport = vRP.Passport(ClosestPed)
                    if TargetPassport then
                        SendWebhookMessage(webhookPlayer, "```prolog\n[PUT IN VEHICLE]: "..Passport.." colocou "..TargetPassport.." no veículo"..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                    end
                else
                    TriggerClientEvent("Notify", source, "vermelho", "Nenhum veículo próximo.", 5000)
                end
            else
                TriggerClientEvent("Notify", source, "vermelho", "Nenhuma pessoa próxima.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "vermelho", "Você não tem permissão para isso.", 5000)
        end
    end
end

function Enemy.removeFromVehicle()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        if vRP.HasService(Passport, "Police") or vRP.HasGroup(Passport, "Admin", 1) then
            local ClosestPed = vRPC.ClosestPed(source, 2)
            if ClosestPed then
                TriggerClientEvent("player:removeFromVehicle", ClosestPed)
                
                local TargetPassport = vRP.Passport(ClosestPed)
                if TargetPassport then
                    SendWebhookMessage(webhookPlayer, "```prolog\n[REMOVE FROM VEHICLE]: "..Passport.." removeu "..TargetPassport.." do veículo"..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                end
            else
                TriggerClientEvent("Notify", source, "vermelho", "Nenhuma pessoa próxima.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "vermelho", "Você não tem permissão para isso.", 5000)
        end
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ENERGETICO SYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
local energeticoCooldown = {}

function Enemy.useEnergetico()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        -- Verificar cooldown
        if energeticoCooldown[Passport] and os.time() < energeticoCooldown[Passport] then
            local remaining = energeticoCooldown[Passport] - os.time()
            TriggerClientEvent("Notify", source, "vermelho", "Aguarde "..remaining.." segundos para usar novamente.", 5000)
            return false
        end
        
        -- Verificar se tem o item
        if vRP.ConsultItem(Passport, "energetico", 1) then
            if vRP.TakeItem(Passport, "energetico", 1) then
                -- Aplicar efeito
                TriggerClientEvent("player:energeticoEffect", source)
                
                -- Cooldown de 30 segundos
                energeticoCooldown[Passport] = os.time() + 30
                
                TriggerClientEvent("Notify", source, "verde", "Energético consumido. Efeito ativo por 15 segundos.", 5000)
                return true
            end
        else
            TriggerClientEvent("Notify", source, "vermelho", "Você não possui um energético.", 5000)
            return false
        end
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN CLOTHES
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.applyAdminClothes(clothesData)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        TriggerClientEvent("adminClothesPlayer", source, clothesData)
        return true
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- TROLL FUNCTIONS (APENAS ADMIN)
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.parachuteColors()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        TriggerClientEvent("player:parachuteColors", source)
        return true
    end
    return false
end

function Enemy.makeFly()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        TriggerClientEvent("player:makeFly", source)
        return true
    end
    return false
end

function Enemy.neyMar(target)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        if target then
            TriggerClientEvent("player:neyMar", target)
        else
            TriggerClientEvent("player:neyMar", source)
        end
        return true
    end
    return false
end

function Enemy.explodirPessoa(target)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        if target then
            local targetSource = vRP.Source(target)
            if targetSource then
                local coords = GetEntityCoords(GetPlayerPed(targetSource))
                TriggerClientEvent("player:explodirPessoa", -1, coords.x, coords.y, coords.z)
            end
        end
        return true
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEAPON COLOR SYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.applyWeaponColor(weaponColor)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        -- Verificar se tem o item necessário para mudar cor
        if vRP.ConsultItem(Passport, "spray", 1) then
            if vRP.TakeItem(Passport, "spray", 1) then
                TriggerClientEvent("player:applyWeaponColor", source, weaponColor)
                TriggerClientEvent("Notify", source, "verde", "Cor da arma aplicada.", 5000)
                return true
            end
        else
            TriggerClientEvent("Notify", source, "vermelho", "Você precisa de um spray de tinta.", 5000)
            return false
        end
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- FPS BOOST
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.toggleFPS()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        TriggerClientEvent("player:toggleFPS", source)
        return true
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- SYNC VEHICLE FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:syncHood")
AddEventHandler("player:syncHood", function(Network, Action)
    TriggerClientEvent("player:syncHoodOptions", -1, Network, Action)
end)

RegisterServerEvent("player:syncTrunk")
AddEventHandler("player:syncTrunk", function(Network, Action)
    TriggerClientEvent("player:syncDoorsOptions", -1, Network, Action)
end)

RegisterServerEvent("player:syncWindows")
AddEventHandler("player:syncWindows", function(Network, Action)
    TriggerClientEvent("player:syncWindows", -1, Network, Action)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SEAT SYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.changeSeat(seatIndex)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        TriggerClientEvent("player:seatPlayer", source, seatIndex)
        return true
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CASTIGO SYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
local castigoPlayers = {}

function Enemy.setCastigo(status)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        castigoPlayers[Passport] = status
        TriggerClientEvent("player:Castigo", source, status)
        return true
    end
    return false
end

function Enemy.isCastigado()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        return castigoPlayers[Passport] or false
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMMANDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("carry", function(source, args, rawCommand)
    Enemy.CarryPlayer(source)
end)

RegisterCommand("rope", function(source, args, rawCommand)
    Enemy.ropeCarry(source)
end)

RegisterCommand("cuff", function(source, args, rawCommand)
    Enemy.toggleHandcuff(source)
end)

RegisterCommand("putinveh", function(source, args, rawCommand)
    Enemy.putInVehicle(source)
end)

RegisterCommand("removeveh", function(source, args, rawCommand)
    Enemy.removeFromVehicle(source)
end)

RegisterCommand("energetico", function(source, args, rawCommand)
    Enemy.useEnergetico(source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport)
    -- Limpar dados do jogador ao desconectar
    if playerCarry[Passport] then
        local targetSource = playerCarry[Passport]
        TriggerClientEvent("player:playerCarry", targetSource, nil, "stop")
        playerCarry[Passport] = nil
    end
    
    if ropeCarry[Passport] then
        local targetSource = ropeCarry[Passport]
        TriggerClientEvent("player:ropeCarry", targetSource, nil)
        ropeCarry[Passport] = nil
    end
    
    handcuffedPlayers[Passport] = nil
    castigoPlayers[Passport] = nil
    energeticoCooldown[Passport] = nil
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEANUP THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        -- Limpar cooldowns expirados
        for passport, cooldown in pairs(energeticoCooldown) do
            if os.time() > cooldown then
                energeticoCooldown[passport] = nil
            end
        end
        
        Citizen.Wait(60000) -- Verificar a cada minuto
    end
end)

