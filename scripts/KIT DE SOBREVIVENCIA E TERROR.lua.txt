--!strict
-- ==========================================================
-- KIT DE SOBREVIVENCIA E TERROR v1.0 - LOADER SEGURO
-- Carrega as 3 ferramentas com verificacao e log de status.
-- ==========================================================

local StarterGui = game:GetService("StarterGui")

local function notify(title: string, text: string, duration: number)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = title,
			Text = text,
			Duration = duration,
		})
	end)
end

local function loadRemoteTool(label: string, url: string): boolean
	local okFetch, body = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not okFetch or type(body) ~= "string" or #body == 0 then
		warn("[Kit] Falha ao baixar " .. label .. ":", tostring(body))
		return false
	end

	local fn, syntaxErr = loadstring(body)
	if not fn then
		warn("[Kit] Erro de sintaxe em " .. label .. ":", tostring(syntaxErr))
		return false
	end

	local okRun, runErr = pcall(fn)
	if not okRun then
		warn("[Kit] Erro ao rodar " .. label .. ":", tostring(runErr))
		return false
	end

	return true
end

notify("Kit Terror & Sobrevivencia", "Carregando ferramentas...", 3)

task.spawn(function()
	local okLuz = loadRemoteTool(
		"Lanterna Tatica",
		"https://raw.githubusercontent.com/pmiguel10766-stack/-hacker-script/refs/heads/main/Luz.lua"
	)
	local okGrab = loadRemoteTool(
		"GrabPack V4",
		"https://raw.githubusercontent.com/pmiguel10766-stack/-hacker-script/refs/heads/main/GrabPack.lua"
	)
	local okDrone = loadRemoteTool(
		"Drone DJI Mini RC v3",
		"https://scriptblox.com/raw/Universal-Script-Drone-DJI-RC-v3-Gemini-IA-231489"
	)

	local loadedCount = (if okLuz then 1 else 0) + (if okGrab then 1 else 0) + (if okDrone then 1 else 0)
	if loadedCount == 3 then
		notify("Kit Executado!", "Luz, GrabPack e Drone carregados.", 5)
	elseif loadedCount > 0 then
		notify("Kit Parcial", tostring(loadedCount) .. "/3 ferramentas carregadas. Veja o console.", 5)
	else
		notify("Falha no Kit", "Nenhuma ferramenta carregou. Veja o console.", 5)
	end
end)
