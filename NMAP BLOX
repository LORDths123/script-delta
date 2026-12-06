-- NMAP BLOX // v0.1.2 PRO EDITION (FIX DISPLAY PLAYERGUI + RESPONSIVO)
-- Recon, Radar (V/A/VM), Detector [GAMEPASS], Remotes + Log, UI Lab Profundo & Minimizar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")

for _, oldName in ipairs({ "NmapBlox_UI", "NmapBlox_Pro_UI" }) do
	local old = playerGui:FindFirstChild(oldName)
	if old then
		old:Destroy()
	end
end

local THEME = {
	bgMain = Color3.fromRGB(11, 14, 20),
	bgHeader = Color3.fromRGB(17, 22, 32),
	bgCard = Color3.fromRGB(16, 20, 29),
	bgInput = Color3.fromRGB(22, 28, 40),
	bgButton = Color3.fromRGB(28, 35, 50),
	bgTabActive = Color3.fromRGB(0, 145, 130),
	accent = Color3.fromRGB(0, 230, 180),
	accentSoft = Color3.fromRGB(0, 165, 135),
	borderSubtle = Color3.fromRGB(38, 48, 66),
	textPrimary = Color3.fromRGB(240, 245, 252),
	textMuted = Color3.fromRGB(145, 165, 190),
	greenFg = Color3.fromRGB(95, 245, 150),
	greenBg = Color3.fromRGB(20, 44, 34),
	yellowFg = Color3.fromRGB(255, 215, 85),
	yellowBg = Color3.fromRGB(46, 40, 20),
	redFg = Color3.fromRGB(255, 105, 115),
	redBg = Color3.fromRGB(50, 22, 28),
	neutralFg = Color3.fromRGB(205, 218, 235),
	neutralBg = Color3.fromRGB(23, 28, 40),
}

local function create(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props) do
		pcall(function()
			inst[k] = v
		end)
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local globalConnections = {}
local listConnections = {}
local activeThreads = {}
local isAlive = true

local function trackGlobal(conn)
	table.insert(globalConnections, conn)
	return conn
end

local function trackList(conn)
	table.insert(listConnections, conn)
	return conn
end

local function trackThread(th)
	table.insert(activeThreads, th)
	return th
end

local function clearListConnections()
	for _, conn in ipairs(listConnections) do
		if conn.Connected then
			pcall(function() conn:Disconnect() end)
		end
	end
	table.clear(listConnections)
end

-- ScreenGui direto no PlayerGui (garante exibição em Delta e qualquer executor)
local gui = create("ScreenGui", {
	Name = "NmapBlox_Pro_UI",
	DisplayOrder = 9999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ResetOnSpawn = false,
	Enabled = true,
}, playerGui)

-- Ajuste automático para telas menores (mobile/tablet/PC)
local vpSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
local panelW = math.clamp(math.floor(vpSize.X * 0.92), 310, 388)
local panelH = math.clamp(math.floor(vpSize.Y * 0.82), 360, 536)

local FULL_SIZE = UDim2.fromOffset(panelW, panelH)
local MIN_SIZE = UDim2.fromOffset(220, 38)
local isMinimized = false

local main = create("Frame", {
	Name = "Main",
	Size = FULL_SIZE,
	Position = UDim2.new(0.5, -math.floor(panelW / 2), 0.5, -math.floor(panelH / 2)),
	BackgroundColor3 = THEME.bgMain,
	BorderSizePixel = 0,
	Visible = true,
	Active = true,
}, gui)
create("UICorner", { CornerRadius = UDim.new(0, 10) }, main)
create("UIStroke", { Color = THEME.accentSoft, Thickness = 1.2 }, main)

-- Toast Notifications
local toastHolder = create("Frame", {
	Name = "ToastHolder",
	Size = UDim2.fromOffset(250, 120),
	Position = UDim2.new(1, -260, 1, -130),
	BackgroundTransparency = 1,
	ZIndex = 50,
}, gui)

local toastLayout = Instance.new("UIListLayout")
toastLayout.SortOrder = Enum.SortOrder.LayoutOrder
toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
toastLayout.Padding = UDim.new(0, 4)
toastLayout.Parent = toastHolder

local function showToast(msg, accentColor)
	if not isAlive then return end
	local toast = create("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = THEME.bgHeader,
		BorderSizePixel = 0,
		ZIndex = 51,
	}, toastHolder)
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, toast)
	create("UIStroke", { Color = accentColor or THEME.accentSoft, Thickness = 1 }, toast)

	create("TextLabel", {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		BackgroundTransparency = 1,
		Text = msg,
		TextColor3 = THEME.textPrimary,
		Font = Enum.Font.SourceSansBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 52,
	}, toast)

	trackThread(task.delay(2.0, function()
		if toast.Parent then
			toast:Destroy()
		end
	end))
end

-- Cabeçalho
local header = create("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 38),
	BackgroundColor3 = THEME.bgHeader,
	BorderSizePixel = 0,
	Active = true,
}, main)
create("UICorner", { CornerRadius = UDim.new(0, 10) }, header)

create("Frame", {
	Size = UDim2.new(1, 0, 0, 8),
	Position = UDim2.new(0, 0, 1, -8),
	BackgroundColor3 = THEME.bgHeader,
	BorderSizePixel = 0,
}, header)

local statusDot = create("Frame", {
	Size = UDim2.fromOffset(8, 8),
	Position = UDim2.fromOffset(10, 15),
	BackgroundColor3 = THEME.accent,
	BorderSizePixel = 0,
}, header)
create("UICorner", { CornerRadius = UDim.new(1, 0) }, statusDot)

local title = create("TextLabel", {
	Size = UDim2.new(1, -90, 1, 0),
	Position = UDim2.fromOffset(24, 0),
	BackgroundTransparency = 1,
	Text = "NMAP BLOX  //  PRO v0.1.2",
	TextColor3 = THEME.accent,
	Font = Enum.Font.SourceSansBold,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, header)

local minBtn = create("TextButton", {
	Size = UDim2.fromOffset(26, 26),
	Position = UDim2.new(1, -60, 0, 6),
	BackgroundColor3 = THEME.bgButton,
	Text = "-",
	TextColor3 = THEME.textPrimary,
	Font = Enum.Font.SourceSansBold,
	TextSize = 16,
}, header)
create("UICorner", { CornerRadius = UDim.new(0, 6) }, minBtn)

local closeBtn = create("TextButton", {
	Size = UDim2.fromOffset(26, 26),
	Position = UDim2.new(1, -30, 0, 6),
	BackgroundColor3 = Color3.fromRGB(165, 42, 56),
	Text = "X",
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.SourceSansBold,
	TextSize = 13,
}, header)
create("UICorner", { CornerRadius = UDim.new(0, 6) }, closeBtn)

-- Drag arrastável (Touch e Mouse)
do
	local dragging = false
	local dragStart = Vector3.zero
	local startPos = UDim2.new()

	trackGlobal(header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end))

	trackGlobal(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))

	trackGlobal(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end))
end

-- Abas
local tabBar = create("Frame", {
	Size = UDim2.new(1, -16, 0, 26),
	Position = UDim2.fromOffset(8, 42),
	BackgroundTransparency = 1,
}, main)

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Parent = tabBar

-- Severidade
local sevBar = create("Frame", {
	Size = UDim2.new(1, -16, 0, 22),
	Position = UDim2.fromOffset(8, 72),
	BackgroundTransparency = 1,
}, main)

local sevLayout = Instance.new("UIListLayout")
sevLayout.FillDirection = Enum.FillDirection.Horizontal
sevLayout.Padding = UDim.new(0, 4)
sevLayout.Parent = sevBar

-- Filtro por palavra-chave + GP rápido
local filterRow = create("Frame", {
	Size = UDim2.new(1, -16, 0, 24),
	Position = UDim2.fromOffset(8, 98),
	BackgroundTransparency = 1,
}, main)

local searchBox = create("TextBox", {
	Size = UDim2.new(0.68, -4, 1, 0),
	Position = UDim2.fromOffset(0, 0),
	BackgroundColor3 = THEME.bgInput,
	PlaceholderText = "Filtrar (gamepass, coin, speed, remote)...",
	PlaceholderColor3 = THEME.textMuted,
	Text = "",
	TextColor3 = THEME.textPrimary,
	Font = Enum.Font.Code,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, filterRow)
create("UICorner", { CornerRadius = UDim.new(0, 6) }, searchBox)

local gpQuickBtn = create("TextButton", {
	Size = UDim2.new(0.14, -4, 1, 0),
	Position = UDim2.new(0.68, 0, 0, 0),
	BackgroundColor3 = Color3.fromRGB(70, 52, 115),
	Text = "GP",
	TextColor3 = Color3.fromRGB(220, 195, 255),
	Font = Enum.Font.SourceSansBold,
	TextSize = 11,
}, filterRow)
create("UICorner", { CornerRadius = UDim.new(0, 6) }, gpQuickBtn)

local clearFilterBtn = create("TextButton", {
	Size = UDim2.new(0.18, 0, 1, 0),
	Position = UDim2.new(0.82, 0, 0, 0),
	BackgroundColor3 = THEME.bgButton,
	Text = "LIMPAR",
	TextColor3 = THEME.textPrimary,
	Font = Enum.Font.SourceSansBold,
	TextSize = 11,
}, filterRow)
create("UICorner", { CornerRadius = UDim.new(0, 6) }, clearFilterBtn)

-- Barra de Telemetria
local infoStrip = create("TextLabel", {
	Size = UDim2.new(1, -16, 0, 22),
	Position = UDim2.fromOffset(8, 126),
	BackgroundColor3 = THEME.bgCard,
	Text = " Alvo: nenhum | Pronto para varredura",
	TextColor3 = THEME.textMuted,
	Font = Enum.Font.Code,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, main)
create("UICorner", { CornerRadius = UDim.new(0, 5) }, infoStrip)

-- Lista Principal
local scroll = create("ScrollingFrame", {
	Size = UDim2.new(1, -16, 1, -266),
	Position = UDim2.fromOffset(8, 152),
	BackgroundColor3 = THEME.bgCard,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = THEME.accentSoft,
}, main)
create("UICorner", { CornerRadius = UDim.new(0, 8) }, scroll)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

-- Painel Inferior de Ações
local labBar = create("Frame", {
	Size = UDim2.new(1, -16, 0, 106),
	Position = UDim2.new(0, 8, 1, -110),
	BackgroundColor3 = THEME.bgHeader,
	BorderSizePixel = 0,
}, main)
create("UICorner", { CornerRadius = UDim.new(0, 8) }, labBar)

local bodyElements = { tabBar, sevBar, filterRow, infoStrip, scroll, labBar }

local function setMinimized(state)
	isMinimized = state
	for _, el in ipairs(bodyElements) do
		el.Visible = not isMinimized
	end
	if isMinimized then
		main.Size = MIN_SIZE
		minBtn.Text = "+"
		title.Text = "NMAP BLOX"
	else
		main.Size = FULL_SIZE
		minBtn.Text = "-"
		title.Text = "NMAP BLOX  //  PRO v0.1.2"
	end
end

trackGlobal(minBtn.MouseButton1Click:Connect(function()
	setMinimized(not isMinimized)
end))

local payloadBox = create("TextBox", {
	Size = UDim2.new(0.54, -6, 0, 26),
	Position = UDim2.fromOffset(6, 6),
	BackgroundColor3 = THEME.bgInput,
	PlaceholderText = "Payload (valor ou args: 100, true)...",
	PlaceholderColor3 = THEME.textMuted,
	Text = "",
	TextColor3 = THEME.textPrimary,
	Font = Enum.Font.Code,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, labBar)
create("UICorner", { CornerRadius = UDim.new(0, 6) }, payloadBox)

local function makeActionBtn(text, size, pos, bgColor, fontSize)
	local btn = create("TextButton", {
		Size = size,
		Position = pos,
		BackgroundColor3 = bgColor,
		Text = text,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.SourceSansBold,
		TextSize = fontSize,
	}, labBar)
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)
	return btn
end

local mutateBtn = makeActionBtn("INJETAR / TESTAR", UDim2.new(0.46, -6, 0, 26), UDim2.new(0.54, 0, 0, 6), Color3.fromRGB(28, 145, 96), 11)
local revertBtn = makeActionBtn("REVERTER", UDim2.new(0.25, -5, 0, 26), UDim2.new(0, 6, 0, 38), Color3.fromRGB(160, 108, 30), 10)
local forceUiBtn = makeActionBtn("FORÇAR UI", UDim2.new(0.25, -5, 0, 26), UDim2.new(0.25, 2, 0, 38), Color3.fromRGB(115, 68, 175), 10)
local hideUiBtn = makeActionBtn("OCULTAR UI", UDim2.new(0.25, -5, 0, 26), UDim2.new(0.50, 0, 0, 38), Color3.fromRGB(125, 50, 68), 10)
local copyPathBtn = makeActionBtn("COPIAR PATH", UDim2.new(0.25, -6, 0, 26), UDim2.new(0.75, 0, 0, 38), Color3.fromRGB(45, 98, 165), 10)

local scanBtn = makeActionBtn("NMAP SCAN", UDim2.new(0.34, -5, 0, 28), UDim2.new(0, 6, 0, 70), Color3.fromRGB(0, 138, 162), 11)
local probeRemoteBtn = makeActionBtn("PROBE REMOTE", UDim2.new(0.33, -4, 0, 28), UDim2.new(0.34, 2, 0, 70), Color3.fromRGB(40, 120, 148), 10)
local inspectChildrenBtn = makeActionBtn("FILHOS UI", UDim2.new(0.33, -6, 0, 28), UDim2.new(0.67, 0, 0, 70), Color3.fromRGB(78, 70, 142), 11)

local function flashButtonText(btn, tempText, defaultText)
	btn.Text = tempText
	trackThread(task.delay(1.1, function()
		if isAlive and btn.Parent then
			btn.Text = defaultText
		end
	end))
end

-- Estado da Ferramenta
local currentTab = "RADAR"
local sevFilter = "ALL"
local selectedTarget = nil
local deepInspectRoot = nil
local baselineValues = {}
local auditStates = {}
local scanResults = {}
local remoteLogs = {}
local searchDebounceToken = 0

local tabButtons = {}
local sevButtons = {}

local function updateTabVisuals()
	for key, entry in pairs(tabButtons) do
		local active = (key == currentTab)
		entry.btn.BackgroundColor3 = active and THEME.bgTabActive or THEME.bgButton
		entry.btn.TextColor3 = active and Color3.new(1, 1, 1) or THEME.textMuted
		entry.stroke.Color = active and THEME.accent or THEME.borderSubtle
	end
end

local function updateSevVisuals()
	for mode, entry in pairs(sevButtons) do
		local active = (mode == sevFilter)
		entry.btn.BackgroundColor3 = active and Color3.fromRGB(36, 46, 66) or THEME.bgInput
		entry.stroke.Color = active and THEME.accent or THEME.borderSubtle
	end
end

trackGlobal(closeBtn.MouseButton1Click:Connect(function()
	isAlive = false
	clearListConnections()
	for _, conn in ipairs(globalConnections) do
		if conn.Connected then
			pcall(function() conn:Disconnect() end)
		end
	end
	table.clear(globalConnections)
	for _, th in ipairs(activeThreads) do
		if th ~= coroutine.running() then
			pcall(task.cancel, th)
		end
	end
	table.clear(activeThreads)
	gui:Destroy()
end))

local function copyToClipboard(text)
	if typeof(setclipboard) == "function" then
		pcall(setclipboard, text)
		flashButtonText(copyPathBtn, "COPIADO!", "COPIAR PATH")
		showToast("Path copiado!", THEME.accent)
	else
		payloadBox.Text = text
		flashButtonText(copyPathBtn, "NO CAMPO", "COPIAR PATH")
		showToast("Path inserido no payload", THEME.yellowFg)
	end
end

local function severityStyle(level)
	if level == "GREEN" then
		return THEME.greenFg, THEME.greenBg, "[OPEN/LOCAL]"
	elseif level == "YELLOW" then
		return THEME.yellowFg, THEME.yellowBg, "[FILTERED/SENS]"
	elseif level == "RED" then
		return THEME.redFg, THEME.redBg, "[SERVER/GUARD]"
	end
	return THEME.neutralFg, THEME.neutralBg, ""
end

local GAMEPASS_HINTS = {
	"gamepass", "game pass", "gamepasses", "2x", "double",
	"vip", "auto", "skip", "perks", "perk", "passid",
}

local FALSE_PASS_HINTS = {
	"password", "passcode", "compass", "bypass", "passed",
}

local PROBES = {
	"admin", "panel", "mod", "staff", "dev",
	"coin", "cash", "money", "gem", "dna", "click", "tap",
	"dmg", "damage", "hit", "rebirth", "trade", "buy", "shop", "reward", "roll",
}

local function looksLikeGamepass(text)
	local lower = text:lower()
	for i = 1, #FALSE_PASS_HINTS do
		if lower:find(FALSE_PASS_HINTS[i], 1, true) then
			return false
		end
	end
	for i = 1, #GAMEPASS_HINTS do
		if lower:find(GAMEPASS_HINTS[i], 1, true) then
			return true
		end
	end
	return false
end

local function isSensitiveSurface(name)
	if looksLikeGamepass(name) then
		return true
	end
	local lower = name:lower()
	for i = 1, #PROBES do
		if lower:find(PROBES[i], 1, true) then
			return true
		end
	end
	return false
end

local function gpPrefix(nameOrPath)
	return looksLikeGamepass(nameOrPath) and "[GAMEPASS] " or ""
end

local function matchesQuery(text, level)
	if sevFilter ~= "ALL" and level ~= sevFilter then
		return false
	end
	local q = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
	if q == "" then
		return true
	end
	return text:lower():find(q, 1, true) ~= nil
end

local function clearList()
	clearListConnections()
	for _, child in ipairs(scroll:GetChildren()) do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
end

local function addGroupHeader(text)
	return create("TextLabel", {
		Size = UDim2.new(1, -6, 0, 22),
		BackgroundTransparency = 1,
		Text = " " .. text,
		TextColor3 = THEME.accent,
		Font = Enum.Font.SourceSansBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, scroll)
end

local function addEmptyPlaceholder(msg)
	create("TextLabel", {
		Size = UDim2.new(1, -6, 0, 30),
		BackgroundColor3 = THEME.neutralBg,
		Text = " " .. msg,
		TextColor3 = THEME.textMuted,
		Font = Enum.Font.Code,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, scroll)
end

local selectedRowStroke = nil

local function highlightRow(btn)
	if selectedRowStroke and selectedRowStroke.Parent then
		selectedRowStroke:Destroy()
	end
	selectedRowStroke = create("UIStroke", {
		Color = THEME.accent,
		Thickness = 1.2,
	}, btn)
end

local function addResultRow(text, level, targetObj, stripText, presetPayload)
	if not matchesQuery(text, level) then
		return false
	end
	local fg, bg, badge = severityStyle(level)
	local lineText = (badge ~= "" and (badge .. " ") or "") .. text

	local btn = create("TextButton", {
		Size = UDim2.new(1, -6, 0, 25),
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		Text = " " .. lineText,
		TextColor3 = fg,
		Font = Enum.Font.Code,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, scroll)
	create("UICorner", { CornerRadius = UDim.new(0, 5) }, btn)

	if selectedTarget and targetObj and selectedTarget.path == targetObj.path then
		highlightRow(btn)
	end

	trackList(btn.MouseButton1Click:Connect(function()
		selectedTarget = targetObj
		highlightRow(btn)
		infoStrip.Text = " " .. (stripText or lineText)
		if presetPayload ~= nil and presetPayload ~= "" then
			payloadBox.Text = tostring(presetPayload)
		end
	end))

	return true
end

local function formatDelta(idKey, currentVal)
	local base = baselineValues[idKey]
	if base ~= nil and tostring(base) ~= tostring(currentVal) then
		return tostring(base) .. " -> " .. tostring(currentVal)
	end
	return tostring(currentVal)
end

local function addLiveAuditRow(idKey, labelText, fullPathText, defaultLevel, getVal, bindChange, onSelect)
	local currentVal = getVal()
	if baselineValues[idKey] == nil then
		baselineValues[idKey] = currentVal
	end
	if auditStates[idKey] == nil then
		auditStates[idKey] = { level = defaultLevel, tag = "" }
	end

	local st = auditStates[idKey]
	local gpTag = gpPrefix(fullPathText)
	local fullText = gpTag .. labelText .. " [" .. formatDelta(idKey, currentVal) .. "]" .. st.tag
	if not matchesQuery(fullText, st.level) then
		return false
	end

	local fg, bg, badge = severityStyle(st.level)
	local btn = create("TextButton", {
		Size = UDim2.new(1, -6, 0, 26),
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		Text = " " .. badge .. " " .. fullText,
		TextColor3 = fg,
		Font = Enum.Font.Code,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, scroll)
	create("UICorner", { CornerRadius = UDim.new(0, 5) }, btn)

	if selectedTarget and selectedTarget.idKey == idKey then
		highlightRow(btn)
	end

	local conn = bindChange(function(newVal)
		if not btn.Parent then return end
		local cur = auditStates[idKey] or { level = defaultLevel, tag = "" }
		local curFg, curBg, curBadge = severityStyle(cur.level)
		btn.TextColor3 = curFg
		btn.BackgroundColor3 = curBg
		btn.Text = " " .. curBadge .. " " .. gpTag .. labelText .. " [" .. formatDelta(idKey, newVal) .. "]" .. cur.tag
	end)
	if conn then
		trackList(conn)
	end

	trackList(btn.MouseButton1Click:Connect(function()
		highlightRow(btn)
		infoStrip.Text = " " .. gpTag .. fullPathText .. " (Base: " .. tostring(baselineValues[idKey]) .. ")"
		onSelect(btn)
	end))

	return true
end

local function getHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid") or nil
end

local function syncFindingForTarget(idKey)
	for _, item in ipairs(scanResults) do
		if item.target and item.target.idKey == idKey then
			local st = auditStates[idKey]
			item.level = (st and st.level) or item.level
			local tagStr = (st and st.tag) or ""
			if item.target.kind == "ValueBase" and item.target.instance and item.target.instance.Parent then
				local p = item.target.instance:GetFullName()
				local rel = p:gsub("^Players%." .. player.Name .. "%.", "")
				item.text = gpPrefix(p) .. "VAL " .. rel .. " = " .. tostring(item.target.instance.Value) .. tagStr
				item.payload = tostring(item.target.instance.Value)
			elseif item.target.kind == "Attribute" and item.target.instance and item.target.instance.Parent then
				local v = item.target.instance:GetAttribute(item.target.key)
				local fullAttr = item.target.instance.Name .. "." .. item.target.key
				item.text = gpPrefix(fullAttr) .. "ATTR " .. fullAttr .. " = " .. tostring(v) .. tagStr
				item.payload = tostring(v)
			elseif item.target.kind == "HumProp" and item.target.humanoid and item.target.humanoid.Parent then
				local v = item.target.humanoid[item.target.prop]
				item.text = "HUM." .. item.target.prop .. " = " .. tostring(v) .. tagStr
				item.payload = tostring(v)
			end
		end
	end
end

local function updateSeverityBadges(openCount, sensCount, guardCount)
	local total = openCount + sensCount + guardCount
	if sevButtons["ALL"] then sevButtons["ALL"].btn.Text = string.format("ALL (%d)", total) end
	if sevButtons["GREEN"] then sevButtons["GREEN"].btn.Text = string.format("VD (%d)", openCount) end
	if sevButtons["YELLOW"] then sevButtons["YELLOW"].btn.Text = string.format("AM (%d)", sensCount) end
	if sevButtons["RED"] then sevButtons["RED"].btn.Text = string.format("VM (%d)", guardCount) end
end

local function runNmapScan()
	table.clear(scanResults)
	local openCount, sensCount, guardCount, gpCount = 0, 0, 0, 0
	local playerPrefix = "^Players%." .. player.Name .. "%."

	local hum = getHumanoid()
	if hum then
		local humPath = hum:GetFullName()
		for _, prop in ipairs({ "WalkSpeed", "JumpPower", "JumpHeight", "Health", "MaxHealth" }) do
			local ok, val = pcall(function() return hum[prop] end)
			if ok and typeof(val) == "number" then
				local propId = humPath .. "::" .. prop
				if baselineValues[propId] == nil then baselineValues[propId] = val end
				local st = auditStates[propId]
				local lvl = st and st.level or "YELLOW"
				if not st then auditStates[propId] = { level = lvl, tag = "" } end
				if lvl == "GREEN" then openCount += 1 elseif lvl == "YELLOW" then sensCount += 1 else guardCount += 1 end
				table.insert(scanResults, {
					level = lvl,
					text = "HUM." .. prop .. " = " .. tostring(val) .. ((st and st.tag) or ""),
					strip = humPath .. "." .. prop,
					target = { kind = "HumProp", humanoid = hum, prop = prop, idKey = propId, path = humPath .. "." .. prop },
					payload = tostring(val),
				})
			end
		end
	end

	for _, obj in ipairs(player:GetDescendants()) do
		if obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("BoolValue") or obj:IsA("StringValue") then
			if baselineValues[obj] == nil then baselineValues[obj] = obj.Value end
			local fullPath = obj:GetFullName()
			local isGp = looksLikeGamepass(fullPath)
			if isGp then gpCount += 1 end

			local st = auditStates[obj]
			local lvl = st and st.level or (isSensitiveSurface(fullPath) and "YELLOW" or "GREEN")
			if not st then auditStates[obj] = { level = lvl, tag = "" } end

			if lvl == "GREEN" then openCount += 1 elseif lvl == "YELLOW" then sensCount += 1 else guardCount += 1 end
			local rel = fullPath:gsub(playerPrefix, "")
			table.insert(scanResults, {
				level = lvl,
				text = (isGp and "[GAMEPASS] " or "") .. "VAL " .. rel .. " = " .. tostring(obj.Value) .. ((st and st.tag) or ""),
				strip = (isGp and "[GAMEPASS] " or "") .. fullPath,
				target = { kind = "ValueBase", instance = obj, idKey = obj, path = fullPath },
				payload = tostring(obj.Value),
			})
		end
	end

	local attrRoots = { player }
	if player.Character then table.insert(attrRoots, player.Character) end
	for _, inst in ipairs(attrRoots) do
		local instPath = inst:GetFullName()
		for k, v in pairs(inst:GetAttributes()) do
			local attrId = instPath .. "::" .. k
			if baselineValues[attrId] == nil then baselineValues[attrId] = v end
			local isGp = looksLikeGamepass(k)
			if isGp then gpCount += 1 end

			local st = auditStates[attrId]
			local lvl = st and st.level or (isSensitiveSurface(k) and "YELLOW" or "GREEN")
			if not st then auditStates[attrId] = { level = lvl, tag = "" } end

			if lvl == "GREEN" then openCount += 1 elseif lvl == "YELLOW" then sensCount += 1 else guardCount += 1 end
			table.insert(scanResults, {
				level = lvl,
				text = (isGp and "[GAMEPASS] " or "") .. "ATTR " .. inst.Name .. "." .. k .. " = " .. tostring(v) .. ((st and st.tag) or ""),
				strip = (isGp and "[GAMEPASS] " or "") .. instPath .. " -> " .. k,
				target = { kind = "Attribute", instance = inst, key = k, idKey = attrId, path = instPath .. " -> Attr: " .. k },
				payload = tostring(v),
			})
		end
	end

	for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
		if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
			local p = obj:GetFullName()
			local isGp = looksLikeGamepass(p)
			if isGp then gpCount += 1 end

			local lvl = isSensitiveSurface(p) and "YELLOW" or "RED"
			if lvl == "GREEN" then openCount += 1 elseif lvl == "YELLOW" then sensCount += 1 else guardCount += 1 end
			table.insert(scanResults, {
				level = lvl,
				text = (isGp and "[GAMEPASS] " or "") .. "[" .. obj.ClassName .. "] " .. p,
				strip = (isGp and "[GAMEPASS] " or "") .. p,
				target = { kind = "RemoteTarget", instance = obj, path = p },
				payload = "",
			})
		end
	end

	for _, root in ipairs({ ReplicatedStorage, StarterPack }) do
		for _, obj in ipairs(root:GetDescendants()) do
			if obj:IsA("Tool") then
				openCount += 1
				local p = obj:GetFullName()
				local isGp = looksLikeGamepass(p)
				if isGp then gpCount += 1 end
				table.insert(scanResults, {
					level = "GREEN",
					text = (isGp and "[GAMEPASS] " or "") .. "[TOOL] " .. p,
					strip = (isGp and "[GAMEPASS] " or "") .. p,
					target = { kind = "ToolTarget", instance = obj, path = p },
					payload = "",
				})
			end
		end
	end

	for _, obj in ipairs(playerGui:GetDescendants()) do
		if obj == gui or obj:IsDescendantOf(gui) then continue end
		if obj:IsA("ScreenGui") or obj:IsA("GuiObject") then
			local p = obj:GetFullName()
			local sens = isSensitiveSurface(p)
			local hidden = (obj:IsA("ScreenGui") and not obj.Enabled) or (obj:IsA("GuiObject") and not obj.Visible)
			if sens or hidden then
				local isGp = looksLikeGamepass(p)
				if isGp then gpCount += 1 end
				local lvl = sens and "YELLOW" or "GREEN"
				if lvl == "GREEN" then openCount += 1 elseif lvl == "YELLOW" then sensCount += 1 else guardCount += 1 end
				local rel = p:gsub(playerPrefix, "")
				table.insert(scanResults, {
					level = lvl,
					text = (isGp and "[GAMEPASS] " or "") .. "[UI] " .. rel,
					strip = (isGp and "[GAMEPASS] " or "") .. p,
					target = { kind = "GuiTarget", instance = obj, path = p },
					payload = "",
				})
			end
		end
	end

	updateSeverityBadges(openCount, sensCount, guardCount)
	infoStrip.Text = string.format(" NMAP: %d Vd | %d Am | %d Vm | %d GP", openCount, sensCount, guardCount, gpCount)
end

local function renderRadarTab()
	clearList()
	if #scanResults == 0 then runNmapScan() end
	addGroupHeader("--- NMAP BLOX RADAR (CACHE ATIVO) ---")
	local shown = 0
	for i = 1, #scanResults do
		local item = scanResults[i]
		if addResultRow(item.text, item.level, item.target, item.strip, item.payload) then
			shown += 1
		end
	end
	if shown == 0 then addEmptyPlaceholder("Nenhum resultado para este filtro.") end
end

local function renderReconTab()
	clearList()
	local playerPrefix = "^Players%." .. player.Name .. "%."
	local shown = 0

	local hum = getHumanoid()
	if hum then
		addGroupHeader("--- HUMANOID (PERSONAGEM ATUAL) ---")
		local humPath = hum:GetFullName()
		for _, prop in ipairs({ "WalkSpeed", "JumpPower", "JumpHeight", "Health", "MaxHealth" }) do
			local ok = pcall(function() return hum[prop] end)
			if ok then
				local propId = humPath .. "::" .. prop
				if addLiveAuditRow(
					propId,
					"Humanoid." .. prop,
					humPath .. "." .. prop,
					"YELLOW",
					function() return hum[prop] end,
					function(cb)
						return hum:GetPropertyChangedSignal(prop):Connect(function()
							cb(hum[prop])
						end)
					end,
					function()
						selectedTarget = { kind = "HumProp", humanoid = hum, prop = prop, idKey = propId, path = humPath .. "." .. prop }
						payloadBox.Text = tostring(hum[prop])
					end
				) then
					shown += 1
				end
			end
		end
	end

	addGroupHeader("--- VALORES & ATRIBUTOS (LIVE) ---")
	for _, obj in ipairs(player:GetDescendants()) do
		if obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("BoolValue") or obj:IsA("StringValue") then
			local fullPath = obj:GetFullName()
			local rel = fullPath:gsub(playerPrefix, "")
			local defLvl = isSensitiveSurface(fullPath) and "YELLOW" or "GREEN"
			if addLiveAuditRow(
				obj,
				rel,
				fullPath,
				defLvl,
				function() return obj.Value end,
				function(cb) return obj.Changed:Connect(cb) end,
				function()
					selectedTarget = { kind = "ValueBase", instance = obj, idKey = obj, path = fullPath }
					payloadBox.Text = tostring(obj.Value)
				end
			) then
				shown += 1
			end
		end
	end

	local roots = { player }
	if player.Character then table.insert(roots, player.Character) end
	for _, inst in ipairs(roots) do
		local instPath = inst:GetFullName()
		for k, _ in pairs(inst:GetAttributes()) do
			local attrId = instPath .. "::" .. k
			local defLvl = isSensitiveSurface(k) and "YELLOW" or "GREEN"
			if addLiveAuditRow(
				attrId,
				inst.Name .. " [" .. k .. "]",
				instPath .. " -> Attr: " .. k,
				defLvl,
				function() return inst:GetAttribute(k) end,
				function(cb)
					return inst:GetAttributeChangedSignal(k):Connect(function()
						cb(inst:GetAttribute(k))
					end)
				end,
				function()
					selectedTarget = { kind = "Attribute", instance = inst, key = k, idKey = attrId, path = instPath .. " -> Attr: " .. k }
					payloadBox.Text = tostring(inst:GetAttribute(k))
				end
			) then
				shown += 1
			end
		end
	end

	if shown == 0 then addEmptyPlaceholder("Nenhum valor ou atributo encontrado.") end
end

local function renderRemotesTab()
	clearList()
	local shown = 0
	if #remoteLogs > 0 then
		addGroupHeader("--- LOG DE DISPAROS (" .. #remoteLogs .. ") ---")
		for i = #remoteLogs, 1, -1 do
			if addResultRow(remoteLogs[i], "GREEN", nil, remoteLogs[i], "") then
				shown += 1
			end
		end
	end

	addGroupHeader("--- REMOTES & TOOLS EXPOSTOS ---")
	for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
		if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
			local p = obj:GetFullName()
			local lvl = isSensitiveSurface(p) and "YELLOW" or "RED"
			if addResultRow(gpPrefix(p) .. "[" .. obj.ClassName .. "] " .. p, lvl, { kind = "RemoteTarget", instance = obj, path = p }, gpPrefix(p) .. p, "") then
				shown += 1
			end
		end
	end
	for _, root in ipairs({ ReplicatedStorage, StarterPack }) do
		for _, obj in ipairs(root:GetDescendants()) do
			if obj:IsA("Tool") then
				local p = obj:GetFullName()
				if addResultRow(gpPrefix(p) .. "[TOOL] " .. p, "GREEN", { kind = "ToolTarget", instance = obj, path = p }, gpPrefix(p) .. p, "") then
					shown += 1
				end
			end
		end
	end

	if shown == 0 then addEmptyPlaceholder("Nenhum remote ou tool encontrado.") end
end

local function renderUiLabTab()
	clearList()
	local playerPrefix = "^Players%." .. player.Name .. "%."
	local shown = 0

	if deepInspectRoot and deepInspectRoot.Parent then
		addGroupHeader("--- FILHOS DE: " .. deepInspectRoot.Name .. " ---")
		for _, desc in ipairs(deepInspectRoot:GetDescendants()) do
			if desc == gui or desc:IsDescendantOf(gui) then continue end
			if desc:IsA("ScreenGui") or desc:IsA("GuiObject") then
				local p = desc:GetFullName()
				local stateStr = desc:IsA("ScreenGui") and (desc.Enabled and "Enabled=true" or "Enabled=false") or (desc.Visible and "Visible=true" or "Visible=false")
				local rel = p:gsub(playerPrefix, "")
				local lvl = ((desc:IsA("ScreenGui") and not desc.Enabled) or (desc:IsA("GuiObject") and not desc.Visible)) and "GREEN" or "YELLOW"
				if addResultRow(gpPrefix(p) .. "[" .. desc.ClassName .. "] " .. rel .. " (" .. stateStr .. ")", lvl, { kind = "GuiTarget", instance = desc, path = p }, gpPrefix(p) .. p .. " | " .. stateStr, "") then
					shown += 1
				end
			end
		end
		if shown == 0 then addEmptyPlaceholder("Container sem filhos GuiObject.") end
		return
	end

	addGroupHeader("--- UI LAB (PLAYERGUI / SENSIVEIS & OCULTAS) ---")
	for _, obj in ipairs(playerGui:GetDescendants()) do
		if obj == gui or obj:IsDescendantOf(gui) then continue end
		if obj:IsA("ScreenGui") or obj:IsA("GuiObject") then
			local p = obj:GetFullName()
			local sens = isSensitiveSurface(p)
			local hidden = (obj:IsA("ScreenGui") and not obj.Enabled) or (obj:IsA("GuiObject") and not obj.Visible)
			if sens or hidden then
				local lvl = sens and "YELLOW" or "GREEN"
				local stateStr = obj:IsA("ScreenGui") and (obj.Enabled and "Enabled=true" or "Enabled=false") or (obj.Visible and "Visible=true" or "Visible=false")
				local rel = p:gsub(playerPrefix, "")
				if addResultRow(gpPrefix(p) .. rel .. " (" .. stateStr .. ")", lvl, { kind = "GuiTarget", instance = obj, path = p }, gpPrefix(p) .. p .. " | " .. stateStr, "") then
					shown += 1
				end
			end
		end
	end

	if shown == 0 then addEmptyPlaceholder("Nenhuma UI sensivel ou oculta.") end
end

local function refreshView()
	updateTabVisuals()
	updateSevVisuals()
	if currentTab == "RADAR" then
		renderRadarTab()
	elseif currentTab == "RECON" then
		renderReconTab()
	elseif currentTab == "REMOTES" then
		renderRemotesTab()
	elseif currentTab == "UILAB" then
		renderUiLabTab()
	end
end

trackGlobal(gpQuickBtn.MouseButton1Click:Connect(function()
	searchDebounceToken += 1
	searchBox.Text = (searchBox.Text:lower() == "gamepass") and "" or "gamepass"
	refreshView()
end))

trackGlobal(clearFilterBtn.MouseButton1Click:Connect(function()
	searchDebounceToken += 1
	searchBox.Text = ""
	deepInspectRoot = nil
	refreshView()
end))

trackGlobal(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	searchDebounceToken += 1
	local token = searchDebounceToken
	trackThread(task.delay(0.12, function()
		if isAlive and token == searchDebounceToken then
			refreshView()
		end
	end))
end))

local function isEditableTarget(target)
	return target ~= nil and (target.kind == "ValueBase" or target.kind == "Attribute" or target.kind == "HumProp")
end

local function readCurrentTargetValue(target)
	if target.kind == "ValueBase" and target.instance then
		return target.instance.Value
	elseif target.kind == "Attribute" and target.instance and target.key then
		return target.instance:GetAttribute(target.key)
	elseif target.kind == "HumProp" and target.humanoid and target.prop then
		return target.humanoid[target.prop]
	end
	return nil
end

local function applyPayload(target, raw)
	if target.kind == "ValueBase" then
		local inst = target.instance
		if not inst or not inst.Parent then return false, "REMOVIDO" end
		if inst:IsA("IntValue") or inst:IsA("NumberValue") then
			local num = tonumber(raw)
			if not num then return false, "NUM INVALIDO" end
			inst.Value = num
			return true, "MUTADO"
		elseif inst:IsA("BoolValue") then
			inst.Value = (tostring(raw):lower() == "true" or tostring(raw) == "1")
			return true, "MUTADO"
		elseif inst:IsA("StringValue") then
			inst.Value = tostring(raw)
			return true, "MUTADO"
		end
	elseif target.kind == "Attribute" then
		local inst = target.instance
		local key = target.key
		if not inst or not inst.Parent or not key then return false, "REMOVIDO" end
		local cur = inst:GetAttribute(key)
		if typeof(cur) == "number" then
			local num = tonumber(raw)
			if not num then return false, "NUM INVALIDO" end
			inst:SetAttribute(key, num)
			return true, "MUTADO"
		elseif typeof(cur) == "boolean" then
			inst:SetAttribute(key, tostring(raw):lower() == "true" or tostring(raw) == "1")
			return true, "MUTADO"
		else
			inst:SetAttribute(key, tostring(raw))
			return true, "MUTADO"
		end
	elseif target.kind == "HumProp" then
		local hum = target.humanoid
		local prop = target.prop
		if not hum or not hum.Parent or not prop then return false, "SEM HUMANOID" end
		local num = tonumber(raw)
		if not num then return false, "NUM INVALIDO" end
		local ok = pcall(function() hum[prop] = num end)
		return ok, ok and "HUM MUTADO" or "ERRO HUM"
	end
	return false, "SEM MUTACAO"
end

trackGlobal(mutateBtn.MouseButton1Click:Connect(function()
	local target = selectedTarget
	if not isEditableTarget(target) then
		flashButtonText(mutateBtn, "SELECIONE ALVO", "INJETAR / TESTAR")
		showToast("Selecione Value, Attribute ou Humanoid", THEME.yellowFg)
		return
	end

	local prev = readCurrentTargetValue(target)
	local ok, msg = applyPayload(target, payloadBox.Text)
	flashButtonText(mutateBtn, msg, "INJETAR / TESTAR")
	if not ok then
		showToast("Erro: " .. msg, THEME.redFg)
		return
	end

	if target.kind == "ValueBase" or target.kind == "HumProp" then
		auditStates[target.idKey] = { level = "YELLOW", tag = " [AUDITORIA]" }
		syncFindingForTarget(target.idKey)
		refreshView()

		trackThread(task.delay(0.6, function()
			if not isAlive then return end
			if readCurrentTargetValue(target) == prev then
				auditStates[target.idKey] = { level = "RED", tag = " [REVERTIDO]" }
				flashButtonText(mutateBtn, "REVERTIDO SRV", "INJETAR / TESTAR")
				showToast("Servidor reverteu o valor", THEME.redFg)
			else
				auditStates[target.idKey] = { level = "GREEN", tag = " [DESSINC]" }
				flashButtonText(mutateBtn, "MANTIDO CLI", "INJETAR / TESTAR")
				showToast("Mantido no cliente (dessinc)", THEME.greenFg)
			end
			syncFindingForTarget(target.idKey)
			refreshView()
		end))
	elseif target.kind == "Attribute" then
		auditStates[target.idKey] = { level = "GREEN", tag = " [DESSINC]" }
		syncFindingForTarget(target.idKey)
		refreshView()
		showToast("Atributo alterado", THEME.greenFg)
	end
end))

trackGlobal(revertBtn.MouseButton1Click:Connect(function()
	local target = selectedTarget
	if not isEditableTarget(target) then
		flashButtonText(revertBtn, "SEM ALVO", "REVERTER")
		return
	end
	local base = baselineValues[target.idKey]
	if base == nil then
		flashButtonText(revertBtn, "SEM BASE", "REVERTER")
		return
	end
	local ok, msg = applyPayload(target, tostring(base))
	if ok then
		auditStates[target.idKey] = nil
		payloadBox.Text = tostring(base)
		flashButtonText(revertBtn, "REVERTIDO!", "REVERTER")
		showToast("Restaurado: " .. tostring(base), THEME.accent)
		syncFindingForTarget(target.idKey)
		refreshView()
	else
		flashButtonText(revertBtn, msg, "REVERTER")
	end
end))

local function forceGuiTree(inst)
	local count = 0
	local curr = inst
	while curr and curr ~= playerGui do
		if curr:IsA("ScreenGui") then
			if not curr.Enabled then curr.Enabled = true; count += 1 end
		elseif curr:IsA("GuiObject") then
			if not curr.Visible then curr.Visible = true; count += 1 end
			pcall(function()
				if curr.Active == false then curr.Active = true; count += 1 end
				if curr.Interactable == false then curr.Interactable = true; count += 1 end
			end)
		end
		curr = curr.Parent
	end
	for _, desc in ipairs(inst:GetDescendants()) do
		if desc:IsA("GuiObject") then
			if not desc.Visible then desc.Visible = true; count += 1 end
			pcall(function()
				if desc.Active == false then desc.Active = true; count += 1 end
				if desc.Interactable == false then desc.Interactable = true; count += 1 end
			end)
		end
	end
	return count
end

trackGlobal(forceUiBtn.MouseButton1Click:Connect(function()
	local target = selectedTarget
	if not target or target.kind ~= "GuiTarget" then
		flashButtonText(forceUiBtn, "SELECIONE UI", "FORÇAR UI")
		return
	end
	local inst = target.instance
	if not inst or not inst.Parent then
		flashButtonText(forceUiBtn, "REMOVIDO", "FORÇAR UI")
		return
	end
	local touched = forceGuiTree(inst)
	flashButtonText(forceUiBtn, touched > 0 and ("ATIVOU (" .. touched .. ")") or "REFORCADO", "FORÇAR UI")
	showToast(string.format("UI forcada (%d props)", touched), THEME.accent)
end))

trackGlobal(hideUiBtn.MouseButton1Click:Connect(function()
	local target = selectedTarget
	if not target or target.kind ~= "GuiTarget" then
		flashButtonText(hideUiBtn, "SELECIONE UI", "OCULTAR UI")
		return
	end
	local inst = target.instance
	if not inst or not inst.Parent then
		flashButtonText(hideUiBtn, "REMOVIDO", "OCULTAR UI")
		return
	end
	if inst:IsA("ScreenGui") then
		inst.Enabled = false
	elseif inst:IsA("GuiObject") then
		inst.Visible = false
	end
	flashButtonText(hideUiBtn, "OCULTADO", "OCULTAR UI")
	showToast("UI ocultada", THEME.yellowFg)
end))

local function parseSingleToken(token)
	local trimmed = token:gsub("^%s+", ""):gsub("%s+$", "")
	if trimmed == "" or trimmed == "nil" then return nil end
	local num = tonumber(trimmed)
	if num ~= nil then return num end
	local lower = trimmed:lower()
	if lower == "true" then return true elseif lower == "false" then return false end
	if (trimmed:sub(1, 1) == "\"" and trimmed:sub(-1) == "\"") or (trimmed:sub(1, 1) == "'" and trimmed:sub(-1) == "'") then
		return trimmed:sub(2, -2)
	end
	return trimmed
end

local function parseArgList(raw)
	local trimmed = raw:gsub("^%s+", ""):gsub("%s+$", "")
	if trimmed == "" then return {} end
	if (trimmed:sub(1, 1) == "{" and trimmed:sub(-1) == "}") or (trimmed:sub(1, 1) == "[" and trimmed:sub(-1) == "]") then
		local okJson, decoded = pcall(function() return HttpService:JSONDecode(trimmed) end)
		if okJson then return { decoded } end
	end
	local args = {}
	for part in string.gmatch(trimmed, "([^,]+)") do
		table.insert(args, parseSingleToken(part))
	end
	return args
end

trackGlobal(probeRemoteBtn.MouseButton1Click:Connect(function()
	local target = selectedTarget
	if not target or target.kind ~= "RemoteTarget" then
		flashButtonText(probeRemoteBtn, "SELECIONE REM", "PROBE REMOTE")
		showToast("Selecione um Remote", THEME.yellowFg)
		return
	end
	local inst = target.instance
	if not inst or not inst.Parent then
		flashButtonText(probeRemoteBtn, "REMOVIDO", "PROBE REMOTE")
		return
	end
	local args = parseArgList(payloadBox.Text)
	local stamp = os.date("%H:%M:%S")
	local argDesc = (#args == 0) and "(sem args)" or ("(" .. payloadBox.Text .. ")")

	if inst:IsA("RemoteEvent") then
		local ok, err = pcall(function()
			if #args == 0 then inst:FireServer() else inst:FireServer(table.unpack(args)) end
		end)
		flashButtonText(probeRemoteBtn, ok and "ENVIADO!" or "ERRO FIRE", "PROBE REMOTE")
		table.insert(remoteLogs, string.format("[%s] FIRE %s %s -> %s", stamp, inst.Name, argDesc, ok and "OK" or tostring(err)))
		showToast(ok and ("Enviado: " .. inst.Name) or "Erro FireServer", ok and THEME.greenFg or THEME.redFg)
	elseif inst:IsA("RemoteFunction") then
		flashButtonText(probeRemoteBtn, "INVOCANDO...", "PROBE REMOTE")
		trackThread(task.spawn(function()
			local ok, result = pcall(function()
				if #args == 0 then return inst:InvokeServer() else return inst:InvokeServer(table.unpack(args)) end
			end)
			if not isAlive then return end
			table.insert(remoteLogs, string.format("[%s] INVOKE %s %s -> %s (%s)", stamp, inst.Name, argDesc, ok and "RET" or "ERR", tostring(result)))
			showToast(ok and ("Retorno: " .. tostring(result)) or "Erro InvokeServer", ok and THEME.accent or THEME.redFg)
			if currentTab == "REMOTES" then refreshView() end
		end))
		return
	end

	if currentTab == "REMOTES" then refreshView() end
end))

trackGlobal(inspectChildrenBtn.MouseButton1Click:Connect(function()
	local target = selectedTarget
	if not target or target.kind ~= "GuiTarget" or not target.instance or not target.instance.Parent then
		flashButtonText(inspectChildrenBtn, "SELECIONE UI", "FILHOS UI")
		showToast("Selecione uma UI primeiro", THEME.yellowFg)
		return
	end
	deepInspectRoot = target.instance
	currentTab = "UILAB"
	flashButtonText(inspectChildrenBtn, "ABERTO!", "FILHOS UI")
	refreshView()
end))

trackGlobal(copyPathBtn.MouseButton1Click:Connect(function()
	local target = selectedTarget
	if not target or not target.path then
		flashButtonText(copyPathBtn, "SELECIONE ALVO", "COPIAR PATH")
		return
	end
	copyToClipboard(target.path)
end))

trackGlobal(scanBtn.MouseButton1Click:Connect(function()
	deepInspectRoot = nil
	runNmapScan()
	currentTab = "RADAR"
	flashButtonText(scanBtn, "MAPEADO!", "NMAP SCAN")
	showToast("Varredura concluida!", THEME.accent)
	refreshView()
end))

local function makeTab(label, tabKey)
	local b = create("TextButton", {
		Size = UDim2.new(0.25, -3, 1, 0),
		BackgroundColor3 = THEME.bgButton,
		Text = label,
		TextColor3 = THEME.textMuted,
		Font = Enum.Font.SourceSansBold,
		TextSize = 11,
	}, tabBar)
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	local st = create("UIStroke", { Color = THEME.borderSubtle, Thickness = 1 }, b)

	tabButtons[tabKey] = { btn = b, stroke = st }
	trackGlobal(b.MouseButton1Click:Connect(function()
		currentTab = tabKey
		if tabKey ~= "UILAB" then deepInspectRoot = nil end
		refreshView()
	end))
end

local function makeSeverityBtn(label, mode, color)
	local b = create("TextButton", {
		Size = UDim2.new(0.25, -3, 1, 0),
		BackgroundColor3 = THEME.bgInput,
		Text = label,
		TextColor3 = color,
		Font = Enum.Font.SourceSansBold,
		TextSize = 10,
	}, sevBar)
	create("UICorner", { CornerRadius = UDim.new(0, 5) }, b)
	local st = create("UIStroke", { Color = THEME.borderSubtle, Thickness = 1 }, b)

	sevButtons[mode] = { btn = b, stroke = st, baseLabel = label }
	trackGlobal(b.MouseButton1Click:Connect(function()
		sevFilter = mode
		refreshView()
	end))
end

makeTab("RADAR", "RADAR")
makeTab("RECON", "RECON")
makeTab("REMOTES", "REMOTES")
makeTab("UI LAB", "UILAB")

makeSeverityBtn("ALL", "ALL", THEME.textPrimary)
makeSeverityBtn("VD", "GREEN", THEME.greenFg)
makeSeverityBtn("AM", "YELLOW", THEME.yellowFg)
makeSeverityBtn("VM", "RED", THEME.redFg)

runNmapScan()
refreshView()
showToast("NMAP BLOX v0.1.2 ativo!", THEME.accent)
