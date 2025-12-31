-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("radio")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Frequency = 0
local Timer = GetGameTimer()

RegisterCommand("radio", function(source)
	local Passport = vRP.Passport(source)
	if not LocalPlayer["state"]["Prison"] then
		SetNuiFocus(true, true)
		SetCursorLocation(0.9, 0.9)
		SendNUIMessage({ action = "open" })

		-- if not IsPedInAnyVehicle(PlayerPedId()) then
			-- vRP.CreateObjects("cellphone@", "cellphone_text_in", "prop_cs_hand_radio", 50, 28422)
		-- end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- RADIOCLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("close_panel",function(Data,Callback)
	SetCursorLocation(0.5,0.5)
	SetNuiFocus(false,false)
    SendNUIMessage({ action = "close" })
	-- vRP.Destroy()
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RADIOACTIVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("connect",function(Data,Callback)
	local Frequency2 = tonumber(Data["frequency"])
	if MumbleIsConnected() and Frequency ~= Frequency2 and vSERVER.Frequency(Frequency2) then
		if Frequency ~= 0 then
			exports["pma-voice"]:removePlayerFromRadio()
		end

		TriggerEvent("Notify","verde","Entrou na frequência <b>"..Frequency2.."</b>.",5000)
		exports["pma-voice"]:setRadioChannel(Frequency2)
		TriggerEvent("sounds:source","radioon",0.5)
		TriggerEvent("hud:Radio",Frequency2)
		Frequency = Frequency2
	end

	Callback("Ok")
end)



RegisterNUICallback("frequency",function(Data,Callback)
	local Frequency2 = tonumber(Data["frequency"])
	if MumbleIsConnected() and Frequency ~= Frequency2 and vSERVER.createRadio(Frequency2) then
		if Frequency ~= 0 then
			exports["pma-voice"]:removePlayerFromRadio()
		end

		TriggerEvent("Notify","verde","Entrou na frequência <b>"..Frequency2.."</b>.",5000)
		exports["pma-voice"]:setRadioChannel(Frequency2)
		TriggerEvent("sounds:source","radioon",0.5)
		TriggerEvent("hud:Radio",Frequency2)
		Frequency = Frequency2
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RADIOINATIVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("disconnect",function(Data,Callback)
	TriggerEvent("radio:RadioClean")

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RADIO:RADIOCLEAN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("radio:RadioClean")
AddEventHandler("radio:RadioClean",function()
	if Frequency ~= 0 then
		TriggerEvent("sounds:source","radiooff",1.0)
		exports["pma-voice"]:removePlayerFromRadio()
		TriggerEvent("hud:Radio","Offline")
		TriggerEvent("Notify","vermelho","Você saiu da Radio",5000)
		Frequency = 0
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADRADIOEXIST
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if GetGameTimer() >= Timer and Frequency ~= 0 then
			Timer = GetGameTimer() + 60000

			local Ped = PlayerPedId()
			if LocalPlayer["state"]["Prison"] then
				TriggerEvent("radio:RadioClean")
			end
		end

		Wait(10000)
	end
end)