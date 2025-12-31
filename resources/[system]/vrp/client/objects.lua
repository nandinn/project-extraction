-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Init = {}
local Objects = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTS:TABLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("objects:Table")
AddEventHandler("objects:Table", function(Table)
    Objects = Table

    if ObjectsBlips then
        for Number = 1, 120 do
            local Number = tostring(Number)
            local Blip = AddBlipForRadius(Table[Number]["x"], Table[Number]["y"], Table[Number]["z"], 10.0)
            SetBlipAlpha(Blip, ObjectsBlipAlpha)
            SetBlipColour(Blip, ObjectsBlipColour)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTS:ADICIONAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("objects:Adicionar")
AddEventHandler("objects:Adicionar",function(Number,Table)
	Objects[Number] = Table
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGETLABEL
--------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTS:REMOVER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("objects:Remover")
AddEventHandler("objects:Remover",function(Number)
	Objects[Number] = nil

	if Init[Number] then
		if DoesEntityExist(Init[Number]) then
			DeleteEntity(Init[Number])
		end

		Init[Number] = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETCOORDSFROMCAM
-----------------------------------------------------------------------------------------------------------------------------------------
function GetCoordsFromCam(Distance,Coords)
	local Rotation = GetGameplayCamRot()
	local Adjusted = vec3((math.pi / 180) * Rotation["x"],(math.pi / 180) * Rotation["y"],(math.pi / 180) * Rotation["z"])
	local Direction = vec3(-math.sin(Adjusted[3]) * math.abs(math.cos(Adjusted[1])),math.cos(Adjusted[3]) * math.abs(math.cos(Adjusted[1])),math.sin(Adjusted[1]))

	return vec3(Coords[1] + Direction[1] * Distance, Coords[2] + Direction[2] * Distance, Coords[3] + Direction[3] * Distance)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTCOORDS
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.objectCoords(Model)
	local Aplication = false
	local ObjectCoords = false
	local ObjectHeading = false

	if LoadModel(Model) then
		local Progress = true
		local Ped = PlayerPedId()
		local Coords = GetEntityCoords(Ped)
		local Heading = GetEntityHeading(Ped)
		local NextObject = CreateObjectNoOffset(Model,Coords["x"],Coords["y"],Coords["z"],false,false,false)
		SetEntityCollision(NextObject,false,false)
		SetEntityHeading(NextObject,Heading)
		SetEntityAlpha(NextObject,100,false)

		while Progress do
			local Ped = PlayerPedId()
			local Cam = GetGameplayCamCoord()
			local Handle = StartExpensiveSynchronousShapeTestLosProbe(Cam,GetCoordsFromCam(10.0,Cam),-1,Ped,4)
			local _,_,Coords = GetShapeTestResult(Handle)

			if Model == "prop_ld_binbag_01" then
				SetEntityCoords(NextObject,Coords["x"],Coords["y"],Coords["z"] + 0.9,false,false,false,false)
			else
				SetEntityCoords(NextObject,Coords["x"],Coords["y"],Coords["z"],false,false,false,false)
			end

			DwText("~g~F~w~  CANCELAR",4,0.015,0.86,0.38,255,255,255,255)
			DwText("~g~E~w~  COLOCAR OBJETO",4,0.015,0.89,0.38,255,255,255,255)
			DwText("~y~SCROLL UP~w~  GIRA ESQUERDA",4,0.015,0.92,0.38,255,255,255,255)
			DwText("~y~SCROLL DOWN~w~  GIRA DIREITA",4,0.015,0.95,0.38,255,255,255,255)

			if IsControlJustPressed(1,38) then
				Aplication = true
				Progress = false
			end

			if IsControlJustPressed(0,49) then
				Progress = false
			end

			if IsControlJustPressed(0,180) then
				local Heading = GetEntityHeading(NextObject)
				SetEntityHeading(NextObject,Heading + 2.5)
			end

			if IsControlJustPressed(0,181) then
				local Heading = GetEntityHeading(NextObject)
				SetEntityHeading(NextObject,Heading - 2.5)
			end

			Wait(1)
		end

		ObjectCoords = GetEntityCoords(NextObject)
		ObjectHeading = GetEntityHeading(NextObject)

		DeleteEntity(NextObject)
	end

	return Aplication,ObjectCoords,ObjectHeading
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTCONTROLLING
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.ObjectControlling(Model)
	local GroundZ = 0.0
	local Aplication = false
	local ObjectCoords = nil
	local ObjectHeading = 0.0

	if LoadModel(Model) then
		local Progress = true
		local Ped = PlayerPedId()
		local Heading = GetEntityHeading(Ped)
		local Coords = GetOffsetFromEntityInWorldCoords(Ped, 0.0, 1.0, 0.0)
		local NextObject = CreateObjectNoOffset(Model, Coords["x"], Coords["y"], Coords["z"], false, false, false)
		SetEntityHeading(NextObject, Heading)
		SetEntityAlpha(NextObject, 175, false)
		PlaceObjectOnGroundProperly(NextObject)
		SetEntityCollision(NextObject, false, false)

		while Progress do
			DrawGraphOutline(NextObject)

			DwText("~g~F~w~  CANCELAR", 4, 0.015, 0.62, 0.38, 255, 255, 255, 255)
			DwText("~g~E~w~  COLOCAR OBJETO", 4, 0.015, 0.65, 0.38, 255, 255, 255, 255)
			DwText("~y~PAGE UP~w~  PARA CIMA", 4, 0.015, 0.68, 0.38, 255, 255, 255, 255)
			DwText("~y~PAGE DOWN~w~  PARA BAIXO", 4, 0.015, 0.71, 0.38, 255, 255, 255, 255)
			DwText("~y~SCROLL UP~w~  GIRA ESQUERDA", 4, 0.015, 0.74, 0.38, 255, 255, 255, 255)
			DwText("~y~SCROLL DOWN~w~  GIRA DIREITA", 4, 0.015, 0.77, 0.38, 255, 255, 255, 255)
			DwText("~y~ARROW UP~w~  PARA LONGE", 4, 0.015, 0.80, 0.38, 255, 255, 255, 255)
			DwText("~y~ARROW DOWN~w~  PARA PERTO", 4, 0.015, 0.83, 0.38, 255, 255, 255, 255)
			DwText("~y~ARROW LEFT~w~  PARA ESQUERDA", 4, 0.015, 0.86, 0.38, 255, 255, 255, 255)
			DwText("~y~ARROW RIGHT~w~  PARA DIREITA", 4, 0.015, 0.89, 0.38, 255, 255, 255, 255)

			if IsControlJustPressed(1, 38) then
				Aplication = true
				Progress = false
			end

			if IsControlJustPressed(0, 49) then
				Progress = false
			end

			if IsDisabledControlPressed(1, 10) then
				local Coords = GetOffsetFromEntityInWorldCoords(NextObject, 0.0, 0.0, 0.005)
				SetEntityCoordsNoOffset(NextObject, Coords["x"], Coords["y"], Coords["z"], false, false, false)
			end

			if IsDisabledControlPressed(1, 11) then
				local Coords = GetOffsetFromEntityInWorldCoords(NextObject, 0.0, 0.0, -0.005)
				SetEntityCoordsNoOffset(NextObject, Coords["x"], Coords["y"], Coords["z"], false, false, false)
			end

			if IsDisabledControlPressed(1, 172) then
				local Coords = GetOffsetFromEntityInWorldCoords(NextObject, 0.0, 0.005, 0.0)
				SetEntityCoordsNoOffset(NextObject, Coords["x"], Coords["y"], Coords["z"], false, false, false)
			end

			if IsDisabledControlPressed(1, 173) then
				local Coords = GetOffsetFromEntityInWorldCoords(NextObject, 0.0, -0.005, 0.0)
				SetEntityCoordsNoOffset(NextObject, Coords["x"], Coords["y"], Coords["z"], false, false, false)
			end

			if IsDisabledControlPressed(1, 174) then
				local Coords = GetOffsetFromEntityInWorldCoords(NextObject, -0.005, 0.0, 0.0)
				SetEntityCoordsNoOffset(NextObject, Coords["x"], Coords["y"], Coords["z"], false, false, false)
			end

			if IsDisabledControlPressed(1, 175) then
				local Coords = GetOffsetFromEntityInWorldCoords(NextObject, 0.005, 0.0, 0.0)
				SetEntityCoordsNoOffset(NextObject, Coords["x"], Coords["y"], Coords["z"], false, false, false)
			end

			if IsControlJustPressed(0, 180) then
				local Heading = GetEntityHeading(NextObject)
				SetEntityHeading(NextObject, Heading + 2.5)
			end

			if IsControlJustPressed(0, 181) then
				local Heading = GetEntityHeading(NextObject)
				SetEntityHeading(NextObject, Heading - 2.5)
			end

			Wait(1)
		end

		ObjectCoords = GetEntityCoords(NextObject)
		ObjectHeading = GetEntityHeading(NextObject)

		DeleteEntity(NextObject)
	end

	return Aplication, ObjectCoords, ObjectHeading
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DWTEXT
-----------------------------------------------------------------------------------------------------------------------------------------
function DwText(Text, Font, x, y, Scale, r, g, b, a)
	SetTextFont(Font)
	SetTextScale(Scale, Scale)
	SetTextColour(r, g, b, a)
	SetTextOutline()
	SetTextEntry("STRING")
	AddTextComponentString(Text)
	DrawText(x, y)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRAWGRAPHOUTLINE
-----------------------------------------------------------------------------------------------------------------------------------------
function DrawGraphOutline(Object)
	local Coords = GetEntityCoords(Object)
	local x, y, z = Coords - GetOffsetFromEntityInWorldCoords(Object, 2.0, 0.0, 0.0),
		Coords - GetOffsetFromEntityInWorldCoords(Object, 0.0, 2.0, 0.0),
		Coords - GetOffsetFromEntityInWorldCoords(Object, 0.0, 0.0, 2.0)
	local x1, x2, y1, y2, z1, z2 = Coords - x, Coords + x, Coords - y, Coords + y, Coords - z, Coords + z
	DrawLine(x1.x, x1.y, x1.z, x2.x, x2.y, x2.z, 255, 0, 0, 255)
	DrawLine(y1.x, y1.y, y1.z, y2.x, y2.y, y2.z, 0, 0, 255, 255)
	DrawLine(z1.x, z1.y, z1.z, z2.x, z2.y, z2.z, 0, 255, 0, 255)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- vRP:EXPLOSION
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("vRP:Explosion")
AddEventHandler("vRP:Explosion",function(Coords)
	AddExplosion(Coords,2,1.0,true,false,false)
end)