-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
UsableF7 = false
Whitelisted = true
CombatLogMinutes = 1
SalarySeconds = 1800
BannedText = "Você Está Banido da Cidade - https://discord.gg/enemygg "
ServerName = "Enemy"
ReleaseText = "Envie seu ID na sala liberação - https://discord.gg/enemygg "
SpawnCoords = vec3(-27.62,-145.58,56.99)
CreatorCoords = vec4(402.81,-996.55,-100.01,184.26)
BackArenaPos = vec3(-1046.43, -474.55, 36.78)                           -- Coordenada padrão da arena
SpawnPrison = vec3(1679.94, 2513.07, 45.56)                             -- Coordenada padrão da prisão
BackPrison = vec3(1896.15, 2604.44, 45.75)                              -- Coordenada padrão de saida da prisão 
BackpackWeightDefault = 100
-----------------------------------------------------------------------------------------------------------------------------------------
-- Setar true se quiser que Limpe os Itens ao morrer e dar /gg ou false para nao Limpar.
-----------------------------------------------------------------------------------------------------------------------------------------
Barbershop = false
-----------------------------------------------------------------------------------------------------------------------------------------
TempClima = 4         --- a cada 4 horas no game mudará o clima...
WeatherList = { "CLEAR","CLEAR","CLEAR","CLEAR" }
-----------------------------------------------------------------------------------------------------------------------------------------
-- BASE
-----------------------------------------------------------------------------------------------------------------------------------------
BaseMode = "steam"
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJETOS
-----------------------------------------------------------------------------------------------------------------------------------------
ObjectsBlips = false                                                     -- ativar blips das caixas de loot
ObjectsBlipAlpha = 200                                                  -- opacidade do blip das caixas de loot
ObjectsBlipColour = 2                                                  -- cor do blip das caixas de loot
-----------------------------------------------------------------------------------------------------------------------------------------
-- MAINTENANCE
-----------------------------------------------------------------------------------------------------------------------------------------
Maintenance = false
MaintenanceText = "O servidor está em manutenção no momento"
MaintenanceLicenses = {
	["1100001601814d6"] = true,
	["11000016ea2d757"] = true,
	["11000016d56b316"] = true,
	["11000015a8d1908"] = true,
	["110000142d94bbd"] = true,
	["11000013d0c8dde"] = true,
	["110000146966fdc"] = true
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTCLOTHES
-----------------------------------------------------------------------------------------------------------------------------------------
StartClothes = {
	["mp_m_freemode_01"] = {
		["pants"] = { item = 16, texture = 5 },
		["arms"] = { item = 0, texture = 0 },
		["tshirt"] = { item = 15, texture = 0 },
		["torso"] = { item = 208, texture = 14 },
		["vest"] = { item = 0, texture = 0 },
		["shoes"] = { item = 34, texture = 0 },
		["mask"] = { item = 0, texture = 0 },
		["backpack"] = { item = 0, texture = 0 },
		["hat"] = { item = -1, texture = 0 },
		["glass"] = { item = 0, texture = 0 },
		["ear"] = { item = -1, texture = 0 },
		["watch"] = { item = -1, texture = 0 },
		["bracelet"] = { item = -1, texture = 0 },
		["accessory"] = { item = 0, texture = 0 },
		["decals"] = { item = 0, texture = 0 }
	},
	["mp_f_freemode_01"] = {
		["pants"] = { item = 153, texture = 3 },
		["arms"] = { item = 14, texture = 0 },
		["tshirt"] = { item = 15, texture = 0 },
		["torso"] = { item = 212, texture = 13 },
		["vest"] = { item = 0, texture = 0 },
		["shoes"] = { item = 35, texture = 0 },
		["mask"] = { item = 0, texture = 0 },
		["backpack"] = { item = 0, texture = 0 },
		["hat"] = { item = -1, texture = 0 },
		["glass"] = { item = 0, texture = 0 },
		["ear"] = { item = -1, texture = 0 },
		["watch"] = { item = -1, texture = 0 },
		["bracelet"] = { item = -1, texture = 0 },
		["accessory"] = { item = 0, texture = 0 },
		["decals"] = { item = 0, texture = 0 }
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- QUEUE
-----------------------------------------------------------------------------------------------------------------------------------------
Queue = {
	["List"] = {},
	["Players"] = {},
	["Counts"] = 0,
	["Connecting"] = {},
	["Threads"] = 0,
	["Max"] = 2048
}