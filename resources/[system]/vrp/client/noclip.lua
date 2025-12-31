-- -----------------------------------------------------------------------------------------------------------------------------------------
-- -- VARIABLES
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- local NoClip = false
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- -- NOCLIP
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- function tvRP.noClip()
-- 	NoClip = not NoClip
-- 	local Ped = PlayerPedId()

-- 	if NoClip then
-- 		LocalPlayer["state"]:set("Invisible",true,false)
-- 		LocalPlayer["state"]:set("Invincible",true,false)

-- 		SetEntityCollision(Ped,false,false)
-- 		SetEntityVisible(Ped,false,false)
-- 		SetEntityInvincible(Ped,false)
-- 	else
-- 		SetEntityCollision(Ped,true,true)
-- 		SetEntityVisible(Ped,true,false)
-- 		SetEntityInvincible(Ped,false)

-- 		LocalPlayer["state"]:set("Invincible",false,false)
-- 		LocalPlayer["state"]:set("Invisible",false,false)
-- 	end

-- 	while NoClip do
-- 		local Speed = 1.0
-- 		local Ped = PlayerPedId()
-- 		local cX,cY,cZ = GetCamDirections()
-- 		local Coords = GetEntityCoords(Ped)
-- 		local X,Y,Z = table.unpack(Coords)

-- 		if IsControlPressed(0,21) then
-- 			Speed = 5.0
-- 		end

-- 		if IsControlPressed(0,32) then
-- 			X = X + Speed * cX
-- 			Y = Y + Speed * cY
-- 			Z = Z + Speed * cZ
-- 		end

-- 		if IsControlPressed(0,269) then
-- 			X = X - Speed * cX
-- 			Y = Y - Speed * cY
-- 			Z = Z - Speed * cZ
-- 		end

-- 		if IsControlPressed(0,10) then
-- 			Z = Z + 0.25
-- 		end

-- 		if IsControlPressed(0,11) then
-- 			Z = Z - 0.25
-- 		end

-- 		SetEntityCoordsNoOffset(Ped,X,Y,Z,false,false,false)

-- 		Wait(1)
-- 	end
-- end
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- -- GETCAMDIRECTION
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- function GetCamDirections()
-- 	local Ped = PlayerPedId()
-- 	local Pitch = GetGameplayCamRelativePitch()
-- 	local Heading = GetGameplayCamRelativeHeading() + GetEntityHeading(Ped)
-- 	local x = -math.sin(Heading * math.pi / 180.0)
-- 	local y = math.cos(Heading * math.pi / 180.0)
-- 	local z = math.sin(Pitch * math.pi / 180.0)
-- 	local Len = math.sqrt(x * x + y * y + z * z)
-- 	if Len ~= 0 then
-- 		x = x / Len
-- 		y = y / Len
-- 		z = z / Len
-- 	end

-- 	return x,y,z
-- end

 -----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local IsNoClipping      = false
local PlayerPed         = nil
local NoClipEntity      = nil
local Camera            = nil
local NoClipAlpha       = nil
local PlayerIsInVehicle = false

local MinY, MaxY        = -89.0, 89.0

-- Configurações de perspectiva
local PedFirstPersonNoClip      = true       -- No Clip em primeira pessoa quando não está em veículo
local VehFirstPersonNoClip      = false      -- No Clip em primeira pessoa quando está em veículo
local ESCEnable                 = true       -- Acesso ao mapa durante NoClip

-- Configurações de velocidade
local Speed                     = 1          -- Padrão: 1
local MaxSpeed                  = 25.0       -- Padrão: 25.0

-- Controles
local MOVE_FORWARDS             = 32         -- W
local MOVE_BACKWARDS            = 33         -- S
local MOVE_LEFT                 = 34         -- A
local MOVE_RIGHT                = 35         -- D
local MOVE_UP                   = 22         -- Espaço
local MOVE_DOWN                 = 36         -- Control Esquerdo

local SPEED_DECREASE            = 14         -- Mouse wheel down
local SPEED_INCREASE            = 15         -- Mouse wheel up
local SPEED_RESET               = 348        -- Mouse wheel click
local SPEED_FAST_MODIFIER       = 19         -- Left Shift
local SPEED_FASTER_MODIFIER     = 21         -- Left Alt

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES AUXILIARES
-----------------------------------------------------------------------------------------------------------------------------------------
local DisabledControls = function()
    EnableControlAction(0, 220, true)
    EnableControlAction(0, 221, true)
    EnableControlAction(0, 245, true)
    if ESCEnable then
        EnableControlAction(0, 200, true)
    end
end

local IsControlAlwaysPressed = function(inputGroup, control)
    return IsControlPressed(inputGroup, control) or IsDisabledControlPressed(inputGroup, control)
end

local IsPedDrivingVehicle = function(ped, veh)
    return ped == GetPedInVehicleSeat(veh, -1)
end

local SetupCam = function()
    local entityRot = GetEntityRotation(NoClipEntity)
    Camera = CreateCameraWithParams("DEFAULT_SCRIPTED_CAMERA", GetEntityCoords(NoClipEntity), vector3(0.0, 0.0, entityRot.z), 75.0)
    SetCamActive(Camera, true)
    RenderScriptCams(true, true, 1000, false, false)

    if PlayerIsInVehicle == 1 then
        AttachCamToEntity(Camera, NoClipEntity, 0.0, VehFirstPersonNoClip == true and 0.5 or -4.5, VehFirstPersonNoClip == true and 1.0 or 2.0, true)
    else
        AttachCamToEntity(Camera, NoClipEntity, 0.0, PedFirstPersonNoClip == true and 0.0 or -2.0, PedFirstPersonNoClip == true and 1.0 or 0.5, true)
    end
end

local DestroyCamera = function()
    SetGameplayCamRelativeHeading(0)
    RenderScriptCams(false, true, 1000, true, true)
    DetachEntity(NoClipEntity, true, true)
    SetCamActive(Camera, false)
    DestroyCam(Camera, true)
end

local GetGroundCoords = function(coords)
    local rayCast               = StartShapeTestRay(coords.x, coords.y, coords.z, coords.x, coords.y, -10000.0, 1, 0)
    local _, hit, hitCoords     = GetShapeTestResult(rayCast)
    return (hit == 1 and hitCoords) or coords
end

local CheckInputRotation = function()
    local rightAxisX = GetControlNormal(0, 220)
    local rightAxisY = GetControlNormal(0, 221)

    local rotation = GetCamRot(Camera, 2)

    local yValue = rightAxisY * -5
    local newX
    local newZ = rotation.z + (rightAxisX * -10)
    if (rotation.x + yValue > MinY) and (rotation.x + yValue < MaxY) then
        newX = rotation.x + yValue
    end
    if newX ~= nil and newZ ~= nil then
        SetCamRot(Camera, vector3(newX, rotation.y, newZ), 2)
    end
    
    SetEntityHeading(NoClipEntity, math.max(0, (rotation.z % 360)))
end

RunNoClipThread = function()
    Citizen.CreateThread(function()
        while IsNoClipping do
            Citizen.Wait(0)
            CheckInputRotation()
            DisabledControls()

            -- Controle de velocidade
            if IsControlAlwaysPressed(2, SPEED_DECREASE) then
                Speed = Speed - 0.5
                if Speed < 0.5 then
                    Speed = 0.5
                end
            elseif IsControlAlwaysPressed(2, SPEED_INCREASE) then
                Speed = Speed + 0.5
                if Speed > MaxSpeed then
                    Speed = MaxSpeed
                end
            elseif IsDisabledControlJustReleased(0, SPEED_RESET) then
                Speed = 1
            end

            -- Modificadores de velocidade
            local multi = 1.0
            if IsControlAlwaysPressed(0, SPEED_FAST_MODIFIER) then
                multi = 2
            elseif IsControlAlwaysPressed(0, SPEED_FASTER_MODIFIER) then
                multi = 4
            elseif IsControlAlwaysPressed(0, SPEED_SLOW_MODIFIER) then
                multi = 0.25
            end

            -- Movimento para frente/trás
            if IsControlAlwaysPressed(0, MOVE_FORWARDS) then
                local pitch = GetCamRot(Camera, 0)

                if pitch.x >= 0 then
                    SetEntityCoordsNoOffset(NoClipEntity, GetOffsetFromEntityInWorldCoords(NoClipEntity, 0.0, 0.5*(Speed * multi), (pitch.x*((Speed/2) * multi))/89))
                else
                    SetEntityCoordsNoOffset(NoClipEntity, GetOffsetFromEntityInWorldCoords(NoClipEntity, 0.0, 0.5*(Speed * multi), -1*((math.abs(pitch.x)*((Speed/2) * multi))/89)))
                end
            elseif IsControlAlwaysPressed(0, MOVE_BACKWARDS) then
                local pitch = GetCamRot(Camera, 2)

                if pitch.x >= 0 then
                    SetEntityCoordsNoOffset(NoClipEntity, GetOffsetFromEntityInWorldCoords(NoClipEntity, 0.0, -0.5*(Speed * multi), -1*(pitch.x*((Speed/2) * multi))/89))
                else
                    SetEntityCoordsNoOffset(NoClipEntity, GetOffsetFromEntityInWorldCoords(NoClipEntity, 0.0, -0.5*(Speed * multi), ((math.abs(pitch.x)*((Speed/2) * multi))/89)))
                end
            end

            -- Movimento lateral
            if IsControlAlwaysPressed(0, MOVE_LEFT) then
                SetEntityCoordsNoOffset(NoClipEntity, GetOffsetFromEntityInWorldCoords(NoClipEntity, -0.5*(Speed * multi), 0.0, 0.0))
            elseif IsControlAlwaysPressed(0, MOVE_RIGHT) then
                SetEntityCoordsNoOffset(NoClipEntity, GetOffsetFromEntityInWorldCoords(NoClipEntity, 0.5*(Speed * multi), 0.0, 0.0))
            end

            -- Movimento vertical
            if IsControlAlwaysPressed(0, MOVE_UP) then
                SetEntityCoordsNoOffset(NoClipEntity, GetOffsetFromEntityInWorldCoords(NoClipEntity, 0.0, 0.0, 0.5*(Speed * multi)))
            elseif IsControlAlwaysPressed(0, MOVE_DOWN) then
                SetEntityCoordsNoOffset(NoClipEntity, GetOffsetFromEntityInWorldCoords(NoClipEntity, 0.0, 0.0, -0.5*(Speed * multi)))
            end

            local coords = GetEntityCoords(NoClipEntity)
   
            RequestCollisionAtCoord(coords.x, coords.y, coords.z)

            FreezeEntityPosition(NoClipEntity, true)
            -- SetEntityCollision(NoClipEntity, false, false)
            -- SetEntityVisible(NoClipEntity, false, false)
            -- SetEntityInvincible(NoClipEntity, true)
            -- SetLocalPlayerVisibleLocally(true)
            -- SetEntityAlpha(NoClipEntity, NoClipAlpha, false)
            -- if PlayerIsInVehicle == 1 then
            --     SetEntityAlpha(PlayerPed, NoClipAlpha, false)
            -- end
            -- SetEveryoneIgnorePlayer(PlayerPed, true)
            -- SetPoliceIgnorePlayer(PlayerPed, true)
        end
        StopNoClip()
    end)
end

StopNoClip = function()
    FreezeEntityPosition(NoClipEntity, false)
    SetEntityCollision(NoClipEntity, true, true)
    SetEntityVisible(NoClipEntity, true, false)
    SetLocalPlayerVisibleLocally(true)
    ResetEntityAlpha(NoClipEntity)
    ResetEntityAlpha(PlayerPed)
    SetEveryoneIgnorePlayer(PlayerPed, false)
    SetPoliceIgnorePlayer(PlayerPed, false)
    ResetEntityAlpha(NoClipEntity)
    SetPoliceIgnorePlayer(PlayerPed, true)

    if GetVehiclePedIsIn(PlayerPed, false) ~= 0 then
        while (not IsVehicleOnAllWheels(NoClipEntity)) and not IsNoClipping do
            Wait(0)
        end
        while not IsNoClipping do
            Wait(0)
            if IsVehicleOnAllWheels(NoClipEntity) then
                return SetEntityInvincible(NoClipEntity, false)
            end
        end
    else
        if (IsPedFalling(NoClipEntity) and math.abs(1 - GetEntityHeightAboveGround(NoClipEntity)) > 1.00) then
            while (IsPedStopped(NoClipEntity) or not IsPedFalling(NoClipEntity)) and not IsNoClipping do
                Wait(0)
            end
        end
        while not IsNoClipping do
            Wait(0)
            if (not IsPedFalling(NoClipEntity)) and (not IsPedRagdoll(NoClipEntity)) then
                return SetEntityInvincible(NoClipEntity, false)
            end
        end
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÃO PRINCIPAL NOCLIP ADAPTADA PARA tvRP
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.noClip()
    IsNoClipping = not IsNoClipping
    PlayerPed    = PlayerPedId()
    PlayerIsInVehicle = IsPedInAnyVehicle(PlayerPed, false)
    
    if PlayerIsInVehicle ~= 0 and IsPedDrivingVehicle(PlayerPed, GetVehiclePedIsIn(PlayerPed, false)) then
        NoClipEntity = GetVehiclePedIsIn(PlayerPed, false)
        SetVehicleEngineOn(NoClipEntity, not IsNoClipping, true, IsNoClipping)
        NoClipAlpha = VehFirstPersonNoClip == true and 0 or 51
    else
        NoClipEntity = PlayerPed
        NoClipAlpha = PedFirstPersonNoClip == true and 0 or 51
    end

    if IsNoClipping then
        -- Ativa estados tvRP
        LocalPlayer["state"]:set("Invisible", true, false)
        LocalPlayer["state"]:set("Invincible", true, false)

            SetEntityInvincible(NoClipEntity, true)
            SetLocalPlayerVisibleLocally(true)
            SetEntityAlpha(NoClipEntity, NoClipAlpha, false)
            if PlayerIsInVehicle == 1 then
                SetEntityAlpha(PlayerPed, NoClipAlpha, false)
            end
            SetEveryoneIgnorePlayer(PlayerPed, true)
            SetPoliceIgnorePlayer(PlayerPed, true)

        FreezeEntityPosition(PlayerPed)
        SetupCam()
        PlaySoundFromEntity(-1, "SELECT", PlayerPed, "HUD_LIQUOR_STORE_SOUNDSET", 0, 0)

        if not PlayerIsInVehicle then
            if PedFirstPersonNoClip then
                Citizen.Wait(1000)
            end
        else
            if VehFirstPersonNoClip then
                Citizen.Wait(1000)
            end
        end

    else
        -- Desativa estados tvRP
        LocalPlayer["state"]:set("Invincible", false, false)
        LocalPlayer["state"]:set("Invisible", false, false)

        local groundCoords = GetGroundCoords(GetEntityCoords(NoClipEntity))
        SetEntityCoords(NoClipEntity, groundCoords.x, groundCoords.y, groundCoords.z, false, false, false, true)
        Citizen.Wait(50)
        DestroyCamera()
        PlaySoundFromEntity(-1, "CANCEL", PlayerPed, "HUD_LIQUOR_STORE_SOUNDSET", 0, 0)
    end
        
    SetUserRadioControlEnabled(not IsNoClipping)
   
    if IsNoClipping then
        RunNoClipThread()
		SetEntityCollision(NoClipEntity, false, false)
        SetEntityVisible(NoClipEntity, false, false)
    end
end