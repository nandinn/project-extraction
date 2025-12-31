local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
tvRP = Tunnel.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
GorzinDev = {}
Tunnel.bindInterface("spawn",GorzinDev)

local Global = {}

function GorzinDev.Characters()
	local Character = {}
	local source = source
	local License = vRP.Identities(source)
	local Consult = vRP.Query("characters/Characters",{ license = License })

	TriggerEvent("vRP:BucketServer",source,"Enter",source)

	if Consult[1] then
		for _,v in pairs(Consult) do
			local Datatable = vRP.UserData(v["id"],"Datatable")
			if Datatable then
				table.insert(Character,{
					["Passport"] = v["id"],
					["Skin"] = Datatable["Skin"],
					["Nome"] = v["name"].." "..v["name2"],
					["Sexo"] = v["sex"],
					["Banco"] = v["bank"],
					["Clothes"] = vRP.UserData(v["id"],"Clothings"),
					["Barber"] = vRP.UserData(v["id"],"Barbershop"),
					["Tattoos"] = vRP.UserData(v["id"],"Tatuagens")
				})
			end
		end
	end
	
	return Character
end

function GorzinDev.CharacterChosen(Passport)
  local source = source
  local license = vRP.Identities(source)
  local query = vRP.Query("characters/UserLicense", { id = Passport, license = license})
  if query and query[1] then
    TriggerEvent("vRP:BucketServer", source, "Exit")
    vRP.CharacterChosen(source, Passport)
    return true
  else
    DropPlayer(source, "Conectando em personagem irregular.")
  end
  return false
end

-- Função para criar registros iniciais do jogador (level 1, armas, etc)
function CreateInitialPlayerData(Passport)
    -- Criar registro na tabela hud_stats com level 1
    vRP.Execute("hud/create_stats", {
        user_id = Passport,
        xp_total = 0,
        kills = 0,
        deaths = 0,
        level = 1
    })
    
    -- Criar registro na tabela player_weapons
    vRP.Execute("weapon/insert_weapons", {
        user_id = Passport,
        fuzil = nil,
        smg = nil,
        pistola = nil
    })
    
    -- Adicionar grupos iniciais (se necessário)
    vRP.Execute("vRP/add_group", {
        user_id = Passport,
        group = "user",
        level = 1
    })
    
    print("[SPAWN] Registros iniciais criados para o personagem "..Passport.." (Level 1)")
end

-- Preparar as queries necessárias
Citizen.CreateThread(function()
    -- Criar tabela hud_stats se não existir
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS hud_stats (
            user_id INTEGER PRIMARY KEY,
            xp_total INTEGER DEFAULT 0,
            kills INTEGER DEFAULT 0,
            deaths INTEGER DEFAULT 0,
            level INTEGER DEFAULT 1,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    -- Criar tabela player_weapons se não existir
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS player_weapons (
            user_id INTEGER PRIMARY KEY,
            fuzil VARCHAR(100) DEFAULT NULL,
            smg VARCHAR(100) DEFAULT NULL,
            pistola VARCHAR(100) DEFAULT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    -- Preparar queries
    vRP._prepare("hud/create_stats", "INSERT INTO hud_stats (user_id, xp_total, kills, deaths, level) VALUES (@user_id, @xp_total, @kills, @deaths, @level)")
    vRP._prepare("hud/get_stats", "SELECT * FROM hud_stats WHERE user_id = @user_id")
    vRP._prepare("weapon/insert_weapons", "INSERT INTO player_weapons (user_id, fuzil, smg, pistola) VALUES (@user_id, @fuzil, @smg, @pistola)")
    vRP._prepare("vRP/add_group", "INSERT IGNORE INTO vrp_user_ids (user_id, permission) VALUES (@user_id, @group)")
end)

function GorzinDev.NewCharacter(name, name2, sex)
  local source = source
  if not Global[source] then
    Global[source] = true
    local license = vRP.Identities(source)
    local account = vRP.Account(license)
    local query = vRP.Query("characters/countPersons", { license = license })
    local AmountCharacters = parseInt(account["chars"])

    if parseInt(AmountCharacters) <= parseInt(query[1]["qtd"]) then
			TriggerClientEvent("Notify",source,"amarelo","Limite de personagem atingido.",3000)
			Global[source] = nil
			return
		end

    local sexo = "F"
		if sex == "mp_m_freemode_01" then
			sexo = "M"
		end

    vRP.Query("characters/newCharacter", { license = license, name = name, sex = sexo, name2 = name2, phone = vRP.GeneratePhone(), blood = math.random(4) })
    local id = vRP.Query("characters/lastCharacters", { license = license })
    
    if id[1] then
      local Passport = id[1].id
      
      -- CRIAR REGISTROS INICIAIS (LEVEL 1, ARMAS, ETC)
      CreateInitialPlayerData(Passport)
      
      TriggerEvent("vRP:BucketServer", source, "Exit")
      vRP.CharacterChosen(source, Passport, sex)
      
      -- Notificar jogador
      TriggerClientEvent("Notify", source, "sucesso", "Personagem criado com sucesso! Nível inicial: 1", 5000)
    end
    
    Global[source] = nil
    return true
  end
end

-- Função para verificar e criar dados para personagens antigos
function GorzinDev.CheckPlayerData(Passport)
    local source = source
    
    -- Verificar se tem registro na hud_stats
    local stats = vRP.Query("hud/get_stats", { user_id = Passport })
    if not stats or #stats == 0 then
        -- Criar registro se não existir
        vRP.Execute("hud/create_stats", {
            user_id = Passport,
            xp_total = 0,
            kills = 0,
            deaths = 0,
            level = 1
        })
        print("[SPAWN] Dados de level criados para personagem antigo: "..Passport)
    end
    
    -- Verificar se tem registro na player_weapons
    local weapons = vRP.Query("weapon/get_weapons", { user_id = Passport })
    if not weapons or #weapons == 0 then
        -- Criar registro se não existir
        vRP.Execute("weapon/insert_weapons", {
            user_id = Passport,
            fuzil = nil,
            smg = nil,
            pistola = nil
        })
        print("[SPAWN] Dados de armas criados para personagem antigo: "..Passport)
    end
end

function GorzinDev.FinshSpawn()
	local source = source
	local Passport = vRP.Passport(source)
	
	if Passport then
	    -- Verificar e criar dados para personagens que já existiam
	    GorzinDev.CheckPlayerData(Passport)
	end
	
	SetPlayerRoutingBucket(source,0)
	tvRP.stopAnim(source,false)
end