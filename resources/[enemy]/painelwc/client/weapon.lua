local Tunnel = module("vrp", "lib/Tunnel")
vSERVER = Tunnel.getInterface("hud")
vSERVER2 = Tunnel.getInterface("painelwc")

local slotArmas = {
    fuzil = nil,
    smg = nil,
    pistola = nil
}

local baseXP = 100
local fator = 2.0
local maxLevel = 200
local weaponsLoaded = false

-- Configuração das armas (do shared.lua)
local armas2 = {
    { id = 1,  name = "G36",       image = "weapons/g36c.png",   category = "Fuzil", spawn = "weapon_specialcarbine",        level = "1" },
    { id = 2,  name = "G36 MK2",   image = "weapons/g3mk2.png",  category = "Fuzil", spawn = "weapon_specialcarbine_mk2",    level = "1" },
    { id = 3,  name = "AK COMPACT",image = "weapons/akcompact.png",category = "Fuzil",spawn = "WEAPON_COMPACTRIFLE",         level = "20" },
    { id = 4,  name = "AK 74",     image = "weapons/ak74.png",   category = "Fuzil", spawn = "weapon_assaultrifle_mk2",      level = "30" },
    { id = 5,  name = "M4A1",      image = "weapons/m4a1.png",   category = "Fuzil", spawn = "weapon_carbinerifle",          level = "30" },
    { id = 6,  name = "M4A4",      image = "weapons/m4a4.png",   category = "Fuzil", spawn = "weapon_carbinerifle_mk2",      level = "35" },
    { id = 7,  name = "MTAR",      image = "weapons/mtar.png",   category = "Sub",   spawn = "weapon_assaultsmg",           level = "1" },
    { id = 8,  name = "TEC-9",     image = "weapons/tec.png",    category = "Sub",   spawn = "weapon_machinepistol",        level = "1" },
    { id = 9,  name = "EVO",       image = "weapons/evo.png",    category = "Sub",   spawn = "weapon_smg_mk2",              level = "30" },
    { id = 10, name = "FIVE FN",   image = "weapons/five.png",   category = "Pistola", spawn = "weapon_pistol_mk2",        level = "1" },
    { id = 11, name = "GLOCK",     image = "weapons/glock.png",  category = "Pistola", spawn = "weapon_combatpistol",      level = "1" },
    { id = 12, name = "GLOCK RAJADA",  image = "weapons/glockrajada.png",category = "Pistola", spawn = "weapon_appistol", level = "10" }
}

-- Zonas de armas (do shared.lua)
local zonasArmas = {
    { coords = vector3(1369.9, -578.45, 74.37),   radius = 200.0 },
    { coords = vector3(1444.54, 6546.84, 15.37),  radius = 300.0 },
    { coords = vector3(-1636.97,-995.7,13.01),    radius = 200.0 },
    { coords = vector3(3056.81, -4715.49, 15.27), radius = 250.0 }
}

-- FUNÇÃO PARA DESEQUIPAR FACA (ADICIONADA AQUI)
function desequiparFaca()
    local ped = PlayerPedId()
    local currentWeapon = GetSelectedPedWeapon(ped)
    
    -- Lista de hashes de armas brancas/facas
    local meleeWeapons = {
        GetHashKey("WEAPON_KNIFE"),
        GetHashKey("WEAPON_KNUCKLE"),
        GetHashKey("WEAPON_NIGHTSTICK"),
        GetHashKey("WEAPON_HAMMER"),
        GetHashKey("WEAPON_BAT"),
        GetHashKey("WEAPON_GOLFCLUB"),
        GetHashKey("WEAPON_CROWBAR"),
        GetHashKey("WEAPON_BOTTLE"),
        GetHashKey("WEAPON_DAGGER"),
        GetHashKey("WEAPON_HATCHET"),
        GetHashKey("WEAPON_MACHETE"),
        GetHashKey("WEAPON_SWITCHBLADE"),
        GetHashKey("WEAPON_BATTLEAXE"),
        GetHashKey("WEAPON_POOLCUE"),
        GetHashKey("WEAPON_WRENCH"),
        GetHashKey("WEAPON_FLASHLIGHT"),
        GetHashKey("WEAPON_KARAMBIT")
    }
    
    -- Verificar se a arma atual é uma faca/arma branca
    local isMeleeWeapon = false
    for _, weaponHash in ipairs(meleeWeapons) do
        if currentWeapon == weaponHash then
            isMeleeWeapon = true
            break
        end
    end
    
    if isMeleeWeapon then
        -- Remover a arma branca e equipar mãos vazias
        RemoveWeaponFromPed(ped, currentWeapon)
        SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)
        TriggerEvent("Notify", "sucesso", "Faca desequipada com sucesso!", 3000)
        print("[WEAPONS] Faca desequipada: " .. currentWeapon)
        return true
    else
        TriggerEvent("Notify", "aviso", "Você não está com uma faca equipada.", 3000)
        return false
    end
end

-- COMANDO PARA DESEQUIPAR FACA (ADICIONADO AQUI)
RegisterCommand("desequiparfaca", function()
    desequiparFaca()
end)

-- TECLA PARA DESEQUIPAR FACA (OPCIONAL)
RegisterKeyMapping("desequiparfaca", "Desequipar Faca", "keyboard", "x") -- Você pode mudar a tecla

function estaNaZona(zonas)
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)

    for _, zona in ipairs(zonas) do
        local dist = #(pos - zona.coords)
        if dist <= zona.radius then
            return true
        end
    end

    return false
end

function getXPToNextLevel(level)
    return math.floor(baseXP * (level ^ fator))
end

function getLevelFromXP(totalXP)
    local level = 1
    local xpAcumulado = 0

    if not totalXP then totalXP = 0 end

    while true do
        local xpParaLevel = getXPToNextLevel(level)
        if totalXP < xpAcumulado + xpParaLevel or level >= maxLevel then
            break
        end
        xpAcumulado = xpAcumulado + xpParaLevel
        level = level + 1
    end

    local xpAtual = totalXP - xpAcumulado
    local xpProximo = getXPToNextLevel(level)
    local xpFalta = xpProximo - xpAtual

    return level, xpAtual, xpProximo, xpFalta
end

-- Função para obter imagem da arma
function getWeaponImage(weaponName)
    for _, arma in pairs(armas2) do
        if arma.spawn == weaponName then
            return arma.image:gsub("^weapons/", "")
        end
    end
    return "pistol.png"
end

-- Função para carregar armas do servidor
function loadPlayerWeapons()
    local weapons = vSERVER2.loadWeapons()
    if weapons then
        slotArmas.fuzil = weapons.fuzil
        slotArmas.smg = weapons.smg
        slotArmas.pistola = weapons.pistola
        weaponsLoaded = true
        
        -- Atualizar hotbar com as armas carregadas
        if weapons.fuzil and weapons.fuzil ~= "nil" then
            TriggerEvent("hud:updateSlotArma", "Fuzil", getWeaponImage(weapons.fuzil))
            print("[WEAPONS] Fuzil carregado: "..weapons.fuzil)
        end
        if weapons.smg and weapons.smg ~= "nil" then
            TriggerEvent("hud:updateSlotArma", "Sub", getWeaponImage(weapons.smg))
            print("[WEAPONS] SMG carregado: "..weapons.smg)
        end
        if weapons.pistola and weapons.pistola ~= "nil" then
            TriggerEvent("hud:updateSlotArma", "Pistola", getWeaponImage(weapons.pistola))
            print("[WEAPONS] Pistola carregada: "..weapons.pistola)
        end
    end
end

RegisterCommand("abrirMenuArmas", function()
    -- Verificar se está em zona de armas
    if not vSERVER2.isInWeaponZone() then
        TriggerEvent("Notify", "aviso", "Você precisa estar em uma zona de armas!")
        return
    end

    SetNuiFocus(true, true)
    SendNUIMessage({ action = "setVisible", data = true })

    local level, xpAtualNoNivel, xpParaProximo = getLevelFromXP(vSERVER.getLevel())
    SendNUIMessage({ action = "setLevel", data = level })
end)

RegisterKeyMapping("abrirMenuArmas", "Abrir menu de armas", "keyboard", "F1")

RegisterNUICallback("selectItem", function(data, cb)
    local title = data["title"]
    local categoria = data["item"]["category"]
    local arma = data["item"]["spawn"]
    local arma2 = data["item"]["image"]
    local weaponLevel = data["item"]["level"]

    if title ~= "ARMAS" then
        return
    end

    -- Verificar se pode usar a arma
    if not vSERVER2.canUseWeapon(weaponLevel) then
        TriggerEvent("Notify", "negado", "Você não tem nível suficiente para usar esta arma!")
        return
    end

    if categoria == "Fuzil" then
        slotArmas.fuzil = arma
        LocalPlayer.state.InWeapon = arma
    elseif categoria == "Sub" then
        slotArmas.smg = arma
    elseif categoria == "Pistola" then
        slotArmas.pistola = arma
    end

    -- SALVAR NO BANCO DE DADOS
    vSERVER2.saveWeapon(categoria, arma)

    equiparArma(arma)
    TriggerEvent("hud:updateSlotArma", categoria, arma2:gsub("^weapons/", ""))
    
    TriggerEvent("Notify", "sucesso", "Arma equipada no slot "..categoria)
    print("[WEAPONS] Arma salva: "..arma.." no slot "..categoria)
end)

RegisterNUICallback("getItens", function(data, cb)
    local weapons = {}
    local armas = vSERVER2.setTable()

    if data.title ~= "ARMAS" then
        return
    end

    if data.category == "Todos" then
        weapons = armas
    else
        for k, v in pairs(armas) do
            if data.category == v.category then
                table.insert(weapons, v)
            end
        end
    end

    cb(weapons)
end)

RegisterNUICallback("removeFocus", function(_, cb)
    SetNuiFocus(false, false)
    cb("ok")
end)

function equiparArma(weaponName)
    if not weaponName then 
        print("[WEAPONS] Tentativa de equipar arma vazia")
        return 
    end
    
    local ped = PlayerPedId()
    local currentWeapon = GetSelectedPedWeapon(ped)
    local weapon = GetHashKey(weaponName)

    print("[WEAPONS] Equipando arma: "..weaponName.. " (Hash: "..weapon..")")

    if currentWeapon == weapon then
        SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)
        print("[WEAPONS] Arma desselecionada: "..weaponName)
        return
    end

    GiveWeaponToPed(ped, weapon, 999, false, true)
    SetCurrentPedWeapon(ped, weapon, true)
    
    -- Aplicar attachments após um pequeno delay
    Citizen.SetTimeout(500, function()
        ApplyAllAttachments()
    end)
    
    print("[WEAPONS] Arma equipada com sucesso: "..weaponName)
end

local components = {
    [`WEAPON_PISTOL`] = {
        "component_at_pi_flsh",
        "component_at_pi_supp"
    },
    [`WEAPON_COMBATPISTOL`] = {
        "component_at_pi_flsh",
        "component_at_pi_supp"
    },
    [`WEAPON_APPISTOL`] = {
        "component_at_pi_flsh"
    },
    [`WEAPON_SMG`] = {
        "component_at_ar_flsh",
        "component_at_pi_supp",
        "component_at_scope_macro"
    },
    [`WEAPON_SMG_MK2`] = {
        "component_smg_mk2_clip_01",
        "component_at_ar_flsh",
        "component_at_sights_smg",
        "component_at_scope_macro_02_smg_mk2",
        "component_at_muzzle_04",
        "component_at_sb_barrel_01"
    },
    [`WEAPON_PISTOL_MK2`] = {
        "component_pistol_mk2_clip_01",
        "component_at_pi_rail",
        "component_at_pi_comp",
        "component_at_pi_flsh_02"
    },
    [`WEAPON_ASSAULTSMG`] = {
        "component_at_scope_macro",
        "component_at_ar_flsh"
    },
    [`WEAPON_CARBINERIFLE`] = {
        "component_at_ar_flsh",
        "component_at_scope_medium",
        "component_at_ar_supp",
        "component_at_ar_afgrip"
    },
    [`WEAPON_SPECIALCARBINE_MK2`] = {
        "COMPONENT_SPECIALCARBINE_MK2_CLIP_01",
        "COMPONENT_AT_MUZZLE_03",
        "COMPONENT_AT_SIGHTS",
        "COMPONENT_AT_AR_AFGRIP_02"
    },
    [`weapon_specialcarbine`] = {
        "COMPONENT_SPECIALCARBINE_CLIP_01",
        "COMPONENT_AT_AR_FLSH",
        "COMPONENT_AT_SCOPE_MEDIUM",
        "COMPONENT_AT_AR_AFGRIP",
    },
    [`WEAPON_ASSAULTRIFLE`] = {
        "component_at_ar_flsh",
        "component_at_scope_macro",
        "component_at_ar_afgrip",
        "component_at_ar_supp"
    },
    [`WEAPON_COMPACTRIFLE`] = {
        "component_at_ar_flsh",
        "component_at_scope_macro"
    },
    [`weapon_assaultrifle_mk2`] = {
        "COMPONENT_ASSAULTRIFLE_MK2_CLIP_01",
        "COMPONENT_AT_AR_FLSH",
        "COMPONENT_AT_SIGHTS",
        "COMPONENT_AT_MUZZLE_01"
    },
    [`weapon_carbinerifle`] = {
        "COMPONENT_CARBINERIFLE_CLIP_01",
        "COMPONENT_AT_AR_FLSH",
        "COMPONENT_AT_SCOPE_MEDIUM",
        "COMPONENT_AT_AR_AFGRIP"
    },
    [`weapon_carbinerifle_mk2`] = {
        "COMPONENT_CARBINERIFLE_MK2_CLIP_01",
        "COMPONENT_AT_AR_FLSH",
        "COMPONENT_AT_SIGHTS",
        "COMPONENT_AT_MUZZLE_01"
    },
    [`weapon_machinepistol`] = {
        "COMPONENT_MACHINEPISTOL_CLIP_01",
        "COMPONENT_AT_PI_SUPP"
    }
}

local appliedComponents = {}

function ApplyAllAttachments()
    local ped = PlayerPedId()
    local weapon = GetSelectedPedWeapon(ped)

    local weaponComponents = components[weapon]
    if not weaponComponents then
        return
    end

    appliedComponents[weapon] = appliedComponents[weapon] or {}

    for _, compName in ipairs(weaponComponents) do
        local compHash = GetHashKey(compName)
        if not appliedComponents[weapon][compHash] then
            if DoesWeaponTakeWeaponComponent(weapon, compHash) then
                GiveWeaponComponentToPed(ped, weapon, compHash)
                appliedComponents[weapon][compHash] = true
                print("[WEAPONS] Attachment aplicado: "..compName)
            else
                print("[WEAPONS] Attachment não compatível: "..compName)
            end
        end
    end
end

RegisterNetEvent("attachs:set")
AddEventHandler("attachs:set", function()
    ApplyAllAttachments()
end)

RegisterNetEvent("weapon:spawn")
AddEventHandler("weapon:spawn", function(categoria, arma, arma2)
    local ped = PlayerPedId()
    
    if categoria == "Fuzil" then
        slotArmas.fuzil = arma
        LocalPlayer.state.InWeapon = arma
    elseif categoria == "Sub" then
        slotArmas.smg = arma
    elseif categoria == "Pistola" then
        slotArmas.pistola = arma
    end

    equiparArma(arma)
    TriggerEvent("hud:updateSlotArma", categoria, arma2)
end)

-- Evento para carregar armas do servidor
RegisterNetEvent("weapon:loadWeapons")
AddEventHandler("weapon:loadWeapons", function(weapons)
    slotArmas.fuzil = weapons.fuzil
    slotArmas.smg = weapons.smg
    slotArmas.pistola = weapons.pistola
    weaponsLoaded = true
    
    print("[WEAPONS] Armas carregadas do servidor:")
    print("[WEAPONS] Fuzil: "..tostring(weapons.fuzil))
    print("[WEAPONS] SMG: "..tostring(weapons.smg))
    print("[WEAPONS] Pistola: "..tostring(weapons.pistola))
    
    -- Atualizar hotbar
    if weapons.fuzil and weapons.fuzil ~= "nil" then
        TriggerEvent("hud:updateSlotArma", "Fuzil", getWeaponImage(weapons.fuzil))
    end
    if weapons.smg and weapons.smg ~= "nil" then
        TriggerEvent("hud:updateSlotArma", "Sub", getWeaponImage(weapons.smg))
    end
    if weapons.pistola and weapons.pistola ~= "nil" then
        TriggerEvent("hud:updateSlotArma", "Pistola", getWeaponImage(weapons.pistola))
    end
end)

local energeticCooldown = false

function energetic()
    if energeticCooldown then
        TriggerEvent("Notify", "aviso", "Você precisa esperar o cooldown terminar!")
        return
    end

    energeticCooldown = true
    local player = PlayerPedId()
    LocalPlayer.state.energetic = 1.49
    TriggerEvent("Notify", "sucesso", "Bebida energética ativada! +Velocidade por 30s")
    
    Wait(30000)
    
    LocalPlayer.state.energetic = 1.1
    TriggerEvent("Notify", "aviso", "Efeito da bebida energética acabou!")
    
    Wait(10000)
    energeticCooldown = false
end

-- Teclas para equipar armas rapidamente
RegisterCommand("tecla_fuzil", function()
    if slotArmas.fuzil then
        equiparArma(slotArmas.fuzil)
        TriggerEvent("Notify", "sucesso", "Fuzil equipado")
    else
        TriggerEvent("Notify", "aviso", "Nenhum fuzil equipado no slot 1")
    end
end)

RegisterCommand("tecla_smg", function()
    if slotArmas.smg then
        equiparArma(slotArmas.smg)
        TriggerEvent("Notify", "sucesso", "SMG equipado")
    else
        TriggerEvent("Notify", "aviso", "Nenhum SMG equipado no slot 2")
    end
end)

RegisterCommand("tecla_pistola", function()
    if slotArmas.pistola then
        equiparArma(slotArmas.pistola)
        TriggerEvent("Notify", "sucesso", "Pistola equipada")
    else
        TriggerEvent("Notify", "aviso", "Nenhuma pistola equipada no slot 3")
    end
end)

RegisterCommand("tecla_faca", function()
    equiparArma(LocalPlayer.state.knifeEquipped or "WEAPON_KARAMBIT")
    TriggerEvent("Notify", "sucesso", "Faca equipada")
end)

RegisterKeyMapping("tecla_fuzil", "Puxar Fuzil", "keyboard", "1")
RegisterKeyMapping("tecla_smg", "Puxar SMG", "keyboard", "2")
RegisterKeyMapping("tecla_pistola", "Puxar Pistola", "keyboard", "3")
RegisterKeyMapping("tecla_faca", "Puxar Faca", "keyboard", "4")

-- Comando para debug
RegisterCommand("debug_armas", function()
    print("=== DEBUG ARMAS ===")
    print("Fuzil: "..tostring(slotArmas.fuzil))
    print("SMG: "..tostring(slotArmas.smg))
    print("Pistola: "..tostring(slotArmas.pistola))
    print("Weapons Loaded: "..tostring(weaponsLoaded))
    
    local ped = PlayerPedId()
    local currentWeapon = GetSelectedPedWeapon(ped)
    print("Arma atual: "..currentWeapon)
    
    -- Verificar zona
    local inZone = vSERVER2.isInWeaponZone()
    print("Na zona de armas: "..tostring(inZone))
end)

-- Sistema de carregamento automático
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(10000) -- Verifica a cada 10 segundos
        
        if not weaponsLoaded then
            loadPlayerWeapons()
        end
    end
end)

-- Carregar armas quando o player spawnar
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        local ped = PlayerPedId()
        
        if IsPedSittingInAnyVehicle(ped) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            if GetPedInVehicleSeat(vehicle, -1) == ped then
                -- Player é o motorista, carregar armas
                if not weaponsLoaded then
                    loadPlayerWeapons()
                end
                Citizen.Wait(5000) -- Esperar mais se estiver em veículo
            end
        end
    end
end)