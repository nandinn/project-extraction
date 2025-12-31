-----------------------------------------------------------------------------------------------------------------------------------------
-- kadu
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("spawn")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Camera = nil
local Characters = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- LOCATE
-----------------------------------------------------------------------------------------------------------------------------------------
local Locate = {
	{ ["Coords"] = vec3(1371.34,-581.34,74.37), ["name"] = "" }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANIMS
-----------------------------------------------------------------------------------------------------------------------------------------
local Anims = {
	{ ["Dict"] = "anim@amb@nightclub@dancers@crowddance_groups@hi_intensity", ["Name"] = "hi_dance_crowd_17_v2_male^2" },
	{ ["Dict"] = "anim@amb@nightclub@mini@dance@dance_solo@male@var_b@", ["Name"] = "high_center_down" },
	{ ["Dict"] = "anim@amb@nightclub@mini@dance@dance_solo@female@var_a@", ["Name"] = "med_center_up" }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- SPAWN:OPENED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("spawn:Opened")
AddEventHandler("spawn:Opened", function()
    local Ped = PlayerPedId()
    SetEntityCoords(Ped, 1368.84,-582.96,74.37, false, false, false, false)
    LocalPlayer["state"]:set("Invisible", true, true)
    SetEntityVisible(Ped, false, false)
    FreezeEntityPosition(Ped, true)
    SetEntityHeading(Ped, 136.07)
    SetEntityHealth(Ped, 101)
    SetPedArmour(Ped, 0)

    Camera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(Camera, 232.0, -1388.64, 30.45)
    RenderScriptCams(true, true, 0, true, true)
    SetCamRot(Camera, 0.0, 0.0, 320.0, 2)
    SetCamActive(Camera, true)

    Characters = vSERVER.Characters()

    if Characters and #Characters > 0 then
        local selected = Characters[1]
        Customization(selected)

        local chosen = vSERVER.CharacterChosen(selected["Passport"])
        if chosen then
            vSERVER.FinshSpawn()

            -- Limpar camera
            if DoesCamExist(Camera) then
                RenderScriptCams(false, false, 0, false, false)
                SetCamActive(Camera, false)
                DestroyCam(Camera, false)
                Camera = nil
            end

            -- Restaurar visibilidade
            SetEntityVisible(Ped, true, false)
            LocalPlayer["state"]:set("Invisible", false, true)
            FreezeEntityPosition(Ped, false)
            SetNuiFocus(false, false)

            if IsScreenFadedOut() then
                DoScreenFadeIn(1000)
            end

            ExecuteCommand("hud")

            -- Aguardar e forçar refresh dos outros players
            Wait(1000)
            RefreshNearbyPlayers()

            return
        end
    end

    Wait(5000)
    SendNUIMessage({ Action = "Spawn", Table = Characters })
    SetNuiFocus(true, true)

    if IsScreenFadedOut() then
        DoScreenFadeIn(1000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHARACTERCHOSEN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("CharacterChosen",function(Data,Callback)
	if vSERVER.CharacterChosen(Data["Passport"]) then
		SendNUIMessage({ Action = "Close" })
		SetNuiFocus(false, false)
		
		-- Limpar camera
		if DoesCamExist(Camera) then
			RenderScriptCams(false, false, 0, false, false)
			SetCamActive(Camera, false)
			DestroyCam(Camera, false)
			Camera = nil
		end
		
		-- Restaurar visibilidade
		local Ped = PlayerPedId()
		SetEntityVisible(Ped, true, false)
		LocalPlayer["state"]:set("Invisible", false, true)
		FreezeEntityPosition(Ped, false)
		
		ExecuteCommand("hud")
	end

	vSERVER.FinshSpawn()
	Wait(1000)
	RefreshNearbyPlayers()
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NEWCHARACTER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("NewCharacter",function(Data,Callback)
	local result = vSERVER.NewCharacter(Data["name"],Data["lastname"],Data["sex"])
	if result then
		-- Após criar personagem novo, fechar o spawn e abrir barbershop
		SendNUIMessage({ Action = "Close" })
		SetNuiFocus(false, false)
		
		-- Limpar camera
		if DoesCamExist(Camera) then
			RenderScriptCams(false, false, 0, false, false)
			SetCamActive(Camera, false)
			DestroyCam(Camera, false)
			Camera = nil
		end
		
		-- Restaurar visibilidade
		local Ped = PlayerPedId()
		SetEntityVisible(Ped, true, false)
		LocalPlayer["state"]:set("Invisible", false, true)
		FreezeEntityPosition(Ped, false)
		
		ExecuteCommand("hud")
		
		Wait(1000)
		-- Abrir barbershop para personagem novo
		
		Wait(2000)
		RefreshNearbyPlayers()
	end
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SWITCHCHARACTER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("SwitchCharacter",function(Data,Callback)
	for _,v in pairs(Characters) do
		if v["Passport"] == Data["Passport"] then
			Customization(v,true)
			break
		end
	end
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- spawn:justSpawn (sempre bucket 0)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("spawn:justSpawn")
AddEventHandler("spawn:justSpawn", function(Open, Barbershop)
    local Ped = PlayerPedId()

    if Open then
        local coords = Barbershop or vec3(1368.84,-582.96,74.37)
        SetEntityCoords(Ped, coords.x, coords.y, coords.z - 1)
        SetEntityHeading(Ped, 0.0)
        FreezeEntityPosition(Ped, false)
        SetEntityVisible(Ped, true, false)
        LocalPlayer["state"]:set("Invisible", false, true)
        SendNUIMessage({ Action = "Close" })
        SetNuiFocus(false, false)

        if DoesCamExist(Camera) then
            RenderScriptCams(false, false, 0, false, false)
            SetCamActive(Camera, false)
            DestroyCam(Camera, false)
            Camera = nil
        end

        Wait(1000)
        ExecuteCommand("hud")
        RefreshNearbyPlayers()

        if Barbershop then
            Wait(1000)
            Wait(90000)
            TriggerEvent("bolo:LiberarID", true)
            TriggerServerEvent("spawn:leaveBucket") -- sempre bucket 0
        else
            TriggerServerEvent("spawn:leaveBucket")
        end

    else
        SetEntityVisible(Ped, true, false)
        LocalPlayer["state"]:set("Invisible", false, true)
        SendNUIMessage({ Action = "Close" })
        Wait(1000)
        ExecuteCommand("hud")
        SetNuiFocus(false, false)

        if DoesCamExist(Camera) then
            RenderScriptCams(false, false, 0, false, false)
            SetCamActive(Camera, false)
            DestroyCam(Camera, false)
            Camera = nil
        end

        RefreshNearbyPlayers()

        if Barbershop then
            Wait(1000)
            Wait(90000)
            TriggerEvent("bolo:LiberarID", true)
            TriggerServerEvent("spawn:leaveBucket")
        else
            TriggerServerEvent("spawn:leaveBucket")
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Spawn",function(Data,Callback)
	if DoesCamExist(Camera) then
		RenderScriptCams(false,false,0,false,false)
		SetCamActive(Camera,false)
		DestroyCam(Camera,false)
		Camera = nil
	end
	SetEntityVisible(PlayerPedId(),true,false)
	LocalPlayer["state"]:set("Invisible",false,true)
	SendNUIMessage({ Action = "Close" })
	Wait(1000)
	ExecuteCommand("hud")
	SetNuiFocus(false,false)
	RefreshNearbyPlayers()
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHOSEN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Chosen",function(Data,Callback)
	local Ped = PlayerPedId()
	local Index = Data["index"]
	SetEntityCoords(Ped,Locate[Index]["Coords"]["x"],Locate[Index]["Coords"]["y"],Locate[Index]["Coords"]["z"] - 1)
	SetCamCoord(Camera,Locate[Index]["Coords"]["x"],Locate[Index]["Coords"]["y"],Locate[Index]["Coords"]["z"] + 1)
	SetCamRot(Camera,0.0,0.0,0.0,2)
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CUSTOMIZATION
-----------------------------------------------------------------------------------------------------------------------------------------
function Customization(Table,Check)
	if not Table["Skin"] then
		Table["Skin"] = "mp_m_freemode_01"
	end
	if LoadModel(Table["Skin"]) then
		if Check then
			if GetEntityModel(PlayerPedId()) ~= GetHashKey(Table["Skin"]) then
				SetPlayerModel(PlayerId(),Table["Skin"])
				SetPedComponentVariation(PlayerPedId(),5,0,0,1)
			end
		else
			SetPlayerModel(PlayerId(),Table["Skin"])
			SetPedComponentVariation(PlayerPedId(),5,0,0,1)
		end
		local Ped = PlayerPedId()
		local Random = math.random(#Anims)
		if LoadAnim(Anims[Random]["Dict"]) then
			TaskPlayAnim(Ped,Anims[Random]["Dict"],Anims[Random]["Name"],8.0,8.0,-1,1,0,0,0,0)
		end
		if Table["Clothes"] then
			exports["skinshop"]:Apply(Table["Clothes"],Ped)
		end
		if Table["Barber"] then
			exports["barbershop"]:Apply(Table["Barber"],Ped)
		end
		if Table["Tattoos"] then
			for Index,Overlay in pairs(Table["Tattoos"]) do
				AddPedDecorationFromHashes(Ped,Overlay,Index)
			end
		end
		SetEntityVisible(Ped,true,false)
		LocalPlayer["state"]:set("Invisible",false,true)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REFRESH NEARBY PLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
function RefreshNearbyPlayers()
	Citizen.CreateThread(function()
		Wait(500)
		local players = GetActivePlayers()
		local myPed = PlayerPedId()
		for _, player in ipairs(players) do
			if player ~= PlayerId() then
				local ped = GetPlayerPed(player)
				if DoesEntityExist(ped) then
					SetEntityVisible(ped, true, false)
					NetworkSetEntityInvisibleToNetwork(ped, false)
				end
			end
		end
		SetEntityVisible(myPed, true, false)
		NetworkSetEntityInvisibleToNetwork(myPed, false)
		LocalPlayer["state"]:set("Invisible", false, true)
	end)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SPAWN:INCREMENT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("spawn:Increment")
AddEventHandler("spawn:Increment",function(Tables)
	for _,v in pairs(Tables) do
		Locate[#Locate + 1] = { ["Coords"] = v["Coords"], ["name"] = "" }
	end
end)

RegisterCommand('spawn', function()
    TriggerEvent('spawn:Opened')
end)
