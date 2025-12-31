fx_version "cerulean"
game "gta5"
lua54 "yes"

author "author"
version "1.0.0"
description "description"


ui_page "web/index.html"

files {
    "web/**",
    "web/images/**"
}

shared_script {
    "@vrp/lib/Utils.lua",
    "src/config.lua"
}

client_scripts {
    "src/client.lua",
}

server_scripts {
    "src/server.lua",
}
