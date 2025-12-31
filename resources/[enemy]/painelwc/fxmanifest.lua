fx_version 'cerulean'
game 'gta5'

client_scripts {
  "@vrp/config/Native.lua",
  "@vrp/lib/Utils.lua",
  'shared.lua',
  'client/*.lua'
}

server_scripts {
  "@vrp/config/Global.lua",
  "@vrp/config/Item.lua",
  "@vrp/lib/Utils.lua",
  'server/*.lua'
}

shared_scripts {
  'shared.lua'
}

ui_page 'web/index.html'

files {
  'web/index.html',
  'web/*',
  'web/**/*',
}
