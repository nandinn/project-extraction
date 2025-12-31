

fx_version 'adamant'
game 'gta5'

client_scripts{
	"@vrp/lib/utils.lua",
	"config.lua",
	"client.lua"
}

server_scripts{
	"@vrp/lib/utils.lua",
	"config.lua",
	"server.lua"
}

ui_page "web-side/index.html"

files {
	"web-side/*",
	"web-side/**/*"
}

exports {
    'exit'
}
