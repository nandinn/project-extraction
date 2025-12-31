fx_version "bodacious"
game "gta5"
lua54 "yes"
this_is_a_map "yes"

server_scripts {
	"@vrp/config/Item.lua",
	"@vrp/config/Vehicle.lua",
	"@vrp/lib/Utils.lua",
	"server-side/*"
}   

client_scripts {
	"@PolyZone/CircleZone.lua",
	"@PolyZone/client.lua",
	"@vrp/config/Global.lua",
	"@vrp/config/Native.lua",
	"@vrp/lib/Utils.lua",
	"client-side/*",
	"metas/*"
}

data_file 'DLC_ITYP_REQUEST' 'stream/mads_no_exp_pumps.ytyp'

data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weaponmachinepistol.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weaponcombatpdw.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weaponheavypistol.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons_assaultrifle_mk2.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons_carbinerifle_mk2.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons_pistol_mk2.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons_smg_mk2.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weaponsnspistol.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weaponspecialcarbine.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons_specialcarbine_mk2.meta'     
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weaponsnowball.meta'   
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons_tacticalrifle.meta'    
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons_heavyrifle.meta'             
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapon_militaryrifle.meta'     
data_file 'WEAPONINFO_FILE_PATCH' 'metas/weapons_bullpuprifle_mk2.meta'                                                                                                                                      