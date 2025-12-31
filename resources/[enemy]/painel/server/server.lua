local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

Enemy = {}
Tunnel.bindInterface("painel",Enemy)

Citizen.CreateThread(function()
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS gangs (
            name VARCHAR(50) PRIMARY KEY,
            owner INTEGER,
            members TEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

vRP.Prepare("gangs/get_gang","SELECT * FROM gangs WHERE name = @name")
vRP.Prepare("gangs/get_user_gang","SELECT * FROM gangs WHERE members LIKE @user_id OR owner = @user_id")
vRP.Prepare("gangs/create_gang","INSERT INTO gangs (name, owner, members) VALUES (@name, @owner, @members)")
vRP.Prepare("gangs/update_members","UPDATE gangs SET members = @members WHERE name = @name")
vRP.Prepare("gangs/delete_gang","DELETE FROM gangs WHERE name = @name")

function Enemy.GetGangUserDB()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local gang = GetUserGang(Passport)
        return gang or ""
    end
    return ""
end

function Enemy.canManage()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local gang = GetUserGang(Passport)
        if gang then
            local gangData = vRP.Query("gangs/get_gang", {name = gang})
            if #gangData > 0 then
                return gangData[1].owner == Passport
            end
        end
    end
    return false
end

function Enemy.getOwner()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local gang = GetUserGang(Passport)
        if gang then
            local gangData = vRP.Query("gangs/get_gang", {name = gang})
            if #gangData > 0 then
                return gangData[1].owner
            end
        end
    end
    return 0
end

function Enemy.getOrganizationData()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local gang = GetUserGang(Passport)
        if gang then
            local gangData = vRP.Query("gangs/get_gang", {name = gang})
            if #gangData > 0 then
                local members = json.decode(gangData[1].members or "[]")
                local membersData = {}
                
                for _, memberId in ipairs(members) do
                    local identity = vRP.Identity(memberId)
                    if identity then
                        table.insert(membersData, {
                            src = memberId,
                            name = identity.name.." "..identity.name2
                        })
                    end
                end
                
                local ownerIdentity = vRP.Identity(gangData[1].owner)
                if ownerIdentity then
                    table.insert(membersData, 1, {
                        src = gangData[1].owner,
                        name = ownerIdentity.name.." "..ownerIdentity.name2.." (Líder)"
                    })
                end
                
                TriggerClientEvent("updateMembers", source, membersData, gang)
                return membersData
            end
        end
    end
    return {}
end

function Enemy.demotePlayer(targetId)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and Enemy.canManage(source) then
        local gang = GetUserGang(Passport)
        if gang then
            local gangData = vRP.Query("gangs/get_gang", {name = gang})
            if #gangData > 0 then
                local members = json.decode(gangData[1].members or "[]")
                local newMembers = {}
                
                for _, memberId in ipairs(members) do
                    if memberId ~= targetId then
                        table.insert(newMembers, memberId)
                    end
                end
                
                vRP.Execute("gangs/update_members", {
                    name = gang,
                    members = json.encode(newMembers)
                })
                
                vRP.RemovePermission(targetId, gang)
                return true
            end
        end
    end
    return false
end

function Enemy.invitePlayer(targetId)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and Enemy.canManage(source) then
        local gang = GetUserGang(Passport)
        if gang then
            local gangData = vRP.Query("gangs/get_gang", {name = gang})
            if #gangData > 0 then
                local members = json.decode(gangData[1].members or "[]")
                table.insert(members, targetId)
                
                vRP.Execute("gangs/update_members", {
                    name = gang,
                    members = json.encode(members)
                })
                
                vRP.SetPermission(targetId, gang, 1)
                return true
            end
        end
    end
    return false
end

function Enemy.leaveGangue()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local gang = GetUserGang(Passport)
        if gang then
            Enemy.demotePlayer(Passport)
            vRP.RemovePermission(Passport, gang)
            TriggerClientEvent("updateMembers", source, {}, "")
        end
    end
end

function Enemy.deleteGangue()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and Enemy.canManage(source) then
        local gang = GetUserGang(Passport)
        if gang then
            local gangData = vRP.Query("gangs/get_gang", {name = gang})
            if #gangData > 0 then
                local members = json.decode(gangData[1].members or "[]")
                
                for _, memberId in ipairs(members) do
                    vRP.RemovePermission(memberId, gang)
                end
                
                vRP.RemovePermission(gangData[1].owner, gang)
                vRP.Execute("gangs/delete_gang", {name = gang})
                TriggerClientEvent("updateMembers", source, {}, "")
            end
        end
    end
end

function GetUserGang(Passport)
    local userGang = vRP.Query("gangs/get_user_gang", {user_id = "%"..Passport.."%"})
    if #userGang > 0 then
        return userGang[1].name
    end
    return nil
end

RegisterCommand("criargang", function(source, args)
    local Passport = vRP.Passport(source)
    if Passport and args[1] then
        local gangName = args[1]
        local existingGang = vRP.Query("gangs/get_gang", {name = gangName})
        
        if #existingGang == 0 then
            vRP.Execute("gangs/create_gang", {
                name = gangName,
                owner = Passport,
                members = "[]"
            })
            
            vRP.SetPermission(Passport, gangName, 1)
            TriggerClientEvent("Notify", source, "verde", "Gangue "..gangName.." criada!", 5000)
        else
            TriggerClientEvent("Notify", source, "vermelho", "Gangue já existe!", 5000)
        end
    end
end)