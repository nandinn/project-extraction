fx_version "bodacious"
game "gta5"
lua54 "yes"
version "6.0.0"
author "ImagicTheCat"

Enemy "yes"
creator "yes"

client_scripts {
	"config/*",
	"lib/Utils.lua",
	"client/*"
}

server_scripts {
	"config/*",
	"lib/Utils.lua",
	"modules/vrp.lua",
	"modules/base.lua",
	"modules/groups.lua",
	"modules/identity.lua",
	"modules/inventory.lua",
	"modules/misc.lua",
	"modules/player.lua",
	"modules/prepare.lua",
	"modules/queue.lua",
	"modules/vehicles.lua",
	"verify/connection.lua"
}

shared_scripts {
	"lib/Index.lua",
	"lib/Instance.lua",
	"config/*"
}

loadscreen "loadscreen/index.html"

files {
	"lib/*",
	"config/*",
	"loadscreen/*",
	"loadscreen/fonts/*",
	"config/**/*"
}
