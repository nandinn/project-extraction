-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPC = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Creative = {}
Tunnel.bindInterface("survival",Creative)

local survival = Tunnel.getInterface("survival")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Death = false
local DeathTimer = 1500
local Cooldown = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------

local lastVehicle = nil
local friends = {}

-- Verifica se o jogador entra em um veículo
CreateThread(function()
    while true do
        Wait(500)

        local ped = PlayerPedId()

        if IsPedInAnyVehicle(ped, false) then
            local veh = GetVehiclePedIsIn(ped, false)

            if veh and veh ~= lastVehicle then
                lastVehicle = veh
            end
        end
    end
end)


RegisterNetEvent('updateMembers')
AddEventHandler("updateMembers", function(group)
    friends = group
end)


-- RegisterCommand("Revive", function()
--     local Ped = PlayerPedId()
--     if Death and DeathTimer <= 0 then
--         SetEntityCoords(Ped, 1369.9, -578.45, 74.37, false, false, false, false)
--         SetEntityHeading(Ped, 68.04)

--         Creative.Revive(200, false)
--         TriggerEvent("admin:resetSpectate")
--     end
-- end)

-- RegisterKeyMapping("Revive", "Reviver", "keyboard", "E")

RegisterCommand("Revive", function()
    local Ped = PlayerPedId()
    if Death and DeathTimer <= 0 then
        -- cordenadas disponiveis
        local spawnLocations = {
            {x = 1369.9, y = -578.45, z = 74.37, heading = 68.04},
            {x = 1292.09, y = -545.47, z = 70.06, heading = 180.0},
            {x = 1266.02, y = -584.42, z = 69.03, heading = 90.0},
            {x = 1283.48, y = -472.31, z = 69.1, heading = 270.0}
        }
        -- acha uma coordenada random
        local randomIndex = math.random(1, #spawnLocations)
        local selectedSpawn = spawnLocations[randomIndex]
        
        SetEntityCoords(Ped, selectedSpawn.x, selectedSpawn.y, selectedSpawn.z, false, false, false, false)
        SetEntityHeading(Ped, selectedSpawn.heading)

        Creative.Revive(200, false)
        TriggerEvent("admin:resetSpectate")
    end
end)

RegisterKeyMapping("Revive", "Reviver", "keyboard", "E")

CreateThread(function()
    while true do
        local TimeDistance = 999

        if LocalPlayer["state"]["Active"] then
            local Ped = PlayerPedId()
            if GetEntityHealth(Ped) <= 100 then
                if not Death then
                    Death = true
                    local Coords = GetEntityCoords(Ped)

                    DeathTimer = 1

                    if lastVehicle and DoesEntityExist(lastVehicle) then
                        DeleteEntity(lastVehicle)
                        local netId = NetworkGetNetworkIdFromEntity(lastVehicle)
                        TriggerServerEvent("Cars:deleteVehicleByNetId", netId)
                    end

                    NetworkResurrectLocalPlayer(Coords, 0.0)
                    NetworkSetFriendlyFireOption(false)
                    SetEntityInvincible(Ped, true)
                    SetEntityHealth(Ped, 100)

                    TriggerServerEvent("playerDied")

                    DisableControlAction(0, 18, true)
                    DisableControlAction(0, 199, true)
                    DisableControlAction(0, 200, true)
                    DisableControlAction(0, 202, true)
                    DisableControlAction(0, 177, true)
                    DisableControlAction(0, 121, true)

                    if not IsEntityPlayingAnim(Ped, "combat@damage@writheidle_c", "writhe_idle_g", 3) and not IsPedInAnyVehicle(Ped) and not IsEntityPlayingAnim(Ped, "nm", "firemans_carry", 3) then
                        vRP.playAnim(false, { "combat@damage@writheidle_c", "writhe_idle_g" }, true)
                    end
                    TriggerEvent("inventory:Close")
                else
                    TimeDistance = 0
                    SetEntityHealth(Ped, 100)

                    DisableControlAction(0, 18, true)
                    DisableControlAction(0, 199, true)
                    DisableControlAction(0, 200, true)
                    DisableControlAction(0, 202, true)
                    DisableControlAction(0, 177, true)
                    DisableControlAction(0, 121, true)

                    if not IsEntityPlayingAnim(Ped, "combat@damage@writheidle_c", "writhe_idle_g", 3) and not IsPedInAnyVehicle(Ped) and not IsEntityPlayingAnim(Ped, "nm", "firemans_carry", 3) then
                        vRP.playAnim(false, { "combat@damage@writheidle_c", "writhe_idle_g" }, true)
                    end

                    if IsPedInAnyVehicle(Ped) then
                        local Vehicle = GetVehiclePedIsUsing(Ped)
                        if GetPedInVehicleSeat(Vehicle, -1) == Ped then
                            SetVehicleEngineOn(Vehicle, false, true, true)
                        end
                    end

                    if GetGameTimer() >= Cooldown then
                        Cooldown = GetGameTimer() + 1000

                        if DeathTimer > 0 then
                            DeathTimer = DeathTimer - 1

                            if DeathTimer <= 0 then
                                if LocalPlayer["state"]["Route"] < 900000 then
                                    TriggerEvent("survival", true)
                                end
                            end
                        end
                    end
                end
            end
        end

        Wait(TimeDistance)
    end
end) --STRIKERDEV


local friends = {} -- lista de server IDs dos amigos (atualize via evento)

RegisterNetEvent('updateMembers')
AddEventHandler('updateMembers', function(newFriends)
    friends = newFriends
end)

RegisterCommand("reviveFriend", function()
    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)

    if GetEntityHealth(ped) > 101 then
        for _, friendServerId in ipairs(friends) do
            local playerIndex = GetPlayerFromServerId(friendServerId.src)
            if playerIndex ~= -1 then
                local targetPed = GetPlayerPed(playerIndex)
                if targetPed and targetPed ~= ped and DoesEntityExist(targetPed) then
                    local targetCoords = GetEntityCoords(targetPed)
                    local distance = #(targetCoords - pedCoords)
                    if GetEntityHealth(targetPed) <= 101 and distance <= 2.0 then
                        if not IsPedInAnyVehicle(ped, false) then
                            local currentWeapon = GetSelectedPedWeapon(ped)
                            SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)
                            vRP.playAnim(false, { "mini@cpr@char_a@cpr_str", "cpr_pumpchest" }, true)
                            local reviveTime = survival.GetReviveTime() or 5000
                            TriggerEvent("Progress", "Reanimando", reviveTime)
                            Wait(reviveTime)
                            ClearPedTasks(ped)
                            SetCurrentPedWeapon(ped, currentWeapon, true)
                            TriggerServerEvent("survival:Revive", friendServerId.src)
                            Death = false
                            DeathTimer = 150
                            NetworkSetFriendlyFireOption(true)
                            SetEntityInvincible(ped, false)
                            TriggerEvent("survival", false)
                        end
                    end
                end
            end
        end
    end
end)

RegisterKeyMapping("reviveFriend", "Reanimar amigo", "keyboard", "E")

CreateThread(function()
    while true do
        local timeIdle = 1000
        local ped = PlayerPedId()
        local pedCoords = GetEntityCoords(ped)

        if GetEntityHealth(ped) > 101 then
            for _, friendServerId in ipairs(friends) do
                local playerIndex = GetPlayerFromServerId(friendServerId.src)
                if playerIndex ~= -1 then
                    local targetPed = GetPlayerPed(playerIndex)
                    if targetPed and targetPed ~= ped and DoesEntityExist(targetPed) then
                        local targetCoords = GetEntityCoords(targetPed)
                        local distance = #(targetCoords - pedCoords)
                        if GetEntityHealth(targetPed) <= 101 then
                            if distance < 5 then
                                timeIdle = 0
                                if distance <= 2.5 then
                                    DrawText3D(targetCoords.x, targetCoords.y, targetCoords.z - 0.30, "~w~Pressione ~r~[E]~w~ para Reanimar")
                                end
                            end
                        end
                    end
                end
            end
        end

        Wait(timeIdle)
    end
end)




function DrawText3D(x, y, z, text)
    SetDrawOrigin(x, y, z, 0)
    SetTextFont(4)
    SetTextProportional(0)
    SetTextScale(0.35, 0.35)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(2, 0, 0, 0, 150)
    SetTextDropShadow()
    SetTextOutline()
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REVIVE
-----------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
-- REVIVE
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Revive", function(Health, Arena)
    local Ped = PlayerPedId()

    SetEntityHealth(Ped, Health)
    SetEntityInvincible(Ped, false)

    -- 🔹 LIMPA TODO SANGUE, SUJEIRA, MOLHADO, FERIMENTOS VISUAIS, ETC
    ClearPedBloodDamage(Ped)
    ResetPedVisibleDamage(Ped)
    ClearPedWetness(Ped)
    ClearPedEnvDirt(Ped)
    ClearPedDamageDecalByZone(Ped, 0, "ALL")
    ClearPedDamageDecalByZone(Ped, 1, "ALL")
    ClearPedDamageDecalByZone(Ped, 2, "ALL")
    ClearPedDamageDecalByZone(Ped, 3, "ALL")
    ClearPedDamageDecalByZone(Ped, 4, "ALL")
    ClearPedDamageDecalByZone(Ped, 5, "ALL")
    ClearPedDamageDecalByZone(Ped, 6, "ALL")
    ClearPedDamageDecalByZone(Ped, 7, "ALL")

    -- 🔹 Remove sangramento visual de efeitos externos (caso algum script use)
    ResetPedMovementClipset(Ped, 0)
    ResetPedStrafeClipset(Ped)
    ResetPedWeaponMovementClipset(Ped)
    ClearPedTasksImmediately(Ped)

    if Arena then
        SetPedArmour(Ped, 99)
    end

    if Death then
        Death = false
        DeathTimer = 5

        ClearPedTasks(Ped)
        NetworkSetFriendlyFireOption(true)

        TriggerEvent("survival", false)

        if LocalPlayer["state"]["Route"] < 900000 then
            TriggerEvent("paramedic:Reset")
            TriggerServerEvent("pma-voice:toggleMute", false)
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REVIVE
-----------------------------------------------------------------------------------------------------------------------------------------
function Creative.Revive(Health,Arena)
	exports["core"]:Revive(Health,Arena)
end