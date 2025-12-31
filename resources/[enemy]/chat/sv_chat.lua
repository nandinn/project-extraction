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
Tunnel.bindInterface("chat",Enemy)
vCLIENT = Tunnel.getInterface("chat")

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
local webhookChat = "https://discord.com/api/webhooks/SEU_WEBHOOK_CHAT"

function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local mutedPlayers = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHAT MESSAGE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("_chat:messageEntered")
AddEventHandler("_chat:messageEntered",function(name,color,message)
	local source = source
	local Passport = vRP.Passport(source)
	
	if not Passport then
		return
	end

	if mutedPlayers[Passport] then
		TriggerClientEvent("Notify",source,"vermelho","Você está mutado.",5000)
		return
	end

	if string.len(message) > 100 then
		return
	end

	local identity = vRP.Identity(Passport)
	if not identity then
		return
	end

	local lowerMessage = string.lower(message)
	local blockList = { 
		"crush","krush","foguete","fogas","north","macaco","ghost","eulen","monster",
		"asgard","skript","redengine","felipemenu","primata","traveco","travesti",
		"veveco","puta","putinha","vagabunda","cadela","prostituta","negro","pretinho",
		"chimpanze","ximpanze","baleia","escurinho","gordo","gordinho","obeso","ztk","plf"
	}

	local subTable = { 
		["u"] = "[u$]", ["s"] = "[s$5]", ["h"] = "[h#]", ["a"] = "[a@4]", 
		["i"] = "[i!1]", ["e"] = "[e3]", ["o"] = "[o0]", ["t"] = "[t7]", 
		["g"] = "[g9]", ["z"] = "[z2]" 
	}

	for _, blockWord in ipairs(blockList) do
		blockWord = string.lower(blockWord)
		for k, v in pairs(subTable) do
			blockWord = string.gsub(blockWord, k, v)
		end
		if string.find(lowerMessage,blockWord) then
			TriggerClientEvent("Notify",source,"vermelho","Mensagem contém palavras proibidas.",5000)
			return
		end
	end

	local loc = ""
	local user_id = Passport
	local playerName = identity.name.." "..identity.name2

	SendWebhookMessage(webhookChat,"```prolog\n[CHAT]: "..user_id.." "..playerName.."\n[MENSAGEM]: "..message..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")

	TriggerClientEvent("chatMessageProximity",-1,source,loc,user_id,playerName,message,color)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMMANDS
-----------------------------------------------------------------------------------------------------------------------------------------
-- Comando para mutar jogador
RegisterCommand("mute",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin",1) then
		if args[1] then
			local OtherPassport = parseInt(args[1])
			local OtherSource = vRP.Source(OtherPassport)
			if OtherSource then
				mutedPlayers[OtherPassport] = true
				TriggerClientEvent("Notify",source,"verde","Passaporte "..OtherPassport.." mutado.",5000)
				TriggerClientEvent("Notify",OtherSource,"vermelho","Você foi mutado do chat.",5000)
				
				SendWebhookMessage(webhookChat,"```prolog\n[MUTE]: "..Passport.." mutou "..OtherPassport..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
			else
				TriggerClientEvent("Notify",source,"vermelho","Passaporte não encontrado.",5000)
			end
		else
			TriggerClientEvent("Notify",source,"vermelho","Uso: /mute [passaporte]",5000)
		end
	end
end)

-- Comando para desmutar jogador
RegisterCommand("unmute",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin",1) then
		if args[1] then
			local OtherPassport = parseInt(args[1])
			local OtherSource = vRP.Source(OtherPassport)
			if OtherSource then
				mutedPlayers[OtherPassport] = nil
				TriggerClientEvent("Notify",source,"verde","Passaporte "..OtherPassport.." desmutado.",5000)
				TriggerClientEvent("Notify",OtherSource,"verde","Você foi desmutado do chat.",5000)
				
				SendWebhookMessage(webhookChat,"```prolog\n[UNMUTE]: "..Passport.." desmutou "..OtherPassport..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
			else
				TriggerClientEvent("Notify",source,"vermelho","Passaporte não encontrado.",5000)
			end
		else
			TriggerClientEvent("Notify",source,"vermelho","Uso: /unmute [passaporte]",5000)
		end
	end
end)

-- Comando para limpar chat global
RegisterCommand("clear",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport  then
		TriggerClientEvent("chat:clear",-1)
	end
end)

-- Comando para anuncio
RegisterCommand("anuncio",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin",1) then
		local message = table.concat(args," ")
		if message ~= "" then
			TriggerClientEvent("chatMessage2",-1,"ANÚNCIO","Prefeitura",message,{255,255,0})
			TriggerClientEvent("Notify",-1,"amarelo",message,10000)
			
			SendWebhookMessage(webhookChat,"```prolog\n[ANUNCIO]: "..Passport.."\n[MENSAGEM]: "..message..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		else
			TriggerClientEvent("Notify",source,"vermelho","Digite uma mensagem.",5000)
		end
	end
end)

-- Comando para staff
RegisterCommand("staff",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport and (vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Moderador",1) or vRP.HasGroup(Passport,"Suporte",1)) then
		local message = table.concat(args," ")
		if message ~= "" then
			local identity = vRP.Identity(Passport)
			local staffName = identity.name.." "..identity.name2
			
			local staffs = vRP.NumPermission("Admin")
			for k,v in pairs(staffs) do
				TriggerClientEvent("chatMessage2",v,"STAFF",staffName,message,{0,255,0})
			end
			
			SendWebhookMessage(webhookChat,"```prolog\n[STAFF]: "..Passport.." "..staffName.."\n[MENSAGEM]: "..message..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		else
			TriggerClientEvent("Notify",source,"vermelho","Digite uma mensagem.",5000)
		end
	end
end)

-- Comando para ocultar/mostrar chat
RegisterCommand("ocultar",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport then
		TriggerClientEvent("chat:ChatStatus",source,not args[1])
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	mutedPlayers[Passport] = nil
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN: MUTE ALL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("muteall",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin",1) then
		local users = vRP.Players()
		for k,v in pairs(users) do
			local userPassport = vRP.Passport(v)
			if userPassport and userPassport ~= Passport then
				mutedPlayers[userPassport] = true
			end
		end
		
		TriggerClientEvent("Notify",-1,"vermelho","Chat mutado por um administrador.",5000)
		TriggerClientEvent("Notify",source,"verde","Chat global mutado.",5000)
		
		SendWebhookMessage(webhookChat,"```prolog\n[MUTEALL]: "..Passport.." mutou o chat global"..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
	end
end)

RegisterCommand("unmuteall",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin",1) then
		mutedPlayers = {}
		
		TriggerClientEvent("Notify",-1,"verde","Chat desmutado por um administrador.",5000)
		TriggerClientEvent("Notify",source,"verde","Chat global desmutado.",5000)
		
		SendWebhookMessage(webhookChat,"```prolog\n[UNMUTEALL]: "..Passport.." desmutou o chat global"..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHAT PROXIMITY
-----------------------------------------------------------------------------------------------------------------------------------------
function GetPlayers()
	local players = {}
	for _, player in ipairs(GetPlayers()) do
		players[#players + 1] = player
	end
	return players
end

function Enemy.messageProximity(loc,user_id,name,message,color)
	local source = source
	local ped = GetPlayerPed(source)
	local coords = GetEntityCoords(ped)
	
	for _, player in ipairs(GetPlayers()) do
		local playerPed = GetPlayerPed(player)
		local playerCoords = GetEntityCoords(playerPed)
		local distance = #(coords - playerCoords)
		
		if distance <= 20.0 then
			TriggerClientEvent("chatMessage",player,loc,user_id,name,message,color)
		end
	end
end