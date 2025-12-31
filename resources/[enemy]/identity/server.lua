local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

Enemy = {}
Tunnel.bindInterface("identity",Enemy)

function Enemy.Identidade()
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local identity = vRP.Identity(Passport)
        if identity then
            local job = "Desempregado"
            local job2 = "Desempregado"
            local staff = ""
            local vip = ""
            
            -- Verificação de emprego (SEM QUERIES)
            if vRP.HasGroup(Passport, "Police") then
                job = "Policial"
            elseif vRP.HasGroup(Passport, "Paramedic") then
                job = "Médico" 
            elseif vRP.HasGroup(Passport, "Mechanic") then
                job = "Mecânico"
            end
            
            -- Verificação de staff (SEM QUERIES)
            if vRP.HasGroup(Passport, "Admin") then
                staff = "Administrador"
            elseif vRP.HasGroup(Passport, "Moderador") then
                staff = "Moderador"
            elseif vRP.HasGroup(Passport, "Suporte") then
                staff = "Suporte"
            end
            
            -- Verificação de VIP (SEM QUERIES)
            if vRP.HasGroup(Passport, "Premium") then
                vip = "Premium"
            end
            
            -- Obter dinheiro (SEM QUERIES - usando função vRP)
            local cash = 0
            local success, moneyResult = pcall(function()
                return vRP.GetMoney(Passport)
            end)
            
            if success and moneyResult then
                cash = moneyResult
            end
            
            -- Kills fixo por enquanto (REMOVI A QUERY PROBLEMÁTICA)
            local kills = 0
            
            return {
                userid = Passport,
                name = identity.name.." "..identity.name2,
                age = identity.age or 21,
                identity = identity.registration or "Não registrado",
                phone = identity.phone or "Não possui",
                job = job,
                job2 = job2,
                vip = vip,
                cash = cash,
                kills = kills,
                staff = staff
            }
        end
    end
    
    -- Retorno padrão em caso de erro
    return {
        userid = 0,
        name = "Indigente",
        age = 0,
        identity = "Não registrado", 
        phone = "Não possui",
        job = "Desempregado",
        job2 = "Desempregado",
        vip = "",
        cash = 0,
        kills = 0,
        staff = ""
    }
end