-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Creative = {}
Tunnel.bindInterface("radio",Creative)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESERVED
-----------------------------------------------------------------------------------------------------------------------------------------
local Reserved = {
	[190] = "Pmerj",
	[22] = "Salgueiro",
	[157] = "Fallet"
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- FREQUENCY
-----------------------------------------------------------------------------------------------------------------------------------------
function Creative.Frequency(Number)
	local source = source
	local Number = parseInt(Number)
	local Passport = vRP.Passport(source)
	
	if Passport then
		-- REMOVIDA A VERIFICAÇÃO DO ITEM RADIO
		-- Qualquer jogador pode usar o rádio sem precisar do item

		if Reserved[Number] then
			if vRP.HasGroup(Passport,"Staff",1) then
				TriggerEvent("DiscordLog","Radio","Passaporte: "..Passport,"⠀\n**Rádio que entrou:** "..Number,3447003)
				return true
			else
				if vRP.HasService(Passport,Reserved[Number]) then
					TriggerEvent("DiscordLog","Radio","Passaporte: "..Passport,"⠀\n**Rádio que entrou:** "..Number,3447003)
					return true
				else
					TriggerClientEvent("Notify",source,"vermelho","Frequência reservada para "..Reserved[Number],5000)
					return false
				end
			end	
		else
			TriggerEvent("DiscordLog","Radio","Passaporte: "..Passport,"⠀\n**Rádio que entrou:** "..Number,3447003)
			return true
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CREATERADIO
-----------------------------------------------------------------------------------------------------------------------------------------
function Creative.createRadio(Number)
	local source = source
	local Number = parseInt(Number)
	local Passport = vRP.Passport(source)
	
	if Passport then
		-- REMOVIDA A VERIFICAÇÃO DO ITEM RADIO
		-- Qualquer jogador pode usar o rádio sem precisar do item

		if Reserved[Number] then
			if vRP.HasGroup(Passport,"Staff",1) then
				TriggerEvent("DiscordLog","Radio","Passaporte: "..Passport,"⠀\n**Rádio que entrou:** "..Number,3447003)
				return true
			else
				if vRP.HasService(Passport,Reserved[Number]) then
					TriggerEvent("DiscordLog","Radio","Passaporte: "..Passport,"⠀\n**Rádio que entrou:** "..Number,3447003)
					return true
				else
					TriggerClientEvent("Notify",source,"vermelho","Frequência reservada para "..Reserved[Number],5000)
					return false
				end
			end	
		else
			TriggerEvent("DiscordLog","Radio","Passaporte: "..Passport,"⠀\n**Rádio que entrou:** "..Number,3447003)
			return true
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKRADIO
-----------------------------------------------------------------------------------------------------------------------------------------
function Creative.CheckRadio()
	local source = source
	local Passport = vRP.Passport(source)
	
	if Passport then
		-- SEMPRE RETORNA FALSE (NÃO PRECISA DE RÁDIO)
		-- Isso permite que qualquer jogador use o rádio
		return false
	end
	
	return false
end