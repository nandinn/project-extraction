-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vSERVER = Tunnel.getInterface("aimlab")

vCLIENT = {}
Tunnel.bindInterface("aimlab",vCLIENT)
Proxy.addInterface("aimlab",vCLIENT)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local nuiOpen = false
local training = false
local trainingActive = false
local currentPeds = {}
local settings = {
    movements = false,
    rolls = false,
}
local counter = {
    targets = 0,
    kills = 0
}

local animations = {
    "combatroll_bwd_p1_135",
    "combatroll_bwd_p1_180",
    "combatroll_bwd_p2_135",
    "combatroll_fwd_p1_00",
    "combatroll_fwd_p1_135",
    "combatroll_fwd_p1_45",
    "combatroll_fwd_p1_90"
}

local config = {
    modes = {
        ['ped'] = {
            start = vec3(-1830.88,2976.84,32.81),
            type = 'npcs',
            ped = 'g_m_y_famdnf_01',
            spawns = {
                vec3(-1821.58,2965.79,32.81),
                vec3(-1819.17,2970.33,32.81),
                vec3(-1816.31,2975.39,32.81),
            }
        }
    }
}

-----------------------------------------------------------------------------------------------------------------------------------------
-- NUI
-----------------------------------------------------------------------------------------------------------------------------------------
local function showNui()
    if nuiOpen then return end
    nuiOpen = true
    SetNuiFocus(false,false)
    SendNUIMessage({ action = "show" })
end

local function hideNui()
    if not nuiOpen then return end
    nuiOpen = false
    SetNuiFocus(false)
    SendNUIMessage({ action = "close" })
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEAPONS
-----------------------------------------------------------------------------------------------------------------------------------------
local function giveTrainingWeapons()
    local ped = PlayerPedId()
    
    -- Remove todas as armas primeiro
    RemoveAllPedWeapons(ped, true)
    
    -- Dá as armas de treino
    GiveWeaponToPed(ped, GetHashKey("WEAPON_PISTOL"), 250, false, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_COMBATPISTOL"), 250, false, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_APPISTOL"), 250, false, true)
    
    SetPedInfiniteAmmo(ped, true, GetHashKey("WEAPON_PISTOL"))
    SetPedInfiniteAmmo(ped, true, GetHashKey("WEAPON_COMBATPISTOL"))
    SetPedInfiniteAmmo(ped, true, GetHashKey("WEAPON_APPISTOL"))
    
    -- Força o equipamento da primeira arma
    SetCurrentPedWeapon(ped, GetHashKey("WEAPON_PISTOL"), true)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ANIMATIONS
-----------------------------------------------------------------------------------------------------------------------------------------
local function animRoll(ped,direct,name,v1,v2)
    local anim = direct
    RequestAnimDict(anim)
    while not HasAnimDictLoaded(anim) do Wait(10) end
    TaskPlayAnim(ped,anim,name,v1,v2,-1,0,0,nil,nil,nil)
end

local function animRun(ped)
    local direcao = math.random(2)
    SetEntityHeading(ped,85.0)
    local anim = "anim@heists@narcotics@trash"
    RequestAnimDict(anim)
    while not HasAnimDictLoaded(anim) do Wait(10) end
    TaskPlayAnim(ped,anim,"run",8.0,-8.0,-1,0,0,nil,nil,nil)
end

local function animRunRoll(ped)
    SetEntityHeading(ped,85.0)
    local anim = "anim@heists@narcotics@trash"
    RequestAnimDict(anim)
    while not HasAnimDictLoaded(anim) do Wait(10) end
    TaskPlayAnim(ped,anim,"run",8.0,-8.0,-1,0,0,nil,nil,nil)
    Wait(500)
    local anim_ = "move_strafe@roll_fps"
    RequestAnimDict(anim_)
    while not HasAnimDictLoaded(anim_) do Wait(10) end
    local random = math.random(#animations)
    TaskPlayAnim(ped,anim_,animations[random],8.0,-8.0,-1,0,0,nil,nil,nil)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ENTITY MANAGEMENT
-----------------------------------------------------------------------------------------------------------------------------------------
local function deleteAllTrainingEntities()
    for _, ped in pairs(currentPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
    currentPeds = {}
end

local function deleteTrainingEntity(ped)
    if DoesEntityExist(ped) then
        DeleteEntity(ped)
        for i, v in pairs(currentPeds) do
            if v == ped then
                table.remove(currentPeds, i)
                break
            end
        end
    end
end

local function createTrainingEntity(mode)
    if not trainingActive then return end
    
    if mode.type == "npcs" then
        local pedHash = GetHashKey(mode.ped)
        RequestModel(pedHash)
        while not HasModelLoaded(pedHash) do Wait(100) end

        local random = math.random(#mode.spawns)
        local clone = CreatePed(4, pedHash, mode.spawns[random].x, mode.spawns[random].y, mode.spawns[random].z-1, 85.04, false, true)
        
        counter.targets = counter.targets + 1
        SendNUIMessage({ action = "targets", targets = counter.targets, kills = counter.kills })
        vSERVER.updateStats(counter.targets,counter.kills)

        SetEntityHeading(clone,85.04)
        SetBlockingOfNonTemporaryEvents(clone,true)
        SetPedFleeAttributes(clone,0,false)
        SetPedCombatAttributes(clone,46,true)
        SetPedAsEnemy(clone,false)
        SetEntityInvincible(clone,false)
        SetPedCanRagdoll(clone,true)
        
        -- Configurações do ped
        SetPedSuffersCriticalHits(clone,true)
        SetPedCanBeTargetted(clone,true)
        SetPedDiesWhenInjured(clone,true)

        table.insert(currentPeds, clone)

        if settings.rolls and settings.movements then
            animRunRoll(clone)
        elseif settings.rolls then
            local randomAnim = math.random(#animations)
            animRoll(clone,"move_strafe@roll_fps",animations[randomAnim],8.0,-8.0)
        elseif settings.movements then
            animRun(clone)
        end

        -- Monitora a vida do ped
        Citizen.CreateThread(function()
            local pedMonitor = clone
            while trainingActive and DoesEntityExist(pedMonitor) do
                if GetEntityHealth(pedMonitor) <= 0 then
                    counter.kills = counter.kills + 1
                    SendNUIMessage({ action = "targets", targets = counter.targets, kills = counter.kills })
                    vSERVER.updateStats(counter.targets,counter.kills)
                    
                    Wait(300)
                    deleteTrainingEntity(pedMonitor)
                    
                    if trainingActive then
                        Wait(500) -- Pequeno delay antes de criar outro
                        createTrainingEntity(mode)
                    end
                    break
                end
                Wait(100)
            end
        end)

        -- Timer de vida do ped (se não for morto)
        Citizen.CreateThread(function()
            local pedTimer = clone
            Wait(15000) -- 15 segundos de vida
            
            if trainingActive and DoesEntityExist(pedTimer) then
                deleteTrainingEntity(pedTimer)
                if trainingActive then
                    createTrainingEntity(mode)
                end
            end
        end)
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- TRAINING CONTROL
-----------------------------------------------------------------------------------------------------------------------------------------
local function startTraining(mode)
    if trainingActive then return end
    
    trainingActive = true
    training = true
    counter = { targets = 0, kills = 0 }
    
    SendNUIMessage({ action = "targets", targets = counter.targets, kills = counter.kills })
    SendNUIMessage({ action = "training", toggle = true })
    
    -- Dá as armas quando inicia o treino
    giveTrainingWeapons()
    
    -- Cria o primeiro ped
    createTrainingEntity(mode)
end

local function stopTraining()
    trainingActive = false
    training = false
    
    SendNUIMessage({ action = "training", toggle = false })
    deleteAllTrainingEntities()
end

local function switchTraining(mode)
    if trainingActive then
        stopTraining()
    else
        startTraining(mode)
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- INPUT CONTROL
-----------------------------------------------------------------------------------------------------------------------------------------
local function nuiButtons(mode)
    Citizen.CreateThread(function()
        while nuiOpen do
            if IsControlJustPressed(0,47) then
                ExecuteCommand("sairffa")
                Wait(1000)
            end

            if IsControlJustPressed(0,38) then
                switchTraining(mode)
                Wait(1000)
            end

            if IsControlJustPressed(0,182) then
                if not trainingActive then
                    counter = { targets = 0, kills = 0 }
                    SendNUIMessage({ action = "targets", targets = counter.targets, kills = counter.kills })
                    vSERVER.updateStats(counter.targets,counter.kills)
                else
                    TriggerEvent("Notify","vermelho","Pause o treino antes de limpar.",3000)
                end
                Wait(1000)
            end

            if IsControlJustPressed(0,246) then
                settings.rolls = not settings.rolls
                SendNUIMessage({ action = "rolls", toggle = settings.rolls })
                Wait(1000)
            end

            if IsControlJustPressed(0,303) then
                settings.movements = not settings.movements
                SendNUIMessage({ action = "movements", toggle = settings.movements })
                Wait(1000)
            end

            Wait(1)
        end
    end)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CLIENT FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
function vCLIENT.joinAimlab()
    if not LocalPlayer.state.inRoyale and not LocalPlayer.state.inGame and not LocalPlayer.state.Races and not LocalPlayer.state.inScrim then
        if vSERVER.joinAimlab() then
            if LocalPlayer.state.inLobby then
                TriggerEvent("core:quitLobby")
            end

            local mode = config.modes["ped"]
            settings = { movements = false, rolls = false }
            counter = { targets = 0, kills = 0 }

            -- Dá as armas ao entrar
            giveTrainingWeapons()
            
            SetEntityCoords(PlayerPedId(),mode.start.x,mode.start.y,mode.start.z)
            SetEntityHeading(PlayerPedId(),272.13)
            
            showNui()
            nuiButtons(mode)
            return true
        end
    end
    return false
end

function vCLIENT.exitAimlab()
    if trainingActive then
        stopTraining()
    end
    hideNui()
    
    -- Remove todas as armas ao sair
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    
    vSERVER.exitAimlab()
end

function vCLIENT.toggleNui()
    if nuiOpen then
        vCLIENT.exitAimlab()
    else
        vCLIENT.joinAimlab()
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- NUI CALLBACKS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("closeNui",function()
    vCLIENT.exitAimlab()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMMAND AND KEY MAPPING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("aimlab", function()
    vCLIENT.toggleNui()
end, false)

RegisterKeyMapping("aimlab", "Abrir Painel Aimlab", "keyboard", "F5")

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("aimlab:join",function()
    vCLIENT.joinAimlab()
end)

RegisterNetEvent("aimlab:toggle",function()
    vCLIENT.toggleNui()
end)

AddEventHandler("onResourceStop",function(resource)
    if resource == GetCurrentResourceName() then
        if trainingActive then
            vCLIENT.exitAimlab()
        end
    end
end)