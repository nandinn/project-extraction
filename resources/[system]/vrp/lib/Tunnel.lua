local _FluxTunnelRes_ = "D44U9IH0EemZBO7vwkwc6jDEmm"; local _FluxTunnelReq_ = "kIkTVn3O3SV1RzaQHKfN3K6lp0ULFQ"; --[[flux_tunnel_ends]] local Tools = module("lib/Tools")

local TriggerRemoteEvent = nil
local RegisterLocalEvent = nil
if SERVER then
	TriggerRemoteEvent = TriggerClientEvent
	RegisterLocalEvent = RegisterServerEvent
else
	TriggerRemoteEvent = TriggerServerEvent
	RegisterLocalEvent = RegisterNetEvent
end

local Tunnel = {}
local function tunnel_resolve(itable,key)
	local mtable = getmetatable(itable)
	local iname = mtable["name"]
	local ids = mtable.tunnel_ids
	local callbacks = mtable.tunnel_callbacks
	local identifier = mtable.identifier
	local fname = key
	local no_wait = false
	if string.sub(key,1,1) == "_" then
		fname = string.sub(key,2)
		no_wait = true
	end

	local fcall = function(...)
		local r = nil
		local profile

		local Message = {...} 
		local dest = nil
		if SERVER then
			dest = Message[1]
			Message = { table.unpack(Message,2,table.maxn(Message)) }
			if parseInt(dest) >= 0 and not no_wait then
				r = async()
			end
		elseif not no_wait then
			r = async()
		end

		local rid = -1
		if r then
			rid = ids:gen()
			callbacks[rid] = r
		end

		if SERVER then
			TriggerRemoteEvent(iname.._FluxTunnelReq_,dest,fname,Message,identifier,rid)
		else
			TriggerRemoteEvent(iname.._FluxTunnelReq_,fname,Message,identifier,rid)
		end

		if r then
			if profile then
				local rets = { r:wait() }
				return table.unpack(rets,1,table.maxn(rets))
			else
				return r:wait()
			end
		end
	end

	itable[key] = fcall

	return fcall
end

function Tunnel.bindInterface(name,interface)
	RegisterLocalEvent(name.._FluxTunnelReq_)
	AddEventHandler(name.._FluxTunnelReq_,function(member,Message,identifier,rid)
		local source = source

		local f = interface[member]

		local rets = {}
		if type(f) == "function" then
			rets = { f(table.unpack(Message,1,table.maxn(Message))) }
		end

		if rid and rid >= 0 then
			if SERVER then
				TriggerRemoteEvent(name..":"..identifier.._FluxTunnelRes_,source,rid,rets)
			else
				TriggerRemoteEvent(name..":"..identifier.._FluxTunnelRes_,rid,rets)
			end
		end
	end)
end

function Tunnel.getInterface(name,identifier)
	if not identifier then
		identifier = GetCurrentResourceName()
	end
  
	local callbacks = {}
	local ids = Tools.newIDGenerator()
	local r = setmetatable({},{ __index = tunnel_resolve, name = name, tunnel_ids = ids, tunnel_callbacks = callbacks, identifier = identifier })

	RegisterLocalEvent(name..":"..identifier.._FluxTunnelRes_)
	AddEventHandler(name..":"..identifier.._FluxTunnelRes_,function(rid,Message)
		local callback = callbacks[rid]
		if callback then
			ids:free(rid)
			callbacks[rid] = nil
			callback(table.unpack(Message,1,table.maxn(Message)))
		end
	end)

	return r
end

return Tunnel