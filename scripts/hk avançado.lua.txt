--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local MAXIMA_OTIMIZACAO_URL = "https://raw.githubusercontent.com/LORDths123/script-delta/refs/heads/main/Maxima%20Otimiza%C3%A7%C3%A3o.lua"
local PROFILES_FILE_NAME = "SilentHK_Profiles_User_" .. tostring(localPlayer.UserId) .. ".json"
local MEMORY_PROFILES_KEY = "__SilentHK_Profiles_Store_" .. tostring(localPlayer.UserId)

local function getUiParent(): Instance
	local ok, res = pcall(function()
		local fn = (type(gethui) == "function" and gethui) or nil
		return fn and fn() or CoreGui
	end)
	if ok and res then
		return res
	end
	return localPlayer:WaitForChild("PlayerGui")
end

local Fluent: any = nil
do
	local ok, mod = pcall(function()
		return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
	end)
	if ok and mod then
		Fluent = mod
	end
end

if not Fluent then
	warn("[FluentUI] Nao foi possivel carregar a biblioteca Fluent.")
	return
end

local state = {
	silentEnabled = false,
	aimbotEnabled = false,
	showSilentFov = false,
	showAimbotFov = false,
	espEnabled = false,
	espTeamCheck = true,
	espTracerEnabled = false,
	espShowName = true,
	espShowDistance = true,
	espShowHp = true,
	wallCheckHK = true,
	wallCheckAimbot = true,
	ignoreTeamHK = false,
	ignoreTeamAimbot = false,
	autoActivateLoaded = true,
	silentFov = 260,
	aimbotFov = 180,
	smoothness = 0.25,
	predictionHK = 0.16,
	predictionAimbot = 0.14,
	espMaxDistance = 800,
	hkMaxDistance = 900,
	aimbotMaxDistance = 700,
	targetPartHK = "Head",
	targetPartAimbot = "Head",
	espColor = Color3.fromRGB(85, 235, 165),
	focusEspColor = Color3.fromRGB(255, 75, 115),
	teamEspColor = Color3.fromRGB(95, 215, 255),
	espTracerColor = Color3.fromRGB(255, 75, 115),
	silentFovColor = Color3.fromRGB(85, 235, 165),
	aimbotFovColor = Color3.fromRGB(255, 195, 70),
}

type SavedProfileMap = { [string]: { [string]: any } }

local profileStore: {
	ownerUserId: number,
	autoStartName: string?,
	profiles: SavedProfileMap,
} = {
	ownerUserId = localPlayer.UserId,
	autoStartName = nil,
	profiles = {},
}

local selectedProfileName: string = ""
local draftProfileName: string = "Padrao"

local function colorToTable(c: Color3): { r: number, g: number, b: number }
	return {
		r = math.clamp(math.round(c.R * 255), 0, 255),
		g = math.clamp(math.round(c.G * 255), 0, 255),
		b = math.clamp(math.round(c.B * 255), 0, 255),
	}
end

local function tableToColor(t: any, fallback: Color3): Color3
	if type(t) == "table" and type(t.r) == "number" and type(t.g) == "number" and type(t.b) == "number" then
		return Color3.fromRGB(
			math.clamp(math.round(t.r), 0, 255),
			math.clamp(math.round(t.g), 0, 255),
			math.clamp(math.round(t.b), 0, 255)
		)
	end
	return fallback
end

local function buildSnapshot(): { [string]: any }
	return {
		silentEnabled = state.silentEnabled,
		aimbotEnabled = state.aimbotEnabled,
		showSilentFov = state.showSilentFov,
		showAimbotFov = state.showAimbotFov,
		espEnabled = state.espEnabled,
		espTeamCheck = state.espTeamCheck,
		espTracerEnabled = state.espTracerEnabled,
		espShowName = state.espShowName,
		espShowDistance = state.espShowDistance,
		espShowHp = state.espShowHp,
		wallCheckHK = state.wallCheckHK,
		wallCheckAimbot = state.wallCheckAimbot,
		ignoreTeamHK = state.ignoreTeamHK,
		ignoreTeamAimbot = state.ignoreTeamAimbot,
		autoActivateLoaded = state.autoActivateLoaded,
		silentFov = state.silentFov,
		aimbotFov = state.aimbotFov,
		smoothness = state.smoothness,
		predictionHK = state.predictionHK,
		predictionAimbot = state.predictionAimbot,
		espMaxDistance = state.espMaxDistance,
		hkMaxDistance = state.hkMaxDistance,
		aimbotMaxDistance = state.aimbotMaxDistance,
		targetPartHK = state.targetPartHK,
		targetPartAimbot = state.targetPartAimbot,
		espColor = colorToTable(state.espColor),
		focusEspColor = colorToTable(state.focusEspColor),
		teamEspColor = colorToTable(state.teamEspColor),
		espTracerColor = colorToTable(state.espTracerColor),
		silentFovColor = colorToTable(state.silentFovColor),
		aimbotFovColor = colorToTable(state.aimbotFovColor),
	}
end

local function hasFileApi(): boolean
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function persistProfiles(): boolean
	local encoded = HttpService:JSONEncode(profileStore)
	local env = (type(getgenv) == "function" and getgenv()) or nil
	if env then
		env[MEMORY_PROFILES_KEY] = encoded
	end
	if hasFileApi() then
		local ok = pcall(function()
			writefile(PROFILES_FILE_NAME, encoded)
		end)
		return ok
	end
	return env ~= nil
end

local function loadProfilesFromStorage()
	local raw: string? = nil
	if hasFileApi() then
		local exists = false
		pcall(function()
			exists = isfile(PROFILES_FILE_NAME)
		end)
		if exists then
			local ok, content = pcall(function()
				return readfile(PROFILES_FILE_NAME)
			end)
			if ok and type(content) == "string" and #content > 0 then
				raw = content
			end
		end
	end
	if not raw then
		local env = (type(getgenv) == "function" and getgenv()) or nil
		if env and type(env[MEMORY_PROFILES_KEY]) == "string" then
			raw = env[MEMORY_PROFILES_KEY]
		end
	end
	if not raw then
		return
	end

	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(decoded) ~= "table" then
		return
	end
	if decoded.ownerUserId ~= nil and tonumber(decoded.ownerUserId) ~= localPlayer.UserId then
		return
	end

	local cleanMap: SavedProfileMap = {}
	if type(decoded.profiles) == "table" then
		for k, v in pairs(decoded.profiles) do
			if type(k) == "string" and #k > 0 and type(v) == "table" then
				cleanMap[k] = v
			end
		end
	end
	profileStore.profiles = cleanMap

	if type(decoded.autoStartName) == "string" and cleanMap[decoded.autoStartName] ~= nil then
		profileStore.autoStartName = decoded.autoStartName
	else
		profileStore.autoStartName = nil
	end
end

local function getProfileNames(): { string }
	local names: { string } = {}
	for k in pairs(profileStore.profiles) do
		table.insert(names, k)
	end
	table.sort(names, function(a: string, b: string): boolean
		return string.lower(a) < string.lower(b)
	end)
	return names
end

local function applySnapshot(data: { [string]: any }, activateToggles: boolean)
	if type(data.autoActivateLoaded) == "boolean" then
		state.autoActivateLoaded = data.autoActivateLoaded
	end
	if type(data.espTeamCheck) == "boolean" then
		state.espTeamCheck = data.espTeamCheck
	elseif type(data.espShowTeam) == "boolean" then
		state.espTeamCheck = not data.espShowTeam
	end
	if type(data.espTracerEnabled) == "boolean" then
		state.espTracerEnabled = data.espTracerEnabled
	end
	if type(data.espShowName) == "boolean" then
		state.espShowName = data.espShowName
	end
	if type(data.espShowDistance) == "boolean" then
		state.espShowDistance = data.espShowDistance
	end
	if type(data.espShowHp) == "boolean" then
		state.espShowHp = data.espShowHp
	end
	if type(data.wallCheckHK) == "boolean" then
		state.wallCheckHK = data.wallCheckHK
	elseif type(data.wallCheck) == "boolean" then
		state.wallCheckHK = data.wallCheck
	end
	if type(data.wallCheckAimbot) == "boolean" then
		state.wallCheckAimbot = data.wallCheckAimbot
	end
	if type(data.ignoreTeamHK) == "boolean" then
		state.ignoreTeamHK = data.ignoreTeamHK
	end
	if type(data.ignoreTeamAimbot) == "boolean" then
		state.ignoreTeamAimbot = data.ignoreTeamAimbot
	end
	if type(data.silentFov) == "number" then
		state.silentFov = math.clamp(data.silentFov, 40, 600)
	end
	if type(data.aimbotFov) == "number" then
		state.aimbotFov = math.clamp(data.aimbotFov, 30, 600)
	end
	if type(data.smoothness) == "number" then
		state.smoothness = math.clamp(data.smoothness, 0.02, 1.0)
	end
	if type(data.predictionHK) == "number" then
		state.predictionHK = math.clamp(data.predictionHK, 0.0, 1.0)
	elseif type(data.prediction) == "number" then
		state.predictionHK = math.clamp(data.prediction, 0.0, 1.0)
	end
	if type(data.predictionAimbot) == "number" then
		state.predictionAimbot = math.clamp(data.predictionAimbot, 0.0, 1.0)
	end
	if type(data.espMaxDistance) == "number" then
		state.espMaxDistance = math.clamp(data.espMaxDistance, 20, 3500)
	end
	if type(data.hkMaxDistance) == "number" then
		state.hkMaxDistance = math.clamp(data.hkMaxDistance, 20, 3500)
	end
	if type(data.aimbotMaxDistance) == "number" then
		state.aimbotMaxDistance = math.clamp(data.aimbotMaxDistance, 20, 3500)
	end
	if type(data.targetPartHK) == "string" then
		state.targetPartHK = data.targetPartHK
	elseif type(data.targetPart) == "string" then
		state.targetPartHK = data.targetPart
	end
	if type(data.targetPartAimbot) == "string" then
		state.targetPartAimbot = data.targetPartAimbot
	end

	state.espColor = tableToColor(data.espColor or data.enemyEspColor, state.espColor)
	state.focusEspColor = tableToColor(data.focusEspColor, state.focusEspColor)
	state.teamEspColor = tableToColor(data.teamEspColor, state.teamEspColor)
	state.espTracerColor = tableToColor(data.espTracerColor, state.espTracerColor)
	state.silentFovColor = tableToColor(data.silentFovColor, state.silentFovColor)
	state.aimbotFovColor = tableToColor(data.aimbotFovColor, state.aimbotFovColor)

	if activateToggles then
		if type(data.silentEnabled) == "boolean" then
			state.silentEnabled = data.silentEnabled
		end
		if type(data.aimbotEnabled) == "boolean" then
			state.aimbotEnabled = data.aimbotEnabled
		end
		if type(data.showSilentFov) == "boolean" then
			state.showSilentFov = data.showSilentFov
		end
		if type(data.showAimbotFov) == "boolean" then
			state.showAimbotFov = data.showAimbotFov
		end
		if type(data.espEnabled) == "boolean" then
			state.espEnabled = data.espEnabled
		end
	end
end

loadProfilesFromStorage()

if profileStore.autoStartName and profileStore.profiles[profileStore.autoStartName] then
	selectedProfileName = profileStore.autoStartName
	draftProfileName = profileStore.autoStartName
	local autoSnap = profileStore.profiles[profileStore.autoStartName]
	local shouldActivate = if type(autoSnap.autoActivateLoaded) == "boolean" then autoSnap.autoActivateLoaded else true
	applySnapshot(autoSnap, shouldActivate)
else
	local names = getProfileNames()
	if #names > 0 then
		selectedProfileName = names[1]
		draftProfileName = names[1]
	end
end

local Win: any = Fluent:CreateWindow({
	Title = "SilentHK + Aimbot",
	SubTitle = "Fluent UI",
	TabWidth = 150,
	Size = UDim2.fromOffset(560, 440),
	Acrylic = false,
	Theme = "Dark",
})

local uiParent = getUiParent()
local Minimizado = false

local floatGui = Instance.new("ScreenGui")
floatGui.Name = "SilentHK_Float_TB"
floatGui.ResetOnSpawn = false
floatGui.IgnoreGuiInset = true
floatGui.DisplayOrder = 1000
floatGui.Parent = uiParent

local TB = Instance.new("TextButton")
TB.Name = "TB"
TB.Size = UDim2.fromOffset(124, 38)
TB.Position = UDim2.new(0, 16, 0.45, 0)
TB.BackgroundColor3 = Color3.fromRGB(24, 29, 40)
TB.TextColor3 = Color3.fromRGB(240, 248, 255)
TB.Font = Enum.Font.GothamBold
TB.TextSize = 11
TB.Text = "MINIMIZAR UI"
TB.Active = true
TB.Parent = floatGui
Instance.new("UICorner", TB).CornerRadius = UDim.new(0, 8)

local tbStroke = Instance.new("UIStroke")
tbStroke.Color = Color3.fromRGB(85, 235, 165)
tbStroke.Thickness = 1.4
tbStroke.Parent = TB

local fovGui = Instance.new("ScreenGui")
fovGui.Name = "SilentHK_Fluent_FOVs"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.Parent = uiParent

local espFolder = Instance.new("Folder")
espFolder.Name = "HK_ESP_Highlights"
espFolder.Parent = uiParent

local infoGui = Instance.new("ScreenGui")
infoGui.Name = "SilentHK_ESP_Info"
infoGui.ResetOnSpawn = false
infoGui.IgnoreGuiInset = true
infoGui.Parent = uiParent

local tracerGui = Instance.new("ScreenGui")
tracerGui.Name = "SilentHK_ESP_Tracers"
tracerGui.ResetOnSpawn = false
tracerGui.IgnoreGuiInset = true
tracerGui.Parent = uiParent

local lookedTracerLine = Instance.new("Frame")
lookedTracerLine.Name = "LookedPlayerTracer"
lookedTracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
lookedTracerLine.BorderSizePixel = 0
lookedTracerLine.Visible = false
lookedTracerLine.Parent = tracerGui

local function setFluentWindowVisible(visible: boolean)
	pcall(function()
		if Win and Win.Root then
			Win.Root.Visible = visible
		end
	end)
	for _, child in ipairs(uiParent:GetChildren()) do
		if child:IsA("ScreenGui") and child ~= floatGui and child ~= fovGui and child ~= infoGui and child ~= tracerGui then
			if string.find(string.lower(child.Name), "fluent") then
				child.Enabled = visible
			end
		end
	end
	local pg = localPlayer:FindFirstChild("PlayerGui")
	if pg then
		for _, child in ipairs(pg:GetChildren()) do
			if child:IsA("ScreenGui") and child ~= floatGui and child ~= fovGui and child ~= infoGui and child ~= tracerGui then
				if string.find(string.lower(child.Name), "fluent") then
					child.Enabled = visible
				end
			end
		end
	end
end

local function applyMinimizedState(minimized: boolean)
	Minimizado = minimized
	local showWindow = not Minimizado
	TB.Text = if Minimizado then "ABRIR UI" else "MINIMIZAR UI"
	setFluentWindowVisible(showWindow)
end

local silentFovCircle = Instance.new("Frame")
silentFovCircle.Name = "SilentHKFovCircle"
silentFovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
silentFovCircle.BackgroundTransparency = 1
silentFovCircle.Visible = state.showSilentFov
silentFovCircle.Parent = fovGui
Instance.new("UICorner", silentFovCircle).CornerRadius = UDim.new(1, 0)

local silentFovStroke = Instance.new("UIStroke")
silentFovStroke.Color = state.silentFovColor
silentFovStroke.Thickness = 1.6
silentFovStroke.Parent = silentFovCircle

local aimbotFovCircle = Instance.new("Frame")
aimbotFovCircle.Name = "AimbotFovCircle"
aimbotFovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
aimbotFovCircle.BackgroundTransparency = 1
aimbotFovCircle.Visible = state.aimbotEnabled and state.showAimbotFov
aimbotFovCircle.Parent = fovGui
Instance.new("UICorner", aimbotFovCircle).CornerRadius = UDim.new(1, 0)

local aimbotFovStroke = Instance.new("UIStroke")
aimbotFovStroke.Color = state.aimbotFovColor
aimbotFovStroke.Thickness = 1.4
aimbotFovStroke.Transparency = 0.2
aimbotFovStroke.Parent = aimbotFovCircle

type EspVisualSet = {
	highlight: Highlight,
	topLabel: TextLabel,
	sideHpLabel: TextLabel,
	sideHpBarBg: Frame,
	sideHpBarFill: Frame,
}

local visualMap: { [Instance]: EspVisualSet } = {}
local lookedTarget: Instance? = nil
local lookedWorldPos: Vector3? = nil

local function isSameTeam(plr: Player?): boolean
	return plr ~= nil and localPlayer.Team ~= nil and plr.Team == localPlayer.Team
end

local function isValidAimTarget(plr: Player, ignoreTeam: boolean): boolean
	if plr == localPlayer then
		return false
	end
	if ignoreTeam and isSameTeam(plr) then
		return false
	end
	return true
end

local function getLocalOrigin(cam: Camera): Vector3
	local myChar = localPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if myRoot and myRoot:IsA("BasePart") then
		return myRoot.Position
	end
	return cam.CFrame.Position
end

local function hideVisualSet(set: EspVisualSet)
	set.highlight.Enabled = false
	set.topLabel.Visible = false
	set.sideHpBarBg.Visible = false
	set.sideHpLabel.Visible = false
end

local function destroyVisualFor(key: Instance)
	local existing = visualMap[key]
	if existing then
		existing.highlight:Destroy()
		existing.topLabel:Destroy()
		existing.sideHpLabel:Destroy()
		existing.sideHpBarBg:Destroy()
		visualMap[key] = nil
	end
end

local function clearAllEsp()
	lookedTarget = nil
	lookedWorldPos = nil
	for key in pairs(visualMap) do
		destroyVisualFor(key)
	end
	lookedTracerLine.Visible = false
end

local function ensureVisualSet(key: Instance, displayName: string): EspVisualSet
	local existing = visualMap[key]
	if existing then
		return existing
	end

	local highlight = Instance.new("Highlight")
	highlight.Name = "ESP_" .. displayName
	highlight.OutlineTransparency = 0.15
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Enabled = false
	highlight.Parent = espFolder

	local topLabel = Instance.new("TextLabel")
	topLabel.Name = "ESPTop_" .. displayName
	topLabel.AnchorPoint = Vector2.new(0.5, 1)
	topLabel.Size = UDim2.fromOffset(180, 14)
	topLabel.BackgroundTransparency = 1
	topLabel.TextStrokeTransparency = 0.25
	topLabel.TextStrokeColor3 = Color3.fromRGB(10, 12, 18)
	topLabel.Font = Enum.Font.GothamBold
	topLabel.TextSize = 11
	topLabel.BorderSizePixel = 0
	topLabel.Visible = false
	topLabel.Parent = infoGui

	local sideHpLabel = Instance.new("TextLabel")
	sideHpLabel.Name = "ESPHpText_" .. displayName
	sideHpLabel.AnchorPoint = Vector2.new(0, 0.5)
	sideHpLabel.Size = UDim2.fromOffset(36, 14)
	sideHpLabel.BackgroundTransparency = 1
	sideHpLabel.TextStrokeTransparency = 0.25
	sideHpLabel.TextStrokeColor3 = Color3.fromRGB(10, 12, 18)
	sideHpLabel.Font = Enum.Font.GothamBold
	sideHpLabel.TextSize = 10
	sideHpLabel.TextXAlignment = Enum.TextXAlignment.Left
	sideHpLabel.BorderSizePixel = 0
	sideHpLabel.Visible = false
	sideHpLabel.Parent = infoGui

	local sideHpBarBg = Instance.new("Frame")
	sideHpBarBg.Name = "ESPHpBar_" .. displayName
	sideHpBarBg.AnchorPoint = Vector2.new(0, 0.5)
	sideHpBarBg.Size = UDim2.fromOffset(3, 22)
	sideHpBarBg.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
	sideHpBarBg.BackgroundTransparency = 0.35
	sideHpBarBg.BorderSizePixel = 0
	sideHpBarBg.Visible = false
	sideHpBarBg.Parent = infoGui
	Instance.new("UICorner", sideHpBarBg).CornerRadius = UDim.new(0, 2)

	local sideHpBarFill = Instance.new("Frame")
	sideHpBarFill.Name = "Fill"
	sideHpBarFill.Size = UDim2.new(1, 0, 1, 0)
	sideHpBarFill.BorderSizePixel = 0
	sideHpBarFill.Parent = sideHpBarBg
	Instance.new("UICorner", sideHpBarFill).CornerRadius = UDim.new(0, 2)

	local set: EspVisualSet = {
		highlight = highlight,
		topLabel = topLabel,
		sideHpLabel = sideHpLabel,
		sideHpBarBg = sideHpBarBg,
		sideHpBarFill = sideHpBarFill,
	}
	visualMap[key] = set
	return set
end

type EspCandidate = {
	key: Instance,
	model: Model,
	title: string,
	plr: Player?,
	hum: Humanoid,
	root: BasePart,
	focusPart: BasePart,
	dist3D: number,
	sameTeam: boolean,
}

local function collectAllEspTargets(cam: Camera): { EspCandidate }
	local list: { EspCandidate } = {}
	local origin = getLocalOrigin(cam)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == localPlayer then
			continue
		end
		local sameTeam = isSameTeam(plr)
		if state.espTeamCheck and sameTeam then
			continue
		end
		local char = plr.Character
		if not char or not char.Parent then
			continue
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		local head = char:FindFirstChild("Head")
		local focusPart: BasePart? = if head and head:IsA("BasePart") then head elseif root and root:IsA("BasePart") then root else nil
		if hum and hum.Health > 0 and root and root:IsA("BasePart") and focusPart then
			local dist3D = (root.Position - origin).Magnitude
			if dist3D <= state.espMaxDistance then
				local _, onScreen = cam:WorldToViewportPoint(root.Position)
				if onScreen then
					table.insert(list, {
						key = plr,
						model = char,
						title = plr.DisplayName,
						plr = plr,
						hum = hum,
						root = root,
						focusPart = focusPart,
						dist3D = dist3D,
						sameTeam = sameTeam,
					})
				end
			end
		end
	end

	return list
end

local function findLookedCandidate(cam: Camera, candidates: { EspCandidate }): EspCandidate?
	local camPos = cam.CFrame.Position
	local camDir = cam.CFrame.LookVector.Unit
	local best: EspCandidate? = nil
	local bestDot = 0.965

	for _, cand in ipairs(candidates) do
		local toTarget = cand.focusPart.Position - camPos
		if toTarget.Magnitude > 0.001 then
			local dot = camDir:Dot(toTarget.Unit)
			if dot >= bestDot then
				bestDot = dot
				best = cand
			end
		end
	end

	return best
end

local function getCandidateColor(cand: EspCandidate, isLooked: boolean): Color3
	if cand.sameTeam then
		return state.teamEspColor
	end
	if isLooked then
		return state.focusEspColor
	end
	return state.espColor
end

local function updateLookedTracer(cam: Camera)
	if not state.espEnabled or not state.espTracerEnabled or not lookedTarget or not lookedWorldPos then
		lookedTracerLine.Visible = false
		return
	end

	local screenPt, onScreen = cam:WorldToViewportPoint(lookedWorldPos)
	if not onScreen or screenPt.Z <= 0 then
		lookedTracerLine.Visible = false
		return
	end

	local startPt = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5 + 22)
	local targetScreen = Vector2.new(screenPt.X, screenPt.Y)
	local delta = targetScreen - startPt
	local len = delta.Magnitude
	if len <= 2 then
		lookedTracerLine.Visible = false
		return
	end

	local mid = (startPt + targetScreen) * 0.5
	lookedTracerLine.BackgroundColor3 = state.espTracerColor
	lookedTracerLine.Size = UDim2.fromOffset(len, 1.5)
	lookedTracerLine.Position = UDim2.fromOffset(mid.X, mid.Y)
	lookedTracerLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	lookedTracerLine.Visible = true
end

local function renderCandidateEsp(cand: EspCandidate, cam: Camera, isLooked: boolean)
	local col = getCandidateColor(cand, isLooked)
	local set = ensureVisualSet(cand.key, cand.title)

	set.highlight.Adornee = cand.model
	set.highlight.FillColor = col
	set.highlight.OutlineColor = col
	set.highlight.FillTransparency = if isLooked then 0.60 else 0.82
	set.highlight.Enabled = true

	local topParts: { string } = {}
	if state.espShowName then
		table.insert(topParts, cand.title)
	end
	if state.espShowDistance then
		table.insert(topParts, tostring(math.round(cand.dist3D)) .. "m")
	end

	local topText = table.concat(topParts, " · ")
	local topPt, topOnScreen = cam:WorldToViewportPoint(cand.focusPart.Position)
	if topText ~= "" and topOnScreen and topPt.Z > 0 then
		set.topLabel.Text = topText
		set.topLabel.TextColor3 = col
		set.topLabel.Position = UDim2.fromOffset(topPt.X, topPt.Y - 12)
		set.topLabel.Visible = true
	else
		set.topLabel.Visible = false
	end

	local centerPt, centerOnScreen = cam:WorldToViewportPoint(cand.root.Position)
	if state.espShowHp and centerOnScreen and centerPt.Z > 0 then
		local maxHp = math.max(1, cand.hum.MaxHealth)
		local ratio = math.clamp(cand.hum.Health / maxHp, 0, 1)
		local hpNum = math.max(0, math.round(cand.hum.Health))
		local hpColor = Color3.fromRGB(255, 85, 110):Lerp(Color3.fromRGB(95, 240, 150), ratio)

		local sideX = centerPt.X + 16
		local sideY = centerPt.Y

		set.sideHpBarBg.Position = UDim2.fromOffset(sideX, sideY)
		set.sideHpBarFill.BackgroundColor3 = hpColor
		set.sideHpBarFill.Size = UDim2.new(1, 0, ratio, 0)
		set.sideHpBarFill.Position = UDim2.new(0, 0, 1 - ratio, 0)
		set.sideHpBarBg.Visible = true

		set.sideHpLabel.Text = tostring(hpNum)
		set.sideHpLabel.TextColor3 = hpColor
		set.sideHpLabel.Position = UDim2.fromOffset(sideX + 6, sideY)
		set.sideHpLabel.Visible = true
	else
		set.sideHpBarBg.Visible = false
		set.sideHpLabel.Visible = false
	end
end

local function refreshAllEsp()
	local cam = Workspace.CurrentCamera
	if not state.espEnabled or not cam then
		clearAllEsp()
		return
	end

	local allCandidates = collectAllEspTargets(cam)
	local looked = findLookedCandidate(cam, allCandidates)
	lookedTarget = if looked then looked.key else nil
	lookedWorldPos = if looked then looked.focusPart.Position else nil

	local activeKeys: { [Instance]: boolean } = {}
	for _, cand in ipairs(allCandidates) do
		activeKeys[cand.key] = true
		renderCandidateEsp(cand, cam, lookedTarget == cand.key)
	end

	for key, set in pairs(visualMap) do
		if not activeKeys[key] then
			hideVisualSet(set)
		end
	end

	updateLookedTracer(cam)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
local rayExclude: { Instance } = {}

local hookInstalled = false
local inHook = false
local oldNamecall: ((...any) -> ...any)? = nil
local cachedSilentPos: Vector3? = nil
local cachedAimbotPos: Vector3? = nil
local lastAimScan = 0
local lastEspScan = 0

local function isClearShot(camPos: Vector3, partPos: Vector3, predPos: Vector3, targetChar: Model, useWallCheck: boolean): boolean
	if not useWallCheck then
		return true
	end
	table.clear(rayExclude)
	if localPlayer.Character then
		table.insert(rayExclude, localPlayer.Character)
	end
	rayParams.FilterDescendantsInstances = rayExclude

	local deltaPart = partPos - camPos
	if deltaPart.Magnitude > 0.05 then
		local hitPart = Workspace:Raycast(camPos, deltaPart, rayParams)
		if hitPart and not hitPart.Instance:IsDescendantOf(targetChar) then
			return false
		end
	end

	local deltaPred = predPos - camPos
	if deltaPred.Magnitude > 0.05 then
		local hitPred = Workspace:Raycast(camPos, deltaPred, rayParams)
		if hitPred and not hitPred.Instance:IsDescendantOf(targetChar) then
			return false
		end
	end

	return true
end

local function resolveTargetPart(char: Model, preferredName: string): BasePart?
	local preferred = char:FindFirstChild(preferredName)
	if preferred and preferred:IsA("BasePart") then
		return preferred
	end
	local head = char:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function computePredictedPoint(part: BasePart, root: BasePart?, dist3D: number, predSec: number): Vector3
	local partVel = part.AssemblyLinearVelocity
	local rootVel = if root then root.AssemblyLinearVelocity else partVel
	local blendedVel = if rootVel.Magnitude > partVel.Magnitude then partVel:Lerp(rootVel, 0.55) else partVel
	local speedScale = 1 + math.clamp(blendedVel.Magnitude / 36, 0, 0.65)
	local distScale = 1 + math.clamp(dist3D / 140, 0, 0.45)
	local effectiveLead = predSec * speedScale * distScale
	return part.Position + (blendedVel * effectiveLead)
end

local function findExactTarget(
	maxFovRadius: number,
	maxDist: number,
	ignoreTeam: boolean,
	partName: string,
	predSec: number,
	useWallCheck: boolean
): (Player?, Vector3?)
	local cam = Workspace.CurrentCamera
	if not cam then
		return nil, nil
	end

	local origin = getLocalOrigin(cam)
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local radiusPx = maxFovRadius * (cam.ViewportSize.Y / 720)

	local bestPlr: Player? = nil
	local bestPos: Vector3? = nil
	local bestScore = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if not isValidAimTarget(plr, ignoreTeam) then
			continue
		end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local part = char and resolveTargetPart(char, partName)
		if char and hum and hum.Health > 0 and part then
			local rootPart = char:FindFirstChild("HumanoidRootPart")
			local root: BasePart? = if rootPart and rootPart:IsA("BasePart") then rootPart else nil
			local dist3D = (part.Position - origin).Magnitude
			if dist3D > maxDist then
				continue
			end

			local pred = computePredictedPoint(part, root, dist3D, predSec)
			local screenPt, onScreen = cam:WorldToViewportPoint(pred)
			if not onScreen or screenPt.Z <= 0 then
				screenPt, onScreen = cam:WorldToViewportPoint(part.Position)
				if not onScreen or screenPt.Z <= 0 then
					continue
				end
			end

			local pxDist = (Vector2.new(screenPt.X, screenPt.Y) - center).Magnitude
			if pxDist <= radiusPx and isClearShot(cam.CFrame.Position, part.Position, pred, char, useWallCheck) then
				local score = pxDist + (dist3D * 0.12)
				if score < bestScore then
					bestScore = score
					bestPlr = plr
					bestPos = pred
				end
			end
		end
	end

	return bestPlr, bestPos
end

local function scanAimTargets()
	if state.silentEnabled then
		local _, hkPos = findExactTarget(
			state.silentFov,
			state.hkMaxDistance,
			state.ignoreTeamHK,
			state.targetPartHK,
			state.predictionHK,
			state.wallCheckHK
		)
		cachedSilentPos = hkPos
	else
		cachedSilentPos = nil
	end

	if state.aimbotEnabled then
		local _, abPos = findExactTarget(
			state.aimbotFov,
			state.aimbotMaxDistance,
			state.ignoreTeamAimbot,
			state.targetPartAimbot,
			state.predictionAimbot,
			state.wallCheckAimbot
		)
		cachedAimbotPos = abPos
	else
		cachedAimbotPos = nil
	end
end

local function scanTargets()
	scanAimTargets()
	refreshAllEsp()
end

local function computePreciseDirection(originPos: Vector3, aimPos: Vector3, fallbackDir: Vector3?): Vector3
	local delta = aimPos - originPos
	if delta.Magnitude > 0.0001 then
		return delta.Unit
	end
	if fallbackDir and fallbackDir.Magnitude > 0.0001 then
		return fallbackDir.Unit
	end
	return Vector3.new(0, 0, -1)
end

local function installHKHook()
	if hookInstalled then
		return
	end
	local env = (type(getgenv) == "function" and getgenv()) or nil
	local hookFn = (env and type(env.hookmetamethod) == "function" and env.hookmetamethod)
		or (type(hookmetamethod) == "function" and hookmetamethod)
	local getNamecall = (env and type(env.getnamecallmethod) == "function" and env.getnamecallmethod)
		or (type(getnamecallmethod) == "function" and getnamecallmethod)
	local checkCallerFn = (env and type(env.checkcaller) == "function" and env.checkcaller)
		or (type(checkcaller) == "function" and checkcaller)

	if not hookFn or not getNamecall then
		warn("[SilentHK] hookmetamethod ou getnamecallmethod indisponivel.")
		return
	end

	hookInstalled = true
	oldNamecall = hookFn(game, "__namecall", function(self: Instance, ...: any)
		if inHook or not state.silentEnabled or self ~= Workspace or not cachedSilentPos then
			return oldNamecall(self, ...)
		end
		if checkCallerFn and checkCallerFn() then
			return oldNamecall(self, ...)
		end

		local aimPos = cachedSilentPos
		inHook = true
		local method = getNamecall()

		if method == "Raycast" then
			local args = { ... }
			if typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
				local orig: Vector3 = args[1]
				local oldVec: Vector3 = args[2]
				if oldVec.Magnitude >= 4 then
					local dir = computePreciseDirection(orig, aimPos, oldVec)
					args[2] = dir * oldVec.Magnitude
					inHook = false
					return oldNamecall(self, table.unpack(args))
				end
			end
		elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
			local args = { ... }
			if typeof(args[1]) == "Ray" then
				local oldRay: Ray = args[1]
				if oldRay.Direction.Magnitude >= 4 then
					local dir = computePreciseDirection(oldRay.Origin, aimPos, oldRay.Direction)
					args[1] = Ray.new(oldRay.Origin, dir * oldRay.Direction.Magnitude)
					inHook = false
					return oldNamecall(self, table.unpack(args))
				end
			end
		end

		inHook = false
		return oldNamecall(self, ...)
	end)
end

local syncingUi = true

local TabSilentHK = Win:AddTab({ Title = "SilentAim HK", Icon = "" })
local TabAimbot = Win:AddTab({ Title = "Aimbot", Icon = "" })
local TabVisuals = Win:AddTab({ Title = "Visuals", Icon = "" })
local TabConfig = Win:AddTab({ Title = "Config", Icon = "" })

local tSilent = TabSilentHK:AddToggle("SilentAimHK", { Title = "Ativar SilentAim HK", Default = state.silentEnabled })
local tShowSilentFov = TabSilentHK:AddToggle("ShowSilentFOV", { Title = "Mostrar FOV Silent HK", Default = state.showSilentFov })
local sSilentFov = TabSilentHK:AddSlider("SilentFOV", {
	Title = "Raio FOV Silent HK",
	Min = 40,
	Max = 600,
	Default = state.silentFov,
	Rounding = 0,
	Callback = function(v: number)
		state.silentFov = v
		scanAimTargets()
	end,
})
local sDetectHK = TabSilentHK:AddSlider("DetectDistHK", {
	Title = "Distancia Alvo Silent HK (studs)",
	Min = 20,
	Max = 3500,
	Default = state.hkMaxDistance,
	Rounding = 0,
	Callback = function(v: number)
		state.hkMaxDistance = v
		scanAimTargets()
	end,
})
local sPredHK = TabSilentHK:AddSlider("PredictionHK", {
	Title = "Prediction HK (x0.01s)",
	Min = 0,
	Max = 100,
	Default = math.round(state.predictionHK * 100),
	Rounding = 0,
	Callback = function(v: number)
		state.predictionHK = v / 100
	end,
})
local dPartHK = TabSilentHK:AddDropdown("TargetPartHK", {
	Title = "Parte do Corpo HK",
	Values = { "Head", "HumanoidRootPart", "UpperTorso" },
	Default = state.targetPartHK,
	Callback = function(v: string)
		state.targetPartHK = v
		scanAimTargets()
	end,
})
local tWallHK = TabSilentHK:AddToggle("WallCheckHK", { Title = "WallCheck HK", Default = state.wallCheckHK })
local tTeamHK = TabSilentHK:AddToggle("IgnoreTeamHK", { Title = "Team Check HK (Ignorar Time)", Default = state.ignoreTeamHK })

local tAimbot = TabAimbot:AddToggle("AimbotActive", { Title = "Ativar Aimbot", Default = state.aimbotEnabled })
local tShowAimFov = TabAimbot:AddToggle("ShowAimbotFOV", { Title = "Mostrar FOV Aimbot", Default = state.showAimbotFov })
local sAimFov = TabAimbot:AddSlider("AimbotFOV", {
	Title = "Raio FOV Aimbot",
	Min = 30,
	Max = 600,
	Default = state.aimbotFov,
	Rounding = 0,
	Callback = function(v: number)
		state.aimbotFov = v
		scanAimTargets()
	end,
})
local sDetectAim = TabAimbot:AddSlider("DetectDistAimbot", {
	Title = "Distancia Alvo Aimbot (studs)",
	Min = 20,
	Max = 3500,
	Default = state.aimbotMaxDistance,
	Rounding = 0,
	Callback = function(v: number)
		state.aimbotMaxDistance = v
		scanAimTargets()
	end,
})
local sPredAimbot = TabAimbot:AddSlider("PredictionAimbot", {
	Title = "Prediction Aimbot (x0.01s)",
	Min = 0,
	Max = 100,
	Default = math.round(state.predictionAimbot * 100),
	Rounding = 0,
	Callback = function(v: number)
		state.predictionAimbot = v / 100
	end,
})
local dPartAimbot = TabAimbot:AddDropdown("TargetPartAimbot", {
	Title = "Parte do Corpo Aimbot",
	Values = { "Head", "HumanoidRootPart", "UpperTorso" },
	Default = state.targetPartAimbot,
	Callback = function(v: string)
		state.targetPartAimbot = v
		scanAimTargets()
	end,
})
local sSmooth = TabAimbot:AddSlider("AimSmooth", {
	Title = "Suavidade Aimbot (%)",
	Min = 2,
	Max = 100,
	Default = math.round(state.smoothness * 100),
	Rounding = 0,
	Callback = function(v: number)
		state.smoothness = v / 100
	end,
})
local tWallAimbot = TabAimbot:AddToggle("WallCheckAimbot", { Title = "WallCheck Aimbot", Default = state.wallCheckAimbot })
local tTeamAim = TabAimbot:AddToggle("IgnoreTeamAimbot", { Title = "Team Check Aimbot (Ignorar Time)", Default = state.ignoreTeamAimbot })

local tEsp = TabVisuals:AddToggle("MasterESP", { Title = "Ativar ESP", Default = state.espEnabled })
local tEspTeamCheck = TabVisuals:AddToggle("ESPTeamCheck", { Title = "Team Check ESP (Ignorar Time)", Default = state.espTeamCheck })
local tEspTracer = TabVisuals:AddToggle("ESPTracer", { Title = "Linha ao Olhar para o Alvo", Default = state.espTracerEnabled })
local tEspName = TabVisuals:AddToggle("ESPShowName", { Title = "ESP Nome (Em Cima)", Default = state.espShowName })
local tEspDistTag = TabVisuals:AddToggle("ESPShowDistTag", { Title = "ESP Distancia (Em Cima)", Default = state.espShowDistance })
local tEspHp = TabVisuals:AddToggle("ESPShowHP", { Title = "ESP Vida (Do Lado)", Default = state.espShowHp })
local sEspDist = TabVisuals:AddSlider("ESPDist", {
	Title = "Distancia Maxima ESP (studs)",
	Min = 20,
	Max = 3500,
	Default = state.espMaxDistance,
	Rounding = 0,
	Callback = function(v: number)
		state.espMaxDistance = v
		refreshAllEsp()
	end,
})
local espColorPicker = TabVisuals:AddColorpicker("EspColor", {
	Title = "Cor ESP",
	Default = state.espColor,
})
local focusColorPicker = TabVisuals:AddColorpicker("FocusEspColor", {
	Title = "Cor ESP ao Olhar",
	Default = state.focusEspColor,
})
local teamColorPicker = TabVisuals:AddColorpicker("TeamEspColor", {
	Title = "Cor ESP Time",
	Default = state.teamEspColor,
})
local tracerColorPicker = TabVisuals:AddColorpicker("EspTracerColor", {
	Title = "Cor Linha Alvo Olhado",
	Default = state.espTracerColor,
})
local silentFovColorPicker = TabVisuals:AddColorpicker("SilentFovColor", {
	Title = "Cor FOV Silent HK",
	Default = state.silentFovColor,
})
local aimbotFovColorPicker = TabVisuals:AddColorpicker("AimbotFovColor", {
	Title = "Cor FOV Aimbot",
	Default = state.aimbotFovColor,
})

local function syncControlsFromState()
	syncingUi = true
	pcall(function() tSilent:SetValue(state.silentEnabled) end)
	pcall(function() tShowSilentFov:SetValue(state.showSilentFov) end)
	pcall(function() sSilentFov:SetValue(state.silentFov) end)
	pcall(function() sDetectHK:SetValue(state.hkMaxDistance) end)
	pcall(function() sPredHK:SetValue(math.round(state.predictionHK * 100)) end)
	pcall(function() dPartHK:SetValue(state.targetPartHK) end)
	pcall(function() tWallHK:SetValue(state.wallCheckHK) end)
	pcall(function() tTeamHK:SetValue(state.ignoreTeamHK) end)

	pcall(function() tAimbot:SetValue(state.aimbotEnabled) end)
	pcall(function() tShowAimFov:SetValue(state.showAimbotFov) end)
	pcall(function() sAimFov:SetValue(state.aimbotFov) end)
	pcall(function() sDetectAim:SetValue(state.aimbotMaxDistance) end)
	pcall(function() sPredAimbot:SetValue(math.round(state.predictionAimbot * 100)) end)
	pcall(function() dPartAimbot:SetValue(state.targetPartAimbot) end)
	pcall(function() sSmooth:SetValue(math.round(state.smoothness * 100)) end)
	pcall(function() tWallAimbot:SetValue(state.wallCheckAimbot) end)
	pcall(function() tTeamAim:SetValue(state.ignoreTeamAimbot) end)

	pcall(function() tEsp:SetValue(state.espEnabled) end)
	pcall(function() tEspTeamCheck:SetValue(state.espTeamCheck) end)
	pcall(function() tEspTracer:SetValue(state.espTracerEnabled) end)
	pcall(function() tEspName:SetValue(state.espShowName) end)
	pcall(function() tEspDistTag:SetValue(state.espShowDistance) end)
	pcall(function() tEspHp:SetValue(state.espShowHp) end)
	pcall(function() sEspDist:SetValue(state.espMaxDistance) end)
	pcall(function() espColorPicker:SetValue(state.espColor) end)
	pcall(function() focusColorPicker:SetValue(state.focusEspColor) end)
	pcall(function() teamColorPicker:SetValue(state.teamEspColor) end)
	pcall(function() tracerColorPicker:SetValue(state.espTracerColor) end)
	pcall(function() silentFovColorPicker:SetValue(state.silentFovColor) end)
	pcall(function() aimbotFovColorPicker:SetValue(state.aimbotFovColor) end)

	silentFovCircle.Visible = state.showSilentFov
	aimbotFovCircle.Visible = state.aimbotEnabled and state.showAimbotFov
	if state.silentEnabled then
		installHKHook()
	end
	scanTargets()
	syncingUi = false
end

tSilent:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.silentEnabled = v
	if v then
		installHKHook()
		scanAimTargets()
	else
		cachedSilentPos = nil
	end
end)

tShowSilentFov:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.showSilentFov = v
	silentFovCircle.Visible = v
end)

tWallHK:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.wallCheckHK = v
	scanAimTargets()
end)

tTeamHK:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.ignoreTeamHK = v
	scanAimTargets()
end)

tAimbot:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.aimbotEnabled = v
	aimbotFovCircle.Visible = v and state.showAimbotFov
	if v then
		scanAimTargets()
	else
		cachedAimbotPos = nil
	end
end)

tShowAimFov:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.showAimbotFov = v
	aimbotFovCircle.Visible = v and state.aimbotEnabled
end)

tWallAimbot:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.wallCheckAimbot = v
	scanAimTargets()
end)

tTeamAim:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.ignoreTeamAimbot = v
	scanAimTargets()
end)

tEsp:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.espEnabled = v
	refreshAllEsp()
end)

tEspTeamCheck:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.espTeamCheck = v
	refreshAllEsp()
end)

tEspTracer:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.espTracerEnabled = v
	refreshAllEsp()
end)

tEspName:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.espShowName = v
	refreshAllEsp()
end)

tEspDistTag:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.espShowDistance = v
	refreshAllEsp()
end)

tEspHp:OnChanged(function(v: boolean)
	if syncingUi then return end
	state.espShowHp = v
	refreshAllEsp()
end)

espColorPicker:OnChanged(function()
	if syncingUi then return end
	state.espColor = espColorPicker.Value
	refreshAllEsp()
end)

focusColorPicker:OnChanged(function()
	if syncingUi then return end
	state.focusEspColor = focusColorPicker.Value
	refreshAllEsp()
end)

teamColorPicker:OnChanged(function()
	if syncingUi then return end
	state.teamEspColor = teamColorPicker.Value
	refreshAllEsp()
end)

tracerColorPicker:OnChanged(function()
	if syncingUi then return end
	state.espTracerColor = tracerColorPicker.Value
	refreshAllEsp()
end)

silentFovColorPicker:OnChanged(function()
	if syncingUi then return end
	state.silentFovColor = silentFovColorPicker.Value
end)

aimbotFovColorPicker:OnChanged(function()
	if syncingUi then return end
	state.aimbotFovColor = aimbotFovColorPicker.Value
end)

local initialNames = getProfileNames()
if #initialNames == 0 then
	table.insert(initialNames, "(Nenhuma salva)")
end

local profileDropdown = TabConfig:AddDropdown("SavedProfilesList", {
	Title = "Lista de Configs Salvas",
	Values = initialNames,
	Default = if selectedProfileName ~= "" then selectedProfileName else initialNames[1],
	Callback = function(v: string)
		if v ~= "(Nenhuma salva)" and profileStore.profiles[v] then
			selectedProfileName = v
			draftProfileName = v
			applySnapshot(profileStore.profiles[v], state.autoActivateLoaded)
			syncControlsFromState()
		end
	end,
})

local function refreshProfileDropdown(preferName: string?)
	local names = getProfileNames()
	if #names == 0 then
		selectedProfileName = ""
		pcall(function()
			profileDropdown:SetValues({ "(Nenhuma salva)" })
			profileDropdown:SetValue("(Nenhuma salva)")
		end)
		return
	end
	local target = preferName
	if not target or not profileStore.profiles[target] then
		target = if profileStore.autoStartName and profileStore.profiles[profileStore.autoStartName] then profileStore.autoStartName else names[1]
	end
	selectedProfileName = target
	pcall(function()
		profileDropdown:SetValues(names)
		profileDropdown:SetValue(target)
	end)
end

TabConfig:AddInput("ProfileNameInput", {
	Title = "Nome da Config",
	Default = draftProfileName,
	Placeholder = "Ex: Legit, Rage, Rank...",
	Callback = function(v: string)
		local trimmed = string.match(v, "^%s*(.-)%s*$") or ""
		if #trimmed > 0 then
			draftProfileName = trimmed
		end
	end,
})

TabConfig:AddToggle("AutoActivateOnLoad", {
	Title = "Ativar Funcoes ao Carregar Config",
	Default = state.autoActivateLoaded,
}):OnChanged(function(v: boolean)
	state.autoActivateLoaded = v
end)

TabConfig:AddButton({
	Title = "Salvar na Lista",
	Callback = function()
		local name = if #draftProfileName > 0 then draftProfileName else ("Config_" .. tostring(os.time()))
		profileStore.profiles[name] = buildSnapshot()
		if not profileStore.autoStartName then
			profileStore.autoStartName = name
		end
		local ok = persistProfiles()
		refreshProfileDropdown(name)
		Fluent:Notify({
			Title = "Lista de Configs",
			Content = if ok then ("Salvo '" .. name .. "' na sua lista.") else "Falha ao salvar.",
			Duration = 3,
		})
	end,
})

TabConfig:AddButton({
	Title = "Definir Selecionada como Auto-Iniciar",
	Callback = function()
		if selectedProfileName == "" or not profileStore.profiles[selectedProfileName] then
			Fluent:Notify({ Title = "Auto-Iniciar", Content = "Selecione uma config salva na lista.", Duration = 3 })
			return
		end
		profileStore.autoStartName = selectedProfileName
		persistProfiles()
		Fluent:Notify({
			Title = "Auto-Iniciar Definido",
			Content = "'" .. selectedProfileName .. "' vai iniciar sozinha ao executar o script.",
			Duration = 3,
		})
	end,
})

TabConfig:AddButton({
	Title = "Remover Auto-Iniciar",
	Callback = function()
		profileStore.autoStartName = nil
		persistProfiles()
		Fluent:Notify({
			Title = "Auto-Iniciar Removido",
			Content = "Nenhuma config iniciara sozinha na proxima execucao.",
			Duration = 3,
		})
	end,
})

TabConfig:AddButton({
	Title = "Apagar Config Selecionada",
	Callback = function()
		if selectedProfileName == "" or not profileStore.profiles[selectedProfileName] then
			Fluent:Notify({ Title = "Apagar Config", Content = "Nenhuma config selecionada para apagar.", Duration = 3 })
			return
		end
		local removedName = selectedProfileName
		profileStore.profiles[removedName] = nil
		if profileStore.autoStartName == removedName then
			profileStore.autoStartName = nil
		end
		persistProfiles()
		refreshProfileDropdown(nil)
		Fluent:Notify({
			Title = "Config Apagada",
			Content = "'" .. removedName .. "' removida da sua lista.",
			Duration = 3,
		})
	end,
})

TabConfig:AddButton({
	Title = "Maxima Otimizacao",
	Callback = function()
		task.spawn(function()
			local ok, err = pcall(function()
				loadstring(game:HttpGet(MAXIMA_OTIMIZACAO_URL))()
			end)
			if ok then
				Fluent:Notify({ Title = "Maxima Otimizacao", Content = "Script de otimizacao executado.", Duration = 3 })
			else
				warn("[MaximaOtimizacao] Erro:", tostring(err))
				Fluent:Notify({ Title = "Maxima Otimizacao", Content = "Falha ao carregar. Veja o console.", Duration = 4 })
			end
		end)
	end,
})

local conns: { RBXScriptConnection } = {}
local draggingTB = false
local movedTB = false
local dragStart = Vector3.zero
local startPos = UDim2.new()

table.insert(conns, TB.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingTB = true
		movedTB = false
		dragStart = input.Position
		startPos = TB.Position
	end
end))

table.insert(conns, UserInputService.InputChanged:Connect(function(input: InputObject)
	if draggingTB and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		if delta.Magnitude > 6 then
			movedTB = true
		end
		TB.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end))

table.insert(conns, UserInputService.InputEnded:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if draggingTB then
			draggingTB = false
			if not movedTB then
				applyMinimizedState(not Minimizado)
			end
		end
	end
end))

table.insert(conns, Players.PlayerRemoving:Connect(function(plr: Player)
	destroyVisualFor(plr)
	if lookedTarget == plr then
		lookedTarget = nil
		lookedWorldPos = nil
	end
end))

table.insert(conns, RunService.RenderStepped:Connect(function(dt: number)
	local now = os.clock()
	if (state.silentEnabled or state.aimbotEnabled) and (now - lastAimScan >= 0.015) then
		lastAimScan = now
		scanAimTargets()
	end
	if state.espEnabled and (now - lastEspScan >= 0.06) then
		lastEspScan = now
		refreshAllEsp()
	elseif not state.espEnabled and next(visualMap) ~= nil then
		clearAllEsp()
	end

	silentFovStroke.Color = state.silentFovColor
	aimbotFovStroke.Color = state.aimbotFovColor

	if state.aimbotEnabled and cachedAimbotPos then
		local cam = Workspace.CurrentCamera
		if cam then
			local safeDt = math.clamp(dt, 1 / 240, 0.05)
			local aggroBoost = math.clamp(state.smoothness * 28, 0.8, 28)
			local stepAlpha = 1 - math.exp(-aggroBoost * safeDt)
			local currentPos = cam.CFrame.Position
			local targetLook = CFrame.lookAt(currentPos, cachedAimbotPos)
			local currentLook = CFrame.lookAt(currentPos, currentPos + cam.CFrame.LookVector)
			local blendedLook = currentLook:Lerp(targetLook, math.clamp(stepAlpha, 0.05, 1))
			cam.CFrame = CFrame.new(currentPos) * blendedLook.Rotation
		end
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		lookedTracerLine.Visible = false
		return
	end
	local center = UDim2.fromOffset(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local scale = cam.ViewportSize.Y / 720

	silentFovCircle.Visible = state.showSilentFov
	if silentFovCircle.Visible then
		local diam = state.silentFov * scale * 2
		silentFovCircle.Size = UDim2.fromOffset(diam, diam)
		silentFovCircle.Position = center
	end

	aimbotFovCircle.Visible = state.aimbotEnabled and state.showAimbotFov
	if aimbotFovCircle.Visible then
		local aimDiam = state.aimbotFov * scale * 2
		aimbotFovCircle.Size = UDim2.fromOffset(aimDiam, aimDiam)
		aimbotFovCircle.Position = center
	end

	if state.espEnabled then
		updateLookedTracer(cam)
	else
		lookedTracerLine.Visible = false
	end
end))

syncControlsFromState()
refreshProfileDropdown(selectedProfileName)

Win:SelectTab(1)
Fluent:Notify({
	Title = "SilentHK + Aimbot",
	Content = if profileStore.autoStartName then ("Auto-iniciado: " .. profileStore.autoStartName) else "ESP com Team Check, Cor do Time e tamanho fixo.",
	Duration = 3,
})
