fx_version "bodacious"
-- use_experimental_fxv2_oal "yes"
game "gta5"
lua54 "yes"

author "By Enemy Team"
version "1.0.0"

ui_page "web/dist/index.html"

client_scripts {
  "@vrp/config/Native.lua",
  "@vrp/lib/Utils.lua",
  "client/client.lua",
  "client/antitk.lua",
}

server_scripts {
  "@vrp/lib/Utils.lua",
  "server/*.lua",
}

files {
  "web/dist/*",
  "web/dist/**/*",
}
              