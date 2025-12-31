local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

CreativeReport = {}
Tunnel.bindInterface("report",CreativeReport)

Citizen.CreateThread(function()
    vRP.Execute([[
        CREATE TABLE IF NOT EXISTS reports (
            id INTEGER PRIMARY KEY AUTO_INCREMENT,
            reporter_id INTEGER,
            reporter_name VARCHAR(255),
            reported_id INTEGER,
            reported_name VARCHAR(255),
            reason TEXT,
            status VARCHAR(50) DEFAULT 'pendente',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            handled_by VARCHAR(100) DEFAULT NULL,
            handled_at TIMESTAMP NULL
        )
    ]])
end)

vRP.Prepare("report/insert_report","INSERT INTO reports (reporter_id, reporter_name, reported_id, reported_name, reason) VALUES (@reporter_id, @reporter_name, @reported_id, @reported_name, @reason)")
vRP.Prepare("report/get_pending_reports","SELECT * FROM reports WHERE status = 'pendente' ORDER BY created_at DESC")
vRP.Prepare("report/update_report_status","UPDATE reports SET status = @status, handled_by = @handled_by, handled_at = CURRENT_TIMESTAMP WHERE id = @id")
vRP.Prepare("report/get_player_reports","SELECT * FROM reports WHERE reporter_id = @player_id OR reported_id = @player_id ORDER BY created_at DESC LIMIT 10")

function CreativeReport.submitReport(reportedId, reason)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then return false end
    
    local identity = vRP.Identity(Passport)
    if not identity then return false end
    
    local reportedPassport = tonumber(reportedId)
    if not reportedPassport then
        TriggerClientEvent("Notify", source, "vermelho", "ID de jogador inválido.", 5000)
        return false
    end
    
    local reportedIdentity = vRP.Identity(reportedPassport)
    if not reportedIdentity then
        TriggerClientEvent("Notify", source, "vermelho", "Jogador não encontrado.", 5000)
        return false
    end
    
    if reportedPassport == Passport then
        TriggerClientEvent("Notify", source, "vermelho", "Você não pode reportar a si mesmo.", 5000)
        return false
    end
    
    if string.len(reason) < 5 then
        TriggerClientEvent("Notify", source, "vermelho", "Motivo muito curto (mínimo 5 caracteres).", 5000)
        return false
    end
    
    if string.len(reason) > 500 then
        TriggerClientEvent("Notify", source, "vermelho", "Motivo muito longo (máximo 500 caracteres).", 5000)
        return false
    end
    
    vRP.Execute("report/insert_report", {
        reporter_id = Passport,
        reporter_name = identity.name.." "..identity.name2,
        reported_id = reportedPassport,
        reported_name = reportedIdentity.name.." "..reportedIdentity.name2,
        reason = reason
    })
    
    TriggerClientEvent("Notify", source, "verde", "Report enviado com sucesso! Aguarde a análise da staff.", 5000)
    
    local admins = vRP.NumPermission("Admin") or {}
    for adminId, _ in pairs(admins) do
        local adminSource = vRP.Source({adminId})
        if adminSource then
            TriggerClientEvent("Notify", adminSource, "amarelo", "📋 Novo report recebido de "..identity.name.." "..identity.name2, 10000)
        end
    end
    
    print("[CREATIVE-REPORT] Novo report: "..identity.name.." "..identity.name2.. " reportou "..reportedIdentity.name.." "..reportedIdentity.name2.. " - Motivo: "..reason)
    
    return true
end

function CreativeReport.getPendingReports()
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then return {} end
    
    if not vRP.HasGroup(Passport, "Admin") then
        return {}
    end
    
    local reports = vRP.Query("report/get_pending_reports", {})
    return reports
end

function CreativeReport.updateReportStatus(reportId, status)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        return false
    end
    
    local identity = vRP.Identity(Passport)
    if not identity then return false end
    
    vRP.Execute("report/update_report_status", {
        id = reportId,
        status = status,
        handled_by = identity.name.." "..identity.name2
    })
    
    TriggerClientEvent("Notify", source, "verde", "Report "..status.." com sucesso.", 5000)
    return true
end

function CreativeReport.getMyReports()
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then return {} end
    
    local reports = vRP.Query("report/get_player_reports", {player_id = Passport})
    return reports
end

RegisterCommand("reports", function(source)
    local Passport = vRP.Passport(source)
    
    if not Passport then return end
    
    if vRP.HasGroup(Passport, "Admin") then
        local reports = CreativeReport.getPendingReports(source)
        if #reports > 0 then
            TriggerClientEvent("chatMessage", source, "^4[REPORTS]^0", {255, 255, 255}, "^4📋 Reports Pendentes:^0")
            for i, report in ipairs(reports) do
                TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, 
                    "^3ID:^0 "..report.id.." | ^3De:^0 "..report.reporter_name.." | ^3Para:^0 "..report.reported_name.." | ^3Motivo:^0 "..report.reason
                )
            end
        else
            TriggerClientEvent("Notify", source, "amarelo", "Nenhum report pendente.", 5000)
        end
    else
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
    end
end)

RegisterCommand("aceitarreport", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    if #args < 1 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /aceitarreport [id]", 5000)
        return
    end
    
    local reportId = tonumber(args[1])
    if not reportId then
        TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
        return
    end
    
    CreativeReport.updateReportStatus(source, reportId, "aceito")
end)

RegisterCommand("rejeitarreport", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    if #args < 1 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /rejeitarreport [id]", 5000)
        return
    end
    
    local reportId = tonumber(args[1])
    if not reportId then
        TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
        return
    end
    
    CreativeReport.updateReportStatus(source, reportId, "rejeitado")
end)

RegisterCommand("meusreports", function(source)
    local Passport = vRP.Passport(source)
    
    if not Passport then return end
    
    local reports = CreativeReport.getMyReports(source)
    if #reports > 0 then
        TriggerClientEvent("chatMessage", source, "^4[MEUS REPORTS]^0", {255, 255, 255}, "^4📋 Seus Reports:^0")
        for i, report in ipairs(reports) do
            local statusColor = report.status == "pendente" and "^3" or report.status == "aceito" and "^2" or "^1"
            TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, 
                "^3ID:^0 "..report.id.." | ^3"..(report.reporter_id == Passport and "Reportado: "..report.reported_name or "Reportado por: "..report.reporter_name).." | ^3Status:^0 "..statusColor..report.status.."^0 | ^3Motivo:^0 "..report.reason
            )
        end
    else
        TriggerClientEvent("Notify", source, "amarelo", "Você não possui reports.", 5000)
    end
end)

RegisterCommand("reportinfo", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    if #args < 1 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /reportinfo [id]", 5000)
        return
    end
    
    local reportId = tonumber(args[1])
    if not reportId then
        TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
        return
    end
    
    local report = vRP.Query("SELECT * FROM reports WHERE id = @id", {id = reportId})
    if #report > 0 then
        local r = report[1]
        TriggerClientEvent("chatMessage", source, "^4[REPORT INFO]^0", {255, 255, 255}, "^4📋 Informações do Report:^0")
        TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, "^3ID:^0 "..r.id)
        TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, "^3Reportado por:^0 "..r.reporter_name.." (ID: "..r.reporter_id..")")
        TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, "^3Jogador reportado:^0 "..r.reported_name.." (ID: "..r.reported_id..")")
        TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, "^3Motivo:^0 "..r.reason)
        TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, "^3Status:^0 "..r.status)
        TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, "^3Data:^0 "..r.created_at)
        if r.handled_by then
            TriggerClientEvent("chatMessage", source, "", {255, 255, 255}, "^3Resolvido por:^0 "..r.handled_by)
        end
    else
        TriggerClientEvent("Notify", source, "negado", "Report não encontrado.", 5000)
    end
end)

RegisterCommand("limparreports", function(source, args)
    local Passport = vRP.Passport(source)
    
    if not Passport or not vRP.HasGroup(Passport, "Admin") then
        TriggerClientEvent("Notify", source, "vermelho", "Sem permissão.", 5000)
        return
    end
    
    local days = tonumber(args[1]) or 30
    vRP.Execute("DELETE FROM reports WHERE created_at < DATE_SUB(NOW(), INTERVAL @days DAY)", {days = days})
    TriggerClientEvent("Notify", source, "sucesso", "Reports antigos limpos (mais de "..days.." dias).", 5000)
end)