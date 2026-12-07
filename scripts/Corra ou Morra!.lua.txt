--!strict
-- ==========================================================
-- CORRA OU MORRA | COMBAT SCRIPT (FOCO RESTRITO A HP 1% A 20%)
-- Criador: @thalisson.ths
-- Escrito: ths
-- ==========================================================

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local localPlayer = Players.LocalPlayer
local camera: Camera? = Workspace.CurrentCamera

type CombatSettings = {
	aimbotEnabled: boolean,
	teamCheck: boolean,
	wallCheck: boolean,
	fovRadius: number,
	showFovCircle: boolean,
	smoothness: number,
	aimMode: number,
	predictionStrength: number,
	maxDistance: number,
	showTargetInfo: boolean,
	criticalHpPercent: number,
	espBoxSize: number,
	espTextSize: number,
}

type FocusedTargetData = {
	playerObj: Player,
	charObj: Model,
	hum: Humanoid,
	hp: number,
	maxHp: number,
	hpPct: number,
	hits: number,
}

local CONFIG_FILE = "CorraOuMorraConfig_ths.json"

local combatSettings: CombatSettings = {
	aimbotEnabled = false,
	teamCheck = true,
	wallCheck = false,
	fovRadius = 240,
	showFovCircle = true,
	smoothness = 0.35,
	aimMode = 1,
	predictionStrength = 0.1,
	maxDistance = 1500,
	showTargetInfo = true,
	criticalHpPercent = 20,
	espBoxSize = 36,
	espTextSize = 10,
}

local function resolveDrawingLib(): any
	local okDirect, directLib = pcall(function(): any
		return (Drawing :: any)
	end)
	if okDirect and type(directLib) == "table" and type(directLib.new) == "function" then
		return directLib
	end
	local okEnv, envLib = pcall(function(): any
		local g = (type((getgenv :: any) and getgenv().getgenv) == "function" and getgenv()) or nil
		return g and g.Drawing
	end)
	if okEnv and type(envLib) == "table" and type(envLib.new) == "function" then
		return envLib
	end
	return nil
end

local drawingLib = resolveDrawingLib()
if not drawingLib then
	warn("[Corra ou Morra] Drawing API nao encontrada neste executor.")
end

local function makeDrawing(kind: string): any
	if not drawingLib or type(drawingLib.new) ~= "function" then
		return nil
	end
	local ok, obj = pcall(function(): any
		return drawingLib.new(kind)
	end)
	return if ok then obj else nil
end

local function removeDrawing(obj: any)
	if not obj then
		return
	end
	pcall(function()
		obj.Visible = false
		if type(obj.Remove) == "function" then
			obj:Remove()
		elseif type(obj.Destroy) == "function" then
			obj:Destroy()
		end
	end)
end

local function getGuiParent(): Instance
	local ok, hui = pcall(function(): Instance
		local fn = (type((getgenv :: any) and getgenv().gethui) == "function" and getgenv().gethui)
			or (type((getfenv() :: any).gethui) == "function" and (getfenv() :: any).gethui)
			or nil
		return if fn then fn() else CoreGui
	end)
	if ok and typeof(hui) == "Instance" then
		return hui
	end
	return localPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()

for _, oldName in ipairs({ "CorraOuMorraMasterGui", "GravelCombatMasterGui", "GravelBlacklistGui", "GravelTargetNotifyGui" }) do
	local existing = guiParent:FindFirstChild(oldName)
	if existing then
		pcall(function()
			existing:Destroy()
		end)
	end
end

local function saveSettings()
	pcall(function()
		local writeFn = (type((getfenv() :: any).writefile) == "function" and (getfenv() :: any).writefile)
			or (type((getgenv :: any) and getgenv().writefile) == "function" and getgenv().writefile)
			or nil
		if type(writeFn) == "function" then
			writeFn(CONFIG_FILE, HttpService:JSONEncode(combatSettings))
		end
	end)
end

local function loadSettings()
	pcall(function()
		local env = (type((getgenv :: any) and getgenv().getgenv) == "function" and getgenv()) or (getfenv() :: any)
		local readFn = env.readfile
		local isFileFn = env.isfile
		if type(readFn) == "function" and type(isFileFn) == "function" and isFileFn(CONFIG_FILE) then
			local decoded = HttpService:JSONDecode(readFn(CONFIG_FILE))
			if type(decoded) == "table" then
				for k, v in pairs(decoded) do
					if (combatSettings :: any)[k] ~= nil and type(v) == type((combatSettings :: any)[k]) then
						(combatSettings :: any)[k] = v
					end
				end
				combatSettings.criticalHpPercent = math.clamp(combatSettings.criticalHpPercent, 1, 20)
				combatSettings.smoothness = math.clamp(combatSettings.smoothness, 0.05, 1.0)
				combatSettings.maxDistance = math.max(combatSettings.maxDistance, 300)
			end
		end
	end)
end
loadSettings()

local blackList: { string } = {}

local function isBlacklisted(playerName: string): boolean
	local lowerTarget = string.lower(playerName)
	for _, name in ipairs(blackList) do
		if string.lower(name) == lowerTarget then
			return true
		end
	end
	return false
end

local function toggleBlacklist(playerName: string)
	local lowerTarget = string.lower(playerName)
	for i, name in ipairs(blackList) do
		if string.lower(name) == lowerTarget then
			table.remove(blackList, i)
			return
		end
	end
	table.insert(blackList, playerName)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CorraOuMorraMasterGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999
screenGui.Parent = guiParent

local connections: { RBXScriptConnection } = {}
local active = true

local function track(conn: RBXScriptConnection): RBXScriptConnection
	table.insert(connections, conn)
	return conn
end

local mainWindow = Instance.new("Frame")
mainWindow.Size = UDim2.fromOffset(260, 355)
mainWindow.Position = UDim2.new(0.05, 0, 0.15, 0)
mainWindow.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
mainWindow.Active = true
mainWindow.Draggable = true
mainWindow.Parent = screenGui

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(180, 50, 255)
mainStroke.Thickness = 2
mainStroke.Parent = mainWindow

Instance.new("UICorner", mainWindow).CornerRadius = UDim.new(0, 10)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -108, 0, 30)
titleLabel.Position = UDim2.new(0, 8, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "CORRA OU MORRA | @thalisson.ths"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 10
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainWindow

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.fromOffset(46, 20)
fpsLabel.Position = UDim2.new(1, -78, 0, 5)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "FPS: 60"
fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
fpsLabel.TextSize = 9
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextXAlignment = Enum.TextXAlignment.Right
fpsLabel.Parent = mainWindow

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.fromOffset(22, 22)
minimizeBtn.Position = UDim2.new(1, -28, 0, 4)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 11
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Parent = mainWindow
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 4)

local mainScroll = Instance.new("ScrollingFrame")
mainScroll.Size = UDim2.new(1, -10, 1, -35)
mainScroll.Position = UDim2.new(0, 5, 0, 32)
mainScroll.BackgroundTransparency = 1
mainScroll.BorderSizePixel = 0
mainScroll.ScrollBarThickness = 2
mainScroll.CanvasSize = UDim2.new(0, 0, 0, 460)
mainScroll.Parent = mainWindow

local mainListLayout = Instance.new("UIListLayout")
mainListLayout.SortOrder = Enum.SortOrder.LayoutOrder
mainListLayout.Padding = UDim.new(0, 6)
mainListLayout.Parent = mainScroll

track(mainListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	mainScroll.CanvasSize = UDim2.new(0, 0, 0, mainListLayout.AbsoluteContentSize.Y + 12)
end))

local minimized = false
track(minimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	mainWindow.Size = if minimized then UDim2.fromOffset(260, 34) else UDim2.fromOffset(260, 355)
	mainScroll.Visible = not minimized
	minimizeBtn.Text = if minimized then "+" else "-"
end))

local function createSwitch(labelName: string, getter: () -> boolean, setter: (boolean) -> ())
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 24)
	btn.TextSize = 9
	btn.Font = Enum.Font.GothamBold
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Parent = mainScroll
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

	local function refresh()
		local on = getter()
		btn.BackgroundColor3 = if on then Color3.fromRGB(50, 200, 100) else Color3.fromRGB(40, 40, 40)
		btn.Text = labelName .. if on then ": [ LIGADO ]" else ": [ DESLIGADO ]"
	end
	refresh()

	track(btn.MouseButton1Click:Connect(function()
		setter(not getter())
		refresh()
		saveSettings()
	end))
end

local function createSlider(labelName: string, minVal: number, maxVal: number, stepVal: number, getter: () -> number, setter: (number) -> (), formatStr: string)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -6, 0, 38)
	frame.BackgroundTransparency = 1
	frame.Parent = mainScroll

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 14)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(200, 200, 200)
	label.TextSize = 8
	label.Font = Enum.Font.GothamBold
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = frame

	local function refreshLabel()
		local v = getter()
		if formatStr == "%%" then
			label.Text = string.format("%s: %d%%", labelName, v)
		else
			label.Text = string.format("%s: " .. formatStr, labelName, v)
		end
	end
	refreshLabel()

	local downBtn = Instance.new("TextButton")
	downBtn.Size = UDim2.new(0.5, -3, 0, 20)
	downBtn.Position = UDim2.new(0, 0, 0, 16)
	downBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
	downBtn.Text = "◄ MENOS"
	downBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	downBtn.TextSize = 8
	downBtn.Font = Enum.Font.GothamBold
	downBtn.Parent = frame
	Instance.new("UICorner", downBtn).CornerRadius = UDim.new(0, 4)

	local upBtn = Instance.new("TextButton")
	upBtn.Size = UDim2.new(0.5, -3, 0, 20)
	upBtn.Position = UDim2.new(0.5, 3, 0, 16)
	upBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
	upBtn.Text = "MAIS ►"
	upBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	upBtn.TextSize = 8
	upBtn.Font = Enum.Font.GothamBold
	upBtn.Parent = frame
	Instance.new("UICorner", upBtn).CornerRadius = UDim.new(0, 4)

	track(downBtn.MouseButton1Click:Connect(function()
		setter(math.clamp(getter() - stepVal, minVal, maxVal))
		refreshLabel()
		saveSettings()
	end))

	track(upBtn.MouseButton1Click:Connect(function()
		setter(math.clamp(getter() + stepVal, minVal, maxVal))
		refreshLabel()
		saveSettings()
	end))
end

createSwitch("AIMBOT", function() return combatSettings.aimbotEnabled end, function(v) combatSettings.aimbotEnabled = v end)
createSwitch("TEAM CHECK", function() return combatSettings.teamCheck end, function(v) combatSettings.teamCheck = v end)
createSwitch("WALL CHECK", function() return combatSettings.wallCheck end, function(v) combatSettings.wallCheck = v end)

local toggleFocusBtn = Instance.new("TextButton")
toggleFocusBtn.Size = UDim2.new(1, -6, 0, 24)
toggleFocusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleFocusBtn.TextSize = 9
toggleFocusBtn.Font = Enum.Font.GothamBold
toggleFocusBtn.Parent = mainScroll
Instance.new("UICorner", toggleFocusBtn).CornerRadius = UDim.new(0, 5)

local function refreshFocusButton()
	if combatSettings.aimMode == 1 then
		toggleFocusBtn.BackgroundColor3 = Color3.fromRGB(30, 100, 200)
		toggleFocusBtn.Text = string.format("FOCO: HP CRÍTICO (1-%d%%)", combatSettings.criticalHpPercent)
	elseif combatSettings.aimMode == 2 then
		toggleFocusBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 30)
		toggleFocusBtn.Text = "FOCO: DISTÂNCIA"
	elseif combatSettings.aimMode == 3 then
		toggleFocusBtn.BackgroundColor3 = Color3.fromRGB(100, 30, 200)
		toggleFocusBtn.Text = "FOCO: NORMAL"
	else
		toggleFocusBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
		toggleFocusBtn.Text = "FOCO: SÓ LISTA NEGRA"
	end
end
refreshFocusButton()

track(toggleFocusBtn.MouseButton1Click:Connect(function()
	combatSettings.aimMode = if combatSettings.aimMode >= 4 then 1 else (combatSettings.aimMode + 1)
	refreshFocusButton()
	saveSettings()
end))

createSlider("RAIO DO FOV", 50, 600, 25, function() return combatSettings.fovRadius end, function(v) combatSettings.fovRadius = v end, "%.0f px")
createSlider("SUAVIDADE (AIM)", 0.05, 1.00, 0.05, function() return combatSettings.smoothness end, function(v) combatSettings.smoothness = v end, "%.2f")
createSlider("DISTÂNCIA MÁXIMA", 200, 2500, 100, function() return combatSettings.maxDistance end, function(v) combatSettings.maxDistance = v end, "%.0f")
createSlider("TAMANHO CAIXA ESP", 16, 80, 4, function() return combatSettings.espBoxSize end, function(v) combatSettings.espBoxSize = v end, "%.0f px")
createSlider("VIDA CRÍTICA (%)", 1, 20, 1, function() return combatSettings.criticalHpPercent end, function(v)
	combatSettings.criticalHpPercent = v
	refreshFocusButton()
end, "%%")

createSwitch("CÍRCULO FOV NA TELA", function() return combatSettings.showFovCircle end, function(v) combatSettings.showFovCircle = v end)
createSwitch("ESP NOTIFICAÇÃO (AO OLHAR)", function() return combatSettings.showTargetInfo end, function(v) combatSettings.showTargetInfo = v end)

local blackWindow = Instance.new("Frame")
blackWindow.Size = UDim2.fromOffset(240, 200)
blackWindow.Position = UDim2.new(0.05, 0, 0.56, 0)
blackWindow.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
blackWindow.Active = true
blackWindow.Draggable = true
blackWindow.Parent = screenGui

local blackStroke = Instance.new("UIStroke")
blackStroke.Color = Color3.fromRGB(220, 50, 50)
blackStroke.Thickness = 2
blackStroke.Parent = blackWindow
Instance.new("UICorner", blackWindow).CornerRadius = UDim.new(0, 10)

local blackTitle = Instance.new("TextLabel")
blackTitle.Size = UDim2.new(1, -30, 0, 26)
blackTitle.Position = UDim2.new(0, 8, 0, 0)
blackTitle.BackgroundTransparency = 1
blackTitle.Text = "LISTA NEGRA (ALVOS)"
blackTitle.TextColor3 = Color3.fromRGB(255, 100, 100)
blackTitle.TextSize = 10
blackTitle.Font = Enum.Font.GothamBold
blackTitle.TextXAlignment = Enum.TextXAlignment.Left
blackTitle.Parent = blackWindow

local blackMinBtn = Instance.new("TextButton")
blackMinBtn.Size = UDim2.fromOffset(20, 20)
blackMinBtn.Position = UDim2.new(1, -26, 0, 3)
blackMinBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
blackMinBtn.Text = "-"
blackMinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
blackMinBtn.TextSize = 10
blackMinBtn.Font = Enum.Font.GothamBold
blackMinBtn.Parent = blackWindow
Instance.new("UICorner", blackMinBtn).CornerRadius = UDim.new(0, 4)

local playersScroll = Instance.new("ScrollingFrame")
playersScroll.Size = UDim2.new(1, -10, 1, -32)
playersScroll.Position = UDim2.new(0, 5, 0, 28)
playersScroll.BackgroundTransparency = 1
playersScroll.BorderSizePixel = 0
playersScroll.ScrollBarThickness = 2
playersScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
playersScroll.Parent = blackWindow

local blListLayout = Instance.new("UIListLayout")
blListLayout.SortOrder = Enum.SortOrder.LayoutOrder
blListLayout.Padding = UDim.new(0, 4)
blListLayout.Parent = playersScroll

local blackMinimized = false
track(blackMinBtn.MouseButton1Click:Connect(function()
	blackMinimized = not blackMinimized
	blackWindow.Size = if blackMinimized then UDim2.fromOffset(240, 30) else UDim2.fromOffset(240, 200)
	playersScroll.Visible = not blackMinimized
	blackMinBtn.Text = if blackMinimized then "+" else "-"
end))

local function updatePlayerUIList()
	for _, child in ipairs(playersScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local count = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then
			count += 1
			local pBtn = Instance.new("TextButton")
			pBtn.Size = UDim2.new(1, -4, 0, 22)
			pBtn.TextSize = 9
			pBtn.Font = Enum.Font.Gotham
			pBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

			local marked = isBlacklisted(p.Name)
			pBtn.BackgroundColor3 = if marked then Color3.fromRGB(180, 30, 30) else Color3.fromRGB(35, 35, 35)
			pBtn.Text = if marked then ("[MARCADO] " .. p.Name) else p.Name

			track(pBtn.MouseButton1Click:Connect(function()
				toggleBlacklist(p.Name)
				updatePlayerUIList()
			end))

			pBtn.Parent = playersScroll
		end
	end
	playersScroll.CanvasSize = UDim2.new(0, 0, 0, count * 26)
end

track(Players.PlayerAdded:Connect(updatePlayerUIList))
track(Players.PlayerRemoving:Connect(updatePlayerUIList))
updatePlayerUIList()

local notifyCard = Instance.new("Frame")
notifyCard.Size = UDim2.fromOffset(220, 68)
notifyCard.Position = UDim2.new(0.5, -110, 0.08, 0)
notifyCard.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
notifyCard.Visible = false
notifyCard.Parent = screenGui

local notifyStroke = Instance.new("UIStroke")
notifyStroke.Color = Color3.fromRGB(255, 30, 30)
notifyStroke.Thickness = 2
notifyStroke.Parent = notifyCard
Instance.new("UICorner", notifyCard).CornerRadius = UDim.new(0, 6)

local targetNameLabel = Instance.new("TextLabel")
targetNameLabel.Size = UDim2.new(1, -10, 0, 18)
targetNameLabel.Position = UDim2.new(0, 5, 0, 3)
targetNameLabel.BackgroundTransparency = 1
targetNameLabel.Text = "NOME DO ALVO"
targetNameLabel.TextColor3 = Color3.fromRGB(255, 30, 30)
targetNameLabel.TextSize = 10
targetNameLabel.Font = Enum.Font.GothamBold
targetNameLabel.TextXAlignment = Enum.TextXAlignment.Left
targetNameLabel.Parent = notifyCard

local targetDetailsLabel = Instance.new("TextLabel")
targetDetailsLabel.Size = UDim2.new(1, -10, 0, 18)
targetDetailsLabel.Position = UDim2.new(0, 5, 0, 20)
targetDetailsLabel.BackgroundTransparency = 1
targetDetailsLabel.Text = "HP: 100/100 (100%) | -- HITS | SORTE: --"
targetDetailsLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
targetDetailsLabel.TextSize = 9
targetDetailsLabel.Font = Enum.Font.GothamBold
targetDetailsLabel.TextXAlignment = Enum.TextXAlignment.Left
targetDetailsLabel.Parent = notifyCard

local hotbarTextLabel = Instance.new("TextLabel")
hotbarTextLabel.Size = UDim2.new(1, -10, 0, 22)
hotbarTextLabel.Position = UDim2.new(0, 5, 0, 40)
hotbarTextLabel.BackgroundTransparency = 1
hotbarTextLabel.Text = "ITENS: [NENHUM]"
hotbarTextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
hotbarTextLabel.TextSize = 10
hotbarTextLabel.Font = Enum.Font.GothamBold
hotbarTextLabel.TextXAlignment = Enum.TextXAlignment.Left
hotbarTextLabel.Parent = notifyCard

local fovCircle = makeDrawing("Circle")
if fovCircle then
	fovCircle.Visible = false
	fovCircle.Thickness = 1.5
	fovCircle.NumSides = 64
	fovCircle.Filled = false
	fovCircle.Color = Color3.fromRGB(180, 50, 255)
end

local espCache: { [Player]: any } = {}
local enemyLastHealth: { [Player]: number } = {}
local enemyDetectedDamage: { [Player]: number } = {}
local lastPositions: { [Player]: Vector3 } = {}

local function createBoxObject(): any
	local box = makeDrawing("Square")
	if box then
		box.Visible = false
		box.Thickness = 2
		box.Filled = false
		box.Color = Color3.fromRGB(0, 255, 0)
		box.Size = Vector2.new(24, 48)
		box.Position = Vector2.new(0, 0)
	end
	return box
end

local function hideBox(box: any)
	if box then
		pcall(function()
			box.Visible = false
		end)
	end
end

local function applyFixedBox(box: any, centerX: number, centerY: number, color: Color3)
	if not box then
		return
	end
	local fixedWidth = math.max(12, combatSettings.espBoxSize * 0.75)
	local fixedHeight = math.max(20, combatSettings.espBoxSize * 1.5)
	pcall(function()
		box.Color = color
		box.Size = Vector2.new(fixedWidth, fixedHeight)
		box.Position = Vector2.new(centerX - fixedWidth * 0.5, centerY - fixedHeight * 0.5)
		box.Visible = true
	end)
end

local function isSameTeam(otherPlayer: Player): boolean
	if not combatSettings.teamCheck then
		return false
	end
	return localPlayer.Team ~= nil and otherPlayer.Team ~= nil and localPlayer.Team == otherPlayer.Team
end

for _, p in ipairs(Players:GetPlayers()) do
	if p ~= localPlayer then
		espCache[p] = createBoxObject()
	end
end

track(Players.PlayerAdded:Connect(function(p: Player)
	if p ~= localPlayer and not espCache[p] then
		espCache[p] = createBoxObject()
	end
end))

track(Players.PlayerRemoving:Connect(function(p: Player)
	if espCache[p] then
		removeDrawing(espCache[p])
		espCache[p] = nil
	end
	enemyLastHealth[p] = nil
	enemyDetectedDamage[p] = nil
	lastPositions[p] = nil
end))

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function isVisible(targetPart: BasePart): boolean
	local cam = Workspace.CurrentCamera
	local myChar = localPlayer.Character
	if not cam or not myChar or not myChar:FindFirstChild("Head") then
		return true
	end
	local filter: { Instance } = { myChar }
	if targetPart.Parent then
		table.insert(filter, targetPart.Parent)
	end
	rayParams.FilterDescendantsInstances = filter
	local origin = cam.CFrame.Position
	local direction = targetPart.Position - origin
	return Workspace:Raycast(origin, direction, rayParams) == nil
end

local function getHotbarItems(pChar: Model): string
	local items: { string } = {}
	for _, item in ipairs(pChar:GetChildren()) do
		if item:IsA("Tool") then
			table.insert(items, item.Name)
		end
	end
	local p = Players:GetPlayerFromCharacter(pChar)
	local backpack = p and p:FindFirstChild("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") then
				table.insert(items, item.Name)
			end
		end
	end
	return if #items > 0 then table.concat(items, ", ") else "NENHUM"
end

local function getPlayerLuckText(p: Player): string
	for _, folderName in ipairs({ "leaderstats", "PlayerStats" }) do
		local folder = p:FindFirstChild(folderName)
		if folder then
			for _, stat in ipairs(folder:GetChildren()) do
				local lowerStat = string.lower(stat.Name)
				if string.find(lowerStat, "sorte", 1, true) or string.find(lowerStat, "luck", 1, true) then
					local val = (stat :: any).Value
					if val ~= nil then
						return tostring(val) .. "%"
					end
				end
			end
		end
	end
	return "--"
end

local function getAimPart(char: Model): BasePart?
	local head = char:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return char:FindFirstChildWhichIsA("BasePart")
end

local currentAimTargetPos: Vector3? = nil

local function applyAimbotCamera(cam: Camera, targetPos: Vector3, dt: number)
	local camPos = cam.CFrame.Position
	local lookDir = targetPos - camPos
	if lookDir.Magnitude < 0.001 then
		return
	end
	local desiredCFrame = CFrame.lookAt(camPos, targetPos, Vector3.yAxis)
	local alpha = math.clamp(combatSettings.smoothness * math.clamp(dt * 60, 0.25, 2.5), 0.05, 1.0)
	cam.CFrame = cam.CFrame:Lerp(desiredCFrame, alpha)
end

local bindName = "CorraOuMorraAimbotCamLock_" .. tostring(localPlayer.UserId)
pcall(function()
	RunService:UnbindFromRenderStep(bindName)
end)
pcall(function()
	RunService:BindToRenderStep(bindName, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		if not active or not combatSettings.aimbotEnabled or not currentAimTargetPos then
			return
		end
		local cam = Workspace.CurrentCamera
		if cam then
			applyAimbotCamera(cam, currentAimTargetPos, dt)
		end
	end)
end)

local fpsAccum = 0
local fpsFrames = 0

track(RunService.RenderStepped:Connect(function(dt: number)
	if not active then
		currentAimTargetPos = nil
		return
	end
	camera = Workspace.CurrentCamera
	local cam = camera
	if not cam then
		currentAimTargetPos = nil
		return
	end

	local safeDt = math.max(dt, 0.001)
	fpsFrames += 1
	fpsAccum += safeDt
	if fpsAccum >= 1 then
		fpsLabel.Text = "FPS: " .. tostring(math.floor(fpsFrames / fpsAccum))
		fpsFrames = 0
		fpsAccum = 0
	end

	local viewport = cam.ViewportSize
	local screenCenter = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)

	if fovCircle then
		pcall(function()
			if combatSettings.aimbotEnabled and combatSettings.showFovCircle then
				fovCircle.Position = screenCenter
				fovCircle.Radius = combatSettings.fovRadius
				fovCircle.Visible = true
			else
				fovCircle.Visible = false
			end
		end)
	end

	local nowClock = os.clock()
	local focusedTarget: FocusedTargetData? = nil
	local closestToCenterForNotify = math.huge
	local critThreshold = math.clamp(combatSettings.criticalHpPercent, 1, 20) / 100

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then
			if not espCache[p] then
				espCache[p] = createBoxObject()
			end
			local box = espCache[p]
			local char = p.Character
			local rootPart = char and char:FindFirstChild("HumanoidRootPart")
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			local anchorPart = if char then getAimPart(char) else nil

			if char
				and rootPart and rootPart:IsA("BasePart")
				and anchorPart
				and humanoid and humanoid.Health > 0
			then
				if not isSameTeam(p) then
					local currentHp = humanoid.Health
					local maxHp = math.max(humanoid.MaxHealth, 1)
					local hpPercent = math.clamp(currentHp / maxHp, 0, 1)
					local distance = (rootPart.Position - cam.CFrame.Position).Magnitude
					local vector, onScreen = cam:WorldToViewportPoint(rootPart.Position)

					if distance > combatSettings.maxDistance or not onScreen or vector.Z <= 0 then
						hideBox(box)
					else
						local blacklisted = isBlacklisted(p.Name)
						local prevHp = enemyLastHealth[p] or currentHp
						local healthDiff = prevHp - currentHp
						if healthDiff > 0 and healthDiff <= 200 then
							enemyDetectedDamage[p] = healthDiff
						end
						enemyLastHealth[p] = currentHp

						local effectiveDamage = enemyDetectedDamage[p] or 15
						if effectiveDamage <= 0 then
							effectiveDamage = 15
						end
						local hitsNeeded = math.ceil(currentHp / effectiveDamage)

						local espColor = Color3.fromRGB(0, 255, 0)
						if blacklisted then
							espColor = Color3.fromRGB(255, 30, 30)
						elseif hpPercent <= critThreshold then
							local flash = math.floor(nowClock * 6) % 2 == 0
							espColor = if flash then Color3.fromRGB(255, 255, 0) else Color3.fromRGB(0, 255, 0)
						end
						applyFixedBox(box, vector.X, vector.Y, espColor)

						local distToScreenCenter = (Vector2.new(vector.X, vector.Y) - screenCenter).Magnitude
						if distToScreenCenter < 110 and distToScreenCenter < closestToCenterForNotify then
							closestToCenterForNotify = distToScreenCenter
							focusedTarget = {
								playerObj = p,
								charObj = char,
								hum = humanoid,
								hp = currentHp,
								maxHp = maxHp,
								hpPct = hpPercent,
								hits = hitsNeeded,
							}
						end
					end
				else
					hideBox(box)
				end
			else
				hideBox(box)
				enemyLastHealth[p] = nil
				enemyDetectedDamage[p] = nil
			end
		end
	end

	if combatSettings.showTargetInfo and focusedTarget then
		local p = focusedTarget.playerObj
		targetNameLabel.Text = string.upper(p.DisplayName or p.Name)
		targetDetailsLabel.Text = string.format(
			"HP: %d/%d (%d%%) | %d HITS | SORTE: %s",
			math.floor(focusedTarget.hp),
			math.floor(focusedTarget.maxHp),
			math.floor(focusedTarget.hpPct * 100),
			focusedTarget.hits,
			getPlayerLuckText(p)
		)
		hotbarTextLabel.Text = "ITENS: [" .. string.upper(getHotbarItems(focusedTarget.charObj)) .. "]"
		notifyCard.Visible = true
	else
		notifyCard.Visible = false
	end

	if combatSettings.aimbotEnabled then
		local bestTargetPos: Vector3? = nil
		local bestMetric = math.huge

		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= localPlayer then
				local char = p.Character
				local rootPart = char and char:FindFirstChild("HumanoidRootPart")
				local aimPart = if char then getAimPart(char) else nil
				local humanoid = char and char:FindFirstChildOfClass("Humanoid")

				if char
					and rootPart and rootPart:IsA("BasePart")
					and aimPart
					and humanoid and humanoid.Health > 0
				then
					if not isSameTeam(p) then
						local distance = (rootPart.Position - cam.CFrame.Position).Magnitude
						local blacklisted = isBlacklisted(p.Name)
						local screenPos, onScreenAim = cam:WorldToViewportPoint(aimPart.Position)
						local distToCenter = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude

						if distance <= combatSettings.maxDistance
							and onScreenAim
							and screenPos.Z > 0
							and distToCenter <= combatSettings.fovRadius
						then
							local passesWall = not combatSettings.wallCheck or isVisible(aimPart)
							if passesWall then
								local currentHp = humanoid.Health
								local maxHp = math.max(humanoid.MaxHealth, 1)
								local hpPercent = math.clamp(currentHp / maxHp, 0, 1)

								local prevPos = lastPositions[p] or rootPart.Position
								local velocity = (rootPart.Position - prevPos) / math.clamp(safeDt, 0.01, 0.1)
								lastPositions[p] = rootPart.Position

								local predictedAimPos = aimPart.Position + (velocity * combatSettings.predictionStrength)
								local metric = math.huge
								local validTarget = true

								if combatSettings.aimMode == 4 then
									if blacklisted then
										metric = distToCenter
									else
										validTarget = false
									end
								elseif combatSettings.aimMode == 1 then
									if hpPercent <= critThreshold then
										metric = if blacklisted then (hpPercent - 1) else hpPercent
									else
										validTarget = false
									end
								elseif combatSettings.aimMode == 2 then
									metric = if blacklisted then (distToCenter - 1000) else distToCenter
								else
									metric = if blacklisted then 0 else distToCenter
								end

								if validTarget and metric < bestMetric then
									bestMetric = metric
									bestTargetPos = predictedAimPos
								end
							end
						end
					end
				else
					lastPositions[p] = nil
				end
			end
		end

		currentAimTargetPos = bestTargetPos
		if bestTargetPos then
			applyAimbotCamera(cam, bestTargetPos, safeDt)
		end
	else
		currentAimTargetPos = nil
	end
end))

print("[Corra ou Morra] Script pronto - Criador: @thalisson.ths | Escrito: ths")
