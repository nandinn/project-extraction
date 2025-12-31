fx_version 'cerulean'
game 'gta5'
client_scripts  {
    "@vrp/config/Native.lua",
	"@vrp/lib/Utils.lua",
    'config.lua',
    'client.lua'
}

server_scripts {
    "@vrp/config/Global.lua",
	"@vrp/config/Item.lua",
	"@vrp/lib/Utils.lua",
    "server.lua"
}

lua54 'yes'

escrow_ignore {
    "config.lua",
    "open.lua",
}