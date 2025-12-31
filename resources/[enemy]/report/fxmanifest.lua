fx_version 'cerulean'
game 'gta5'

name 'Sistema de Reports'
author 'Seu Nome'
version '1.0.0'
description 'Sistema completo de reports para staff'

-- Dependências
dependencies {
    'vrp'
}

-- Client scripts
client_scripts {
    '@vrp/lib/utils.lua',
    'client.lua'
}

-- Server scripts
server_scripts {
    '@vrp/lib/utils.lua',
    'server.lua'
}

-- UI files
ui_page 'nui/index.html'
files {
    'nui/index.html'
}   