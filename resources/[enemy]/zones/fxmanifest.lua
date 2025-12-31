fx_version 'cerulean'
game 'gta5'


shared_script 'config.lua'
ui_page 'html/index.html'

client_scripts {
	"@vrp/config/Native.lua",
	"@vrp/lib/Utils.lua",
	"client.lua"
}

server_scripts {
	"@vrp/config/Global.lua",
	"@vrp/config/Item.lua",
	"@vrp/lib/Utils.lua",
	"server.lua"
}

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}