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
Tunnel.bindInterface("admin",Enemy)
vCLIENT = Tunnel.getInterface("admin")
vKEYBOARD = Tunnel.getInterface("keyboard")

function SendWebhookMessage(webhook,message)
    if webhook ~= nil and webhook ~= "" then
        PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDVEHS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("addvehs",function(source,Message)
    local Passport = vRP.Passport(source)
    if vRP.HasGroup(Passport,"Admin",1) then
        if Message[1] and Message[2] then
            local OtherIdentity = Message[2]
            local OtherPlayer = vRP.Passport(OtherIdentity)
            if vRP.Request(source,"Deseja adicionar o carro <b>"..Message[1].."</b> para o Passaporte: <b>"..Message[2].." Sim ou Não") then
                vRP.Query("vehicles/addVehicles",{ Passport = Message[2], vehicle = Message[1], plate = vRP.GeneratePlate(), work = "false" })
                TriggerClientEvent("Notify",source,"verde", "Você adicionou o veículo <b>"..Message[1].."</b> para o Passaporte: <b>"..Message[2].."</b>.", 5000)
                TriggerClientEvent("Notify",OtherPlayer,"verde", "O veículo <b>"..Message[1].."</b> foi adicionado na sua garagem.", 5000)
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANNOUNCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("anuncioo",function(source)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Staff",1) then
			local Keyboard = vKEYBOARD.keyTertiary(source,"Mensagem:","Cor:","Nome:")
			if Keyboard then
				TriggerClientEvent("Notify",-1,Keyboard[2],Keyboard[1],"<br><b>Mensagem enviada por:</b>",Keyboard[3],5000)
			end
		end
	end
end)
RegisterCommand('anuncioadm',function(source,args,rawCommand)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) then
			local messagetype = vKEYBOARD.keyArea(source,"Mensagem","")
			if messagetype then
				return
			end

			local messagetype2 = vKEYBOARD.keyArea(source,"aqui coloque POLICE","")
			if messagetype2 then
				return
			end
			
			
			local message = vKEYBOARD.keyArea(source,"Seu Nome:","")
			if message then
				return
			end


			local timer = vKEYBOARD.keyArea(source,"Duração da mensagem:","")
			if timer then
				return
			end

			--TriggerClientEvent("Notify",-1,messagetype2,messagetype,message,timer)
			TriggerClientEvent("Notify",-1,messagetype2,messagetype,"<br><b>Mensagem enviada por:</b> ",message,timer)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- P
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("pp",function(source,Message,History)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] and vRP.GetHealth(source) > 100 then
		if vRP.HasService(Passport,"Police") then
			TriggerClientEvent("Notify",-1,"verde",History:sub(1).."<b>Enviado por: </b> "..History:sub(2),30000)

			TriggerEvent("Discord","Polices","**Passaporte:** "..Passport.."\n**Mensagem:** "..History:sub(2),9807270)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- P
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("p",function(source,Message,History)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] and vRP.GetHealth(source) > 100 then
		if vRP.HasService(Passport,"Police") then
			TriggerClientEvent("Notify",-1,"verde","<b>1º BPM de Energy informa:</b> "..History:sub(2),30000)

			TriggerEvent("Discord","Polices","**Passaporte:** "..Passport.."\n**Mensagem:** "..History:sub(2),9807270)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- Checar a quantidade de players e ids online.     ~ admin/server-side/core.lua
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("pon",function(source,args,rawCommand)
    local user_id = vRP.Passport(source)
    if vRP.HasGroup(user_id, "Admin",1) or vRP.HasGroup(user_id, "Moderador",1) or vRP.HasGroup(user_id, "Suporte",1) then
        local users = vRP.Players()
        local players = ""
        local quantidade = 0
        for k,v in pairs(users) do
            if k ~= #users then
                players = players..", "
            end
            players = players..k
            quantidade = quantidade + 1
        end
        TriggerClientEvent("Notify",source,"amarelo","TOTAL ONLINE : <b>"..quantidade.."</b><br>ID's ONLINE : <b>"..players.."</b>",5000)
    end
end)
RegisterCommand("ptr",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1 or 2 or 3 or 4) then
			local id,Police = vRP.NumPermission("Police")
			local id, Mecanico = vRP.NumPermission("Mechanic")
			local id,Paramedico = vRP.NumPermission("Paramedic")
			
			TriggerClientEvent("Notify",source,"verde","POLICIAIS ONLINE : <b>"..Police.."</b><br>MEDICOS ONLINE : <b>"..Paramedico.."</b> MECANICOS ONLINE : <b>"..Mecanico.."</b>",5000)		
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REM CAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("remvehs",function(source,Message)
    local Passport = vRP.Passport(source)
    if vRP.HasGroup(Passport,"Admin",1) then
        if Message[1] and Message[2] then
            local OtherPlayer = vRP.Passport(parseInt(Message[2]))
            local OtherIdentity = vRP.Identity(parseInt(Message[2]))
            if vRP.Request(source,"Deseja retirar o veículo <b>"..VehicleName(Message[1]).."</b> do Passaporte: <b>"..parseInt(Message[2]).." "..OtherIdentity.name.." "..OtherIdentity.name2.."</b> ?","Sim","Não") then
                vRP.Query("vehicles/removeVehicles",{ Passport = parseInt(Message[2]), vehicle = Message[1] })
                TriggerClientEvent("Notify",source,"verde", "Você removeu o veículo <b>"..VehicleName(Message[1]).."</b> do Passaporte: <b>"..parseInt(Message[2]).."</b>.", 5000)
                TriggerClientEvent("Notify",OtherPlayer,"vermelho", "O veículo <b>"..VehicleName(Message[1]).."</b> foi removido da sua garagem.", 5000)
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BARBERSHOP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("barbearia",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Staff",1) then
			TriggerClientEvent("barbershop:Open",source)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SKINSHOP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("skinshop",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Staff",1) then
			TriggerClientEvent("skinshop:Open",source)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SKIN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("skin",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] then
		if vRP.HasGroup(Passport,"Admin") then
			local ClosestPed = vRP.Source(Message[1])
			if ClosestPed then
				vRPC.Skin(ClosestPed,Message[2])
				vRP.SkinCharacter(parseInt(Message[1]),Message[2])
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDBACK - 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("addback",function(source,args,rawCommand)
    local Passport = vRP.Passport(source)
    if Passport and args[1] then
        if vRP.HasGroup(Passport,"Admin",1) then
            local nuser_id = parseInt(args[1])
            local amountWeight = parseInt(args[2])
            vRP.SetWeight(nuser_id,amountWeight)
            TriggerClientEvent("Notify",source,"verde","Mochila adicionado para <b>"..nuser_id.."</b> em "..amountWeight.."KG.",5000)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMBACK - 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("remback",function(source,args,rawCommand)
    local Passport = vRP.Passport(source)
    if Passport and args[1] then
        if vRP.HasGroup(Passport,"Admin",1) then
            local nuser_id = parseInt(args[1])
            local amountWeight = parseInt(args[2])
            vRP.RemoveWeight(nuser_id,amountWeight)
            TriggerClientEvent("Notify",source,"verde","Mochila removida de <b>"..nuser_id.."</b> em "..amountWeight.."KG.",5000)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDCAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("addcar",function(source,Message)
	local source = source
	local Passport = vRP.Passport(source)
	local Sources = vRP.Source(Message[1])
	if vRP.HasGroup(Passport,"Admin",1) then
		if Passport and Message[1] and Message[2] then
			vRP.Query("vehicles/addVehicles",{ Passport = parseInt(Message[1]), vehicle = Message[2], plate = vRP.GeneratePlate(), work = tostring(false) })
			TriggerClientEvent("Notify",source,"verde","Adicionado o veiculo <b>"..Message[2].."</b> na garagem de ID <b>"..Message[1].."</b>.",10000)
			TriggerClientEvent("Notify",Sources,"verde","Adicionado o veiculo <b>"..Message[2].."</b> em sua garagem<b> .",10000)
			SendWebhookMessage(webhookaddcar,"```prolog\n[Passaporte]: "..Passport.." \n[Colocou Veiculo:]: "..Message[2].."\n[Para ID:]: "..Message[1]..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		end
	end
end)
RegisterCommand("remcar",function(source,Message)
	local source = source
	local Passport = vRP.Passport(source)
	if vRP.HasGroup(Passport,"Admin",1) then
		if Passport and Message[1] and Message[2] then
			vRP.Query("vehicles/removeVehicles",{ Passport = parseInt(Message[1]), vehicle = Message[2]})
			TriggerClientEvent("Notify",source,"verde","Retirado o veiculo <b>"..Message[2].."</b> da garagem de ID <b>"..Message[1].."</b>.",10000)
			SendWebhookMessage(webhookremcar,"```prolog\n[Passaporte]: "..Passport.." \n[Para Id:]: "..Message[1].."\n[Retirou Veiculo:]: "..Message[2]..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANNOUNCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("anuncio",function(source,Message,History)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] then
		if  vRP.HasPermission(Passport,"Admin",1) or vRP.HasPermission(Passport,"Moderador",1) then
			TriggerClientEvent("Notify",-1,"verde","<b>Prefeitura:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"Policia") then
			TriggerClientEvent("Notify",-1,"verde","<b>Polícia:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"Bope") then
			TriggerClientEvent("Notify",-1,"verde","<b>BOPE:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"PoliciaFederal") then
			TriggerClientEvent("Notify",-1,"verde","<b>Polícia Federal:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"Pmerj") then
			TriggerClientEvent("Notify",-1,"verde","<b>Polícia Militar RJ:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"Pcerj") then
			TriggerClientEvent("Notify",-1,"verde","<b>Polícia Civil RJ:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"Choque") then
			TriggerClientEvent("Notify",-1,"verde","<b>Batalhao do Choque:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"Prf") then
			TriggerClientEvent("Notify",-1,"verde","<b>Polícia Rodoviaria Federal:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"Core") then
			TriggerClientEvent("Notify",-1,"verde","<b>Polícia:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"Hospital") then
			TriggerClientEvent("Notify",-1,"verde","<b>Hospital:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"AutoSport") then
			TriggerClientEvent("Notify",-1,"verde","<b>Mecânica AutoSport:</b> "..History:sub(9),60000)
		elseif vRP.HasPermission(Passport,"EastCustoms") then
			TriggerClientEvent("Notify",-1,"verde","<b>Mecânica EastCustoms:</b> "..History:sub(9),60000)
		end
		TriggerEvent("Discord","Announce","**Passaporte:** "..Passport.."\n**Text:** "..History:sub(9),3553599)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANNOUNCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("anuncioo",function(source)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Staff",1) then
			local Keyboard = vKEYBOARD.keyTertiary(source,"Mensagem:","Cor:","Nome:")
			if Keyboard then
				TriggerClientEvent("Notify",-1,Keyboard[2],Keyboard[1],Keyboard[3])
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANNOUNCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("avisopm",function(source)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Police") then
			local Keyboard = vKEYBOARD.keyArea(source,"Mensagem:")
			if Keyboard then
				TriggerClientEvent("Notify",-1,"police",Keyboard[1],30000)
				--TriggerEvent("Discord","God","**avisopm**\n\n**Passaporte:** "..Passport.."\n**Deu God em Si mesmo:** \n**Horário:** "..os.date("%H:%M:%S"),3553599)
				TriggerEvent("Discord","Avisopm","**Aviso PM**\n\n**Passaporte:** "..Passport.."\n**Enviou no Avisopm:** "..Keyboard[1].."\n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANNOUNCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("avisomec",function(source)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Mechanic") then
			local Keyboard = vKEYBOARD.keyArea(source,"Mensagem:")
			if Keyboard then
				TriggerClientEvent("Notify",-1,"mecanico",Keyboard[1],30000)
				TriggerEvent("Discord","Avisomec","**Aviso MEC**\n\n**Passaporte:** "..Passport.."\n**Enviou no AvisoMEC:** "..Keyboard[1].."\n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEBUG
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("debug",function(source)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) then
			TriggerClientEvent("ToggleDebug",source)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- MODMAIL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("modmail",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",2) and parseInt(Message[1]) > 0 then
			local OtherPassport = parseInt(Message[1])
			local ClosestPed = vRP.Source(OtherPassport)
			if ClosestPed then
			    local Keyboard = vKEYBOARD.keyTertiary(source,"Mensagem:","Cor:","Tempo (em MS):")
			        if Keyboard then
			        TriggerClientEvent("Notify",ClosestPed,Keyboard[2],Keyboard[1],Keyboard[3])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESTARTED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("restarte",function(source,Message,History)
	if source == 0 then
		GlobalState["Weather"] = "THUNDER"
		TriggerClientEvent("Notify",-1,"amarelo","Um grande terremoto se aproxima, abriguem-se enquanto há tempo pois o terremoto chegará em" ..History:sub(9).. " minutos.",60000)
		print("Terremoto anunciado")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESTARTEDCANCEL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("restartecancel",function(source)
	if source == 0 then
		GlobalState["Weather"] = "EXTRASUNNY"
		TriggerClientEvent("Notify",-1,"amarelo","Nosso sistema meteorológico detectou que o terremoto passou por agora, porém o mesmo pode voltar a qualquer momento",60000)
		print("Terremoto cancelado")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UGROUPS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ugroups",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and parseInt(Message[1]) > 0 then
		local Messages = ""
		local Groups = vRP.Groups()
		local OtherPassport = Message[1]
		for Permission,_ in pairs(Groups) do
			local Data = vRP.DataGroups(Permission)
			if Data[OtherPassport] then
				Messages = Messages..Permission.."<br>"
			end
		end

		if Messages ~= "" then
			TriggerClientEvent("Notify",source,"verde",Messages,30000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPCDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("wl",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		local OtherPassport = parseInt(Message[1])
		if vRP.HasGroup(Passport,"Admin",1 or 2 or 3 or 4 or 5) or vRP.HasGroup(Passport,"Moderador",1) and OtherPassport > 0 then
			TriggerClientEvent("Notify",source,"verde","ID: <b>"..Message[1].."</b> Liberado <b>",5000)
			vRP.Query("accounts/updateWhitelist",{ id = Message[1], whitelist = 1 })
			TriggerEvent("Discord","Petroleo","**al**\n\n**Passaporte:** "..Passport.."\n**Aprovou ID:** "..Message[1]" Na Whitelist",3553599)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARINV
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("clearinv",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) and parseInt(Message[1]) > 0 then
			TriggerClientEvent("Notify",source,"verde","Limpeza concluída.",5000)
			vRP.ClearInventory(Message[1])

			TriggerEvent("Discord","Clearinv","**clearinv**\n\n**Passaporte:** "..Passport.."\n**Para:** "..Message[1],3553599)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARCHEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("clearchest",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) and Message[1] then
			local Consult = vRP.Query("chests/GetChests",{ name = Message[1] })
			if Consult[1] then
				TriggerClientEvent("Notify",source,"verde","Limpeza concluída.",5000)
				vRP.SetSrvData("Chest:"..Message[1],{},true)
				
				TriggerEvent("Discord","Clearchest","**clearchest**\n\n**Passaporte:** "..Passport.."\n**Chest:** "..Message[2],3553599)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("gem",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) and parseInt(Message[1]) > 0 and parseInt(Message[2]) > 0 then
			local Amount = parseInt(Message[2])
			local OtherPassport = parseInt(Message[1])
			local Identity = vRP.Identity(OtherPassport)
			if Identity then
				TriggerClientEvent("Notify",source,"verde","Gemas entregues.",5000)
				vRP.Query("accounts/AddGems",{ license = Identity["license"], gems = Amount })
				vRP.UpgradeGemstone(Passport,Amount)
				TriggerEvent("Discord","Gemstone","**Source:** "..source.."\n**Passaporte:** "..Passport.."\n**Para:** "..OtherPassport.."\n**Gemas:** "..Amount.."\n**Address:** "..GetPlayerEndpoint(source),3092790)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("addgem",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) and parseInt(Message[1]) > 0 and parseInt(Message[2]) > 0 then
			local Amount = parseInt(Message[2])
			local OtherPassport = parseInt(Message[1])
			local Identity = vRP.Identity(OtherPassport)
			if Identity then
				TriggerClientEvent("Notify",source,"verde","Gemas entregues.",5000)
				vRP.UpgradeGemstone(OtherPassport,Amount)
				
				local OtherSource = vRP.Source(OtherPassport)
				if OtherSource then
					TriggerClientEvent("Notify",OtherSource,"azul","Você recebeu <b>"..Amount.."x Gemas</b>.",5000)
				end
				
				TriggerEvent("Discord","Gemstone","**Source:** "..source.."\n**Passaporte:** "..Passport.."\n**Para:** "..OtherPassport.."\n**Gemas:** "..Amount.."\n**Address:** "..GetPlayerEndpoint(source),3092790)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPS
-----------------------------------------------------------------------------------------------------------------------------------------
local Blips = {}
RegisterCommand("blips",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Moderador",1) or vRP.HasGroup(Passport,"Suporte",1)  then
			local Text = ""
			
			if not Blips[Passport] then
				Blips[Passport] = true
				Text = "Ativado"
			else
				Blips[Passport] = nil
				Text = "Desativado"
			end
			
			vRPC.BlipAdmin(source)
			
			TriggerEvent("Discord","Blips","**blips**\n\n**Passaporte:** "..Passport.."\n**Situação:** "..Text.." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GOD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("god",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin") or vRP.HasGroup(Passport,"Moderador") or vRP.HasGroup(Passport,"Suporte") or vRP.HasGroup(Passport,"Paceria",2)  then
			if Message[1] then
				TriggerEvent("Discord","God","**Passaporte:** "..Passport.."\n**Comando:** god "..Message[1],0xa3c846)
				local OtherPassport = parseInt(Message[1])
				local ClosestPed = vRP.Source(OtherPassport)
				if ClosestPed then
					vRP.UpgradeThirst(OtherPassport,100)
					vRP.UpgradeHunger(OtherPassport,100)
					vRP.DowngradeStress(OtherPassport,100)
					vRP.Revive(ClosestPed,200)
					--TriggerEvent("Discord","God","**god**\n\n**Passaporte:** "..Passport.."\n**Para:** "..OtherPassport.." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
				end
			else
				vRP.Revive(source,200,true)
				vRP.SetArmour(source,99)
				vRP.UpgradeThirst(Passport,100)
				vRP.UpgradeHunger(Passport,100)
				vRP.DowngradeStress(Passport,100)
				--TriggerEvent("Discord","God","**god**\n\n**Passaporte:** "..Passport.."\n**Deu God em Si mesmo:** \n**Horário:** "..os.date("%H:%M:%S"),3553599)

				TriggerClientEvent("paramedic:Reset",source)

				vRPC.Destroy(source)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GOD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("good",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) then
			if Message[1] then
				local OtherPassport = parseInt(Message[1])
				local ClosestPed = vRP.Source(OtherPassport)
				if ClosestPed then
					vRP.UpgradeThirst(OtherPassport,100)
					vRP.UpgradeHunger(OtherPassport,100)
					vRP.DowngradeStress(OtherPassport,100)
					vRP.Revive(ClosestPed,200)
					vRP.SetArmour(source,99)
					TriggerEvent("Discord","God22","**god**\n\n**Passaporte:** "..Passport.."\n**Para:** "..OtherPassport.." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
				end
			else
				vRP.Revive(source,200,true)
				vRP.SetArmour(source,99)
				vRP.UpgradeThirst(Passport,100)
				vRP.UpgradeHunger(Passport,100)
				vRP.DowngradeStress(Passport,100)
				TriggerEvent("Discord","God22","**god**\n\n**Passaporte:** "..Passport.."\n**Deu God em Si mesmo:** \n**Horário:** "..os.date("%H:%M:%S"),3553599)

				TriggerClientEvent("paramedic:Reset",source)

				vRPC.Destroy(source)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GOD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("god2",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Moderador",1) or vRP.HasGroup(Passport,"Suporte",1) then
			if Message[1] then
				local OtherPassport = parseInt(Message[1])
				local ClosestPed = vRP.Source(OtherPassport)
				if ClosestPed then
					vRP.UpgradeThirst(OtherPassport,100)
					vRP.UpgradeHunger(OtherPassport,100)
					vRP.DowngradeStress(OtherPassport,100)
					vRP.Revive(ClosestPed,150)
					--vRP.SetArmour(source,99)
					TriggerEvent("Discord","God22","**god**\n\n**Passaporte:** "..Passport.."\n**Para:** "..OtherPassport.." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
				end
			else
				vRP.Revive(source,150,true)
				--vRP.SetArmour(source,99)
				vRP.UpgradeThirst(Passport,100)
				vRP.UpgradeHunger(Passport,100)
				vRP.DowngradeStress(Passport,100)
				TriggerEvent("Discord","God22","**god**\n\n**Passaporte:** "..Passport.."\n**Deu God em Si mesmo:** \n**Horário:** "..os.date("%H:%M:%S"),3553599)

				TriggerClientEvent("paramedic:Reset",source)

				vRPC.Destroy(source)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEM
-----------------------------------------------------------------------------------------------------------------------------------------
-- RegisterCommand("item",function(source,Message)
-- 	local Passport = vRP.Passport(source)
-- 	if Passport then
-- 		if vRP.HasGroup(Passport,"Admin") or vRP.HasGroup(Passport,"Suporte") or vRP.HasGroup(Passport,"Moderador") then
-- 			if Message[1] and Message[2] and itemBody(Message[1]) ~= nil then
-- 				local Amount = parseInt(Message[2])
-- 				vRP.GenerateItem(Passport,Message[1],Amount,true)
-- 				TriggerClientEvent("inventory:Update",source,"Backpack")
-- 				-- TriggerEvent("Discord","Item","**item**\n\n**Passaporte:** "..Passport.."\n**Item:** "..Amount.."x "..itemName(Message[1]).." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
-- 			end
-- 		end
-- 	end
-- end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("item",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",2) then
			if Message[1] and Message[2] and itemBody(Message[1]) ~= nil then
				vRP.GenerateItem(Passport,Message[1],parseInt(Message[2]),true)
				TriggerEvent("Discord","Item","**item**\n\n**Passaporte:** "..Passport.."\n**Item:** "..Amount.."x "..itemName(Message[1]).." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end
end)

RegisterCommand("kit",function(source)
    local Passport = vRP.Passport(source) 
    if Passport then
        if vRP.HasGroup(Passport, "Admin") or vRP.HasGroup(Passport, "CriaCupula") then
            vRP.GenerateItem(Passport, "WEAPON_PISTOL_MK2", 10, true)
			vRP.GenerateItem(Passport, "WEAPON_APPISTOL", 15, true)
			vRP.GenerateItem(Passport, "ladder", 15, true)
            vRP.GenerateItem(Passport, "WEAPON_SPECIALCARBINE_MK2", 10, true)
			vRP.GenerateItem(Passport, "WEAPON_SPECIALCARBINE", 10, true)
            vRP.GenerateItem(Passport, "WEAPON_PISTOL_AMMO", 5000, true)
            vRP.GenerateItem(Passport, "WEAPON_RIFLE_AMMO", 5000, true)
            vRP.GenerateItem(Passport, "cocaine", 3000, true)
			vRP.GenerateItem(Passport, "joint", 6000, true)
			vRP.GenerateItem(Passport, "rope", 30, true)
			vRP.GenerateItem(Passport, "radio", 80, true)
			vRP.GenerateItem(Passport, "cellphone", 30, true)
			vRP.GenerateItem(Passport, "drugtable", 50, true)
			vRP.GenerateItem(Passport, "backpack", 300, true)
            TriggerClientEvent("inventory:Update", source, "Backpack")
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEM2
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("item2",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) and Message[3] and itemBody(Message[1]) then
			local OtherPassport = parseInt(Message[3])
			if OtherPassport > 0 then
				local Amount = parseInt(Message[2])
				local Item = itemName(Message[1])
				vRP.GenerateItem(Message[3],Message[1],Amount,true)
				TriggerClientEvent("Notify",source,"verde","Você enviou <b>"..Amount.."x "..Item.."</b> para o passaporte <b>"..OtherPassport.."</b>.",5000)
				
				TriggerEvent("Discord","Item2","**item2*\n\n**Passaporte:** "..Passport.."\n**Para:** "..OtherPassport.."\n**Item:** "..Amount.."x "..Item.." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DELETE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("delete",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] then
		if vRP.HasGroup(Passport,"Admin",1) then
			local OtherPassport = parseInt(Message[1])
			vRP.Query("characters/removeCharacter",{ id = OtherPassport })
			TriggerClientEvent("Notify",source,"verde","Personagem <b>"..OtherPassport.."</b> deletado.",5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NC
-----------------------------------------------------------------------------------------------------------------------------------------
local Noclip = {}
RegisterCommand("nc",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Moderador",1) or vRP.HasGroup(Passport,"Suporte",1) or vRP.HasGroup(Passport,"Paceria",1) then
			local Text = ""
			
			if not Noclip[Passport] then
				Noclip[Passport] = true
				Text = "Ativado"
			else
				Noclip[Passport] = nil
				Text = "Desativado"
			end
			
			vRPC.noClip(source)
			
			TriggerEvent("Discord","God","**nc**\n\n**Passaporte:** "..Passport.."\n**Situação:** "..Text.." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- KICK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kick",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Moderador",1) and parseInt(Message[1]) > 0 then
			local OtherSource = vRP.Source(Message[1])
			if OtherSource then
				TriggerClientEvent("Notify",source,"amarelo","Passaporte <b>"..Message[1].."</b> expulso.",5000)
				vRP.Kick(OtherSource,"Expulso da cidade.")
				
				TriggerEvent("Discord","Kick","**kick**\n\n**Passaporte:** "..Passport.."\n**Expulsou Passaporte:** "..Message[1].." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end
end)
RegisterCommand("haridadekick10", function(source, args)
    if not args[1] or tonumber(args[1]) == nil then
        if source ~= 0 then
            TriggerClientEvent("Notify", source, "vermelho", "Você precisa especificar um Passaporte válido.", 5000)
        else
            print("^1Você precisa especificar um Passaporte válido.^0")
        end
        return
    end

    local passportToKick = tonumber(args[1])
    local otherSource = vRP.Source(passportToKick)

    if otherSource then
        if source ~= 0 then
            TriggerClientEvent("Notify", source, "amarelo", "Passaporte <b>" .. passportToKick .. "</b> expulso.", 5000)
        else
            print("^2Passaporte " .. passportToKick .. " expulso com sucesso.^0")
        end
        vRP.Kick(otherSource, "Expulso da cidade.")
        local passport = source ~= 0 and vRP.Passport(source) or "CONSOLE"
        --TriggerEvent("Discord", "Kick", "**kick**\n\n**Executor:** " .. passport .. "\n**Expulsou Passaporte:** " .. passportToKick .. " \n**Horário:** " .. os.date("%H:%M:%S"), 3553599)
    else
        if source ~= 0 then
            TriggerClientEvent("Notify", source, "vermelho", "Passaporte <b>" .. passportToKick .. "</b> não encontrado na cidade.", 5000)
        else
            print("^1Passaporte " .. passportToKick .. " não encontrado na cidade.^0")
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- BAN
-----------------------------------------------------------------------------------------------------------------------------------------
-- RegisterCommand("ban",function(source,Message)
-- 	local Passport = vRP.Passport(source)
-- 	if Passport then
-- 		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Moderador",1) and parseInt(Message[1]) > 0 and parseInt(Message[2]) > 0 then
-- 			local Days = parseInt(Message[2])
-- 			local OtherPassport = parseInt(Message[1])
-- 			local Identity = vRP.Identity(OtherPassport)
-- 			if Identity then
-- 				vRP.Query("banneds/InsertBanned",{ license = Identity["license"], time = Days })
-- 				TriggerClientEvent("Notify",source,"amarelo","Passaporte <b>"..OtherPassport.."</b> banido por <b>"..Days.."</b> dias.",5000)
-- 				TriggerEvent("Discord","Ban","**ban**\n\n**Passaporte:** "..Passport.."\n**Para:** "..Message[1].."\n**Tempo:** "..Message[2].." dias \n**Horário:** "..os.date("%H:%M:%S"),3553599)
				
-- 				local OtherSource = vRP.Source(OtherPassport)
-- 				if OtherSource then
-- 					vRP.Kick(OtherSource,"Banido.")
-- 				end
-- 			end
-- 		end
-- 	end
-- end)

RegisterCommand("ban", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        -- IDs que não podem ser banidos
        local protectedIDs = {704} -- Substitua pelos IDs que deseja proteger.

        local OtherPassport = parseInt(Message[1])
        local Days = parseInt(Message[2])

        -- Verificar se o ID é protegido
        if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasGroup(Passport, "Moderador", 1) and Days > 0 and OtherPassport > 0 then
            if not vRP.TableContains(protectedIDs, OtherPassport) then
                local Identity = vRP.Identity(OtherPassport)
                if Identity then
                    vRP.Query("banneds/InsertBanned", { license = Identity["license"], time = Days })
                    TriggerClientEvent("Notify", source, "amarelo", "Passaporte <b>"..OtherPassport.."</b> banido por <b>"..Days.."</b> dias.", 5000)
                    TriggerEvent("Discord", "Ban", "**ban**\n\n**Passaporte:** "..Passport.."\n**Para:** "..Message[1].."\n**Tempo:** "..Message[2].." dias \n**Horário:** "..os.date("%H:%M:%S"), 3553599)

                    local OtherSource = vRP.Source(OtherPassport)
                    if OtherSource then
                        vRP.Kick(OtherSource, "Banido.")
                    end
                end
            else
                TriggerClientEvent("Notify", source, "vermelho", "Você não pode banir o ID protegido <b>"..OtherPassport.."</b>.", 5000)
            end
        end
    end
end)

-- Função auxiliar para verificar se um valor está em uma tabela
function vRP.TableContains(table, element)
    for _, value in pairs(table) do
        if value == element then
            return true
        end
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- UNBAN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("unban",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Moderador",1) and parseInt(Message[1]) > 0 then
			local OtherPassport = parseInt(Message[1])
			local Identity = vRP.Identity(OtherPassport)
			if Identity then
				vRP.Query("banneds/RemoveBanned",{ license = Identity["license"] })
				TriggerClientEvent("Notify",source,"verde","Passaporte <b>"..OtherPassport.."</b> desbanido.",5000)
				
				TriggerEvent("Discord","Unban","**unban**\n\n**Passaporte:** "..Passport.."\n**Para:** "..OtherPassport.." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPCDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tpcds",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",2) then
			local Keyboard = vKEYBOARD.keySingle(source,"Cordenadas:")
			if Keyboard then
				local Split = splitString(Keyboard[1],",")
				vRP.Teleport(source,Split[1] or 0,Split[2] or 0,Split[3] or 0)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("cds",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",2) or vRP.HasGroup(Passport,"Staff",1) then
			local Ped = GetPlayerPed(source)
			local Coords = GetEntityCoords(Ped)
			local heading = GetEntityHeading(Ped)

			vKEYBOARD.keyCopy(source,"Cordenadas:",mathLength(Coords["x"])..","..mathLength(Coords["y"])..","..mathLength(Coords["z"])..","..mathLength(heading))
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("group",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if  parseInt(Message[1]) > 0 and Message[2] and parseInt(Message[3]) then
--if Passport == 1 or vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"CriaCupula",1) then
				TriggerClientEvent("Notify",source,"verde","Adicionado <b>"..Message[2].."</b> ao passaporte <b>"..Message[1].."</b>.",5000)
				TriggerEvent("Discord","Group","**ID:** "..Passport.."\n**Setou:** "..Message[1].." \n**Grupo:** "..Message[2].." \n**Horário:** "..os.date("%H:%M:%S"),3092790)
				vRP.SetPermission(Message[1],Message[2],Message[3])
			end
		--
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UNGROUP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ungroup",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"CriaCupula",1) and parseInt(Message[1]) > 0 and Message[2] then
			TriggerClientEvent("Notify",source,"verde","Removido <b>"..Message[2].."</b> ao passaporte <b>"..Message[1].."</b>.",5000)
			TriggerEvent("Discord","Ungroup","**ID:** "..Passport.."\n**Removeu:** "..Message[1].." \n**Grupo:** "..Message[2].." \n**Horário:** "..os.date("%H:%M:%S"),3092790)
			vRP.RemovePermission(Message[1],Message[2])
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPTOME
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tptome",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin") or vRP.HasGroup(Passport,"Moderador") or vRP.HasGroup(Passport,"Suporte") and parseInt(Message[1]) > 0 then
			local ClosestPed = vRP.Source(Message[1])
			if ClosestPed then
				local Ped = GetPlayerPed(source)
				local Coords = GetEntityCoords(Ped)
				
				vRP.Teleport(ClosestPed,Coords["x"],Coords["y"],Coords["z"])
				TriggerEvent("Discord","Tptome","**tptome**\n\n**Passaporte:** "..Passport.."\n**Para:** "..Message[1].." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPTO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tpto",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if  vRP.HasGroup(Passport,"Admin") or vRP.HasGroup(Passport,"Moderador") or vRP.HasGroup(Passport,"Suporte") or vRP.HasGroup(Passport,"Paceria",1) and parseInt(Message[1]) > 0 then
			local ClosestPed = vRP.Source(Message[1])
			if ClosestPed then
				local Ped = GetPlayerPed(ClosestPed)
				local Coords = GetEntityCoords(Ped)
				vRP.Teleport(source,Coords["x"],Coords["y"],Coords["z"])
				TriggerEvent("Discord","Tpto","**tpto**\n\n**Passaporte:** "..Passport.."\n**Para:** "..Message[1].." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPWAY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tpway",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin") or RP.HasGroup(Passport,"Moderador") or RP.HasGroup(Passport,"Suporte") then
			vCLIENT.teleportWay(source)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPWAY
-----------------------------------------------------------------------------------------------------------------------------------------
--RegisterCommand("limbo",function(source)
	--local Passport = vRP.Passport(source)
	--if Passport and vRP.GetHealth(source) <= 100 then
	--	vCLIENT.teleportLimbo(source)
	--end
--end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- HASH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("hash",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) then
			local vehicle = vRPC.VehicleHash(source)
			if vehicle then
				vKEYBOARD.keyCopy(source,"Hash do veículo:",Vehicle)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TUNING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tuning",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) then
			TriggerClientEvent("admin:vehicleTuning",source)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- FIX
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("fix", function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Admin") or vRP.HasGroup(Passport,"Suporte") or vRP.HasGroup(Passport,"Moderador") then
            local Vehicle, Network, Plate = vRPC.VehicleList(source, 10)
            if Vehicle then
                TriggerClientEvent("inventory:repairAdmin", source, Network, Plate)
                TriggerClientEvent("Notify", source, "verde", "Veículo " .. Plate .. " reparado com sucesso.", 5000)
                local playerId = source
                local message = string.format("**ID: %d** reparou o veículo com a placa **%s** com sucesso.", playerId, Plate)
                TriggerEvent("Discord", "Fix", message, 0x00FF00)
            else
                TriggerClientEvent("Notify", source, "amarelo", "Não há veículo próximo.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "amarelo", "Você não tem permissões para isso.", 5000)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- LIMPAREA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("limparea",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) then
			local Ped = GetPlayerPed(source)
			local Coords = GetEntityCoords(Ped)
			TriggerClientEvent("syncarea",source,Coords["x"],Coords["y"],Coords["z"],100)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("players",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Staff",1) then
			TriggerClientEvent("Notify",source,"azul","<b>Jogadores Conectados:</b> "..GetNumPlayerIndices(),5000)
		end
	end
end)
RegisterCommand("ids",function(source)
	if source ~= 0 then
		local Passport = vRP.Passport(source)
		if not vRP.HasGroup(Passport,"Admin",1) then
			return
		end
	end
	
	local Text = ""
	local List = vRP.Players()
	
	for OtherPlayer,_ in pairs(List) do
		if Text == "" then
			Text = OtherPlayer
		else
			Text = Text..", "..OtherPlayer
		end
	end
	
	if source ~= 0 then
		TriggerClientEvent("Notify",source,"azul","<b>Jogadores Conectados:</b> "..GetNumPlayerIndices()..".",10000)
		TriggerClientEvent("Notify",source,"azul","<b>IDs Conectados:</b> "..Text..".",20000)
	else
		print("^2IDs Conectados:^7 "..Text)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN:COORDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("admin:Coords")
AddEventHandler("admin:Coords",function(Coords)
	vRP.Archive("coordenadas.txt",mathLength(Coords["x"])..","..mathLength(Coords["y"])..","..mathLength(Coords["z"]))
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CDS
-----------------------------------------------------------------------------------------------------------------------------------------
function Enemy.buttonTxt()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) then
			local Ped = GetPlayerPed(source)
			local Coords = GetEntityCoords(Ped)
			local heading = GetEntityHeading(Ped)

			vRP.Archive(Passport..".txt",mathLength(Coords["x"])..","..mathLength(Coords["y"])..","..mathLength(Coords["z"])..","..mathLength(heading))
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONSOLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("console",function(source,Message,History)
	if source == 0 then
		TriggerClientEvent("Notify",-1,"azul",History:sub(9),60000)
		print("Anunciado com sucesso!")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- KICKALL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kickall",function(source)
	if source ~= 0 then
		local Passport = vRP.Passport(source)
		if not vRP.HasGroup(Passport,"Admin",1) then
			return
		end
	end

	local List = vRP.Players()
	for _,Sources in pairs(List) do
		vRP.Kick(Sources,"Desconectado, a cidade reiniciou.")
		Wait(100)
	end

	TriggerEvent("SaveServer",true)
	TriggerEvent("SaveServer2",false)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("save",function(source)
	if source ~= 0 then
		local Passport = vRP.Passport(source)
		if not vRP.HasGroup(Passport,"Admin") then
			return
		end
	end

	TriggerEvent("SaveServer",false)
	TriggerEvent("SaveServer2",false)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVEAUTO
-----------------------------------------------------------------------------------------------------------------------------------------
local LastSave = os.time() + 600
CreateThread(function()
	while true do
		Wait(60000)

		if os.time() >= LastSave then
			TriggerEvent("SaveServer",false)
			TriggerEvent("SaveServer2",false)
			print('Salvou o Banco de Dados com Sucesso!! by CRIMINAL RJ')
			LastSave = os.time() + 600
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMALL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("itemall",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) then
			local Text = ""
			local List = vRP.Players()
			
			for OtherPlayer,_ in pairs(List) do
				async(function()
					if Text == "" then
						Text = OtherPlayer
					else
						Text = Text..", "..OtherPlayer
					end
					
					vRP.GenerateItem(OtherPlayer,Message[1],Message[2],true)
				end)
			end
			
			TriggerClientEvent("Notify",source,"verde","Envio concluído e Sua LOG foi Enviado para o Discord",10000)
				
				TriggerEvent("Discord","Itemall","**itemall**\n\n**Passaporte:** "..Passport.."\n**Para:** "..Text.."\n**Item:** "..Message[2].."x "..itemName(Message[1]).." \n**Horário:** "..os.date("%H:%M:%S"),3553599)
			end
		end
	end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RACECOORDS
-----------------------------------------------------------------------------------------------------------------------------------------
local Checkpoint = 0
function Enemy.raceCoords(vehCoords,leftCoords,rightCoords)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		Checkpoint = Checkpoint + 1

		vRP.Archive("races.txt","["..Checkpoint.."] = {")

		vRP.Archive("races.txt","{ "..mathLength(vehCoords["x"])..","..mathLength(vehCoords["y"])..","..mathLength(vehCoords["z"]).." },")
		vRP.Archive("races.txt","{ "..mathLength(leftCoords["x"])..","..mathLength(leftCoords["y"])..","..mathLength(leftCoords["z"]).." },")
		vRP.Archive("races.txt","{ "..mathLength(rightCoords["x"])..","..mathLength(rightCoords["y"])..","..mathLength(rightCoords["z"]).." }")

		vRP.Archive("races.txt","},")
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SPECTATE
-----------------------------------------------------------------------------------------------------------------------------------------
local Spectate = {}
RegisterCommand("spectate",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Staff",1) then
			if Spectate[Passport] then
				local Ped = GetPlayerPed(Spectate[Passport])
				if DoesEntityExist(Ped) then
					SetEntityDistanceCullingRadius(Ped,0.0)
				end

				TriggerClientEvent("admin:resetSpectate",source)
				Spectate[Passport] = nil
			else
				local nsource = vRP.Source(Message[1])
				if nsource then
					local Ped = GetPlayerPed(nsource)
					if DoesEntityExist(Ped) then
						SetEntityDistanceCullingRadius(Ped,999999999.0)
						Wait(1000)
						TriggerClientEvent("admin:initSpectate",source,nsource)
						Spectate[Passport] = nsource
					end
				end
			end
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES FALTANTES NO SERVER
-----------------------------------------------------------------------------------------------------------------------------------------

-- Função para obter staffs online
function Enemy.staffsOnline()
    local source = source
    local staffsList = {}
    local users = vRP.Players()
    
    for k,v in pairs(users) do
        local passport = vRP.Passport(v)
        if passport then
            if vRP.HasGroup(passport, "Admin", 1) or vRP.HasGroup(passport, "Moderador", 1) or vRP.HasGroup(passport, "Suporte", 1) then
                local identity = vRP.Identity(passport)
                if identity then
                    local cargo = "Staff"
                    if vRP.HasGroup(passport, "Admin", 1) then
                        cargo = "Admin"
                    elseif vRP.HasGroup(passport, "Moderador", 1) then
                        cargo = "Moderador"
                    elseif vRP.HasGroup(passport, "Suporte", 1) then
                        cargo = "Suporte"
                    end
                    
                    table.insert(staffsList, {
                        user_id = passport,
                        name = identity.name.." "..identity.name2,
                        cargo = cargo
                    })
                end
            end
        end
    end
    
    return staffsList
end

-- Função para aplicar cor de arma
function Enemy.applyWeaponColor(weaponColor)
    local source = source
    local passport = vRP.Passport(source)
    if passport and weaponColor then
        -- A cor será aplicada no cliente através do evento
        return true
    end
    return false
end

-- Função para obter posições (já existe no cliente, mas vamos criar no servidor também se necessário)
function Enemy.getPositions()
    local source = source
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    return {x = coords.x, y = coords.y, z = coords.z}
end

-- Função para modo de administração (wallhack)
function Enemy.toggleAdminMode()
    local source = source
    local passport = vRP.Passport(source)
    if passport and (vRP.HasGroup(passport, "Admin", 1) or vRP.HasGroup(passport, "Moderador", 1) or vRP.HasGroup(passport, "Suporte", 1)) then
        return true
    end
    return false
end

-- Função para atualizar lista de jogadores para o modo admin
function Enemy.updateAdminList()
    local source = source
    local passport = vRP.Passport(source)
    if passport and (vRP.HasGroup(passport, "Admin", 1) or vRP.HasGroup(passport, "Moderador", 1) or vRP.HasGroup(passport, "Suporte", 1)) then
        local playersData = {}
        local users = vRP.Players()
        
        for k,v in pairs(users) do
            local userPassport = vRP.Passport(v)
            if userPassport then
                local identity = vRP.Identity(userPassport)
                if identity then
                    -- Obter gangue do jogador
                    local gangue = ""
                    local groups = vRP.Groups()
                    for groupName, _ in pairs(groups) do
                        if string.find(groupName:lower(), "gang") or string.find(groupName:lower(), "fac") then
                            if vRP.HasGroup(userPassport, groupName) then
                                gangue = groupName
                                break
                            end
                        end
                    end
                    
                    -- Obter emprego
                    local job = ""
                    local gerente = ""
                    -- Aqui você precisaria implementar a lógica para obter o emprego atual do jogador
                    -- Isso depende de como seu sistema de empregos está implementado
                    
                    playersData[userPassport] = {
                        user_id = userPassport,
                        name = identity.name.." "..identity.name2,
                        gangue = gangue,
                        job = job,
                        gerente = gerente
                    }
                end
            end
        end
        
        return playersData
    end
    return {}
end

-- Função para pneu blindado
function Enemy.toggleBulletproofTires()
    local source = source
    local passport = vRP.Passport(source)
    if passport and vRP.HasGroup(passport, "Admin", 1) then
        return true
    end
    return false
end

-- Função para aplicar roupa administrativa
function Enemy.applyAdminClothes(clothesData)
    local source = source
    local passport = vRP.Passport(source)
    if passport and vRP.HasGroup(passport, "Admin", 1) then
        -- As roupas serão aplicadas no cliente
        return true
    end
    return false
end

-- Função para carregar cores do veículo
function Enemy.loadVehicleColors()
    local source = source
    local passport = vRP.Passport(source)
    if passport then
        -- Aqui você implementaria a lógica para carregar as cores salvas do banco de dados
        -- Por enquanto, retornaremos cores padrão
        return {0, 0, 0, 0} -- preto, preto, 0, 0
    end
    return nil
end

-- Função para salvar cores do veículo
function Enemy.saveVehicleColors(colors)
    local source = source
    local passport = vRP.Passport(source)
    if passport then
        -- Aqui você implementaria a lógica para salvar as cores no banco de dados
        return true
    end
    return false
end

-- Função para espectar automaticamente o killer
function Enemy.autoSpectateKiller(killerServerId)
    local source = source
    local passport = vRP.Passport(source)
    if passport and (vRP.HasGroup(passport, "Admin", 1) or vRP.HasGroup(passport, "Moderador", 1) or vRP.HasGroup(passport, "Suporte", 1)) then
        return true
    end
    return false
end

-- Função para fade screen
function Enemy.fadeScreen(time)
    local source = source
    local passport = vRP.Passport(source)
    if passport and vRP.HasGroup(passport, "Admin", 1) then
        return true
    end
    return false
end

-- Função para limpar área (já existe, mas vamos verificar)
function Enemy.clearArea(coords)
    local source = source
    local passport = vRP.Passport(source)
    if passport and vRP.HasGroup(passport, "Admin", 1) then
        -- A limpeza é feita no cliente
        return true
    end
    return false
end

-- Função para teleportar para waypoint
function Enemy.teleportToWaypoint()
    local source = source
    local passport = vRP.Passport(source)
    if passport and (vRP.HasGroup(passport, "Admin", 1) or vRP.HasGroup(passport, "Moderador", 1) or vRP.HasGroup(passport, "Suporte", 1)) then
        return true
    end
    return false
end

-- Função para teleportar para limbo
function Enemy.teleportToLimbo()
    local source = source
    local passport = vRP.Passport(source)
    if passport and vRP.GetHealth(source) <= 100 then
        return true
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTOS PARA AS FUNÇÕES
-----------------------------------------------------------------------------------------------------------------------------------------

-- Evento para staffs online
RegisterServerEvent("admin:showStaffsOnline")
AddEventHandler("admin:showStaffsOnline", function()
    local source = source
    local staffs = Enemy.staffsOnline()
    TriggerClientEvent("admin:showStaffsOnline", source, staffs)
end)

-- Evento para aplicar cor da arma
RegisterServerEvent("applyWeaponColor")
AddEventHandler("applyWeaponColor", function(weaponColor)
    local source = source
    if Enemy.applyWeaponColor(weaponColor) then
        TriggerClientEvent("applyWeaponColor", source, weaponColor)
    end
end)

-- Evento para carregar cores do veículo
RegisterServerEvent("colorcar:getColors")
AddEventHandler("colorcar:getColors", function()
    local source = source
    local colors = Enemy.loadVehicleColors()
    if colors then
        TriggerClientEvent("colorcar:loadColors", source, colors)
    end
end)

-- Evento para salvar cores do veículo
RegisterServerEvent("colorcar:saveColors")
AddEventHandler("colorcar:saveColors", function(colors)
    local source = source
    Enemy.saveVehicleColors(colors)
end)

-- Evento para espectar killer automaticamente
RegisterServerEvent("admin:autoSpectateKiller")
AddEventHandler("admin:autoSpectateKiller", function(killerServerId)
    local source = source
    if Enemy.autoSpectateKiller(killerServerId) then
        TriggerClientEvent("admin:initSpectate", source, killerServerId)
    end
end)

-- Evento para fade screen
RegisterServerEvent("admin:fadeScreen")
AddEventHandler("admin:fadeScreen", function(time)
    local source = source
    if Enemy.fadeScreen(time) then
        TriggerClientEvent("fadeScreen", source, time)
    end
end)

-- Evento para toggle do modo admin
RegisterServerEvent("admin:toggleAdminMode")
AddEventHandler("admin:toggleAdminMode", function()
    local source = source
    if Enemy.toggleAdminMode() then
        local playerData = Enemy.updateAdminList()
        TriggerClientEvent("admin:updateAdminList", source, playerData)
    end
end)

-- Evento para aplicar roupas admin
RegisterServerEvent("admin:applyClothes")
AddEventHandler("admin:applyClothes", function(clothesData)
    local source = source
    if Enemy.applyAdminClothes(clothesData) then
        TriggerClientEvent("adminClothes", source, clothesData)
    end
end)

-- Evento para pneu blindado
RegisterServerEvent("admin:bulletproofTires")
AddEventHandler("admin:bulletproofTires", function()
    local source = source
    if Enemy.toggleBulletproofTires() then
        TriggerClientEvent("pneu:blindado", source)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	if Spectate[Passport] then
		Spectate[Passport] = nil
	end
end)