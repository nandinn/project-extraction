local friends = {}
local name2 = ""
local friendBlips = {}

-- Função para limpar TODOS os blips
local function ClearAllBlips()
    for serverId, blip in pairs(friendBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    friendBlips = {}
end

RegisterNetEvent('updateMembers')
AddEventHandler("updateMembers", function(group, name)
    -- CRITICAL: Limpar blips antigos ANTES de atualizar
    ClearAllBlips()
    
    friends = group
    name2 = name
    
    -- Se não há membros, garantir que está tudo limpo
    if not next(friends) then
        friends = {}
    end
end)

CreateThread(function()
    while true do
        Wait(0)

        local ped = PlayerPedId()
        local myCoords = GetEntityCoords(ped)
        local myServerId = GetPlayerServerId(PlayerId())

        if not next(friends) then
            Wait(500)
            goto continue
        end

        -- Impedir tiro se estiver mirando em amigo
        if IsPlayerFreeAiming(PlayerId()) then
            local _, aimedPed = GetEntityPlayerIsFreeAimingAt(PlayerId())

            if aimedPed and IsPedAPlayer(aimedPed) then
                local targetPlayer = NetworkGetPlayerIndexFromPed(aimedPed)
                if targetPlayer ~= -1 then
                    local targetServerId = GetPlayerServerId(targetPlayer)

                    for _, friendId in pairs(friends) do
                        if friendId.src == targetServerId then
                            DisablePlayerFiring(PlayerId(), true)
                            break
                        end
                    end
                end
            end
        end

        -- Mostrar nome, distância e adicionar blip com escala variável
        for _, src in ipairs(friends) do
            local playerId = GetPlayerFromServerId(src.src)

            if playerId ~= -1 then
                local targetPed = GetPlayerPed(playerId)

                if targetPed ~= ped and DoesEntityExist(targetPed) then
                    local targetCoords = GetEntityCoords(targetPed)
                    local dist = #(myCoords - targetCoords)

                    if dist < 105.0 then
                        local name = src.name
                        local distRounded = math.floor(dist + 0.5)

                        -- Calcular escala baseada na distância
                        -- Quanto mais longe, menor o blip (0.9 perto, 0.4 longe)
                        local blipScale = 0.9 - (dist / 105.0) * 0.5
                        if blipScale < 0.4 then blipScale = 0.4 end
                        if blipScale > 0.9 then blipScale = 0.9 end

                        -- Mostrar nome até 105 metros (mesma distância do blip)
                        DrawText3D(
                            targetCoords.x,
                            targetCoords.y,
                            targetCoords.z + 1.0,
                            string.format("~r~[%dm]~w~ %s", distRounded, name),
                            dist -- Passa a distância para ajustar o texto também
                        )

                        if not friendBlips[src.src] or not DoesBlipExist(friendBlips[src.src]) then
                            local blip = AddBlipForEntity(targetPed)
                            SetBlipSprite(blip, 1)
                            SetBlipColour(blip, 3)
                            SetBlipScale(blip, blipScale)
                            SetBlipAsShortRange(blip, true)
                            SetBlipShowCone(blip, true)
                            ShowHeadingIndicatorOnBlip(blip, true)
                            BeginTextCommandSetBlipName("STRING")
                            AddTextComponentString(name)
                            EndTextCommandSetBlipName(blip)

                            friendBlips[src.src] = blip
                        else
                            -- Atualizar posição E escala do blip existente
                            SetBlipCoords(friendBlips[src.src], targetCoords)
                            SetBlipScale(friendBlips[src.src], blipScale)
                        end
                    end
                end
            end
        end

        ::continue::
        -- Remover blips de quem não está mais nos friends
        for serverId, blip in pairs(friendBlips) do
            local stillFriend = false
            for _, friend in pairs(friends) do
                if friend.src == serverId then
                    stillFriend = true
                    break
                end
            end

            if not stillFriend then
                if DoesBlipExist(blip) then
                    RemoveBlip(blip)
                end
                friendBlips[serverId] = nil
            end
        end
    end
end)

-- Thread otimizada para verificar blips perdidos
CreateThread(function()
    while true do
        Wait(15000) -- verifica a cada 15s
        
        if next(friends) then -- Só executa se tiver amigos na gang
            local myPed = PlayerPedId()
            local myCoords = GetEntityCoords(myPed)
            
            -- Força a criação de blips apenas para membros próximos que deveriam ter blip
            for _, src in ipairs(friends) do
                local playerId = GetPlayerFromServerId(src.src)
                
                if playerId ~= -1 then
                    local targetPed = GetPlayerPed(playerId)
                    
                    if targetPed ~= myPed and DoesEntityExist(targetPed) then
                        local targetCoords = GetEntityCoords(targetPed)
                        local dist = #(myCoords - targetCoords)
                        
                        -- FORCA A CRIACAO SE ESTIVER DENTRO DE 105 METROS
                        if dist < 105.0 and (not friendBlips[src.src] or not DoesBlipExist(friendBlips[src.src])) then
                            -- Calcular escala baseada na distância
                            local blipScale = 0.9 - (dist / 105.0) * 0.5
                            if blipScale < 0.4 then blipScale = 0.4 end
                            if blipScale > 0.9 then blipScale = 0.9 end
                            
                            local blip = AddBlipForEntity(targetPed)
                            SetBlipSprite(blip, 1)
                            SetBlipColour(blip, 3)
                            SetBlipScale(blip, blipScale)
                            SetBlipAsShortRange(blip, true)
                            SetBlipShowCone(blip, true)
                            ShowHeadingIndicatorOnBlip(blip, true)
                            BeginTextCommandSetBlipName("STRING")
                            AddTextComponentString(src.name)
                            EndTextCommandSetBlipName(blip)
                            
                            friendBlips[src.src] = blip
                            print("Blip recuperado para: " .. src.name) -- Debug
                        end
                    end
                end
            end
        end
    end
end)

function DrawText3D(x, y, z, text, dist)
    local onScreen, _x, _y = GetScreenCoordFromWorldCoord(x, y, z)
    local camDist = #(GetGameplayCamCoords() - vec(x, y, z))

    local scale = (4.00001 / camDist) * 0.3
    
    -- Quanto mais longe, menor o texto
    local distanceFactor = 1.0 - (dist / 105.0) * 0.4 -- Reduz até 40% no máximo
    scale = scale * distanceFactor
    
    if scale > 0.2 then
        scale = 0.2
    elseif scale < 0.10 then
        scale = 0.10
    end

    local fov = (1 / GetGameplayCamFov()) * 100
    scale = scale * fov

    if scale >= 0.31 then
        scale = 0.3
    end

    if onScreen then
        SetTextFont(4)
        SetTextScale(scale, scale)
        SetTextColour(255, 255, 255, 210) 
        SetTextProportional(true)
        SetTextCentre(true)
        SetTextDropshadow(50, 210, 210, 210, 255)
        SetTextOutline()
        SetTextEntry("STRING")
        AddTextComponentString(text)
        DrawText(_x, _y - 0.025)
    end
end