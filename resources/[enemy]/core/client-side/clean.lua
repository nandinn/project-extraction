-----------------------------------
-- [CONNECTION]
-----------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

-----------------------------------
-- [THREADS]
-----------------------------------
local time = 2000
local delaycars = time
local cooldown = 100
Spawn = Spawn or {}

CreateThread(function()
    local targetLocation = vector3(133.48, -1039.78, 57.79) -- Localização específica
    local maxDistance = 10000000000000.0 -- Distância máxima em metros

    while true do
        if delaycars > 0 then
            delaycars = delaycars - 1
        end

        if delaycars == 0 then
            local veh = getVehicles()
            for k, v in pairs(veh) do
                if checkCarFunction(k) then
                    -- Pega a posição do veículo
                    local vehCoords = GetEntityCoords(k)
                    
                    -- Calcula a distância entre o veículo e a localização alvo
                    local distance = #(vehCoords - targetLocation)

                    -- Deleta apenas se estiver dentro da distância máxima
                    if distance <= maxDistance then
                        deleteVehicle2(k)
                    end
                end
            end

    		-- TriggerEvent('chatMessage2', icon,"Syna PVP","Todos os veículos sem p1 foram deletados com sucesso.",{83, 138, 244})

            delaycars = time
        end

        Wait(cooldown)
    end
end)

RegisterNetEvent("core:clean")
AddEventHandler("core:clean", function()
 	local veh = getVehicles()
    for k, v in pairs(veh) do
        if checkCarFunction(k) then
            -- Pega a posição do veículo
            local vehCoords = GetEntityCoords(k)
            
            -- Calcula a distância entre o veículo e a localização alvo
            local distance = #(vehCoords - targetLocation)
            -- Deleta apenas se estiver dentro da distância máxima
            if distance <= maxDistance then
                deleteVehicle2(k)
            end
        end
    end
    TriggerEvent('chatMessage2', icon,"SYNA PVP","Todos os veículos sem p1 foram deletados com sucesso.",{83, 138, 244})
end)
 


-----------------------------------
-- [FUNCTIONS]
-----------------------------------
-- Função que coleta todos os veículos presentes no jogo
function getVehicles()
	local r = {}
	local vehs = {}

	-- Coleta todos os veículos no mapa
	local it, veh = FindFirstVehicle()
	if veh then
		table.insert(vehs, veh)
	end
	local ok
	repeat
		ok, veh = FindNextVehicle(it)
		if ok and veh then
			table.insert(vehs, veh)
		end
	until not ok
	EndFindVehicle(it)

	-- Armazena os veículos em uma tabela
	for _, veh in pairs(vehs) do
		r[veh] = veh
	end
	return r
end

function deleteVehicle2(vehicle)
    if IsEntityAVehicle(vehicle) then
        DeleteEntity(vehicle)
    end
end

-- Função para verificar se o veículo está vazio
function checkCarFunction(veh)
	if DoesEntityExist(veh) then -- Verifica se a entidade (veículo) ainda existe
		local vehid = VehToNet(veh)
		if NetworkDoesNetworkIdExist(vehid) then
			local v = NetToVeh(vehid)
			if DoesEntityExist(v) and IsEntityAVehicle(v) then
				if checkCar(v) then 
					return true
				else 
					return false
				end
			end
		end
	end
	return false -- Se a entidade não existir, retorne falso
end


-- Verifica se o veículo está vazio (sem motoristas)
function checkCar(veh)
	for i = -2, 8 do
		if GetPedInVehicleSeat(veh, i) > 0 then
			return false
		end
	end
	return true
end

