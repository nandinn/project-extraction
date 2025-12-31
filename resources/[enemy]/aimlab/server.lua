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
Tunnel.bindInterface("aimlab",Enemy)
vCLIENT = Tunnel.getInterface("aimlab")

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
local webhookAimlab = "https://discord.com/api/webhooks/SEU_WEBHOOK_AQUI"

function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- DATABASE
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS aimlab_stats (
            user_id INTEGER PRIMARY KEY,
            total_targets INTEGER DEFAULT 0,
            total_kills INTEGER DEFAULT 0,
            best_accuracy DECIMAL(5,2) DEFAULT 0.0,
            sessions INTEGER DEFAULT 0,
            total_time INTEGER DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local playersInAimlab = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- PrepareS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("aimlab/get_stats","SELECT * FROM aimlab_stats WHERE user_id = @user_id")
vRP.Prepare("aimlab/insert_stats","INSERT INTO aimlab_stats (user_id, total_targets, total_kills, best_accuracy, sessions, total_time) VALUES (@user_id, @total_targets, @total_kills, @best_accuracy, @sessions, @total_time)")
vRP.Prepare("aimlab/update_stats","UPDATE aimlab_stats SET total_targets = total_targets + @total_targets, total_kills = total_kills + @total_kills, best_accuracy = @best_accuracy, sessions = sessions + 1, total_time = total_time + @total_time, updated_at = CURRENT_TIMESTAMP WHERE user_id = @user_id")
vRP.Prepare("aimlab/leaderboard","SELECT user_id, best_accuracy, total_kills FROM aimlab_stats ORDER BY best_accuracy DESC, total_kills DESC LIMIT 10")
vRP.Prepare("aimlab/reset_stats","DELETE FROM aimlab_stats WHERE user_id = @user_id")
vRP.Prepare("aimlab/all_stats","SELECT * FROM aimlab_stats ORDER BY best_accuracy DESC")

-----------------------------------------------------------------------------------------------------------------------------------------
-- JOIN AIMLAB
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.joinAimlab()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		playersInAimlab[Passport] = {
			source = source,
			startTime = os.time(),
			targets = 0,
			kills = 0
		}

		SendWebhookMessage(webhookAimlab,"```prolog\n[ENTROU NO AIMLAB]: "..Passport.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		return true
	end
	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EXIT AIMLAB
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.exitAimlab()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and playersInAimlab[Passport] then
		local sessionData = playersInAimlab[Passport]
		local sessionTime = os.time() - sessionData.startTime
		
		local sessionAccuracy = 0.0
		if sessionData.targets > 0 then
			sessionAccuracy = (sessionData.kills / sessionData.targets) * 100
		end

		local stats = vRP.Query("aimlab/get_stats",{ user_id = Passport })
		local bestAccuracy = 0.0
		
		if #stats > 0 then
			bestAccuracy = stats[1].best_accuracy
			if sessionAccuracy > bestAccuracy then
				bestAccuracy = sessionAccuracy
			end
			
			vRP.Execute("aimlab/update_stats",{
				user_id = Passport,
				total_targets = sessionData.targets,
				total_kills = sessionData.kills,
				best_accuracy = bestAccuracy,
				total_time = sessionTime
			})
		else
			vRP.Execute("aimlab/insert_stats",{
				user_id = Passport,
				total_targets = sessionData.targets,
				total_kills = sessionData.kills,
				best_accuracy = sessionAccuracy,
				sessions = 1,
				total_time = sessionTime
			})
		end

		SendWebhookMessage(webhookAimlab,"```prolog\n[SAIU DO AIMLAB]: "..Passport.."\n[ALVOS]: "..sessionData.targets.."\n[ACERTOS]: "..sessionData.kills.."\n[PRECISAO]: "..parseInt(sessionAccuracy).."%"..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		
		playersInAimlab[Passport] = nil
		return true
	end
	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE STATS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.updateStats(targets,kills)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and playersInAimlab[Passport] then
		playersInAimlab[Passport].targets = targets
		playersInAimlab[Passport].kills = kills
		return true
	end
	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- GET STATS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.getStats()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local stats = vRP.Query("aimlab/get_stats",{ user_id = Passport })
		if #stats > 0 then
			return stats[1]
		end
	end
	return nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- GET LEADERBOARD
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.getLeaderboard()
	local source = source
	local leaderboard = vRP.Query("aimlab/leaderboard")
	local formatted = {}
	
	for i,data in ipairs(leaderboard) do
		local identity = vRP.Identity(data.user_id)
		if identity then
			table.insert(formatted,{
				position = i,
				name = identity.name.." "..identity.name2,
				accuracy = parseInt(data.best_accuracy),
				kills = data.total_kills
			})
		end
	end
	
	return formatted
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- RESET STATS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.resetStats()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		vRP.Execute("aimlab/reset_stats",{ user_id = Passport })
		SendWebhookMessage(webhookAimlab,"```prolog\n[RESETOU STATS]: "..Passport.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		return true
	end
	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN: GET ALL STATS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.getAllStats()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin",1) then
		return vRP.Query("aimlab/all_stats")
	end
	return {}
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMMANDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("aimlab",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport then
		if vCLIENT.joinAimlab(source) then
			TriggerClientEvent("Notify",source,"verde","Entrando no Aimlab...",3000)
		end
	end
end)


RegisterCommand("aimtop",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport then
		local leaderboard = Enemy.getLeaderboard(source)
		if #leaderboard > 0 then
			local message = ""
			for k,v in pairs(leaderboard) do
				message = message.."<b>"..v.position.."º "..v.name.."</b> - "..v.accuracy.."% ("..v.kills.." kills)<br>"
			end
			TriggerClientEvent("Notify",source,"amarelo",message,15000)
		else
			TriggerClientEvent("Notify",source,"amarelo","Nenhum dado no leaderboard.",5000)
		end
	end
end)

RegisterCommand("aimreset",function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin",1) then
		if args[1] then
			local OtherPassport = parseInt(args[1])
			vRP.Execute("aimlab/reset_stats",{ user_id = OtherPassport })
			TriggerClientEvent("Notify",source,"verde","Estatísticas do passaporte "..OtherPassport.." resetadas.",5000)
		else
			TriggerClientEvent("Notify",source,"vermelho","Uso: /aimreset [passaporte]",5000)
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	if playersInAimlab[Passport] then
		Enemy.exitAimlab(Passport)
	end
end)