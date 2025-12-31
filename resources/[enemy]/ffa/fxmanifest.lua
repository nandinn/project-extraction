fx_version 'cerulean'
game 'gta5'

author 'kotim'
description 'Sistema FFA (Free For All) com UI transparente'
version '1.2.0'

lua54 'yes'

-- Scripts
shared_script 'config.lua'
client_scripts {
	"@vrp/config/Item.lua",
	"@vrp/config/Vehicle.lua",
	"@vrp/lib/Utils.lua",
	"client.lua"
}   
server_scripts {
	"@vrp/config/Item.lua",
	"@vrp/config/Vehicle.lua",
	"@vrp/lib/Utils.lua",
	"server.lua"
}   




-- UI
ui_page 'ui.html'

files {
    'ui.html'
}

-- ✅ Habilita transparência real no renderizador NUI (sem fundo preto)
use_experimental_fxv2_oal 'yes'
dependency '/assetpacks'
