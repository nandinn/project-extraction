fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'kotim'
description 'Hit Damage'
version '1.0.1'

ui_page 'interface/index.html'

server_scripts {
    '@vrp/lib/Utils.lua',
    '@vrp/lib/Proxy.lua',
    'server.lua'
}

client_scripts {
    '@vrp/lib/Utils.lua',
    '@vrp/lib/Proxy.lua',
    'client.lua'
}

files {
    'interface/*.html',
    'interface/*.css',
    'interface/*.js'
}