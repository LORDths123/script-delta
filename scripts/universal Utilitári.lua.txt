--!strict
-- ==========================================================
-- GRAVEL.CC | ULTIMATE UNIVERSAL EDITION [LORDTHS EDITION - V58.02]
-- ==========================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera: Camera? = Workspace.CurrentCamera

type RGBTuple = { number }

type SettingsTable = {
	aimbotEnabled: boolean,
	smartAssistEnabled: boolean,
	aimbotTeamCheck: boolean,
	wallCheck: boolean,
	showFovCircle: boolean,
	targetPart: string,
	smoothness: number,
	fov: number,
	prediction: boolean,
	dynamicFov: boolean,
	dynBaseSize: number,
	dynSizeClose: number,
	dynSizeFar: number,
	dynMaxDist: number,
	dynOffsetX: number,
	dynOffsetY: number,
	dynamicAimEnabled: boolean,
	dynamicAimFov: number,
	showDynamicAimFov: boolean,
	dynAimCloseSmooth: number,
	dynAimMediumSmooth: number,
	dynAimFarSmooth: number,
	pulseAlertEnabled: boolean,
	targetHudEnabled: boolean,
	antiRecoilEnabled: boolean,
	independentEspAim: boolean,
	showEspAimFovCircle: boolean,
	espAimFov: number,
	triggerbotEnabled: boolean,
	hitboxExpander: boolean,
	hitboxSize: number,
	espEnabled: boolean,
	espTeamCheck: boolean,
	espEnemies: boolean,
	espAllies: boolean,
	espHealthBar: boolean,
	espNameTag: boolean,
	espDistance: boolean,
	partHeadEnabled: boolean,
	partTorsoEnabled: boolean,
	partArmsEnabled: boolean,
	partLegsEnabled: boolean,
	espHandItemEnabled: boolean,
	radarAdvancedEnabled: boolean,
	radarEspProximityEnabled: boolean,
	radarProximityRange: number,
	radarLoSAlert: boolean,
	lootEspEnabled: boolean,
	lootMaxDistance: number,
	lootBoxEnabled: boolean,
	lootLineEnabled: boolean,
	lootNameEnabled: boolean,
	crosshairEnabled: boolean,
	fullbright: boolean,
	customFovValue: number,
	thirdPerson: boolean,
	bhop: boolean,
	wallHackEnabled: boolean,
	noclipEnabled: boolean,
	universalCrosshairDot: boolean,
	lockedTargetName: string,
	fontSize: number,
	colors: { [string]: RGBTuple },
}

type EspDrawingSet = {
	box: any,
	barBg: any,
	barFill: any,
	nameTag: any,
	handBox: any,
	handText: any,
	partHead: any,
	partTorso: any,
	partLeftArm: any,
	partRightArm: any,
	partLeftLeg: any,
	partRightLeg: any,
	radarBlip: Frame,
}

type LootDrawingSet = {
	box: any,
	line: any,
	text: any,
}

local targetGuiParent: Instance = player:WaitForChild("PlayerGui")
do
	local okCore, coreRes = pcall(function(): Instance
		local fn = (type((getgenv :: any) and getgenv().gethui) == "function" and getgenv().gethui)
			or (type((getfenv() :: any).gethui) == "function" and (getfenv() :: any).gethui)
			or nil
		return if fn then fn() else CoreGui
	end)
	if okCore and typeof(coreRes) == "Instance" then
		targetGuiParent = coreRes
	end
end

local settings: SettingsTable = {
	aimbotEnabled = false,
	smartAssistEnabled = false,
	aimbotTeamCheck = true,
	wallCheck = false,
	showFovCircle = true,
	targetPart = "Head",
	smoothness = 4.0,
	fov = 200,
	prediction = true,

	dynamicFov = false,
	dynBaseSize = 120,
	dynSizeClose = 200,
	dynSizeFar = 30,
	dynMaxDist = 120,
	dynOffsetX = 0,
	dynOffsetY = 0,

	dynamicAimEnabled = false,
	dynamicAimFov = 150,
	showDynamicAimFov = true,
	dynAimCloseSmooth = 1.2,
	dynAimMediumSmooth = 4.0,
	dynAimFarSmooth = 12.0,

	pulseAlertEnabled = false,

	targetHudEnabled = true,
	antiRecoilEnabled = false,

	independentEspAim = false,
	showEspAimFovCircle = true,
	espAimFov = 150,

	triggerbotEnabled = false,
	hitboxExpander = false,
	hitboxSize = 6.0,

	espEnabled = false,
	espTeamCheck = true,
	espEnemies = true,
	espAllies = false,
	espHealthBar = true,
	espNameTag = true,
	espDistance = true,

	partHeadEnabled = false,
	partTorsoEnabled = false,
	partArmsEnabled = false,
	partLegsEnabled = false,

	espHandItemEnabled = false,

	radarAdvancedEnabled = false,
	radarEspProximityEnabled = true,
	radarProximityRange = 200,
	radarLoSAlert = true,

	lootEspEnabled = false,
	lootMaxDistance = 100,
	lootBoxEnabled = true,
	lootLineEnabled = true,
	lootNameEnabled = true,

	crosshairEnabled = false,
	fullbright = false,
	customFovValue = 70,
	thirdPerson = false,
	bhop = false,

	wallHackEnabled = false,
	noclipEnabled = false,
	universalCrosshairDot = true,

	lockedTargetName = "",
	fontSize = 11,

	colors = {
		enemy = { 255, 50, 50 },
		ally = { 50, 150, 255 },
		bodyParts = { 255, 50, 50 },
		espHand = { 255, 220, 50 },
		espAim = { 180, 50, 255 },
		fovCircle = { 240, 240, 240 },
		dynAimFovCircle = { 255, 220, 50 },
		espAimFovCircle = { 180, 50, 255 },
		radarBlip = { 255, 50, 50 },
		radarBoxOverride = { 255, 140, 0 },
		loot = { 255, 220, 50 },
		crosshair = { 240, 240, 240 },
	},
}

local configFileName = "GravelHub_LordthsConfigV58.json"
local connections: { RBXScriptConnection } = {}
local scriptActive = true
local defaultBrightness = Lighting.Brightness
local defaultMinZoom = player.CameraMinZoomDistance
local defaultMaxZoom = player.CameraMaxZoomDistance

local function trackConn(conn: RBXScriptConnection): RBXScriptConnection
	table.insert(connections, conn)
	return conn
end

local function getRGB(colorTable: RGBTuple?): Color3
	if type(colorTable) ~= "table" then
		return Color3.fromRGB(240, 240, 240)
	end
	local r = tonumber(colorTable[1]) or 240
	local g = tonumber(colorTable[2]) or 240
	local b = tonumber(colorTable[3]) or 240
	return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
end

local function safeDrawing(kind: string): any
	local fn = (type((getfenv() :: any).Drawing) == "table" and (getfenv() :: any).Drawing.new)
		or (type((getgenv :: any) and getgenv().Drawing) == "table" and getgenv().Drawing.new)
		or nil
	if type(fn) ~= "function" then
		return nil
	end
	local ok, obj = pcall(fn, kind)
	if ok and obj then
		return obj
	end
	return nil
end

local function destroyDrawing(obj: any)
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

local function saveConfig()
	pcall(function()
		local writeFn = (type((getfenv() :: any).writefile) == "function" and (getfenv() :: any).writefile)
			or (type((getgenv :: any) and getgenv().writefile) == "function" and getgenv().writefile)
			or nil
		if type(writeFn) == "function" then
			writeFn(configFileName, HttpService:JSONEncode(settings))
		end
	end)
end

local function loadConfig()
	pcall(function()
		local env = (type((getgenv :: any) and getgenv().getgenv) == "function" and getgenv()) or (getfenv() :: any)
		local readFn = env.readfile
		local isFileFn = env.isfile
		if type(readFn) == "function" and type(isFileFn) == "function" and isFileFn(configFileName) then
			local content = readFn(configFileName)
			local data = HttpService:JSONDecode(content)
			if type(data) == "table" then
				for k, v in pairs(data) do
					if k == "colors" and type(v) == "table" then
						for ck, cv in pairs(v) do
							if settings.colors[ck] ~= nil and type(cv) == "table" then
								settings.colors[ck] = cv
							end
						end
					elseif (settings :: any)[k] ~= nil then
						(settings :: any)[k] = v
					end
				end
			end
		end
	end)
end

loadConfig()

local function create<T>(class: string, props: { [string]: any }, parent: Instance?): T
	local obj = Instance.new(class)
	for key, value in pairs(props) do
		pcall(function()
			(obj :: any)[key] = value
		end)
	end
	if parent then
		obj.Parent = parent
	end
	return obj :: any
end

local oldGui = targetGuiParent:FindFirstChild("GravelMasterLordthsEditionV58")
if oldGui then
	pcall(function()
		oldGui:Destroy()
	end)
end

local gui = create("ScreenGui", {
	Name = "GravelMasterLordthsEditionV58",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
}, targetGuiParent) :: ScreenGui

local main = create("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(580, 420),
	Position = UDim2.new(0.5, -290, 0.5, -210),
	BackgroundColor3 = Color3.fromRGB(10, 10, 10),
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 10,
}, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(0, 8) }, main)
create("UIStroke", { Color = Color3.fromRGB(45, 45, 45), Thickness = 1.2 }, main)

local infoPopup = create("Frame", {
	Name = "InfoPopup",
	Size = UDim2.fromOffset(280, 130),
	Position = UDim2.new(0.5, -140, 0.5, -65),
	BackgroundColor3 = Color3.fromRGB(12, 12, 12),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 50000,
}, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(0, 8) }, infoPopup)
create("UIStroke", { Color = Color3.fromRGB(180, 50, 255), Thickness = 1.5 }, infoPopup)

local infoTitleLabel = create("TextLabel", {
	Size = UDim2.new(1, -40, 0, 28),
	Position = UDim2.fromOffset(12, 6),
	BackgroundTransparency = 1,
	Text = "INFORMACAO DA FUNCAO",
	TextColor3 = Color3.fromRGB(240, 240, 240),
	TextSize = 12,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 50001,
}, infoPopup) :: TextLabel

local infoCloseBtn = create("TextButton", {
	Size = UDim2.fromOffset(24, 24),
	Position = UDim2.new(1, -30, 0, 8),
	BackgroundColor3 = Color3.fromRGB(180, 50, 50),
	BackgroundTransparency = 0.2,
	Text = "X",
	TextColor3 = Color3.fromRGB(240, 240, 240),
	TextSize = 10,
	Font = Enum.Font.GothamBold,
	ZIndex = 50002,
}, infoPopup) :: TextButton
create("UICorner", { CornerRadius = UDim.new(0, 5) }, infoCloseBtn)
create("UIStroke", { Color = Color3.fromRGB(220, 80, 80), Thickness = 1 }, infoPopup)

local infoDescLabel = create("TextLabel", {
	Size = UDim2.new(1, -24, 1, -45),
	Position = UDim2.fromOffset(12, 36),
	BackgroundTransparency = 1,
	Text = "Descricao detalhada da funcao aparecera aqui.",
	TextColor3 = Color3.fromRGB(200, 200, 200),
	TextSize = 11,
	Font = Enum.Font.GothamMedium,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = true,
	ZIndex = 50001,
}, infoPopup) :: TextLabel

trackConn(infoCloseBtn.MouseButton1Click:Connect(function()
	infoPopup.Visible = false
end))

local function showInfoPopup(title: string, description: string)
	infoTitleLabel.Text = "INFO: " .. string.upper(title)
	infoDescLabel.Text = description
	infoPopup.Visible = true
end

local loadingScreen = create("Frame", {
	Size = UDim2.fromOffset(380, 190),
	Position = UDim2.new(0.5, -190, 0.5, -95),
	BackgroundColor3 = Color3.fromRGB(10, 10, 10),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	ZIndex = 60000,
}, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(0, 8) }, loadingScreen)
create("UIStroke", { Color = Color3.fromRGB(50, 50, 50), Thickness = 1.2 }, loadingScreen)

create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 30),
	Position = UDim2.fromOffset(0, 30),
	BackgroundTransparency = 1,
	Text = "GRAVEL.CC // ULTIMATE",
	TextColor3 = Color3.fromRGB(240, 240, 240),
	TextSize = 15,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 60001,
}, loadingScreen)

create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 20),
	Position = UDim2.fromOffset(0, 60),
	BackgroundTransparency = 1,
	Text = "Carregando Lordths Edition V58.02...",
	TextColor3 = Color3.fromRGB(130, 130, 130),
	TextSize = 11,
	Font = Enum.Font.GothamMedium,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 60001,
}, loadingScreen)

local loadBarBg = create("Frame", {
	Size = UDim2.fromOffset(320, 6),
	Position = UDim2.new(0.5, -160, 0, 115),
	BackgroundColor3 = Color3.fromRGB(25, 25, 25),
	BorderSizePixel = 0,
	ZIndex = 60001,
}, loadingScreen) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, loadBarBg)

local loadBarFill = create("Frame", {
	Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = Color3.fromRGB(240, 240, 240),
	BorderSizePixel = 0,
	ZIndex = 60002,
}, loadBarBg) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, loadBarFill)

local menuVisible = true
local function toggleMenu()
	menuVisible = not menuVisible
	main.Visible = menuVisible
	if not menuVisible then
		infoPopup.Visible = false
	end
end

task.spawn(function()
	pcall(function()
		TweenService:Create(loadBarFill, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = UDim2.new(0.55, 0, 1, 0) }):Play()
		task.wait(0.25)
		if not scriptActive then
			return
		end
		TweenService:Create(loadBarFill, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = UDim2.new(1, 0, 1, 0) }):Play()
		task.wait(0.25)
	end)
	if not scriptActive then
		return
	end
	if loadingScreen and loadingScreen.Parent then
		loadingScreen:Destroy()
	end
	menuVisible = true
	main.Visible = true
end)

local hudContainer = create("Frame", {
	Size = UDim2.fromOffset(230, 64),
	Position = UDim2.new(0, 15, 0, 15),
	BackgroundTransparency = 1,
	ZIndex = 30,
}, gui) :: Frame

local watermark = create("Frame", {
	Size = UDim2.fromOffset(230, 28),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundColor3 = Color3.fromRGB(12, 12, 12),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ZIndex = 31,
}, hudContainer) :: Frame
create("UICorner", { CornerRadius = UDim.new(0, 6) }, watermark)
create("UIStroke", { Color = Color3.fromRGB(50, 50, 50), Thickness = 1 }, watermark)

local watermarkLabel = create("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "gravel.cc (LORDths) | fps: -- | ms: --",
	TextColor3 = Color3.fromRGB(220, 220, 220),
	TextSize = 10,
	Font = Enum.Font.GothamBold,
	ZIndex = 32,
}, watermark) :: TextLabel

local notificationPill = create("Frame", {
	Size = UDim2.fromOffset(230, 0),
	Position = UDim2.new(0, 0, 0, 32),
	BackgroundColor3 = Color3.fromRGB(15, 15, 15),
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 29,
}, hudContainer) :: Frame
create("UICorner", { CornerRadius = UDim.new(0, 6) }, notificationPill)
local notifStroke = create("UIStroke", { Color = Color3.fromRGB(50, 255, 100), Thickness = 1.2 }, notificationPill) :: UIStroke

local notifTextLabel = create("TextLabel", {
	Size = UDim2.new(1, -12, 1, 0),
	Position = UDim2.fromOffset(6, 0),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.fromRGB(240, 240, 240),
	TextSize = 10,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = true,
	ZIndex = 30,
}, notificationPill) :: TextLabel

local activeNotifTween: Tween? = nil
local function notify(text: string, alertType: string)
	if not scriptActive then
		return
	end
	pcall(function()
		if activeNotifTween then
			activeNotifTween:Cancel()
		end
	end)

	local strokeColor = Color3.fromRGB(50, 255, 100)
	if alertType == "amarelo" then
		strokeColor = Color3.fromRGB(255, 220, 50)
	elseif alertType == "vermelho" then
		strokeColor = Color3.fromRGB(255, 50, 50)
	end

	notifStroke.Color = strokeColor
	notifTextLabel.Text = text

	local openTween = TweenService:Create(notificationPill, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(230, 30) })
	openTween:Play()
	activeNotifTween = openTween

	task.delay(3.5, function()
		if scriptActive and notificationPill and notificationPill.Parent and notificationPill.AbsoluteSize.Y > 0 then
			local closeTween = TweenService:Create(notificationPill, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromOffset(230, 0) })
			closeTween:Play()
		end
	end)
end

local fpsFrames = 0
local fpsTime = 0
trackConn(RunService.RenderStepped:Connect(function(dt: number)
	if not scriptActive then
		return
	end
	fpsFrames += 1
	fpsTime += dt
	if fpsTime >= 0.5 then
		local currentFps = math.floor(fpsFrames / fpsTime)
		local currentPing = 0
		pcall(function()
			currentPing = math.floor(player:GetNetworkPing() * 1000)
		end)
		watermarkLabel.Text = string.format("gravel.cc (LORDths) | fps: %d | ms: %d", currentFps, currentPing)
		fpsFrames = 0
		fpsTime = 0
	end
end))

local floatingToggleBtn = create("TextButton", {
	Size = UDim2.fromOffset(45, 45),
	Position = UDim2.new(0, 15, 0, 90),
	BackgroundColor3 = Color3.fromRGB(12, 12, 12),
	BackgroundTransparency = 0.2,
	Text = "THS",
	TextColor3 = Color3.fromRGB(255, 50, 50),
	TextSize = 11,
	Font = Enum.Font.GothamBold,
	ZIndex = 40,
}, gui) :: TextButton
create("UICorner", { CornerRadius = UDim.new(1, 0) }, floatingToggleBtn)
create("UIStroke", { Color = Color3.fromRGB(180, 50, 255), Thickness = 1.5 }, floatingToggleBtn)

local btnDragging = false
local btnDragStart = Vector3.zero
local btnStartPos = UDim2.new()
local btnMoved = false

trackConn(floatingToggleBtn.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		btnDragging = true
		btnDragStart = input.Position
		btnStartPos = floatingToggleBtn.Position
		btnMoved = false
	end
end))

trackConn(UserInputService.InputChanged:Connect(function(input: InputObject)
	if btnDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - btnDragStart
		if delta.Magnitude > 5 then
			btnMoved = true
		end
		floatingToggleBtn.Position = UDim2.new(btnStartPos.X.Scale, btnStartPos.X.Offset + delta.X, btnStartPos.Y.Scale, btnStartPos.Y.Offset + delta.Y)
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		btnDragging = false
	end
end))

trackConn(floatingToggleBtn.MouseButton1Click:Connect(function()
	if not btnMoved then
		toggleMenu()
	end
end))

local top = create("Frame", {
	Size = UDim2.new(1, 0, 0, 35),
	BackgroundColor3 = Color3.fromRGB(15, 15, 15),
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
	ZIndex = 11,
}, main) :: Frame
create("UICorner", { CornerRadius = UDim.new(0, 8) }, top)
create("UIStroke", { Color = Color3.fromRGB(40, 40, 40), Thickness = 0.8 }, top)

create("TextLabel", {
	Size = UDim2.new(1, -90, 1, 0),
	Position = UDim2.fromOffset(15, 0),
	BackgroundTransparency = 1,
	Text = "GRAVEL.CC  //  LORDTHS EDITION",
	TextColor3 = Color3.fromRGB(240, 240, 240),
	TextSize = 11,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 12,
}, top)

local espDrawings: { [Player]: EspDrawingSet } = {}
local lootDrawings: { [Model]: LootDrawingSet } = {}
local espAimLineObj = safeDrawing("Line")

local function restoreEnvironmentOnExit()
	pcall(function()
		Lighting.Brightness = defaultBrightness
	end)
	pcall(function()
		player.CameraMinZoomDistance = defaultMinZoom
		player.CameraMaxZoomDistance = defaultMaxZoom
	end)
	pcall(function()
		if Workspace.CurrentCamera then
			Workspace.CurrentCamera.FieldOfView = 70
		end
	end)
	pcall(function()
		if settings.wallHackEnabled then
			for _, part in ipairs(Workspace:GetDescendants()) do
				if part:IsA("BasePart") and (not player.Character or not part:IsDescendantOf(player.Character)) then
					if part.Transparency == 0.6 then
						part.Transparency = 0
					end
				end
			end
		end
	end)
	destroyDrawing(espAimLineObj)
	espAimLineObj = nil

	for plr, cache in pairs(espDrawings) do
		destroyDrawing(cache.box)
		destroyDrawing(cache.barBg)
		destroyDrawing(cache.barFill)
		destroyDrawing(cache.nameTag)
		destroyDrawing(cache.handBox)
		destroyDrawing(cache.handText)
		destroyDrawing(cache.partHead)
		destroyDrawing(cache.partTorso)
		destroyDrawing(cache.partLeftArm)
		destroyDrawing(cache.partRightArm)
		destroyDrawing(cache.partLeftLeg)
		destroyDrawing(cache.partRightLeg)
		pcall(function()
			cache.radarBlip:Destroy()
		end)
		espDrawings[plr] = nil
	end

	for model, cache in pairs(lootDrawings) do
		destroyDrawing(cache.box)
		destroyDrawing(cache.line)
		destroyDrawing(cache.text)
		lootDrawings[model] = nil
	end
end

local close = create("TextButton", {
	Size = UDim2.fromOffset(22, 22),
	Position = UDim2.new(1, -28, 0, 6),
	BackgroundColor3 = Color3.fromRGB(20, 20, 20),
	BackgroundTransparency = 0.2,
	Text = "X",
	TextColor3 = Color3.fromRGB(240, 240, 240),
	TextSize = 9,
	Font = Enum.Font.GothamBold,
	ZIndex = 12,
}, top) :: TextButton
create("UICorner", { CornerRadius = UDim.new(0, 5) }, close)

trackConn(close.MouseButton1Click:Connect(function()
	if not scriptActive then
		return
	end
	scriptActive = false
	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(connections)
	restoreEnvironmentOnExit()
	pcall(function()
		gui:Destroy()
	end)
end))

local dragging = false
local dragStart = Vector3.zero
local startPosition = UDim2.new()

trackConn(top.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = main.Position
	end
end))

trackConn(UserInputService.InputChanged:Connect(function(input: InputObject)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end))

local tabScroll = create("ScrollingFrame", {
	Size = UDim2.new(1, -20, 0, 36),
	Position = UDim2.fromOffset(10, 40),
	BackgroundTransparency = 1,
	CanvasSize = UDim2.new(0, 700, 0, 0),
	ScrollBarThickness = 2,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ZIndex = 11,
}, main) :: ScrollingFrame

local tabLayout = Instance.new("UIListLayout")
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabScroll

local pagesContainer = create("Frame", {
	Position = UDim2.fromOffset(8, 82),
	Size = UDim2.new(1, -16, 1, -90),
	BackgroundTransparency = 1,
	ZIndex = 11,
}, main) :: Frame

local pages: { [string]: ScrollingFrame } = {}
local tabButtons: { [string]: TextButton } = {}

local function createPage(name: string): ScrollingFrame
	local page = create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		CanvasSize = UDim2.new(0, 0, 0, 1500),
		ScrollBarThickness = 2,
		ZIndex = 11,
	}, pagesContainer) :: ScrollingFrame
	pages[name] = page
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = page
	return page
end

local pageCombat = createPage("Combate")
local pageVisuals = createPage("Visuals ESP")
local pageRadarWorld = createPage("Radar & Mundo")
local pageColors = createPage("Cores Globais")
local pageTools = createPage("Ferramentas")

local function switchPage(targetName: string)
	for pName, pObj in pairs(pages) do
		pObj.Visible = (pName == targetName)
	end
	for name, btn in pairs(tabButtons) do
		if name == targetName then
			btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
			btn.TextColor3 = Color3.fromRGB(240, 240, 240)
		else
			btn.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
			btn.TextColor3 = Color3.fromRGB(160, 160, 160)
		end
	end
end

local function createTabButton(text: string, targetPage: string)
	local btn = create("TextButton", {
		Size = UDim2.fromOffset(110, 30),
		BackgroundColor3 = Color3.fromRGB(8, 8, 8),
		Text = text,
		TextColor3 = Color3.fromRGB(160, 160, 160),
		TextSize = 10,
		Font = Enum.Font.GothamBold,
		ZIndex = 12,
	}, tabScroll) :: TextButton
	create("UICorner", { CornerRadius = UDim.new(0, 5) }, btn)
	create("UIStroke", { Color = Color3.fromRGB(35, 35, 35), Thickness = 1 }, btn)
	tabButtons[targetPage] = btn
	trackConn(btn.MouseButton1Click:Connect(function()
		switchPage(targetPage)
	end))
end

createTabButton("Combate", "Combate")
createTabButton("Visuals ESP", "Visuals ESP")
createTabButton("Radar & Mundo", "Radar & Mundo")
createTabButton("Cores Globais", "Cores Globais")
createTabButton("Ferramentas", "Ferramentas")
switchPage("Combate")

local function createDrawer(parent: Instance, drawerTitle: string, infoText: string): Frame
	local drawerContainer = create("Frame", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Color3.fromRGB(18, 18, 18),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 12,
	}, parent) :: Frame
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, drawerContainer)
	create("UIStroke", { Color = Color3.fromRGB(45, 45, 45), Thickness = 1 }, drawerContainer)

	local header = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		Text = "  [+] GAVETA: " .. drawerTitle,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 11,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
	}, drawerContainer) :: TextButton

	local infoBtn = create("TextButton", {
		Size = UDim2.fromOffset(40, 24),
		Position = UDim2.new(1, -46, 0, 7),
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		Text = "INFO",
		TextColor3 = Color3.fromRGB(200, 150, 255),
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		ZIndex = 14,
	}, drawerContainer) :: TextButton
	create("UICorner", { CornerRadius = UDim.new(0, 4) }, infoBtn)
	trackConn(infoBtn.MouseButton1Click:Connect(function()
		showInfoPopup(drawerTitle, infoText)
	end))

	local contentHolder = create("Frame", {
		Size = UDim2.new(1, -16, 0, 0),
		Position = UDim2.fromOffset(8, 42),
		BackgroundTransparency = 1,
		ZIndex = 13,
	}, drawerContainer) :: Frame

	local contentLayout = Instance.new("UIListLayout")
	contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
	contentLayout.Padding = UDim.new(0, 6)
	contentLayout.Parent = contentHolder

	local isOpen = false
	trackConn(header.MouseButton1Click:Connect(function()
		isOpen = not isOpen
		local targetHeight = contentLayout.AbsoluteContentSize.Y + 50
		if isOpen then
			header.Text = "  [-] GAVETA: " .. drawerTitle
			TweenService:Create(drawerContainer, TweenInfo.new(0.25), { Size = UDim2.new(1, 0, 0, targetHeight) }):Play()
		else
			header.Text = "  [+] GAVETA: " .. drawerTitle
			TweenService:Create(drawerContainer, TweenInfo.new(0.25), { Size = UDim2.new(1, 0, 0, 38) }):Play()
		end
	end))

	trackConn(contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if isOpen then
			drawerContainer.Size = UDim2.new(1, 0, 0, contentLayout.AbsoluteContentSize.Y + 50)
		end
	end))

	return contentHolder
end

local function createToggle(parent: Instance, text: string, infoText: string, initial: boolean, callback: (boolean) -> ())
	local container = create("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = Color3.fromRGB(15, 15, 15),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 14,
	}, parent) :: Frame
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, container)
	create("UIStroke", { Color = Color3.fromRGB(30, 30, 30), Thickness = 1 }, container)

	create("TextLabel", {
		Size = UDim2.new(1, -95, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = settings.fontSize,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15,
	}, container)

	local infoBtn = create("TextButton", {
		Size = UDim2.fromOffset(36, 20),
		Position = UDim2.new(1, -84, 0.5, -10),
		BackgroundColor3 = Color3.fromRGB(25, 25, 25),
		Text = "INFO",
		TextColor3 = Color3.fromRGB(200, 150, 255),
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		ZIndex = 18,
	}, container) :: TextButton
	create("UICorner", { CornerRadius = UDim.new(0, 4) }, infoBtn)
	trackConn(infoBtn.MouseButton1Click:Connect(function()
		showInfoPopup(text, infoText)
	end))

	local switchBg = create("TextButton", {
		Size = UDim2.fromOffset(36, 18),
		Position = UDim2.new(1, -44, 0.5, -9),
		BackgroundColor3 = if initial then Color3.fromRGB(240, 240, 240) else Color3.fromRGB(20, 20, 20),
		BorderSizePixel = 0,
		Text = "",
		ZIndex = 16,
	}, container) :: TextButton
	create("UICorner", { CornerRadius = UDim.new(1, 0) }, switchBg)

	local switchCircle = create("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = if initial then UDim2.new(1, -16, 0.5, -7) else UDim2.new(0, 2, 0.5, -7),
		BackgroundColor3 = Color3.fromRGB(10, 10, 10),
		BorderSizePixel = 0,
		ZIndex = 17,
	}, switchBg) :: Frame
	create("UICorner", { CornerRadius = UDim.new(1, 0) }, switchCircle)

	local state = initial
	trackConn(switchBg.MouseButton1Click:Connect(function()
		state = not state
		callback(state)
		saveConfig()
		local targetPos = if state then UDim2.new(1, -16, 0.5, -7) else UDim2.new(0, 2, 0.5, -7)
		local targetColor = if state then Color3.fromRGB(240, 240, 240) else Color3.fromRGB(20, 20, 20)
		TweenService:Create(switchCircle, TweenInfo.new(0.2), { Position = targetPos }):Play()
		TweenService:Create(switchBg, TweenInfo.new(0.2), { BackgroundColor3 = targetColor }):Play()
	end))
end

local function createSlider(parent: Instance, title: string, infoText: string, minValue: number, maxValue: number, initial: number, isDecimal: boolean, callback: (number) -> ())
	local container = create("Frame", {
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = Color3.fromRGB(15, 15, 15),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 14,
	}, parent) :: Frame
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, container)
	create("UIStroke", { Color = Color3.fromRGB(30, 30, 30), Thickness = 1 }, container)

	create("TextLabel", {
		Size = UDim2.new(1, -115, 0, 22),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = settings.fontSize,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15,
	}, container)

	local infoBtn = create("TextButton", {
		Size = UDim2.fromOffset(36, 18),
		Position = UDim2.new(1, -110, 0, 8),
		BackgroundColor3 = Color3.fromRGB(25, 25, 25),
		Text = "INFO",
		TextColor3 = Color3.fromRGB(200, 150, 255),
		TextSize = 8,
		Font = Enum.Font.GothamBold,
		ZIndex = 18,
	}, container) :: TextButton
	create("UICorner", { CornerRadius = UDim.new(0, 4) }, infoBtn)
	trackConn(infoBtn.MouseButton1Click:Connect(function()
		showInfoPopup(title, infoText)
	end))

	local valBox = create("TextBox", {
		Size = UDim2.fromOffset(55, 20),
		Position = UDim2.new(1, -65, 0, 6),
		BackgroundColor3 = Color3.fromRGB(25, 25, 25),
		Text = tostring(initial),
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 11,
		Font = Enum.Font.GothamBold,
		ClearTextOnFocus = false,
		ZIndex = 16,
	}, container) :: TextBox
	create("UICorner", { CornerRadius = UDim.new(0, 4) }, valBox)

	local track = create("Frame", {
		Size = UDim2.new(1, -24, 0, 6),
		Position = UDim2.fromOffset(12, 34),
		BackgroundColor3 = Color3.fromRGB(25, 25, 25),
		BorderSizePixel = 0,
		ZIndex = 15,
	}, container) :: Frame
	create("UICorner", { CornerRadius = UDim.new(1, 0) }, track)

	local span = math.max(maxValue - minValue, 0.0001)
	local initPct = math.clamp((initial - minValue) / span, 0, 1)

	local fill = create("Frame", {
		Size = UDim2.new(initPct, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(240, 240, 240),
		BorderSizePixel = 0,
		ZIndex = 16,
	}, track) :: Frame
	create("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

	local knob = create("Frame", {
		Size = UDim2.fromOffset(12, 12),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(initPct, 0, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 17,
	}, track) :: Frame
	create("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local currentVal = initial
	local function updateValue(val: number)
		local clamped = math.clamp(val, minValue, maxValue)
		currentVal = if isDecimal then (math.floor(clamped * 10 + 0.5) / 10) else math.floor(clamped + 0.5)
		local pct = math.clamp((currentVal - minValue) / span, 0, 1)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		knob.Position = UDim2.new(pct, 0, 0.5, 0)
		valBox.Text = tostring(currentVal)
		callback(currentVal)
		saveConfig()
	end

	trackConn(valBox.FocusLost:Connect(function()
		local num = tonumber(valBox.Text)
		if num then
			updateValue(num)
		else
			valBox.Text = tostring(currentVal)
		end
	end))

	local sliderDragging = false
	local function applyInput(input: InputObject)
		local width = math.max(track.AbsoluteSize.X, 1)
		local posRatio = math.clamp((input.Position.X - track.AbsolutePosition.X) / width, 0, 1)
		updateValue(minValue + posRatio * (maxValue - minValue))
	end

	trackConn(track.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = true
			applyInput(input)
		end
	end))

	trackConn(UserInputService.InputChanged:Connect(function(input: InputObject)
		if sliderDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			applyInput(input)
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = false
		end
	end))
end

local function createColorPicker(parent: Instance, title: string, colorKey: string)
	local container = create("Frame", {
		Size = UDim2.new(1, 0, 0, 140),
		BackgroundColor3 = Color3.fromRGB(15, 15, 15),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 14,
	}, parent) :: Frame
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, container)
	create("UIStroke", { Color = Color3.fromRGB(30, 30, 30), Thickness = 1 }, container)

	create("TextLabel", {
		Size = UDim2.new(1, -60, 0, 24),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = settings.fontSize,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15,
	}, container)

	local previewBox = create("Frame", {
		Size = UDim2.fromOffset(30, 18),
		Position = UDim2.new(1, -42, 0, 8),
		BackgroundColor3 = getRGB(settings.colors[colorKey]),
		BorderSizePixel = 0,
		ZIndex = 15,
	}, container) :: Frame
	create("UICorner", { CornerRadius = UDim.new(0, 4) }, previewBox)
	create("UIStroke", { Color = Color3.fromRGB(60, 60, 60), Thickness = 1 }, previewBox)

	local sliderHolder = create("Frame", {
		Size = UDim2.new(1, -24, 0, 95),
		Position = UDim2.fromOffset(12, 34),
		BackgroundTransparency = 1,
		ZIndex = 15,
	}, container) :: Frame

	local function makeChanSlider(chanName: string, chanIdx: number)
		local initChan = (settings.colors[colorKey] and settings.colors[colorKey][chanIdx]) or 240
		createSlider(sliderHolder, chanName, "Ajuste do canal " .. chanName, 0, 255, initChan, false, function(val: number)
			if not settings.colors[colorKey] then
				settings.colors[colorKey] = { 240, 240, 240 }
			end
			settings.colors[colorKey][chanIdx] = val
			previewBox.BackgroundColor3 = getRGB(settings.colors[colorKey])
			saveConfig()
		end)
	end

	makeChanSlider("Red (R)", 1)
	makeChanSlider("Green (G)", 2)
	makeChanSlider("Blue (B)", 3)
end

-- ABA 1: COMBATE
local drawerAimbot = createDrawer(pageCombat, "AIMBOT PADRAO", "Mira automatica convencional.")
createToggle(drawerAimbot, "Ativar Aimbot Padrao", "Ativa o Aimbot convencional.", settings.aimbotEnabled, function(v) settings.aimbotEnabled = v end)
createToggle(drawerAimbot, "Smart Aim Assist", "Assistente para evitar puxadas bruscas.", settings.smartAssistEnabled, function(v) settings.smartAssistEnabled = v end)
createToggle(drawerAimbot, "Aim Team Check", "Evita travar em aliados.", settings.aimbotTeamCheck, function(v) settings.aimbotTeamCheck = v end)
createToggle(drawerAimbot, "Wall Check", "Nao trava atraves de paredes.", settings.wallCheck, function(v) settings.wallCheck = v end)
createToggle(drawerAimbot, "Show FOV Circle", "Exibe o circulo do FOV padrao.", settings.showFovCircle, function(v) settings.showFovCircle = v end)
createToggle(drawerAimbot, "Movement Prediction", "Preve movimento do alvo.", settings.prediction, function(v) settings.prediction = v end)
createSlider(drawerAimbot, "FOV Padrao", "Raio estatico do circulo de alcance da mira padrao.", 10, 400, settings.fov, false, function(v) settings.fov = v end)
createSlider(drawerAimbot, "Smoothness (Suavidade)", "Suavidade do Aimbot Padrao.", 1, 20, settings.smoothness, true, function(v) settings.smoothness = v end)

local drawerDynFov = createDrawer(pageCombat, "DYNAMIC FOV (PASTA AIM)", "FOV que ajusta de tamanho conforme a distancia.")
createToggle(drawerDynFov, "Ativar Dynamic FOV", "Altera o tamanho do FOV por distancia.", settings.dynamicFov, function(v) settings.dynamicFov = v end)
createSlider(drawerDynFov, "Tamanho Quando Perto", "Tamanho do FOV quando o alvo estiver proximo.", 10, 400, settings.dynSizeClose, false, function(v) settings.dynSizeClose = v end)
createSlider(drawerDynFov, "Tamanho Quando Longe", "Tamanho do FOV quando o alvo estiver distante.", 5, 200, settings.dynSizeFar, false, function(v) settings.dynSizeFar = v end)
createSlider(drawerDynFov, "Distancia Maxima (Studs)", "Distancia limite de calculo.", 30, 300, settings.dynMaxDist, false, function(v) settings.dynMaxDist = v end)
createSlider(drawerDynFov, "Offset X (Lado)", "Offset horizontal da mira.", -200, 200, settings.dynOffsetX, false, function(v) settings.dynOffsetX = v end)
createSlider(drawerDynFov, "Offset Y (Altura)", "Offset vertical da mira.", -200, 200, settings.dynOffsetY, false, function(v) settings.dynOffsetY = v end)

local drawerDynAim = createDrawer(pageCombat, "AIMBOT DINAMICO", "Mira dinamica com forca adaptativa por distancia.")
createToggle(drawerDynAim, "Ativar Aimbot Dinamico", "Liga o Aimbot adaptativo.", settings.dynamicAimEnabled, function(v) settings.dynamicAimEnabled = v end)
createToggle(drawerDynAim, "Mostrar FOV Dinamico Aim", "Exibe o circulo visual do Aim Dinamico.", settings.showDynamicAimFov, function(v) settings.showDynamicAimFov = v end)
createSlider(drawerDynAim, "FOV do Aim Dinamico", "Tamanho do circulo exclusivo.", 10, 400, settings.dynamicAimFov, false, function(v) settings.dynamicAimFov = v end)
createSlider(drawerDynAim, "Suavidade MUITO PERTO", "Suavidade de perto.", 0.5, 5, settings.dynAimCloseSmooth, true, function(v) settings.dynAimCloseSmooth = v end)
createSlider(drawerDynAim, "Suavidade MEDIA", "Suavidade em distancias medias.", 2, 10, settings.dynAimMediumSmooth, true, function(v) settings.dynAimMediumSmooth = v end)
createSlider(drawerDynAim, "Suavidade LONGE", "Suavidade quando distante.", 5, 25, settings.dynAimFarSmooth, true, function(v) settings.dynAimFarSmooth = v end)

local drawerAssist = createDrawer(pageCombat, "ASSISTENTES EXTRAS", "Triggerbot e Hitbox.")
createToggle(drawerAssist, "Triggerbot", "Disparos automaticos.", settings.triggerbotEnabled, function(v) settings.triggerbotEnabled = v end)
createToggle(drawerAssist, "Hitbox Expander", "Expande o corpo dos oponentes.", settings.hitboxExpander, function(v) settings.hitboxExpander = v end)
createSlider(drawerAssist, "Hitbox Size", "Multiplicador de tamanho.", 2, 15, settings.hitboxSize, false, function(v) settings.hitboxSize = v end)

-- ABA 2: VISUALS ESP
local drawerEspMaster = createDrawer(pageVisuals, "ESP PRINCIPAL E CAIXAS", "Contornos visuais dos jogadores.")
createToggle(drawerEspMaster, "ESP Master (Geral)", "Liga o ESP global.", settings.espEnabled, function(v) settings.espEnabled = v end)
createToggle(drawerEspMaster, "ESP Team Check", "Separa aliados de inimigos.", settings.espTeamCheck, function(v) settings.espTeamCheck = v end)
createToggle(drawerEspMaster, "ESP Inimigos", "Mostra caixas nos oponentes.", settings.espEnemies, function(v) settings.espEnemies = v end)
createToggle(drawerEspMaster, "ESP Aliados", "Mostra caixas na equipe.", settings.espAllies, function(v) settings.espAllies = v end)
createToggle(drawerEspMaster, "ESP Health Bar", "Exibe barra de vida.", settings.espHealthBar, function(v) settings.espHealthBar = v end)
createToggle(drawerEspMaster, "Name Tag ESP", "Exibe nome.", settings.espNameTag, function(v) settings.espNameTag = v end)
createToggle(drawerEspMaster, "ESP Distancia (m)", "Exibe distancia.", settings.espDistance, function(v) settings.espDistance = v end)
createToggle(drawerEspMaster, "Alerta Pulsante Visivel", "Pisca apenas se visivel.", settings.pulseAlertEnabled, function(v) settings.pulseAlertEnabled = v end)

local drawerEspAim = createDrawer(pageVisuals, "ESP AIM (INDICADOR VISUAL)", "Linha mostrando em quem sua mira esta focada.")
createToggle(drawerEspAim, "Ativar ESP Aim (Linha de Alvo)", "Linha do centro ate o alvo.", settings.independentEspAim, function(v) settings.independentEspAim = v end)
createToggle(drawerEspAim, "Mostrar FOV do ESP Aim", "Exibe o circulo visual do ESP Aim.", settings.showEspAimFovCircle, function(v) settings.showEspAimFovCircle = v end)
createSlider(drawerEspAim, "Alcance do FOV (ESP Aim)", "Raio de deteccao do ESP Aim.", 10, 400, settings.espAimFov, false, function(v) settings.espAimFov = v end)

local drawerEspParts = createDrawer(pageVisuals, "ESP PARTES ESPECIFICAS", "Contornos por membros.")
createToggle(drawerEspParts, "ESP Cabeca", "Caixa na cabeca.", settings.partHeadEnabled, function(v) settings.partHeadEnabled = v end)
createToggle(drawerEspParts, "ESP Tronco", "Caixa no tronco.", settings.partTorsoEnabled, function(v) settings.partTorsoEnabled = v end)
createToggle(drawerEspParts, "ESP Bracos", "Contorno nos bracos.", settings.partArmsEnabled, function(v) settings.partArmsEnabled = v end)
createToggle(drawerEspParts, "ESP Pernas", "Contorno nas pernas.", settings.partLegsEnabled, function(v) settings.partLegsEnabled = v end)

local drawerEspHand = createDrawer(pageVisuals, "ESP MAO E ITENS", "Rastreio do item em maos.")
createToggle(drawerEspHand, "ESP Mao", "Item na mao.", settings.espHandItemEnabled, function(v) settings.espHandItemEnabled = v end)

-- ABA 3: RADAR & MUNDO
local drawerRadarPro = createDrawer(pageRadarWorld, "RADAR TATICO PRO", "Mini-radar e ESP de tela por proximidade.")
createToggle(drawerRadarPro, "Ativar Radar Tatico Pro", "Ativa o elemento visual do mini-radar na tela.", settings.radarAdvancedEnabled, function(v) settings.radarAdvancedEnabled = v end)
createToggle(drawerRadarPro, "ESP 3D Por Aproximacao", "Desenha caixas no jogo APENAS para inimigos proximos do raio.", settings.radarEspProximityEnabled, function(v) settings.radarEspProximityEnabled = v end)
createToggle(drawerRadarPro, "Alerta de Visao Direta (LoS)", "Avisa se o inimigo te olha.", settings.radarLoSAlert, function(v) settings.radarLoSAlert = v end)
createSlider(drawerRadarPro, "Raio de Proximidade (Studs)", "Alcance maximo configuravel da deteccao.", 20, 500, settings.radarProximityRange, false, function(v) settings.radarProximityRange = v end)

local drawerLoot = createDrawer(pageRadarWorld, "LOOT ESP", "Localizador de itens.")
createToggle(drawerLoot, "Ativar Loot ESP", "Rastreio de itens pelo mapa.", settings.lootEspEnabled, function(v) settings.lootEspEnabled = v end)
createToggle(drawerLoot, "Mostrar Caixa", "Desenha caixas.", settings.lootBoxEnabled, function(v) settings.lootBoxEnabled = v end)
createToggle(drawerLoot, "Mostrar Linha", "Desenha linhas.", settings.lootLineEnabled, function(v) settings.lootLineEnabled = v end)
createToggle(drawerLoot, "Mostrar Nome", "Exibe nome.", settings.lootNameEnabled, function(v) settings.lootNameEnabled = v end)
createSlider(drawerLoot, "Distancia Maxima (Studs)", "Alcance limite.", 5, 500, settings.lootMaxDistance, false, function(v) settings.lootMaxDistance = v end)

-- ABA 4: CORES GLOBAIS
local drawerColorsEsp = createDrawer(pageColors, "CORES DOS ESPs & JOGADORES", "Ajuste RGB das caixas e partes.")
createColorPicker(drawerColorsEsp, "Cor Inimigos", "enemy")
createColorPicker(drawerColorsEsp, "Cor Aliados", "ally")
createColorPicker(drawerColorsEsp, "Cor ESP Partes do Corpo", "bodyParts")
createColorPicker(drawerColorsEsp, "Cor ESP Mao / Item", "espHand")
createColorPicker(drawerColorsEsp, "Cor ESP Aim (Linha de Alvo)", "espAim")

local drawerColorsFov = createDrawer(pageColors, "CORES DOS CIRCULOS DE FOV", "Ajuste RGB dos circulos de mira.")
createColorPicker(drawerColorsFov, "Cor FOV Padrao", "fovCircle")
createColorPicker(drawerColorsFov, "Cor FOV Dinamico Aim", "dynAimFovCircle")
createColorPicker(drawerColorsFov, "Cor FOV ESP Aim", "espAimFovCircle")

local drawerColorsWorld = createDrawer(pageColors, "CORES DE MUNDO & RADAR", "Ajuste RGB do radar e itens.")
createColorPicker(drawerColorsWorld, "Cor Radar Blips", "radarBlip")
createColorPicker(drawerColorsWorld, "Cor ESP por Aproximacao", "radarBoxOverride")
createColorPicker(drawerColorsWorld, "Cor Loot ESP", "loot")
createColorPicker(drawerColorsWorld, "Cor Crosshair Central", "crosshair")

-- ABA 5: FERRAMENTAS & MISC
local drawerTools = createDrawer(pageTools, "UTILITARIOS E MISC", "Ferramentas gerais.")
createToggle(drawerTools, "Target HUD", "Painel com dados do alvo.", settings.targetHudEnabled, function(v) settings.targetHudEnabled = v end)
createToggle(drawerTools, "No-Clip", "Atravessar paredes.", settings.noclipEnabled, function(v) settings.noclipEnabled = v end)
createToggle(drawerTools, "Wall Hack", "Paredes transparentes.", settings.wallHackEnabled, function(v)
	settings.wallHackEnabled = v
	for _, part in ipairs(Workspace:GetDescendants()) do
		if part:IsA("BasePart") and (not player.Character or not part:IsDescendantOf(player.Character)) then
			pcall(function()
				part.Transparency = if v then 0.6 else 0
			end)
		end
	end
end)
createToggle(drawerTools, "Crosshair Central", "Mira de tela.", settings.universalCrosshairDot, function(v) settings.universalCrosshairDot = v end)
createToggle(drawerTools, "Fullbright", "Iluminacao total.", settings.fullbright, function(v)
	settings.fullbright = v
	Lighting.Brightness = if v then 3 else defaultBrightness
end)
createToggle(drawerTools, "Anti-Recoil", "Reduz coice da arma.", settings.antiRecoilEnabled, function(v) settings.antiRecoilEnabled = v end)
createToggle(drawerTools, "Third Person", "Libera distancia de camera em terceira pessoa.", settings.thirdPerson, function(v)
	settings.thirdPerson = v
	if v then
		player.CameraMinZoomDistance = 6
		player.CameraMaxZoomDistance = math.max(defaultMaxZoom, 24)
	else
		player.CameraMinZoomDistance = defaultMinZoom
		player.CameraMaxZoomDistance = defaultMaxZoom
	end
end)
createToggle(drawerTools, "Bunny Hop", "Pulos automaticos.", settings.bhop, function(v) settings.bhop = v end)
createSlider(drawerTools, "Custom Camera FOV", "Campo de visao da camera.", 70, 120, settings.customFovValue, false, function(v) settings.customFovValue = v end)

local fovCircleFrame = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, fovCircleFrame)
local fovStroke = create("UIStroke", { Thickness = 1.5, Transparency = 0.2 }, fovCircleFrame) :: UIStroke

local dynAimFovCircleFrame = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, dynAimFovCircleFrame)
local dynAimFovStroke = create("UIStroke", { Thickness = 1.5, Transparency = 0.2 }, dynAimFovCircleFrame) :: UIStroke

local espAimFovCircleFrame = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, espAimFovCircleFrame)
local espAimFovStroke = create("UIStroke", { Thickness = 1.5, Transparency = 0.2 }, espAimFovCircleFrame) :: UIStroke

local crosshairDot = create("Frame", {
	Size = UDim2.fromOffset(4, 4),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BorderSizePixel = 0,
	Visible = false,
}, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, crosshairDot)

if espAimLineObj then
	espAimLineObj.Visible = false
	espAimLineObj.Thickness = 2.5
end

local radarHolder = create("Frame", {
	Size = UDim2.fromOffset(130, 130),
	Position = UDim2.new(1, -145, 0, 50),
	BackgroundColor3 = Color3.fromRGB(10, 10, 10),
	BackgroundTransparency = 0.4,
	Visible = false,
}, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, radarHolder)
create("UIStroke", { Color = Color3.fromRGB(40, 40, 40), Thickness = 1.2 }, radarHolder)

local radarCenterDot = create("Frame", {
	Size = UDim2.fromOffset(6, 6),
	Position = UDim2.new(0.5, -3, 0.5, -3),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BorderSizePixel = 0,
}, radarHolder) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, radarCenterDot)

local targetHudBox = create("Frame", {
	Size = UDim2.fromOffset(230, 104),
	Position = UDim2.new(0.5, -115, 0, 12),
	BackgroundColor3 = Color3.fromRGB(10, 10, 10),
	BackgroundTransparency = 0.3,
	Visible = false,
	ZIndex = 5000,
}, gui) :: Frame
create("UICorner", { CornerRadius = UDim.new(0, 8) }, targetHudBox)
create("UIStroke", { Color = Color3.fromRGB(180, 50, 255), Thickness = 1.5 }, targetHudBox)

local hudNameLabel = create("TextLabel", { Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 4), BackgroundTransparency = 1, Text = "ALVO: NENHUM", TextColor3 = Color3.fromRGB(240, 240, 240), TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5001 }, targetHudBox) :: TextLabel
local hudStatusTag = create("TextLabel", { Size = UDim2.fromOffset(80, 18), Position = UDim2.new(1, -88, 0, 6), BackgroundColor3 = Color3.fromRGB(30, 30, 30), Text = "OCULTO", TextColor3 = Color3.fromRGB(255, 80, 80), TextSize = 9, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5001 }, targetHudBox) :: TextLabel
create("UICorner", { CornerRadius = UDim.new(0, 4) }, hudStatusTag)
local hudWeaponLabel = create("TextLabel", { Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 26), BackgroundTransparency = 1, Text = "Equipado: Maos Vazias", TextColor3 = Color3.fromRGB(200, 150, 255), TextSize = 10, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5001 }, targetHudBox) :: TextLabel
local hudLoSLabel = create("TextLabel", { Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 44), BackgroundTransparency = 1, Text = "Visao Direta: Seguro", TextColor3 = Color3.fromRGB(50, 255, 100), TextSize = 10, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5001 }, targetHudBox) :: TextLabel
local hudInfoLabel = create("TextLabel", { Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 62), BackgroundTransparency = 1, Text = "Distancia: 0m | HP: 0/100", TextColor3 = Color3.fromRGB(170, 170, 170), TextSize = 10, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5001 }, targetHudBox) :: TextLabel
local hudBarBg = create("Frame", { Size = UDim2.new(1, -16, 0, 10), Position = UDim2.fromOffset(8, 84), BackgroundColor3 = Color3.fromRGB(20, 20, 20), BorderSizePixel = 0, ZIndex = 5001 }, targetHudBox) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, hudBarBg)
local hudBarFill = create("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(50, 255, 100), BorderSizePixel = 0, ZIndex = 5002 }, hudBarBg) :: Frame
create("UICorner", { CornerRadius = UDim.new(1, 0) }, hudBarFill)

local function makeSquare(thickness: number, filled: boolean): any
	local sq = safeDrawing("Square")
	if sq then
		sq.Visible = false
		sq.Thickness = thickness
		sq.Filled = filled
	end
	return sq
end

local function makeLine(thickness: number): any
	local ln = safeDrawing("Line")
	if ln then
		ln.Visible = false
		ln.Thickness = thickness
	end
	return ln
end

local function makeText(size: number): any
	local tx = safeDrawing("Text")
	if tx then
		tx.Visible = false
		tx.Size = size
		tx.Center = true
		tx.Outline = true
	end
	return tx
end

local function createDrawingObjects(): EspDrawingSet
	local barBg = makeSquare(1, true)
	if barBg then
		barBg.Color = Color3.fromRGB(0, 0, 0)
	end
	return {
		box = makeSquare(1.5, false),
		barBg = barBg,
		barFill = makeSquare(1, true),
		nameTag = makeText(11),
		handBox = makeSquare(1, false),
		handText = makeText(8),
		partHead = makeSquare(1, false),
		partTorso = makeSquare(1, false),
		partLeftArm = makeSquare(1, false),
		partRightArm = makeSquare(1, false),
		partLeftLeg = makeSquare(1, false),
		partRightLeg = makeSquare(1, false),
		radarBlip = create("Frame", {
			Size = UDim2.fromOffset(6, 6),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Visible = false,
		}, radarHolder) :: Frame,
	}
end

for _, p in ipairs(Players:GetPlayers()) do
	if p ~= player then
		local set = createDrawingObjects()
		create("UICorner", { CornerRadius = UDim.new(1, 0) }, set.radarBlip)
		espDrawings[p] = set
	end
end

trackConn(Players.PlayerAdded:Connect(function(p: Player)
	if not scriptActive or p == player then
		return
	end
	local set = createDrawingObjects()
	create("UICorner", { CornerRadius = UDim.new(1, 0) }, set.radarBlip)
	espDrawings[p] = set
end))

trackConn(Players.PlayerRemoving:Connect(function(p: Player)
	local cache = espDrawings[p]
	if not cache then
		return
	end
	destroyDrawing(cache.box)
	destroyDrawing(cache.barBg)
	destroyDrawing(cache.barFill)
	destroyDrawing(cache.nameTag)
	destroyDrawing(cache.handBox)
	destroyDrawing(cache.handText)
	destroyDrawing(cache.partHead)
	destroyDrawing(cache.partTorso)
	destroyDrawing(cache.partLeftArm)
	destroyDrawing(cache.partRightArm)
	destroyDrawing(cache.partLeftLeg)
	destroyDrawing(cache.partRightLeg)
	pcall(function()
		cache.radarBlip:Destroy()
	end)
	espDrawings[p] = nil
end))

local function getOrCreateLootDrawings(model: Model): LootDrawingSet
	local existing = lootDrawings[model]
	if existing then
		return existing
	end
	local created: LootDrawingSet = {
		box = makeSquare(1.5, false),
		line = makeLine(1.2),
		text = makeText(12),
	}
	lootDrawings[model] = created
	return created
end

local function isAlly(targetPlayer: Player, useTeamCheck: boolean): boolean
	if not useTeamCheck then
		return false
	end
	if player.Team and targetPlayer.Team then
		return player.Team == targetPlayer.Team
	end
	return false
end

-- RaycastParams reutilizados para evitar alocar por frame
local visRayParams = RaycastParams.new()
visRayParams.FilterType = Enum.RaycastFilterType.Exclude
visRayParams.IgnoreWater = true

local trigRayParams = RaycastParams.new()
trigRayParams.FilterType = Enum.RaycastFilterType.Exclude
trigRayParams.IgnoreWater = true
local cachedTrigChar: Model? = nil

local function refreshTrigFilter()
	local myChar = player.Character
	if myChar == cachedTrigChar then
		return
	end
	cachedTrigChar = myChar
	local filter: { Instance } = {}
	if myChar then
		table.insert(filter, myChar)
	end
	trigRayParams.FilterDescendantsInstances = filter
end

local function isVisible(targetPart: BasePart): boolean
	local cam = Workspace.CurrentCamera
	local myChar = player.Character
	if not cam or not myChar or not myChar:FindFirstChild("Head") then
		return true
	end
	local filter: { Instance } = { myChar }
	if targetPart.Parent then
		table.insert(filter, targetPart.Parent)
	end
	visRayParams.FilterDescendantsInstances = filter
	local origin = cam.CFrame.Position
	local direction = targetPart.Position - origin
	return Workspace:Raycast(origin, direction, visRayParams) == nil
end

local function renderPartBox(drawingObj: any, partInstance: Instance?, color: Color3, enabled: boolean, cam: Camera, scaleFactor: number)
	if not drawingObj then
		return
	end
	if not enabled or not partInstance or not partInstance:IsA("BasePart") then
		drawingObj.Visible = false
		return
	end
	local vPos, vOn = cam:WorldToViewportPoint(partInstance.Position)
	if vOn and vPos.Z > 0 then
		local s = math.clamp((scaleFactor * 220) / vPos.Z, 3, 14)
		drawingObj.Size = Vector2.new(s, s)
		drawingObj.Position = Vector2.new(vPos.X - s * 0.5, vPos.Y - s * 0.5)
		drawingObj.Color = color
		drawingObj.Visible = true
	else
		drawingObj.Visible = false
	end
end

local function hideEspSet(cache: EspDrawingSet)
	if cache.box then cache.box.Visible = false end
	if cache.barBg then cache.barBg.Visible = false end
	if cache.barFill then cache.barFill.Visible = false end
	if cache.nameTag then cache.nameTag.Visible = false end
	if cache.handBox then cache.handBox.Visible = false end
	if cache.handText then cache.handText.Visible = false end
	if cache.partHead then cache.partHead.Visible = false end
	if cache.partTorso then cache.partTorso.Visible = false end
	if cache.partLeftArm then cache.partLeftArm.Visible = false end
	if cache.partRightArm then cache.partRightArm.Visible = false end
	if cache.partLeftLeg then cache.partLeftLeg.Visible = false end
	if cache.partRightLeg then cache.partRightLeg.Visible = false end
	cache.radarBlip.Visible = false
end

local cachedLootModels: { [Model]: BasePart } = {}

local function scanLoot()
	local newModels: { [Model]: BasePart } = {}
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local nameLower = string.lower(obj.Name)
			local parentLower = if obj.Parent then string.lower(obj.Parent.Name) else ""
			if string.find(nameLower, "marker", 1, true)
				or string.find(parentLower, "marker", 1, true)
				or string.find(nameLower, "collect", 1, true)
				or string.find(nameLower, "item", 1, true)
				or string.find(nameLower, "coin", 1, true)
			then
				local topModel: Instance = obj
				while topModel.Parent and topModel.Parent ~= Workspace and topModel.Parent ~= game do
					topModel = topModel.Parent
				end
				if topModel:IsA("Model") and not newModels[topModel] then
					local primary = topModel.PrimaryPart or topModel:FindFirstChildWhichIsA("BasePart")
					if primary then
						newModels[topModel] = primary
					end
				end
			end
		end
	end
	cachedLootModels = newModels
end

task.spawn(function()
	scanLoot()
	while scriptActive do
		task.wait(30)
		if not scriptActive then
			break
		end
		if settings.lootEspEnabled then
			scanLoot()
		end
	end
end)

trackConn(RunService.RenderStepped:Connect(function(_dt: number)
	if not scriptActive then
		return
	end
	pcall(function()
		camera = Workspace.CurrentCamera
		local cam = camera
		if not cam then
			return
		end

		crosshairDot.Visible = settings.universalCrosshairDot or settings.crosshairEnabled
		crosshairDot.BackgroundColor3 = getRGB(settings.colors.crosshair)
		cam.FieldOfView = settings.customFovValue

		local myChar = player.Character
		local myRootPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local myRoot = if myRootPart and myRootPart:IsA("BasePart") then myRootPart else nil
		local myHeadPart = myChar and myChar:FindFirstChild("Head")
		local myHead = if myHeadPart and myHeadPart:IsA("BasePart") then myHeadPart else nil

		if settings.noclipEnabled and myRoot then
			myRoot.CanCollide = false
		end

		radarHolder.Visible = settings.radarAdvancedEnabled
		local viewport = cam.ViewportSize
		local screenCenter = Vector2.new((viewport.X * 0.5) + settings.dynOffsetX, (viewport.Y * 0.5) + settings.dynOffsetY)

		local currentAimbotFov = settings.fov
		local closestEnemyStuds = math.huge

		if settings.dynamicFov and myRoot then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and not isAlly(p, settings.aimbotTeamCheck) and p.Character then
					local hrp = p.Character:FindFirstChild("HumanoidRootPart")
					if hrp and hrp:IsA("BasePart") then
						local dist = (hrp.Position - myRoot.Position).Magnitude
						if dist < closestEnemyStuds then
							closestEnemyStuds = dist
						end
					end
				end
			end
			if closestEnemyStuds < math.huge then
				local progress = math.clamp(closestEnemyStuds / math.max(settings.dynMaxDist, 1), 0, 1)
				currentAimbotFov = settings.dynSizeClose + (settings.dynSizeFar - settings.dynSizeClose) * progress
			else
				currentAimbotFov = settings.dynSizeClose
			end
		end

		local bestStdTarget: { Position: Vector3, Part: BasePart, Character: Model }? = nil
		local bestStdDist = currentAimbotFov
		local bestDynTarget: { Position: Vector3, Part: BasePart, Character: Model }? = nil
		local bestDynDist = settings.dynamicAimFov
		local dynTargetStuds = 0
		local bestEspAimDist = settings.espAimFov
		local espAimTargetPart: BasePart? = nil
		local activeTargetPlayer: Player? = nil

		local pulseColorPattern = if (os.clock() % 1) < 0.5 then Color3.fromRGB(255, 50, 50) else Color3.fromRGB(255, 220, 50)

		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local isTeammate = isAlly(p, settings.aimbotTeamCheck)
				if not isTeammate then
					local char = p.Character
					local rootCandidate = char and char:FindFirstChild("HumanoidRootPart")
					local headCandidate = char and char:FindFirstChild("Head")
					local humanoid = char and char:FindFirstChildOfClass("Humanoid")
					local chosenCandidate = headCandidate or (char and char:FindFirstChild(settings.targetPart))

					if char
						and rootCandidate and rootCandidate:IsA("BasePart")
						and chosenCandidate and chosenCandidate:IsA("BasePart")
						and humanoid and humanoid.Health > 0
					then
						local passesWallCheck = isVisible(chosenCandidate)
						local calcPos = chosenCandidate.Position
						if settings.prediction then
							calcPos = calcPos + (rootCandidate.AssemblyLinearVelocity * 0.08)
						end

						local screenPos, onScreen = cam:WorldToViewportPoint(calcPos)
						if onScreen and screenPos.Z > 0 then
							local screenPosVector = Vector2.new(screenPos.X, screenPos.Y)
							local distToCenter = (screenPosVector - screenCenter).Magnitude

							if settings.aimbotEnabled
								and distToCenter <= currentAimbotFov
								and distToCenter < bestStdDist
								and (not settings.wallCheck or passesWallCheck)
							then
								bestStdDist = distToCenter
								bestStdTarget = { Position = calcPos, Part = chosenCandidate, Character = char }
								activeTargetPlayer = p
							end

							if settings.dynamicAimEnabled
								and distToCenter <= settings.dynamicAimFov
								and distToCenter < bestDynDist
								and (not settings.wallCheck or passesWallCheck)
							then
								bestDynDist = distToCenter
								bestDynTarget = { Position = calcPos, Part = chosenCandidate, Character = char }
								activeTargetPlayer = p
								if myRoot then
									dynTargetStuds = (rootCandidate.Position - myRoot.Position).Magnitude
								end
							end

							if settings.independentEspAim
								and distToCenter <= settings.espAimFov
								and distToCenter < bestEspAimDist
								and (not settings.wallCheck or passesWallCheck)
							then
								bestEspAimDist = distToCenter
								espAimTargetPart = chosenCandidate
							end
						end
					end
				end
			end
		end

		if settings.targetHudEnabled and activeTargetPlayer and activeTargetPlayer.Character then
			local targetChar = activeTargetPlayer.Character
			local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
			local targetRootCandidate = targetChar:FindFirstChild("HumanoidRootPart")
			local targetHeadCandidate = targetChar:FindFirstChild("Head")
			local targetRoot = if targetRootCandidate and targetRootCandidate:IsA("BasePart") then targetRootCandidate else nil
			local targetHead = if targetHeadCandidate and targetHeadCandidate:IsA("BasePart") then targetHeadCandidate else nil

			if targetHum then
				local distMeters = 0
				if myRoot and targetRoot then
					distMeters = math.floor((targetRoot.Position - myRoot.Position).Magnitude / 3)
				end

				local equippedTool = "Maos Vazias"
				for _, item in ipairs(targetChar:GetChildren()) do
					if item:IsA("Tool") then
						equippedTool = item.Name
						break
					end
				end

				local visibleNow = if targetHead then isVisible(targetHead) else false
				hudNameLabel.Text = "ALVO: " .. activeTargetPlayer.Name
				hudWeaponLabel.Text = "Equipado: " .. equippedTool
				hudInfoLabel.Text = "Distancia: " .. tostring(distMeters) .. "m | HP: " .. tostring(math.floor(targetHum.Health)) .. "/" .. tostring(math.floor(targetHum.MaxHealth))

				hudStatusTag.Text = if visibleNow then "VISIVEL" else "OCULTO"
				hudStatusTag.TextColor3 = if visibleNow then Color3.fromRGB(50, 255, 100) else Color3.fromRGB(255, 80, 80)

				local alertTriggered = false
				if settings.radarLoSAlert and targetHead and targetRoot and myHead then
					local originPos = targetHead.Position
					local lookDir = targetHead.CFrame.LookVector
					local toMeDir = (myHead.Position - originPos).Unit
					if lookDir:Dot(toMeDir) > 0.4 and (targetRoot.Position - myHead.Position).Magnitude < 150 then
						alertTriggered = true
					end
				end

				if alertTriggered then
					hudLoSLabel.Text = "Visao Direta: ALERTA (Olhando p/ ti!)"
					hudLoSLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
				else
					hudLoSLabel.Text = "Visao Direta: Seguro"
					hudLoSLabel.TextColor3 = Color3.fromRGB(50, 255, 100)
				end

				local maxHp = math.max(targetHum.MaxHealth, 1)
				local hpPercent = math.clamp(targetHum.Health / maxHp, 0, 1)
				hudBarFill.Size = UDim2.new(hpPercent, 0, 1, 0)
				targetHudBox.Visible = true
			else
				targetHudBox.Visible = false
			end
		else
			targetHudBox.Visible = false
		end

		if settings.triggerbotEnabled then
			refreshTrigFilter()
			local mouseRay = cam:ViewportPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
			local rayResult = Workspace:Raycast(mouseRay.Origin, mouseRay.Direction * 150, trigRayParams)
			if rayResult and rayResult.Instance then
				local hitModel = rayResult.Instance:FindFirstAncestorOfClass("Model")
				if hitModel then
					local hitPlayer = Players:GetPlayerFromCharacter(hitModel)
					local hitHum = hitModel:FindFirstChildOfClass("Humanoid")
					if hitPlayer and hitPlayer ~= player and not isAlly(hitPlayer, settings.aimbotTeamCheck) and hitHum and hitHum.Health > 0 then
						local clickFn = (type((getfenv() :: any).mouse1click) == "function" and (getfenv() :: any).mouse1click)
							or (type((getgenv :: any) and getgenv().mouse1click) == "function" and getgenv().mouse1click)
							or nil
						if type(clickFn) == "function" then
							task.spawn(clickFn)
						end
					end
				end
			end
		end

		if settings.hitboxExpander then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and not isAlly(p, settings.aimbotTeamCheck) and p.Character then
					local hrp = p.Character:FindFirstChild("HumanoidRootPart")
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					if hrp and hrp:IsA("BasePart") and hum and hum.Health > 0 then
						hrp.Size = Vector3.new(settings.hitboxSize, settings.hitboxSize, settings.hitboxSize)
						hrp.Transparency = 0.7
						hrp.CanCollide = false
					end
				end
			end
		end

		if settings.lootEspEnabled then
			local activeItems: { [Model]: boolean } = {}
			for model, primaryPart in pairs(cachedLootModels) do
				if model.Parent and primaryPart.Parent and myRoot then
					local dist = (primaryPart.Position - myRoot.Position).Magnitude
					if dist <= settings.lootMaxDistance then
						local vector, onScreen = cam:WorldToViewportPoint(primaryPart.Position)
						if onScreen and vector.Z > 0 then
							local cache = getOrCreateLootDrawings(model)
							local activeColor = getRGB(settings.colors.loot)
							local depth = math.max(vector.Z, 1)

							if cache.box then
								if settings.lootBoxEnabled then
									local size = Vector2.new(1500 / depth, 2200 / depth)
									cache.box.Size = size
									cache.box.Position = Vector2.new(vector.X - size.X * 0.5, vector.Y - size.Y * 0.5)
									cache.box.Color = activeColor
									cache.box.Visible = true
								else
									cache.box.Visible = false
								end
							end

							if cache.line then
								if settings.lootLineEnabled then
									cache.line.From = screenCenter
									cache.line.To = Vector2.new(vector.X, vector.Y)
									cache.line.Color = activeColor
									cache.line.Visible = true
								else
									cache.line.Visible = false
								end
							end

							if cache.text then
								if settings.lootNameEnabled then
									cache.text.Text = "[" .. model.Name .. " | " .. tostring(math.floor(dist / 3)) .. "m]"
									cache.text.Position = Vector2.new(vector.X, vector.Y - 18)
									cache.text.Color = activeColor
									cache.text.Visible = true
								else
									cache.text.Visible = false
								end
							end

							activeItems[model] = true
						end
					end
				end
			end
			for model, cache in pairs(lootDrawings) do
				if not activeItems[model] then
					if cache.box then cache.box.Visible = false end
					if cache.line then cache.line.Visible = false end
					if cache.text then cache.text.Visible = false end
				end
			end
		else
			for _, cache in pairs(lootDrawings) do
				if cache.box then cache.box.Visible = false end
				if cache.line then cache.line.Visible = false end
				if cache.text then cache.text.Visible = false end
			end
		end

		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				if not espDrawings[p] then
					local newSet = createDrawingObjects()
					create("UICorner", { CornerRadius = UDim.new(1, 0) }, newSet.radarBlip)
					espDrawings[p] = newSet
				end
				local cache = espDrawings[p]
				local char = p.Character
				local rootCand = char and char:FindFirstChild("HumanoidRootPart")
				local headCand = char and char:FindFirstChild("Head")
				local humanoid = char and char:FindFirstChildOfClass("Humanoid")

				if char and rootCand and rootCand:IsA("BasePart") and humanoid and humanoid.Health > 0 then
					local isTeammate = isAlly(p, settings.espTeamCheck)
					local showBox = false
					local activeColor = getRGB(settings.colors.enemy)

					local distToMeStuds = if myRoot then (rootCand.Position - myRoot.Position).Magnitude else math.huge
					local targetIsVisible = if headCand and headCand:IsA("BasePart") then isVisible(headCand) else false

					local isProximityTarget = false
					if settings.radarEspProximityEnabled and not isTeammate and distToMeStuds <= settings.radarProximityRange then
						showBox = true
						isProximityTarget = true
						activeColor = getRGB(settings.colors.radarBoxOverride)
					end

					if settings.espEnabled and not isProximityTarget then
						if isTeammate then
							if settings.espAllies then
								showBox = true
								activeColor = getRGB(settings.colors.ally)
							end
						else
							if settings.espEnemies then
								showBox = true
							end
						end
					end

					if settings.pulseAlertEnabled and targetIsVisible and not isTeammate then
						activeColor = pulseColorPattern
					end

					if settings.independentEspAim and headCand and headCand == espAimTargetPart then
						activeColor = getRGB(settings.colors.espAim)
						showBox = true
					end

					if showBox then
						local vector, onScreen = cam:WorldToViewportPoint(rootCand.Position)
						if onScreen and vector.Z > 0 and vector.Z < 450 then
							local depth = math.max(vector.Z, 1)
							local w = math.clamp(1200 / depth, 12, 50)
							local h = math.clamp(2000 / depth, 25, 90)
							local pos = Vector2.new(vector.X - w * 0.5, vector.Y - h * 0.5)

							if cache.box then
								cache.box.Size = Vector2.new(w, h)
								cache.box.Position = pos
								cache.box.Color = activeColor
								cache.box.Visible = true
							end

							if settings.espHealthBar and cache.barBg and cache.barFill then
								local maxHp = math.max(humanoid.MaxHealth, 1)
								local healthPercent = math.clamp(humanoid.Health / maxHp, 0, 1)
								cache.barBg.Size = Vector2.new(3, h)
								cache.barBg.Position = Vector2.new(pos.X - 5, pos.Y)
								cache.barBg.Visible = true
								cache.barFill.Size = Vector2.new(1, h * healthPercent)
								cache.barFill.Position = Vector2.new(pos.X - 4, pos.Y + (h * (1 - healthPercent)))
								cache.barFill.Color = activeColor
								cache.barFill.Visible = true
							else
								if cache.barBg then cache.barBg.Visible = false end
								if cache.barFill then cache.barFill.Visible = false end
							end

							if (settings.espNameTag or settings.espDistance) and cache.nameTag then
								local distStr = if settings.espDistance and distToMeStuds < math.huge then " [" .. tostring(math.floor(distToMeStuds / 3)) .. "m]" else ""
								local nameStr = if settings.espNameTag then p.Name else ""
								cache.nameTag.Text = nameStr .. distStr
								cache.nameTag.Position = Vector2.new(vector.X, pos.Y - 16)
								cache.nameTag.Color = activeColor
								cache.nameTag.Visible = true
							elseif cache.nameTag then
								cache.nameTag.Visible = false
							end
						else
							if cache.box then cache.box.Visible = false end
							if cache.barBg then cache.barBg.Visible = false end
							if cache.barFill then cache.barFill.Visible = false end
							if cache.nameTag then cache.nameTag.Visible = false end
						end
					else
						if cache.box then cache.box.Visible = false end
						if cache.barBg then cache.barBg.Visible = false end
						if cache.barFill then cache.barFill.Visible = false end
						if cache.nameTag then cache.nameTag.Visible = false end
					end

					if not isTeammate or settings.espAllies then
						local bpColor = getRGB(settings.colors.bodyParts)
						renderPartBox(cache.partHead, headCand, bpColor, settings.partHeadEnabled, cam, 1.0)
						renderPartBox(cache.partTorso, char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or rootCand, bpColor, settings.partTorsoEnabled, cam, 1.4)
						renderPartBox(cache.partLeftArm, char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("Left Arm"), bpColor, settings.partArmsEnabled, cam, 1.1)
						renderPartBox(cache.partRightArm, char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm"), bpColor, settings.partArmsEnabled, cam, 1.1)
						renderPartBox(cache.partLeftLeg, char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("Left Leg"), bpColor, settings.partLegsEnabled, cam, 1.2)
						renderPartBox(cache.partRightLeg, char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg"), bpColor, settings.partLegsEnabled, cam, 1.2)
					else
						renderPartBox(cache.partHead, nil, Color3.new(), false, cam, 1)
						renderPartBox(cache.partTorso, nil, Color3.new(), false, cam, 1)
						renderPartBox(cache.partLeftArm, nil, Color3.new(), false, cam, 1)
						renderPartBox(cache.partRightArm, nil, Color3.new(), false, cam, 1)
						renderPartBox(cache.partLeftLeg, nil, Color3.new(), false, cam, 1)
						renderPartBox(cache.partRightLeg, nil, Color3.new(), false, cam, 1)
					end

					if settings.espHandItemEnabled and (not isTeammate or settings.espAllies) then
						local activeTool: Tool? = nil
						for _, item in ipairs(char:GetChildren()) do
							if item:IsA("Tool") then
								activeTool = item
								break
							end
						end
						local handlePart = activeTool and (activeTool:FindFirstChild("Handle") or activeTool:FindFirstChildWhichIsA("BasePart"))
						if activeTool and handlePart and handlePart:IsA("BasePart") then
							local vector, onScreen = cam:WorldToViewportPoint(handlePart.Position)
							if onScreen and vector.Z > 0 then
								local dynamicScale = math.clamp(700 / math.max(vector.Z, 1), 5, 11)
								if cache.handBox then
									cache.handBox.Size = Vector2.new(dynamicScale, dynamicScale)
									cache.handBox.Position = Vector2.new(vector.X - dynamicScale * 0.5, vector.Y - dynamicScale * 0.5)
									cache.handBox.Color = getRGB(settings.colors.espHand)
									cache.handBox.Visible = true
								end
								if cache.handText then
									cache.handText.Text = "[" .. activeTool.Name .. "]"
									cache.handText.Position = Vector2.new(vector.X, vector.Y - 9)
									cache.handText.Color = getRGB(settings.colors.espHand)
									cache.handText.Visible = true
								end
							else
								if cache.handBox then cache.handBox.Visible = false end
								if cache.handText then cache.handText.Visible = false end
							end
						else
							if cache.handBox then cache.handBox.Visible = false end
							if cache.handText then cache.handText.Visible = false end
						end
					else
						if cache.handBox then cache.handBox.Visible = false end
						if cache.handText then cache.handText.Visible = false end
					end

					if settings.radarAdvancedEnabled and myRoot then
						local relPos = myRoot.CFrame:PointToObjectSpace(rootCand.Position)
						local radarX = math.clamp(relPos.X / 2.5, -55, 55)
						local radarY = math.clamp(relPos.Z / 2.5, -55, 55)
						cache.radarBlip.Position = UDim2.new(0.5, radarX, 0.5, radarY)
						cache.radarBlip.BackgroundColor3 = getRGB(settings.colors.radarBlip)
						cache.radarBlip.Visible = true
					else
						cache.radarBlip.Visible = false
					end
				else
					hideEspSet(cache)
				end
			end
		end

		if espAimLineObj then
			if settings.independentEspAim and espAimTargetPart then
				local screenPos, onScreen = cam:WorldToViewportPoint(espAimTargetPart.Position)
				if onScreen then
					espAimLineObj.From = screenCenter
					espAimLineObj.To = Vector2.new(screenPos.X, screenPos.Y)
					espAimLineObj.Color = getRGB(settings.colors.espAim)
					espAimLineObj.Visible = true
				else
					espAimLineObj.Visible = false
				end
			else
				espAimLineObj.Visible = false
			end
		end

		fovCircleFrame.Position = UDim2.new(0.5, settings.dynOffsetX, 0.5, settings.dynOffsetY)
		fovCircleFrame.Size = UDim2.fromOffset(currentAimbotFov * 2, currentAimbotFov * 2)
		fovCircleFrame.Visible = settings.showFovCircle and settings.aimbotEnabled
		fovStroke.Color = if (settings.pulseAlertEnabled and bestStdTarget and isVisible(bestStdTarget.Part))
			then pulseColorPattern
			else getRGB(settings.colors.fovCircle)

		dynAimFovCircleFrame.Position = UDim2.new(0.5, settings.dynOffsetX, 0.5, settings.dynOffsetY)
		dynAimFovCircleFrame.Size = UDim2.fromOffset(settings.dynamicAimFov * 2, settings.dynamicAimFov * 2)
		dynAimFovCircleFrame.Visible = settings.showDynamicAimFov and settings.dynamicAimEnabled
		dynAimFovStroke.Color = if (settings.pulseAlertEnabled and bestDynTarget and isVisible(bestDynTarget.Part))
			then pulseColorPattern
			else getRGB(settings.colors.dynAimFovCircle)

		espAimFovCircleFrame.Position = UDim2.new(0.5, settings.dynOffsetX, 0.5, settings.dynOffsetY)
		espAimFovCircleFrame.Size = UDim2.fromOffset(settings.espAimFov * 2, settings.espAimFov * 2)
		espAimFovCircleFrame.Visible = settings.independentEspAim and settings.showEspAimFovCircle
		espAimFovStroke.Color = getRGB(settings.colors.espAimFovCircle)

		if settings.aimbotEnabled and bestStdTarget then
			local direction = CFrame.lookAt(cam.CFrame.Position, bestStdTarget.Position)
			local alpha = math.clamp(1 / math.max(settings.smoothness, 0.1), 0.01, 1)
			cam.CFrame = cam.CFrame:Lerp(direction, alpha)
		elseif settings.dynamicAimEnabled and bestDynTarget then
			local direction = CFrame.lookAt(cam.CFrame.Position, bestDynTarget.Position)
			local computedSmooth = settings.dynAimMediumSmooth
			if dynTargetStuds <= 25 then
				computedSmooth = settings.dynAimCloseSmooth + (settings.dynAimMediumSmooth - settings.dynAimCloseSmooth) * math.clamp(dynTargetStuds / 25, 0, 1)
			else
				computedSmooth = settings.dynAimMediumSmooth + (settings.dynAimFarSmooth - settings.dynAimMediumSmooth) * math.clamp((dynTargetStuds - 25) / 100, 0, 1)
			end
			local alpha = math.clamp(1 / math.max(computedSmooth, 0.1), 0.01, 1)
			cam.CFrame = cam.CFrame:Lerp(direction, alpha)
		end
	end)
end))

notify("Gravel.cc V58.02 Ativo!", "verde")
print("[Gravel LORDths Edition] V58.02 carregado com sucesso!")
