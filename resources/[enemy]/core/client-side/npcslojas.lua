-----------------------------------------------------------------------------------------------------------------------------------------
-- kadu
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Enemy = {}
Tunnel.bindInterface("core",Enemy)
vSERVER = Tunnel.getInterface("core")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local pedList = {
    ---- LOBBY samir
    {
        ["coords"] = { 1376.01,-594.26,74.34,51.03 },
        ["hash"] = "g_m_y_ballaorig_01",
        ["name"] = " PRESSIONE ~r~[E]~s~  ROUPAS",
        ["callback"] = "skinshop:Open",
        ["tunnel"] = "client"
    },
    {
        ["coords"] = { -1647.09,-991.75,13.01,229.61 },
        ["hash"] = "g_m_y_ballaorig_01",
        ["name"] = " PRESSIONE ~r~[E]~s~  ROUPAS",
        ["callback"] = "skinshop:Open",
        ["tunnel"] = "client"
    },
    {
        ["coords"] = { 1361.12,-596.72,74.32,357.17 },
        ["hash"] = "g_m_y_famca_01",
        ["name"] = " PRESSIONE  ~r~[E]~s~  BARBEARIA",
        ["callback"] = "barbershop:Open",
        ["args"] = { "barber" },
        ["tunnel"] = "client"
    },
    {
        ["coords"] = { -1650.88,-996.31,13.01,226.78 },
        ["hash"] = "g_m_y_famca_01",
        ["name"] = " PRESSIONE  ~r~[E]~s~  BARBEARIA",
        ["callback"] = "barbershop:Open",
        ["args"] = { "barber" },
        ["tunnel"] = "client"
    },
    {
        ["coords"] = { 1380.88,-589.5,74.34,56.7 },
        ["hash"] = "g_m_y_salvaboss_01",
        ["name"] = " PRESSIONE  ~r~[E]~s~ TATUAGEM",
        ["callback"] = "tattooshop:Open",
        ["args"] = { "tatu" },
        ["tunnel"] = "client"
    },
 -- Lobby Paleto 
    {
        ["coords"] = { 1444.91,6532.69,16.39,65.2 },
        ["hash"] = "g_m_y_ballaorig_01",
        ["name"] = " PRESSIONE ~r~[E]~s~  ROUPAS",
        ["callback"] = "skinshop:Open",
        ["tunnel"] = "client"
    },
    {
        ["coords"] = { 1441.72,6521.99,18.23,96.38 },
        ["hash"] = "g_m_y_salvaboss_01",
        ["name"] = " PRESSIONE  ~r~[E]~s~ TATUAGEM",
        ["callback"] = "tattooshop:Open",
        ["args"] = { "tatu" },
        ["tunnel"] = "client"
    }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    for k,v in pairs(pedList) do
        RequestModel(GetHashKey(v["hash"]))
        while not HasModelLoaded(GetHashKey(v["hash"])) do
            Citizen.Wait(0)
        end

        local ped = CreatePed(4, GetHashKey(v["hash"]), v["coords"][1], v["coords"][2], v["coords"][3] - 1, v["coords"][4], false, true)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetPedArmour(ped,100)		
        SetEntityNoCollisionEntity(ped, PlayerPedId(), false)
        SetEntityCanBeDamaged(ped, false)
        SetEntityCollision(ped, false, false)
        SetPedCanRagdoll(ped, false)
        SetPedCanBeTargetted(ped, false)
        SetPedCanRagdollFromPlayerImpact(ped, false)
    end

    Citizen.Wait(1000)

    while true do
        local idle = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for k,v in pairs(pedList) do
            local distance = #(coords - vec3(v["coords"][1], v["coords"][2], v["coords"][3]))
            if distance <= 4 then
                idle = 0
                if v["name"] ~= nil then
                    DrawText3D(v["coords"][1], v["coords"][2], v["coords"][3] + 1, v["name"])
                end
            end
        end

        Citizen.Wait(idle)
    end
end)

RegisterCommand("npcInteract", function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    for k,v in pairs(pedList) do
        local distance = #(coords - vec3(v["coords"][1], v["coords"][2], v["coords"][3]))
        if distance <= 4 then
            if v["tunnel"] == "server" then
                if v["args"] then
                    TriggerServerEvent(v["callback"], table.unpack(v["args"]))
                else
                    TriggerServerEvent(v["callback"])
                end
            else
                if v["args"] then
                    TriggerEvent(v["callback"], table.unpack(v["args"]))
                else
                    TriggerEvent(v["callback"])
                end
            end
        end
    end
end)

RegisterKeyMapping("npcInteract", "Interagir com NPC", "keyboard", "E")


-----------------------------------------------------------------------------------------------------------------------------------------
-- DrawText3D
-----------------------------------------------------------------------------------------------------------------------------------------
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





