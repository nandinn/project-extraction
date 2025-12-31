fx_version "cerulean"
game "gta5"

files {
    "web-side/**",
}

ui_page "web-side/index.html"


shared_script "@vrp/lib/utils.lua"

client_scripts {
    "client.lua"
}

server_scripts {
    "server.lua",
}