-----------------------------------------------------------------------------------------------------------------------------------------
-- DRIFT
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        local timedistance = 1000
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped) then
            local vehicle = GetVehiclePedIsIn(PlayerPedId())
            local speed = GetEntitySpeed(vehicle) * 2.236936
            if GetPedInVehicleSeat(vehicle,-1) == ped then
            timedistance = 100            
                if speed <= 80.0 then
                    if IsControlPressed(1,21) then
                        SetVehicleReduceGrip(vehicle,true)
                    else
                        SetVehicleReduceGrip(vehicle,false)
                    end
                end
            end
        end
        Citizen.Wait(timedistance)
    end
end)