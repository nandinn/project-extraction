fx_version 'cerulean'
game 'gta5'

author 'Balish'
description 'Screenshare'
version '1.0.0'

server_scripts {
    "@vrp/lib/Utils.lua",
    'server.lua'
}

client_scripts {
    "@vrp/config/Native.lua",
	"@vrp/lib/Utils.lua",
    'client.lua'
}

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js',
    'nui/*'
}