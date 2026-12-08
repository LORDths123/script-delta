local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = localPlayer:WaitForChild("PlayerGui")

local env = (typeof(getgenv) == "function" and getgenv()) or _G
if type(env.__THS_SEMI_ADMIN_STOP) == "function" then
	pcall(env.__THS_SEMI_ADMIN_STOP)
end

local UI = {}
local Mod = {}
local hasDrawing = (type(Drawing) == "table" and type(Drawing.new) == "function")

local function safeClipboardSet(text)
	if type(setclipboard) == "function" then
		pcall(setclipboard, tostring(text))
		return true
	end
	return false
end

local function safeDrawingNew(drawType, props)
	if not hasDrawing then
		return nil
	end
	local ok, obj = pcall(function()
		local inst = Drawing.new(drawType)
		if props then
			for k, v in pairs(props) do
				inst[k] = v
			end
		end
		return inst
	end)
	return ok and obj or nil
end

local function safeDrawingHide(obj)
	if obj then
		pcall(function()
			obj.Visible = false
		end)
	end
end

local function safeDrawingRemove(obj)
	if obj then
		pcall(function()
			obj.Visible = false
			obj:Remove()
		end)
	end
end

-- 1. Carregamento Velvet UI com fallback garantido
local Velvet = nil
do
	local ok, lib = pcall(function()
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/DexCodeSX/Velvet/main/Library.lua"))()
	end)
	if ok and type(lib) == "table" and type(lib.CreateWindow) == "function" then
		Velvet = lib
	end
end

if not Velvet then
	Velvet = {
		CreateWindow = function(_, opts)
			local gui = Instance.new("ScreenGui")
			gui.Name = "VelvetFallbackUI"
			gui.ResetOnSpawn = false
			gui.DisplayOrder = 20
			gui.Parent = playerGui

			local main = Instance.new("Frame")
			main.Size = UDim2.fromOffset(310, 350)
			main.Position = UDim2.fromOffset(20, 90)
			main.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
			main.BorderSizePixel = 0
			main.Active = true
			main.Draggable = true
			main.Parent = gui
			Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -16, 0, 28)
			titleLbl.Position = UDim2.fromOffset(8, 4)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Text = (opts and opts.Title) or "Semi-Admin"
			titleLbl.TextColor3 = Color3.fromRGB(245, 247, 255)
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 14
			titleLbl.Parent = main

			local tabBar = Instance.new("Frame")
			tabBar.Size = UDim2.new(1, -16, 0, 26)
			tabBar.Position = UDim2.fromOffset(8, 34)
			tabBar.BackgroundTransparency = 1
			tabBar.Parent = main

			local tabLayout = Instance.new("UIListLayout")
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabLayout.Padding = UDim.new(0, 4)
			tabLayout.Parent = tabBar

			local pagesFolder = Instance.new("Frame")
			pagesFolder.Size = UDim2.new(1, -16, 1, -68)
			pagesFolder.Position = UDim2.fromOffset(8, 64)
			pagesFolder.BackgroundTransparency = 1
			pagesFolder.Parent = main

			local tabs = {}

			local function makeSection(parentScroll)
				local sec = Instance.new("Frame")
				sec.AutomaticSize = Enum.AutomaticSize.Y
				sec.Size = UDim2.new(1, -6, 0, 0)
				sec.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
				sec.BorderSizePixel = 0
				sec.Parent = parentScroll
				Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 6)

				local lay = Instance.new("UIListLayout")
				lay.Padding = UDim.new(0, 4)
				lay.Parent = sec

				local pad = Instance.new("UIPadding")
				pad.PaddingTop = UDim.new(0, 6)
				pad.PaddingBottom = UDim.new(0, 6)
				pad.PaddingLeft = UDim.new(0, 6)
				pad.PaddingRight = UDim.new(0, 6)
				pad.Parent = sec

				return {
					AddToggle = function(_, _, cfg)
						local stateVal = cfg and (cfg.Default == true) or false
						local btn = Instance.new("TextButton")
						btn.Size = UDim2.new(1, 0, 0, 26)
						btn.BackgroundColor3 = stateVal and Color3.fromRGB(65, 95, 175) or Color3.fromRGB(38, 42, 54)
						btn.Text = ((cfg and cfg.Text) or "Toggle") .. ": " .. (stateVal and "ON" or "OFF")
						btn.TextColor3 = Color3.fromRGB(245, 247, 255)
						btn.Font = Enum.Font.GothamBold
						btn.TextSize = 11
						btn.BorderSizePixel = 0
						btn.Parent = sec
						btn.MouseButton1Click:Connect(function()
							stateVal = not stateVal
							btn.BackgroundColor3 = stateVal and Color3.fromRGB(65, 95, 175) or Color3.fromRGB(38, 42, 54)
							btn.Text = ((cfg and cfg.Text) or "Toggle") .. ": " .. (stateVal and "ON" or "OFF")
							if cfg and cfg.Callback then
								cfg.Callback(stateVal)
							end
						end)
					end,
					AddSlider = function(_, _, cfg)
						local cur = (cfg and (cfg.Default or cfg.Min)) or 20
						local minV = (cfg and cfg.Min) or 10
						local maxV = (cfg and cfg.Max) or 100
						local stepV = (cfg and cfg.Step) or 8
						local btn = Instance.new("TextButton")
						btn.Size = UDim2.new(1, 0, 0, 26)
						btn.BackgroundColor3 = Color3.fromRGB(34, 38, 49)
						btn.Text = ((cfg and cfg.Text) or "Valor") .. ": " .. tostring(cur) .. " (Toque p/ +" .. tostring(stepV) .. ")"
						btn.TextColor3 = Color3.fromRGB(220, 230, 255)
						btn.Font = Enum.Font.Gotham
						btn.TextSize = 11
						btn.BorderSizePixel = 0
						btn.Parent = sec
						btn.MouseButton1Click:Connect(function()
							cur += stepV
							if cur > maxV then
								cur = minV
							end
							btn.Text = ((cfg and cfg.Text) or "Valor") .. ": " .. tostring(cur) .. " (Toque p/ +" .. tostring(stepV) .. ")"
							if cfg and cfg.Callback then
								cfg.Callback(cur)
							end
						end)
					end,
					AddButton = function(_, cfg)
						local btn = Instance.new("TextButton")
						btn.Size = UDim2.new(1, 0, 0, 26)
						btn.BackgroundColor3 = Color3.fromRGB(52, 58, 76)
						btn.Text = (cfg and cfg.Text) or "Botao"
						btn.TextColor3 = Color3.fromRGB(255, 255, 255)
						btn.Font = Enum.Font.GothamBold
						btn.TextSize = 11
						btn.BorderSizePixel = 0
						btn.Parent = sec
						btn.MouseButton1Click:Connect(function()
							if cfg and cfg.Callback then
								cfg.Callback()
							end
						end)
					end,
				}
			end

			return {
				AddTab = function(_, tabName)
					local scroll = Instance.new("ScrollingFrame")
					scroll.Size = UDim2.fromScale(1, 1)
					scroll.CanvasSize = UDim2.fromOffset(0, 480)
					scroll.ScrollBarThickness = 3
					scroll.BackgroundTransparency = 1
					scroll.Visible = (#tabs == 0)
					scroll.Parent = pagesFolder

					local sLay = Instance.new("UIListLayout")
					sLay.Padding = UDim.new(0, 6)
					sLay.Parent = scroll

					local tabBtn = Instance.new("TextButton")
					tabBtn.Size = UDim2.fromOffset(92, 24)
					tabBtn.BackgroundColor3 = (#tabs == 0) and Color3.fromRGB(75, 100, 180) or Color3.fromRGB(35, 39, 50)
					tabBtn.Text = tabName
					tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
					tabBtn.Font = Enum.Font.GothamBold
					tabBtn.TextSize = 11
					tabBtn.BorderSizePixel = 0
					tabBtn.Parent = tabBar

					table.insert(tabs, { btn = tabBtn, page = scroll })

					tabBtn.MouseButton1Click:Connect(function()
						for _, t in ipairs(tabs) do
							t.page.Visible = (t.page == scroll)
							t.btn.BackgroundColor3 = (t.btn == tabBtn) and Color3.fromRGB(75, 100, 180) or Color3.fromRGB(35, 39, 50)
						end
					end)

					return {
						AddSection = function()
							return makeSection(scroll)
						end,
					}
				end,
			}
		end,
	}
end

local function safeAddToggle(section, id, cfg)
	if not section or type(section.AddToggle) ~= "function" then
		return
	end
	pcall(function()
		section:AddToggle(id, cfg)
	end)
end

local function safeAddSlider(section, id, cfg)
	if not section or type(section.AddSlider) ~= "function" then
		return
	end
	pcall(function()
		section:AddSlider(id, cfg)
	end)
end

local function safeAddButton(section, cfg)
	if not section or type(section.AddButton) ~= "function" then
		return
	end
	pcall(function()
		section:AddButton(cfg)
	end)
end

-- 2. Configuracoes e estado geral
local CFG = {
	TRAIL_STYLES = { "Passos MM2", "Linha Solida", "Pontilhado" },
	LINE_ORIGINS = { "Baixo", "Meio", "Cima" },
	BOX_STYLES = { "Cantos", "Cheia" },
	LOCAL_TRAIL_COLOR = Color3.fromRGB(235, 165, 255),
	SELF_ESP_COLOR = Color3.fromRGB(255, 255, 255),
	TOOL_ESP_COLOR = Color3.fromRGB(255, 195, 65),
	EXPOSED_GREEN_COLOR = Color3.fromRGB(45, 255, 110),
	BLACKLIST_RED_COLOR = Color3.fromRGB(255, 35, 55),
	MINI_BAR_ESP_COLOR = Color3.fromRGB(255, 185, 45),
	DEFAULT_BOX_COLOR = Color3.fromRGB(225, 210, 255),
	DEFAULT_LINE_COLOR = Color3.fromRGB(165, 130, 255),
	SKELETON_LINKS_R15 = {
		{ "Head", "UpperTorso" },
		{ "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "LeftUpperArm" },
		{ "LeftUpperArm", "LeftLowerArm" },
		{ "LeftLowerArm", "LeftHand" },
		{ "UpperTorso", "RightUpperArm" },
		{ "RightUpperArm", "RightLowerArm" },
		{ "RightLowerArm", "RightHand" },
		{ "LowerTorso", "LeftUpperLeg" },
		{ "LeftUpperLeg", "LeftLowerLeg" },
		{ "LeftLowerLeg", "LeftFoot" },
		{ "LowerTorso", "RightUpperLeg" },
		{ "RightUpperLeg", "RightLowerLeg" },
		{ "RightLowerLeg", "RightFoot" },
	},
	SKELETON_LINKS_R6 = {
		{ "Head", "Torso" },
		{ "Torso", "Left Arm" },
		{ "Torso", "Right Arm" },
		{ "Torso", "Left Leg" },
		{ "Torso", "Right Leg" },
	},
	BODY_PART_NAMES = {
		"Head", "UpperTorso", "LowerTorso", "Torso",
		"LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm",
		"RightUpperArm", "RightLowerArm", "RightHand", "Right Arm",
		"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg",
		"RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg",
	},
	DISTINCT_NEON_COLORS = {
		Color3.fromRGB(255, 45, 85), Color3.fromRGB(0, 255, 220), Color3.fromRGB(255, 230, 0),
		Color3.fromRGB(145, 75, 255), Color3.fromRGB(45, 255, 95), Color3.fromRGB(255, 125, 20),
		Color3.fromRGB(30, 145, 255), Color3.fromRGB(255, 55, 185), Color3.fromRGB(165, 255, 30),
		Color3.fromRGB(0, 205, 255), Color3.fromRGB(255, 80, 140), Color3.fromRGB(115, 255, 195),
		Color3.fromRGB(255, 185, 45), Color3.fromRGB(110, 95, 255), Color3.fromRGB(235, 255, 110),
		Color3.fromRGB(255, 55, 45), Color3.fromRGB(55, 255, 155), Color3.fromRGB(205, 85, 255),
		Color3.fromRGB(255, 150, 75), Color3.fromRGB(65, 195, 255), Color3.fromRGB(255, 105, 220),
		Color3.fromRGB(195, 255, 65), Color3.fromRGB(255, 95, 95), Color3.fromRGB(40, 235, 255),
		Color3.fromRGB(175, 125, 255), Color3.fromRGB(255, 210, 85), Color3.fromRGB(80, 255, 120),
		Color3.fromRGB(255, 70, 175), Color3.fromRGB(95, 165, 255), Color3.fromRGB(220, 255, 145),
		Color3.fromRGB(255, 105, 55), Color3.fromRGB(60, 255, 235), Color3.fromRGB(155, 80, 255),
		Color3.fromRGB(255, 240, 125),
	},
}

local state = {
	flyArmed = false,
	flyActive = false,
	glideActive = false,
	hoverLockActive = false,
	hoverTargetY = nil,
	keepFlyingOnGround = false,

	powerButtonsFloatVisible = false,
	powerDialOpen = false,
	powerDialMode = "SPEED",
	speedPowerEnabled = false,
	speedPowerValue = 36,
	jumpPowerValue = 75,
	baseWalkSpeed = nil,
	baseJumpPower = nil,

	shiftLockEnabled = false,
	shiftLockFloatVisible = false,
	flySpeed = 32,
	glideFallSpeed = 1.6,
	flyVerticalAxis = 0,

	noclipEnabled = false,
	noPlayerCollideEnabled = false,
	stealthModEnabled = false,
	invisibleEnabled = false,

	trailEnabled = false,
	onlyLocalPlayer = false,
	styleIndex = 1,
	stepStride = 1.85,
	lineMinDist = 0.35,
	dotMinDist = 0.75,
	airStepMinDist = 0.35,
	footSideOffset = 0.42,
	tickInterval = 0.02,
	floorRayDist = 42.0,
	yOffset = -2.05,

	-- Flags do seu boneco (ou padrao quando espOthersUseMyEsp = true)
	espEnabled = false,
	espBox2D = true,
	boxStyleIndex = 1,
	espLine = true,
	lineOriginIndex = 1,
	espName = true,
	espDistance = true,
	espExposedGreen = true,
	espAura = true,
	espSkeleton = true,
	espBodyParts = true,
	espShowHandTool = true,

	-- Flags independentes para os outros jogadores quando espOthersUseMyEsp = false
	othersEspBox2D = true,
	othersEspLine = true,
	othersEspName = true,
	othersEspDistance = true,
	othersEspAura = true,
	othersEspSkeleton = true,
	othersEspBodyParts = true,
	othersEspShowHandTool = true,

	-- Configuracao propria do ESP da mini barra (•••)
	miniBarEspConfig = {
		box2D = true,
		line = true,
		name = true,
		distance = true,
		aura = true,
		skeleton = true,
		bodyParts = true,
		showHandTool = true,
	},

	espSelfInGeneral = true,
	espOthersUseMyEsp = false,
	espMaxDistance = math.huge,
	espInterval = 0.02,

	spectateEnabled = false,
	spectateTarget = nil,
	spectateWindowOpen = false,
	spectateEnforceUntil = 0,
	spectateLongRangeMode = false,
	spectateCamDist = 11,
	spectateCamHeight = 3.2,
	spectateYaw = 0,
	spectatePitch = -0.18,
	lastSpectatePos = nil,
	sortByDistance = false,
	menuTargetPlayer = nil,
	searchFilter = "",

	freeCamEnabled = false,
	freeCamSpeed = 52,
	freeCamSensitivity = 0.0038,
	freeCamYaw = 0,
	freeCamPitch = 0,
	freeCamPos = nil,
	lastStreamRequestPos = nil,
	lastStreamRequestAt = 0,
	streamRequestInFlight = false,
	savedFreeCamWalkSpeed = nil,
	savedFreeCamJumpPower = nil,

	fpsMsWindowOpen = true,
}

local runtime = {
	playerStates = {},
	espEntries = {},
	hiddenEspPlayers = {},
	miniBarEspUsers = {}, -- [UserId] = true
	blacklistedUsers = {}, -- [UserId] = true
	lastKnownPositions = {}, -- [UserId] = Vector3
	usedColorKeys = {},
	connections = {},
	charHookConns = {},
	invisWatchConns = {},
	savedInvisProps = {},
	thumbnailCache = {},
	rootTrailFolder = nil,
	espAuraFolder = nil,
	rayFilterDirty = true,
	lastTrailTick = 0,
	lastEspTick = 0,
	lastStatsTick = 0,
	lastSpectateStreamAt = 0,
	lastAnchorScanAt = 0,
	fpsFrames = 0,
	fpsLastSample = os.clock(),
	currentFps = 60,
	smoothedMs = 16,
	activeFlyVerticalInput = nil,
	activePowerInput = nil,
	maxVerticalOffset = 38,
}

local trailRayParams = RaycastParams.new()
trailRayParams.FilterType = Enum.RaycastFilterType.Exclude
trailRayParams.IgnoreWater = true

local visRayParams = RaycastParams.new()
visRayParams.FilterType = Enum.RaycastFilterType.Exclude
visRayParams.IgnoreWater = true

local function getActiveCamera()
	local cur = workspace.CurrentCamera
	if cur then
		camera = cur
	end
	return camera
end

-- Funcoes base e utilidades ADM de servidor publico
function Mod.requestAreaStreamNear(pos, now, minInterval, minMove)
	if not pos or state.streamRequestInFlight then
		return
	end
	local movedEnough = (not state.lastStreamRequestPos) or ((pos - state.lastStreamRequestPos).Magnitude >= (minMove or 20))
	local intervalElapsed = (now - state.lastStreamRequestAt) >= (minInterval or 0.14)
	if not movedEnough and not intervalElapsed then
		return
	end
	state.lastStreamRequestAt = now
	state.lastStreamRequestPos = pos
	state.streamRequestInFlight = true
	task.spawn(function()
		pcall(function()
			if typeof(localPlayer.RequestStreamAroundAsync) == "function" then
				localPlayer:RequestStreamAroundAsync(pos)
			end
		end)
		state.streamRequestInFlight = false
	end)
end

function Mod.requestFreeCamAreaStream(pos, now, forceRefresh)
	Mod.requestAreaStreamNear(pos, now, if forceRefresh then 0.8 else 0.18, 20)
end

function Mod.extractCharacterPos(target)
	if not target or target.Parent ~= Players then
		return nil
	end
	local char = target.Character
	if not char or not char.Parent then
		return nil
	end
	local root = char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("Head")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
		or char:FindFirstChildWhichIsA("BasePart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	local okPivot, pivotCf = pcall(function()
		return char:GetPivot()
	end)
	if okPivot and typeof(pivotCf) == "CFrame" then
		return pivotCf.Position
	end
	return nil
end

function Mod.refreshKnownPlayerAnchors()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Parent == Players then
			local livePos = Mod.extractCharacterPos(plr)
			if livePos then
				runtime.lastKnownPositions[plr.UserId] = livePos
				if plr == state.spectateTarget then
					state.lastSpectatePos = livePos
				end
			end
		end
	end
end

function Mod.getTargetAnchorPos(target)
	if not target or target.Parent ~= Players then
		return state.lastSpectatePos
	end
	local livePos = Mod.extractCharacterPos(target)
	if livePos then
		runtime.lastKnownPositions[target.UserId] = livePos
		if target == state.spectateTarget then
			state.lastSpectatePos = livePos
		end
		return livePos
	end
	local savedPos = runtime.lastKnownPositions[target.UserId]
	if savedPos then
		if target == state.spectateTarget then
			state.lastSpectatePos = savedPos
		end
		return savedPos
	end
	return if target == state.spectateTarget then state.lastSpectatePos else nil
end

function Mod.getPlayerDistanceStuds(target)
	local cam = getActiveCamera()
	local myPos = Mod.getTargetAnchorPos(localPlayer) or (cam and cam.CFrame.Position)
	local targetPos = Mod.getTargetAnchorPos(target)
	if myPos and targetPos then
		return math.floor((targetPos - myPos).Magnitude)
	end
	return nil
end

function Mod.teleportToPlayer(target)
	if not target or target == localPlayer or target.Parent ~= Players then
		return false
	end
	local pos = Mod.getTargetAnchorPos(target)
	if not pos then
		return false
	end
	Mod.requestAreaStreamNear(pos, os.clock(), 0, 0)
	task.wait(0.06)
	local freshPos = Mod.getTargetAnchorPos(target) or pos
	local myChar = localPlayer.Character
	local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("UpperTorso") or myChar:FindFirstChild("Torso"))
	if myRoot and myRoot:IsA("BasePart") then
		local dest = freshPos + Vector3.new(0, 3.5, 4.5)
		pcall(function()
			if myChar and myChar.PrimaryPart then
				myChar:PivotTo(CFrame.lookAt(dest, freshPos + Vector3.new(0, 1.5, 0)))
			else
				myRoot.CFrame = CFrame.lookAt(dest, freshPos + Vector3.new(0, 1.5, 0))
			end
		end)
		return true
	end
	return false
end

function Mod.tryPullPlayer(target)
	if not target or typeof(target) ~= "Instance" or not target:IsA("Player") or target == localPlayer or target.Parent ~= Players then
		return false, "Alvo invalido"
	end
	local myChar = localPlayer.Character
	local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("UpperTorso") or myChar:FindFirstChild("Torso"))
	if not myRoot or not myRoot:IsA("BasePart") then
		return false, "Seu personagem nao carregou"
	end
	local destCf = myRoot.CFrame * CFrame.new(0, 0, -4.5)

	-- Tenta RemoteEvents de admin presentes em ReplicatedStorage com seguranca
	local dispatchedEvent = false
	local okSearch, descendants = pcall(function()
		return ReplicatedStorage:GetDescendants()
	end)
	if okSearch and type(descendants) == "table" then
		for _, obj in ipairs(descendants) do
			if obj and obj.Parent and obj:IsA("RemoteEvent") then
				local n = string.lower(tostring(obj.Name))
				if string.find(n, "bring", 1, true) or string.find(n, "pull", 1, true) or string.find(n, "admin", 1, true) then
					pcall(function()
						obj:FireServer("Bring", target)
					end)
					pcall(function()
						obj:FireServer(target, destCf)
					end)
					dispatchedEvent = true
				end
			end
		end
	end

	-- Tenta mover o personagem alvo se existir e o cliente tiver posse/acesso
	local tChar = target.Character
	if tChar and tChar.Parent then
		local tRoot = tChar:FindFirstChild("HumanoidRootPart") or tChar:FindFirstChild("UpperTorso") or tChar:FindFirstChild("Torso")
		if tRoot and tRoot:IsA("BasePart") then
			local okMove = pcall(function()
				if tChar.PrimaryPart then
					tChar:PivotTo(destCf)
				else
					tRoot.CFrame = destCf
				end
			end)
			if okMove then
				local afterPos = Mod.extractCharacterPos(target)
				if afterPos and (afterPos - destCf.Position).Magnitude <= 14 then
					return true, "Puxado com sucesso"
				end
			end
		end
	end

	if dispatchedEvent then
		return true, "Comando enviado (sujeito ao servidor)"
	end
	return false, "Servidor protege outro jogador (sem evento)"
end

function Mod.cleanupLocalVisualEffects()
	local removedCount = 0
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Explosion") then
			local parentModel = obj:FindFirstAncestorOfClass("Model")
			local isPlayerChar = false
			if parentModel then
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr.Character == parentModel then
						isPlayerChar = true
						break
					end
				end
			end
			if not isPlayerChar then
				local ok = pcall(function()
					if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
						obj.Enabled = false
					end
					obj:Destroy()
				end)
				if ok then
					removedCount += 1
				end
			end
		end
	end
	return removedCount
end

function Mod.resetAllPlayerStatesSafely()
	if state.freeCamEnabled then
		Mod.setFreeCamEnabled(false)
	end
	Mod.stopSpectate()
	Mod.disarmFly()
	state.noclipEnabled = false
	state.noPlayerCollideEnabled = false
	state.stealthModEnabled = false
	Mod.setInvisible(false)
	state.speedPowerEnabled = false
	state.shiftLockEnabled = false
	Mod.refreshShiftLockFloatVisual()
	Mod.refreshFlyFloatVisual()
	Mod.restoreNormalCamera()

	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.AutoRotate = true
		if state.baseWalkSpeed ~= nil then
			hum.WalkSpeed = state.baseWalkSpeed
		else
			hum.WalkSpeed = 16
		end
		if state.baseJumpPower ~= nil then
			hum.JumpPower = state.baseJumpPower
		end
	end
end

function Mod.applyFreeCamCharacterPause(active)
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if active then
		if hum then
			if state.savedFreeCamWalkSpeed == nil then
				state.savedFreeCamWalkSpeed = hum.WalkSpeed
			end
			if state.savedFreeCamJumpPower == nil then
				state.savedFreeCamJumpPower = hum.JumpPower
			end
			hum.WalkSpeed = 0
			hum.JumpPower = 0
		end
		if root and root:IsA("BasePart") then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
	else
		if hum then
			if state.savedFreeCamWalkSpeed ~= nil then
				hum.WalkSpeed = state.savedFreeCamWalkSpeed
			elseif state.speedPowerEnabled then
				hum.WalkSpeed = state.speedPowerValue
			end
			if state.savedFreeCamJumpPower ~= nil then
				hum.JumpPower = state.savedFreeCamJumpPower
			end
		end
		state.savedFreeCamWalkSpeed = nil
		state.savedFreeCamJumpPower = nil
	end
end

function Mod.setCharacterPhysicsLock(char, locked)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hum.Parent then
		return
	end
	if locked then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Physics)
		end)
		if root and root:IsA("BasePart") then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
	else
		pcall(function()
			if hum:GetState() == Enum.HumanoidStateType.Physics then
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end
		end)
	end
end

function Mod.captureAndApplySpeedPower()
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if state.baseWalkSpeed == nil then
		state.baseWalkSpeed = hum.WalkSpeed
	end
	if state.speedPowerEnabled then
		hum.WalkSpeed = state.speedPowerValue
	elseif state.baseWalkSpeed ~= nil then
		hum.WalkSpeed = state.baseWalkSpeed
	end
end

function Mod.applyJumpPowerToHumanoid(hum, boostImpulse)
	if not hum then
		return
	end
	if state.baseJumpPower == nil then
		state.baseJumpPower = hum.JumpPower
	end
	hum.UseJumpPower = true
	hum.JumpPower = state.jumpPowerValue
	if boostImpulse then
		local root = hum.Parent and hum.Parent:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			Mod.setCharacterPhysicsLock(hum.Parent, false)
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, state.jumpPowerValue, root.AssemblyLinearVelocity.Z)
		end
	end
end

-- 3. Botoes flutuantes
do
	UI.flyFloatGui = Instance.new("ScreenGui")
	UI.flyFloatGui.Name = "SemiAdminFlyFloatGui"
	UI.flyFloatGui.ResetOnSpawn = false
	UI.flyFloatGui.DisplayOrder = 25
	UI.flyFloatGui.Enabled = false
	UI.flyFloatGui.Parent = playerGui

	UI.flyFloatContainer = Instance.new("Frame")
	UI.flyFloatContainer.Size = UDim2.fromOffset(112, 184)
	UI.flyFloatContainer.Position = UDim2.new(0.79, -56, 0.26, -92)
	UI.flyFloatContainer.BackgroundTransparency = 1
	UI.flyFloatContainer.Active = true
	UI.flyFloatContainer.Draggable = true
	UI.flyFloatContainer.Parent = UI.flyFloatGui

	local function makeFlyBtn(yPos, bg, text, textSize, strokeColor, strokeThick)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(112, 40)
		btn.Position = UDim2.fromOffset(0, yPos)
		btn.BackgroundColor3 = bg
		btn.Text = text
		btn.TextColor3 = Color3.fromRGB(220, 235, 255)
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = textSize
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = true
		btn.Parent = UI.flyFloatContainer
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
		local st = Instance.new("UIStroke")
		st.Color = strokeColor
		st.Thickness = strokeThick
		st.Parent = btn
		return btn, st
	end

	UI.flyFloatBtn, UI.flyFloatStroke = makeFlyBtn(0, Color3.fromRGB(45, 130, 225), "FLY", 13, Color3.fromRGB(165, 215, 255), 1.6)
	UI.flyFloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.glideFloatBtn, UI.glideFloatStroke = makeFlyBtn(46, Color3.fromRGB(36, 42, 56), "PLANAR", 13, Color3.fromRGB(115, 135, 175), 1.4)
	UI.hoverFloatBtn, UI.hoverFloatStroke = makeFlyBtn(92, Color3.fromRGB(36, 42, 56), "PARADO", 13, Color3.fromRGB(115, 135, 175), 1.4)
	UI.keepGroundFloatBtn, UI.keepGroundFloatStroke = makeFlyBtn(138, Color3.fromRGB(36, 42, 56), "CHAO: PARA", 11, Color3.fromRGB(115, 135, 175), 1.4)

	UI.verticalStickPad = Instance.new("Frame")
	UI.verticalStickPad.Name = "VerticalFlyAnalogPad"
	UI.verticalStickPad.Size = UDim2.fromOffset(72, 134)
	UI.verticalStickPad.Position = UDim2.fromOffset(-82, 12)
	UI.verticalStickPad.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	UI.verticalStickPad.BackgroundTransparency = 0.22
	UI.verticalStickPad.BorderSizePixel = 0
	UI.verticalStickPad.Active = true
	UI.verticalStickPad.Parent = UI.flyFloatContainer
	Instance.new("UICorner", UI.verticalStickPad).CornerRadius = UDim.new(0, 16)

	local vStroke = Instance.new("UIStroke")
	vStroke.Color = Color3.fromRGB(95, 145, 235)
	vStroke.Thickness = 1.5
	vStroke.Parent = UI.verticalStickPad

	local upHint = Instance.new("TextLabel")
	upHint.Size = UDim2.new(1, 0, 0, 16)
	upHint.Position = UDim2.fromOffset(0, 4)
	upHint.BackgroundTransparency = 1
	upHint.Text = "SUBIR"
	upHint.TextColor3 = Color3.fromRGB(165, 215, 255)
	upHint.Font = Enum.Font.GothamBold
	upHint.TextSize = 9
	upHint.Parent = UI.verticalStickPad

	local downHint = Instance.new("TextLabel")
	downHint.Size = UDim2.new(1, 0, 0, 16)
	downHint.Position = UDim2.new(0, 0, 1, -20)
	downHint.BackgroundTransparency = 1
	downHint.Text = "DESCER"
	downHint.TextColor3 = Color3.fromRGB(165, 215, 255)
	downHint.Font = Enum.Font.GothamBold
	downHint.TextSize = 9
	downHint.Parent = UI.verticalStickPad

	UI.verticalThumb = Instance.new("TextButton")
	UI.verticalThumb.Size = UDim2.fromOffset(42, 42)
	UI.verticalThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
	UI.verticalThumb.BackgroundColor3 = Color3.fromRGB(55, 130, 230)
	UI.verticalThumb.Text = "↕"
	UI.verticalThumb.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.verticalThumb.Font = Enum.Font.GothamBlack
	UI.verticalThumb.TextSize = 18
	UI.verticalThumb.BorderSizePixel = 0
	UI.verticalThumb.AutoButtonColor = false
	UI.verticalThumb.Parent = UI.verticalStickPad
	Instance.new("UICorner", UI.verticalThumb).CornerRadius = UDim.new(1, 0)

	UI.powerButtonsGui = Instance.new("ScreenGui")
	UI.powerButtonsGui.Name = "SemiAdminPowerButtonsGui"
	UI.powerButtonsGui.ResetOnSpawn = false
	UI.powerButtonsGui.DisplayOrder = 26
	UI.powerButtonsGui.Enabled = false
	UI.powerButtonsGui.Parent = playerGui

	UI.speedFloatBtn = Instance.new("TextButton")
	UI.speedFloatBtn.Size = UDim2.fromOffset(124, 38)
	UI.speedFloatBtn.Position = UDim2.new(0.79, -62, 0.56, -19)
	UI.speedFloatBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
	UI.speedFloatBtn.Text = "ATIVAR SPEED"
	UI.speedFloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.speedFloatBtn.Font = Enum.Font.GothamBlack
	UI.speedFloatBtn.TextSize = 11
	UI.speedFloatBtn.BorderSizePixel = 0
	UI.speedFloatBtn.Active = true
	UI.speedFloatBtn.Draggable = true
	UI.speedFloatBtn.Parent = UI.powerButtonsGui
	Instance.new("UICorner", UI.speedFloatBtn).CornerRadius = UDim.new(0, 10)
	UI.speedFloatStroke = Instance.new("UIStroke")
	UI.speedFloatStroke.Color = Color3.fromRGB(155, 255, 215)
	UI.speedFloatStroke.Thickness = 1.5
	UI.speedFloatStroke.Parent = UI.speedFloatBtn

	UI.jumpFloatBtn = Instance.new("TextButton")
	UI.jumpFloatBtn.Size = UDim2.fromOffset(124, 38)
	UI.jumpFloatBtn.Position = UDim2.new(0.79, -62, 0.65, -19)
	UI.jumpFloatBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 225)
	UI.jumpFloatBtn.Text = "PULAR"
	UI.jumpFloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.jumpFloatBtn.Font = Enum.Font.GothamBlack
	UI.jumpFloatBtn.TextSize = 12
	UI.jumpFloatBtn.BorderSizePixel = 0
	UI.jumpFloatBtn.Active = true
	UI.jumpFloatBtn.Draggable = true
	UI.jumpFloatBtn.Parent = UI.powerButtonsGui
	Instance.new("UICorner", UI.jumpFloatBtn).CornerRadius = UDim.new(0, 10)
	UI.jumpFloatStroke = Instance.new("UIStroke")
	UI.jumpFloatStroke.Color = Color3.fromRGB(215, 190, 255)
	UI.jumpFloatStroke.Thickness = 1.5
	UI.jumpFloatStroke.Parent = UI.jumpFloatBtn

	UI.powerRoundBtn = Instance.new("TextButton")
	UI.powerRoundBtn.Size = UDim2.fromOffset(48, 48)
	UI.powerRoundBtn.Position = UDim2.new(0.79, -116, 0.60, -24)
	UI.powerRoundBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
	UI.powerRoundBtn.Text = "SPD"
	UI.powerRoundBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.powerRoundBtn.Font = Enum.Font.GothamBlack
	UI.powerRoundBtn.TextSize = 11
	UI.powerRoundBtn.BorderSizePixel = 0
	UI.powerRoundBtn.Active = true
	UI.powerRoundBtn.Draggable = true
	UI.powerRoundBtn.Parent = UI.powerButtonsGui
	Instance.new("UICorner", UI.powerRoundBtn).CornerRadius = UDim.new(1, 0)
	UI.powerRoundStroke = Instance.new("UIStroke")
	UI.powerRoundStroke.Color = Color3.fromRGB(185, 255, 230)
	UI.powerRoundStroke.Thickness = 2
	UI.powerRoundStroke.Parent = UI.powerRoundBtn

	UI.powerStickPad = Instance.new("Frame")
	UI.powerStickPad.Size = UDim2.fromOffset(72, 134)
	UI.powerStickPad.Position = UDim2.new(0.79, -196, 0.60, -67)
	UI.powerStickPad.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	UI.powerStickPad.BackgroundTransparency = 0.22
	UI.powerStickPad.BorderSizePixel = 0
	UI.powerStickPad.Active = true
	UI.powerStickPad.Draggable = true
	UI.powerStickPad.Visible = false
	UI.powerStickPad.Parent = UI.powerButtonsGui
	Instance.new("UICorner", UI.powerStickPad).CornerRadius = UDim.new(0, 16)
	UI.powerStickStroke = Instance.new("UIStroke")
	UI.powerStickStroke.Color = Color3.fromRGB(70, 215, 165)
	UI.powerStickStroke.Thickness = 1.6
	UI.powerStickStroke.Parent = UI.powerStickPad

	UI.powerUpHintLbl = Instance.new("TextLabel")
	UI.powerUpHintLbl.Size = UDim2.new(1, 0, 0, 16)
	UI.powerUpHintLbl.Position = UDim2.fromOffset(0, 4)
	UI.powerUpHintLbl.BackgroundTransparency = 1
	UI.powerUpHintLbl.Text = "MAIS SPD"
	UI.powerUpHintLbl.TextColor3 = Color3.fromRGB(165, 255, 225)
	UI.powerUpHintLbl.Font = Enum.Font.GothamBold
	UI.powerUpHintLbl.TextSize = 9
	UI.powerUpHintLbl.Parent = UI.powerStickPad

	UI.powerDownHintLbl = Instance.new("TextLabel")
	UI.powerDownHintLbl.Size = UDim2.new(1, 0, 0, 16)
	UI.powerDownHintLbl.Position = UDim2.new(0, 0, 1, -20)
	UI.powerDownHintLbl.BackgroundTransparency = 1
	UI.powerDownHintLbl.Text = "MENOS SPD"
	UI.powerDownHintLbl.TextColor3 = Color3.fromRGB(165, 255, 225)
	UI.powerDownHintLbl.Font = Enum.Font.GothamBold
	UI.powerDownHintLbl.TextSize = 9
	UI.powerDownHintLbl.Parent = UI.powerStickPad

	UI.powerThumb = Instance.new("TextButton")
	UI.powerThumb.Size = UDim2.fromOffset(42, 42)
	UI.powerThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
	UI.powerThumb.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
	UI.powerThumb.Text = tostring(state.speedPowerValue)
	UI.powerThumb.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.powerThumb.Font = Enum.Font.GothamBlack
	UI.powerThumb.TextSize = 12
	UI.powerThumb.BorderSizePixel = 0
	UI.powerThumb.AutoButtonColor = false
	UI.powerThumb.Parent = UI.powerStickPad
	Instance.new("UICorner", UI.powerThumb).CornerRadius = UDim.new(1, 0)

	UI.shiftLockFloatGui = Instance.new("ScreenGui")
	UI.shiftLockFloatGui.Name = "SemiAdminShiftLockFloatGui"
	UI.shiftLockFloatGui.ResetOnSpawn = false
	UI.shiftLockFloatGui.DisplayOrder = 26
	UI.shiftLockFloatGui.Enabled = false
	UI.shiftLockFloatGui.Parent = playerGui

	UI.shiftLockFloatBtn = Instance.new("TextButton")
	UI.shiftLockFloatBtn.Size = UDim2.fromOffset(112, 38)
	UI.shiftLockFloatBtn.Position = UDim2.new(0.79, -56, 0.47, -19)
	UI.shiftLockFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
	UI.shiftLockFloatBtn.Text = "SHIFT LOCK: OFF"
	UI.shiftLockFloatBtn.TextColor3 = Color3.fromRGB(220, 235, 255)
	UI.shiftLockFloatBtn.Font = Enum.Font.GothamBlack
	UI.shiftLockFloatBtn.TextSize = 11
	UI.shiftLockFloatBtn.BorderSizePixel = 0
	UI.shiftLockFloatBtn.Active = true
	UI.shiftLockFloatBtn.Draggable = true
	UI.shiftLockFloatBtn.Parent = UI.shiftLockFloatGui
	Instance.new("UICorner", UI.shiftLockFloatBtn).CornerRadius = UDim.new(0, 10)
	UI.shiftLockFloatStroke = Instance.new("UIStroke")
	UI.shiftLockFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	UI.shiftLockFloatStroke.Thickness = 1.5
	UI.shiftLockFloatStroke.Parent = UI.shiftLockFloatBtn
end

function Mod.refreshShiftLockFloatVisual()
	UI.shiftLockFloatGui.Enabled = state.shiftLockFloatVisible
	if state.shiftLockEnabled then
		UI.shiftLockFloatBtn.Text = "SHIFT LOCK: ON"
		UI.shiftLockFloatBtn.BackgroundColor3 = Color3.fromRGB(55, 145, 235)
		UI.shiftLockFloatStroke.Color = Color3.fromRGB(175, 220, 255)
	else
		UI.shiftLockFloatBtn.Text = "SHIFT LOCK: OFF"
		UI.shiftLockFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
		UI.shiftLockFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	end
end

UI.shiftLockFloatBtn.MouseButton1Click:Connect(function()
	state.shiftLockEnabled = not state.shiftLockEnabled
	Mod.refreshShiftLockFloatVisual()
end)

function Mod.resetFlyVerticalAnalog()
	runtime.activeFlyVerticalInput = nil
	state.flyVerticalAxis = 0
	if UI.verticalThumb then
		UI.verticalThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
	end
end

function Mod.resetPowerAnalogThumb()
	runtime.activePowerInput = nil
	if UI.powerThumb then
		UI.powerThumb.Position = UDim2.new(0.5, -21, 0.5, -21)
	end
end

function Mod.refreshPowerRoundVisual()
	UI.powerStickPad.Visible = state.powerButtonsFloatVisible and state.powerDialOpen
	if not state.powerDialOpen then
		UI.powerRoundBtn.Text = "OFF"
		UI.powerRoundBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 74)
		UI.powerRoundStroke.Color = Color3.fromRGB(150, 165, 195)
		return
	end
	if state.powerDialMode == "SPEED" then
		UI.powerUpHintLbl.Text = "MAIS SPD"
		UI.powerDownHintLbl.Text = "MENOS SPD"
		UI.powerThumb.Text = tostring(state.speedPowerValue)
		UI.powerThumb.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		UI.powerStickStroke.Color = Color3.fromRGB(70, 215, 165)
		UI.powerRoundBtn.Text = "SPD"
		UI.powerRoundBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		UI.powerRoundStroke.Color = Color3.fromRGB(185, 255, 230)
	else
		UI.powerUpHintLbl.Text = "MAIS JUMP"
		UI.powerDownHintLbl.Text = "MENOS JUMP"
		UI.powerThumb.Text = tostring(state.jumpPowerValue)
		UI.powerThumb.BackgroundColor3 = Color3.fromRGB(130, 85, 225)
		UI.powerStickStroke.Color = Color3.fromRGB(175, 135, 255)
		UI.powerRoundBtn.Text = "JMP"
		UI.powerRoundBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 225)
		UI.powerRoundStroke.Color = Color3.fromRGB(225, 200, 255)
	end
end

function Mod.refreshFlyFloatVisual()
	UI.flyFloatGui.Enabled = state.flyArmed
	UI.powerButtonsGui.Enabled = state.powerButtonsFloatVisible

	if state.flyActive then
		UI.flyFloatBtn.Text = "UNFLY"
		UI.flyFloatBtn.BackgroundColor3 = Color3.fromRGB(215, 65, 75)
		UI.flyFloatStroke.Color = Color3.fromRGB(255, 175, 180)
	else
		UI.flyFloatBtn.Text = "FLY"
		UI.flyFloatBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 225)
		UI.flyFloatStroke.Color = Color3.fromRGB(165, 215, 255)
	end

	if state.glideActive then
		UI.glideFloatBtn.Text = "PLANANDO"
		UI.glideFloatBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		UI.glideFloatStroke.Color = Color3.fromRGB(155, 255, 215)
	else
		UI.glideFloatBtn.Text = "PLANAR"
		UI.glideFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
		UI.glideFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	end

	if state.hoverLockActive then
		UI.hoverFloatBtn.Text = "PARADO: ON"
		UI.hoverFloatBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 225)
		UI.hoverFloatStroke.Color = Color3.fromRGB(215, 190, 255)
	else
		UI.hoverFloatBtn.Text = "PARADO"
		UI.hoverFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
		UI.hoverFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	end

	if state.keepFlyingOnGround then
		UI.keepGroundFloatBtn.Text = "CHAO: VOANDO"
		UI.keepGroundFloatBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 225)
		UI.keepGroundFloatStroke.Color = Color3.fromRGB(165, 215, 255)
	else
		UI.keepGroundFloatBtn.Text = "CHAO: PARA"
		UI.keepGroundFloatBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
		UI.keepGroundFloatStroke.Color = Color3.fromRGB(115, 135, 175)
	end

	UI.verticalStickPad.Visible = state.flyArmed and state.flyActive and (not state.glideActive)

	if state.speedPowerEnabled then
		UI.speedFloatBtn.Text = "DESATIVAR SPEED (" .. tostring(state.speedPowerValue) .. ")"
		UI.speedFloatBtn.BackgroundColor3 = Color3.fromRGB(215, 65, 75)
		UI.speedFloatStroke.Color = Color3.fromRGB(255, 175, 180)
	else
		UI.speedFloatBtn.Text = "ATIVAR SPEED (" .. tostring(state.speedPowerValue) .. ")"
		UI.speedFloatBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
		UI.speedFloatStroke.Color = Color3.fromRGB(155, 255, 215)
	end

	UI.jumpFloatBtn.Text = "PULAR (" .. tostring(state.jumpPowerValue) .. ")"
	Mod.refreshPowerRoundVisual()
end

do
	local lastRound, lastSpd, lastJmp = 0, 0, 0
	local function onRound()
		local now = os.clock()
		if (now - lastRound) < 0.14 then
			return
		end
		lastRound = now
		Mod.resetPowerAnalogThumb()
		if not state.powerDialOpen then
			state.powerDialMode = "SPEED"
			state.powerDialOpen = true
		elseif state.powerDialMode == "SPEED" then
			state.powerDialMode = "JUMP"
			state.powerDialOpen = true
		else
			state.powerDialOpen = false
			state.powerDialMode = "SPEED"
		end
		Mod.refreshFlyFloatVisual()
	end
	UI.powerRoundBtn.MouseButton1Click:Connect(onRound)
	UI.powerRoundBtn.Activated:Connect(onRound)

	local function onSpd()
		local now = os.clock()
		if (now - lastSpd) < 0.14 then
			return
		end
		lastSpd = now
		state.speedPowerEnabled = not state.speedPowerEnabled
		Mod.captureAndApplySpeedPower()
		Mod.refreshFlyFloatVisual()
	end
	UI.speedFloatBtn.MouseButton1Click:Connect(onSpd)
	UI.speedFloatBtn.Activated:Connect(onSpd)

	local function onJmp()
		local now = os.clock()
		if (now - lastJmp) < 0.14 then
			return
		end
		lastJmp = now
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			Mod.applyJumpPowerToHumanoid(hum, true)
		end
		Mod.refreshFlyFloatVisual()
	end
	UI.jumpFloatBtn.MouseButton1Click:Connect(onJmp)
	UI.jumpFloatBtn.Activated:Connect(onJmp)
end

function Mod.updateFlyVerticalAnalogFromY(screenY)
	local padTop = UI.verticalStickPad.AbsolutePosition.Y
	local padHeight = UI.verticalStickPad.AbsoluteSize.Y
	if padHeight <= 1 then
		return
	end
	local centerY = padTop + (padHeight * 0.5)
	local deltaY = math.clamp(screenY - centerY, -runtime.maxVerticalOffset, runtime.maxVerticalOffset)
	state.flyVerticalAxis = -deltaY / runtime.maxVerticalOffset
	UI.verticalThumb.Position = UDim2.new(0.5, -21, 0.5, deltaY - 21)
end

function Mod.beginFlyVerticalDrag(input)
	if not state.flyArmed then
		return
	end
	if not state.flyActive then
		state.flyActive = true
	end
	if state.glideActive then
		state.glideActive = false
	end
	local root = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") and state.hoverLockActive and state.hoverTargetY == nil then
		state.hoverTargetY = root.Position.Y
	end
	runtime.activeFlyVerticalInput = input
	Mod.updateFlyVerticalAnalogFromY(input.Position.Y)
	Mod.refreshFlyFloatVisual()
end

for _, obj in ipairs({ UI.verticalThumb, UI.verticalStickPad }) do
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			Mod.beginFlyVerticalDrag(input)
		end
	end)
end

function Mod.updatePowerAnalogFromY(screenY)
	local padTop = UI.powerStickPad.AbsolutePosition.Y
	local padHeight = UI.powerStickPad.AbsoluteSize.Y
	if padHeight <= 1 then
		return
	end
	local centerY = padTop + (padHeight * 0.5)
	local deltaY = math.clamp(screenY - centerY, -runtime.maxVerticalOffset, runtime.maxVerticalOffset)
	local norm = -deltaY / runtime.maxVerticalOffset
	UI.powerThumb.Position = UDim2.new(0.5, -21, 0.5, deltaY - 21)

	if state.powerDialMode == "SPEED" then
		state.speedPowerValue = math.clamp(math.round(45 + norm * 45), 16, 120)
		if state.speedPowerEnabled then
			Mod.captureAndApplySpeedPower()
		end
	else
		state.jumpPowerValue = math.clamp(math.round(80 + norm * 80), 35, 220)
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			Mod.applyJumpPowerToHumanoid(hum, false)
		end
	end
	Mod.refreshFlyFloatVisual()
end

for _, obj in ipairs({ UI.powerThumb, UI.powerStickPad }) do
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if state.powerDialOpen then
				runtime.activePowerInput = input
				Mod.updatePowerAnalogFromY(input.Position.Y)
			end
		end
	end)
end

table.insert(runtime.connections, UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
		if runtime.activeFlyVerticalInput and input == runtime.activeFlyVerticalInput then
			Mod.updateFlyVerticalAnalogFromY(input.Position.Y)
		end
		if runtime.activePowerInput and input == runtime.activePowerInput then
			Mod.updatePowerAnalogFromY(input.Position.Y)
		end
		if state.freeCamEnabled then
			local delta = input.Delta
			state.freeCamYaw -= delta.X * state.freeCamSensitivity
			state.freeCamPitch = math.clamp(state.freeCamPitch - delta.Y * state.freeCamSensitivity, math.rad(-85), math.rad(85))
		elseif state.spectateEnabled and state.spectateLongRangeMode then
			local delta = input.Delta
			state.spectateYaw -= delta.X * 0.0042
			state.spectatePitch = math.clamp(state.spectatePitch - delta.Y * 0.0042, math.rad(-80), math.rad(80))
		end
	end
end))

table.insert(runtime.connections, UserInputService.InputEnded:Connect(function(input)
	if runtime.activeFlyVerticalInput and input == runtime.activeFlyVerticalInput then
		Mod.resetFlyVerticalAnalog()
	end
	if runtime.activePowerInput and input == runtime.activePowerInput then
		Mod.resetPowerAnalogThumb()
	end
end))

function Mod.setFlyFlightState(active)
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not state.flyArmed then
		state.flyActive = false
		state.glideActive = false
		state.hoverLockActive = false
		state.hoverTargetY = nil
		Mod.resetFlyVerticalAnalog()
		Mod.setCharacterPhysicsLock(char, false)
		Mod.refreshFlyFloatVisual()
		return
	end
	state.flyActive = active
	if not active then
		state.glideActive = false
		state.hoverLockActive = false
		state.hoverTargetY = nil
		Mod.resetFlyVerticalAnalog()
		Mod.setCharacterPhysicsLock(char, false)
		if root and root:IsA("BasePart") then
			root.AssemblyLinearVelocity = Vector3.zero
		end
	else
		if root and root:IsA("BasePart") and state.hoverLockActive then
			state.hoverTargetY = root.Position.Y
		end
		if not state.glideActive then
			Mod.setCharacterPhysicsLock(char, true)
		end
	end
	Mod.refreshFlyFloatVisual()
end

function Mod.setGlideState(enabled)
	local char = localPlayer.Character
	if not state.flyArmed then
		state.glideActive = false
		Mod.refreshFlyFloatVisual()
		return
	end
	state.glideActive = enabled
	if enabled then
		state.flyActive = true
		state.hoverLockActive = false
		state.hoverTargetY = nil
		Mod.resetFlyVerticalAnalog()
		Mod.setCharacterPhysicsLock(char, false)
	elseif state.flyActive then
		Mod.setCharacterPhysicsLock(char, true)
	end
	Mod.refreshFlyFloatVisual()
end

function Mod.setHoverLockState(enabled)
	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not state.flyArmed then
		state.hoverLockActive = false
		state.hoverTargetY = nil
		Mod.refreshFlyFloatVisual()
		return
	end
	state.hoverLockActive = enabled
	if enabled then
		state.flyActive = true
		state.glideActive = false
		state.hoverTargetY = if (root and root:IsA("BasePart")) then root.Position.Y else state.hoverTargetY
		Mod.setCharacterPhysicsLock(char, true)
	else
		state.hoverTargetY = nil
	end
	Mod.refreshFlyFloatVisual()
end

function Mod.disarmFly()
	local char = localPlayer.Character
	state.flyArmed = false
	state.flyActive = false
	state.glideActive = false
	state.hoverLockActive = false
	state.hoverTargetY = nil
	Mod.resetFlyVerticalAnalog()
	Mod.setCharacterPhysicsLock(char, false)
	Mod.refreshFlyFloatVisual()
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

do
	local t1, t2, t3, t4 = 0, 0, 0, 0
	UI.flyFloatBtn.MouseButton1Click:Connect(function()
		if state.flyArmed and (os.clock() - t1) >= 0.14 then
			t1 = os.clock()
			Mod.setFlyFlightState(not state.flyActive)
		end
	end)
	UI.glideFloatBtn.MouseButton1Click:Connect(function()
		if state.flyArmed and (os.clock() - t2) >= 0.14 then
			t2 = os.clock()
			Mod.setGlideState(not state.glideActive)
		end
	end)
	UI.hoverFloatBtn.MouseButton1Click:Connect(function()
		if state.flyArmed and (os.clock() - t3) >= 0.14 then
			t3 = os.clock()
			Mod.setHoverLockState(not state.hoverLockActive)
		end
	end)
	UI.keepGroundFloatBtn.MouseButton1Click:Connect(function()
		if state.flyArmed and (os.clock() - t4) >= 0.14 then
			t4 = os.clock()
			state.keepFlyingOnGround = not state.keepFlyingOnGround
			Mod.refreshFlyFloatVisual()
		end
	end)
end

function Mod.bindLocalCharacterFly(char)
	for _, c in ipairs(runtime.charHookConns) do
		c:Disconnect()
	end
	table.clear(runtime.charHookConns)
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 6)
	if hum and hum:IsA("Humanoid") then
		state.baseWalkSpeed = hum.WalkSpeed
		state.baseJumpPower = hum.JumpPower
		if state.speedPowerEnabled then
			hum.WalkSpeed = state.speedPowerValue
		end
		if not state.freeCamEnabled then
			hum.AutoRotate = true
		end
		table.insert(runtime.charHookConns, hum.Died:Connect(function()
			state.flyActive = false
			state.glideActive = false
			state.hoverLockActive = false
			state.hoverTargetY = nil
			Mod.resetFlyVerticalAnalog()
			Mod.refreshFlyFloatVisual()
		end))
	end
end

function Mod.alignCharacterToCameraYaw(root, hum)
	local cam = getActiveCamera()
	if not root or not root.Parent or not cam then
		return
	end
	if hum and not hum.AutoRotate then
		hum.AutoRotate = true
	end
	local look = cam.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude > 0.001 then
		local pos = root.Position
		root.CFrame = CFrame.lookAt(pos, pos + flatLook.Unit)
	end
end

-- 4. Cores e filtros de Raycast
function Mod.colorToKey(c)
	return tostring(math.floor(c.R * 255 + 0.5)) .. "," .. tostring(math.floor(c.G * 255 + 0.5)) .. "," .. tostring(math.floor(c.B * 255 + 0.5))
end

runtime.usedColorKeys[Mod.colorToKey(CFG.LOCAL_TRAIL_COLOR)] = "LOCAL_RESERVED"

function Mod.acquireUniqueNeonColor(plr)
	if plr == localPlayer then
		return CFG.LOCAL_TRAIL_COLOR, Mod.colorToKey(CFG.LOCAL_TRAIL_COLOR)
	end
	if runtime.playerStates[plr] and runtime.playerStates[plr].color then
		return runtime.playerStates[plr].color, runtime.playerStates[plr].colorKey
	end
	local palette = CFG.DISTINCT_NEON_COLORS
	local startIdx = (math.abs(tonumber(plr.UserId) or 1) % #palette) + 1
	for offset = 0, #palette - 1 do
		local idx = ((startIdx - 1 + offset) % #palette) + 1
		local cand = palette[idx]
		local key = Mod.colorToKey(cand)
		if not runtime.usedColorKeys[key] then
			runtime.usedColorKeys[key] = plr
			return cand, key
		end
	end
	local step = 0
	while step < 2048 do
		local cand = Color3.fromHSV(((step * 0.61803398875) + 0.23) % 1, 1.0, 1.0)
		local key = Mod.colorToKey(cand)
		if not runtime.usedColorKeys[key] then
			runtime.usedColorKeys[key] = plr
			return cand, key
		end
		step += 1
	end
	local fallback = Color3.fromHSV((step * 0.05) % 1, 1.0, 1.0)
	local fKey = Mod.colorToKey(fallback) .. "#" .. tostring(plr.UserId)
	runtime.usedColorKeys[fKey] = plr
	return fallback, fKey
end

function Mod.releasePlayerColor(tState)
	if tState and tState.player ~= localPlayer and tState.colorKey and runtime.usedColorKeys[tState.colorKey] == tState.player then
		runtime.usedColorKeys[tState.colorKey] = nil
	end
end

function Mod.ensureRootTrailFolder()
	if runtime.rootTrailFolder and runtime.rootTrailFolder.Parent then
		return runtime.rootTrailFolder
	end
	local old = workspace:FindFirstChild("THS_LiveJumpArc_Trails")
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "THS_LiveJumpArc_Trails"
	f.Parent = workspace
	runtime.rootTrailFolder = f
	runtime.rayFilterDirty = true
	return f
end

function Mod.ensureEspAuraFolder()
	if runtime.espAuraFolder and runtime.espAuraFolder.Parent then
		return runtime.espAuraFolder
	end
	local old = workspace:FindFirstChild("THS_DrawingEsp_Auras")
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "THS_DrawingEsp_Auras"
	f.Parent = workspace
	runtime.espAuraFolder = f
	return f
end

function Mod.syncRayFilterIfNeeded()
	if not runtime.rayFilterDirty then
		return
	end
	local list = {}
	for plr, tState in pairs(runtime.playerStates) do
		if tState.char and tState.char.Parent then
			table.insert(list, tState.char)
		elseif plr.Character then
			table.insert(list, plr.Character)
		end
	end
	if runtime.rootTrailFolder and runtime.rootTrailFolder.Parent then
		table.insert(list, runtime.rootTrailFolder)
	end
	if runtime.espAuraFolder and runtime.espAuraFolder.Parent then
		table.insert(list, runtime.espAuraFolder)
	end
	trailRayParams.FilterDescendantsInstances = list
	runtime.rayFilterDirty = false
end

function Mod.rayHitsSolidObstacle(origin, targetPos, targetChar)
	local delta = targetPos - origin
	local dist = delta.Magnitude
	if dist <= 1 then
		return false
	end
	local dirUnit = delta.Unit
	local currentOrigin = origin
	local remaining = dist

	local excludeList = {}
	if localPlayer.Character then
		table.insert(excludeList, localPlayer.Character)
	end
	if targetChar then
		table.insert(excludeList, targetChar)
	end
	if runtime.rootTrailFolder and runtime.rootTrailFolder.Parent then
		table.insert(excludeList, runtime.rootTrailFolder)
	end
	if runtime.espAuraFolder and runtime.espAuraFolder.Parent then
		table.insert(excludeList, runtime.espAuraFolder)
	end
	visRayParams.FilterDescendantsInstances = excludeList

	for _ = 1, 6 do
		local result = workspace:Raycast(currentOrigin, dirUnit * remaining, visRayParams)
		if not result or not result.Instance then
			return false
		end
		local hitInst = result.Instance
		if targetChar and hitInst:IsDescendantOf(targetChar) then
			return false
		end
		local isTransparentPart = hitInst:IsA("BasePart") and (hitInst.Transparency >= 0.9 or not hitInst.CanCollide)
		if isTransparentPart then
			table.insert(excludeList, hitInst)
			visRayParams.FilterDescendantsInstances = excludeList
			local stepDist = (result.Position - currentOrigin).Magnitude + 0.1
			currentOrigin = result.Position + dirUnit * 0.1
			remaining -= stepDist
			if remaining <= 0.5 then
				return false
			end
		else
			return true
		end
	end
	return true
end

function Mod.isTargetExposed(targetChar, targetRoot)
	local cam = getActiveCamera()
	if not targetChar or not targetRoot or not cam then
		return false
	end
	local camPos = cam.CFrame.Position
	local head = targetChar:FindFirstChild("Head")
	if head and head:IsA("BasePart") and not Mod.rayHitsSolidObstacle(camPos, head.Position, targetChar) then
		return true
	end
	if not Mod.rayHitsSolidObstacle(camPos, targetRoot.Position, targetChar) then
		return true
	end
	if not Mod.rayHitsSolidObstacle(camPos, targetRoot.Position + Vector3.new(0, 1.4, 0), targetChar) then
		return true
	end
	return false
end

-- 5. Trilha 3D leve no Workspace
function Mod.clearPlayerTrails(tState)
	if not tState then
		return
	end
	if tState.folder then
		tState.folder:Destroy()
		tState.folder = nil
	end
	tState.lastGroundAnchor = nil
	tState.lastAirPoint = nil
	tState.inJumpCycle = false
	tState.isLeftFoot = true
end

function Mod.disconnectPlayerCharConns(tState)
	if not tState or not tState.charConns then
		return
	end
	for _, c in ipairs(tState.charConns) do
		c:Disconnect()
	end
	table.clear(tState.charConns)
end

local function styleNeonPart(part, color)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0
end

function Mod.ensurePlayerFolder(tState)
	local rootFolder = Mod.ensureRootTrailFolder()
	if not rootFolder then
		return nil
	end
	if not tState.folder or not tState.folder.Parent then
		local f = Instance.new("Folder")
		f.Name = "Trail_" .. tostring(tState.player.UserId)
		f.Parent = rootFolder
		tState.folder = f
	end
	return tState.folder
end

function Mod.probeFloorBelow(worldPos)
	Mod.syncRayFilterIfNeeded()
	local hit = workspace:Raycast(worldPos + Vector3.new(0, 1.5, 0), Vector3.new(0, -state.floorRayDist, 0), trailRayParams)
	if hit and hit.Position then
		return hit.Position, hit.Normal, true
	end
	return nil, Vector3.yAxis, false
end

function Mod.spawnFootprintAtPoint(tState, root, worldPos, moveDir, floorNormal)
	local folder = Mod.ensurePlayerFolder(tState)
	if not folder then
		return
	end
	local isLeft = tState.isLeftFoot
	tState.isLeftFoot = not tState.isLeftFoot

	local up = floorNormal.Unit
	local forward = moveDir - up * moveDir:Dot(up)
	if forward.Magnitude < 0.01 then
		local look = root.CFrame.LookVector
		forward = look - up * look:Dot(up)
		forward = if forward.Magnitude < 0.01 then Vector3.zAxis else forward.Unit
	else
		forward = forward.Unit
	end

	local right = forward:Cross(up)
	right = if right.Magnitude < 0.01 then Vector3.xAxis else right.Unit

	local pos = worldPos + (up * 0.035) + (right * (state.footSideOffset * (if isLeft then -1 else 1)))
	local baseCf = CFrame.fromMatrix(pos, right, up, -forward)

	local sole = Instance.new("Part")
	sole.Name = "MM2_Sole"
	sole.Shape = Enum.PartType.Cylinder
	styleNeonPart(sole, tState.color)
	sole.Size = Vector3.new(0.05, 0.44, 0.64)
	sole.CFrame = baseCf * CFrame.new(0, 0, -0.16) * CFrame.Angles(0, 0, math.rad(90))
	sole.Parent = folder

	local heel = Instance.new("Part")
	heel.Name = "MM2_Heel"
	heel.Shape = Enum.PartType.Cylinder
	styleNeonPart(heel, tState.color)
	heel.Size = Vector3.new(0.05, 0.34, 0.34)
	heel.CFrame = baseCf * CFrame.new(0, 0, 0.32) * CFrame.Angles(0, 0, math.rad(90))
	heel.Parent = folder
end

function Mod.spawnSolidSegment(tState, posA, posB, thickness)
	local delta = posB - posA
	local dist = delta.Magnitude
	if dist < 0.04 then
		return
	end
	local folder = Mod.ensurePlayerFolder(tState)
	if not folder then
		return
	end
	local seg = Instance.new("Part")
	seg.Name = "Trail_LineSeg"
	styleNeonPart(seg, tState.color)
	local t = thickness or 0.24
	seg.Size = Vector3.new(t, t * 0.75, dist + 0.03)
	local mid = (posA + posB) * 0.5
	seg.CFrame = CFrame.lookAt(mid, mid + delta.Unit)
	seg.Parent = folder
end

function Mod.spawnDotAt(tState, pos)
	local folder = Mod.ensurePlayerFolder(tState)
	if not folder then
		return
	end
	local dot = Instance.new("Part")
	dot.Name = "Trail_Dot"
	dot.Shape = Enum.PartType.Ball
	styleNeonPart(dot, tState.color)
	dot.Size = Vector3.new(0.42, 0.42, 0.42)
	dot.CFrame = CFrame.new(pos)
	dot.Parent = folder
end

function Mod.emitGroundSpan(tState, root, posA, posB, floorPosB, floorNormalB)
	local styleName = CFG.TRAIL_STYLES[state.styleIndex] or "Passos MM2"
	local delta = posB - posA
	local dist = delta.Magnitude
	if dist < 0.04 then
		return
	end
	if styleName == "Passos MM2" then
		Mod.spawnFootprintAtPoint(tState, root, floorPosB or (posB + Vector3.new(0, state.yOffset, 0)), delta.Unit, floorNormalB or Vector3.yAxis)
	elseif styleName == "Pontilhado" then
		local steps = math.max(1, math.floor(dist / state.dotMinDist))
		for i = 1, steps do
			Mod.spawnDotAt(tState, posA:Lerp(posB, i / steps))
		end
	else
		Mod.spawnSolidSegment(tState, posA, posB, 0.28)
	end
end

function Mod.emitLiveAirSpan(tState, posA, posB)
	local styleName = CFG.TRAIL_STYLES[state.styleIndex] or "Passos MM2"
	local delta = posB - posA
	local dist = delta.Magnitude
	if dist < 0.04 then
		return
	end
	if styleName == "Pontilhado" then
		local steps = math.max(1, math.floor(dist / state.dotMinDist))
		for i = 1, steps do
			Mod.spawnDotAt(tState, posA:Lerp(posB, i / steps))
		end
	else
		Mod.spawnSolidSegment(tState, posA, posB, if styleName == "Passos MM2" then 0.20 else 0.28)
	end
end

function Mod.isGroundedNow(root, hum)
	local st = hum:GetState()
	local floorPos, floorNormal, foundFloor = Mod.probeFloorBelow(root.Position)
	if not foundFloor or not floorPos then
		return false, nil, Vector3.yAxis
	end
	local heightAboveFloor = root.Position.Y - floorPos.Y
	local onGroundByState = (hum.FloorMaterial ~= Enum.Material.Air) and (st ~= Enum.HumanoidStateType.Freefall) and (st ~= Enum.HumanoidStateType.Jumping)
	local closeToFloor = (heightAboveFloor <= ((hum.HipHeight > 0 and hum.HipHeight + 1.35) or 3.35)) and (math.abs(root.AssemblyLinearVelocity.Y) <= 4.0)
	if onGroundByState or closeToFloor then
		return true, floorPos, floorNormal
	end
	return false, floorPos, floorNormal
end

function Mod.resetAllTrailsKeepAlive()
	for plr, tState in pairs(runtime.playerStates) do
		Mod.clearPlayerTrails(tState)
		if plr.Parent == Players and tState.alive and tState.root and tState.root.Parent then
			tState.lastGroundAnchor = tState.root.Position
		end
	end
end

function Mod.clearAllWorldTrails()
	for _, tState in pairs(runtime.playerStates) do
		Mod.clearPlayerTrails(tState)
	end
	if runtime.rootTrailFolder then
		runtime.rootTrailFolder:Destroy()
		runtime.rootTrailFolder = nil
	end
	runtime.rayFilterDirty = true
end

function Mod.setTrailEnabled(val)
	state.trailEnabled = if val then true else false
	if not state.trailEnabled then
		Mod.clearAllWorldTrails()
	else
		runtime.rayFilterDirty = true
		for plr, tState in pairs(runtime.playerStates) do
			if plr.Character and tState.root and tState.root.Parent and tState.alive then
				tState.lastGroundAnchor = tState.root.Position
			end
		end
	end
end

function Mod.bindTrailCharacter(tState, char)
	Mod.disconnectPlayerCharConns(tState)
	Mod.clearPlayerTrails(tState)
	tState.alive = false
	tState.char = nil
	tState.root = nil
	runtime.rayFilterDirty = true
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 6)
	local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 6)
	if not hum or not hum:IsA("Humanoid") or not root or not root:IsA("BasePart") or hum.Health <= 0 then
		Mod.clearPlayerTrails(tState)
		return
	end
	tState.char = char
	tState.root = root
	tState.alive = true
	tState.lastGroundAnchor = root.Position
	tState.lastAirPoint = nil
	tState.inJumpCycle = false
	tState.isLeftFoot = true
	runtime.lastKnownPositions[tState.player.UserId] = root.Position
	runtime.rayFilterDirty = true

	table.insert(tState.charConns, hum.Died:Connect(function()
		tState.alive = false
		tState.char = nil
		tState.root = nil
		runtime.rayFilterDirty = true
		Mod.clearPlayerTrails(tState)
	end))
	table.insert(tState.charConns, char.AncestryChanged:Connect(function(_, parent)
		if not parent then
			tState.alive = false
			tState.char = nil
			tState.root = nil
			runtime.rayFilterDirty = true
			Mod.clearPlayerTrails(tState)
		end
	end))
end

function Mod.trackPlayerTrail(plr)
	if not plr or runtime.playerStates[plr] then
		return
	end
	local uniqueColor, colorKey = Mod.acquireUniqueNeonColor(plr)
	local tState = {
		player = plr, color = uniqueColor, colorKey = colorKey, folder = nil,
		charConns = {}, playerConns = {}, char = nil, root = nil, alive = false,
		lastGroundAnchor = nil, lastAirPoint = nil, inJumpCycle = false, isLeftFoot = true,
	}
	runtime.playerStates[plr] = tState
	runtime.rayFilterDirty = true
	if plr.Character then
		task.spawn(Mod.bindTrailCharacter, tState, plr.Character)
	end
	table.insert(tState.playerConns, plr.CharacterAdded:Connect(function(char)
		Mod.clearPlayerTrails(tState)
		runtime.rayFilterDirty = true
		task.spawn(Mod.bindTrailCharacter, tState, char)
	end))
	table.insert(tState.playerConns, plr.CharacterRemoving:Connect(function()
		local lastPos = Mod.extractCharacterPos(plr)
		if lastPos then
			runtime.lastKnownPositions[plr.UserId] = lastPos
		end
		tState.alive = false
		tState.char = nil
		tState.root = nil
		runtime.rayFilterDirty = true
		Mod.clearPlayerTrails(tState)
	end))
end

function Mod.untrackPlayerTrail(plr)
	local tState = runtime.playerStates[plr]
	if not tState then
		return
	end
	runtime.playerStates[plr] = nil
	runtime.rayFilterDirty = true
	Mod.disconnectPlayerCharConns(tState)
	for _, c in ipairs(tState.playerConns) do
		c:Disconnect()
	end
	table.clear(tState.playerConns)
	Mod.clearPlayerTrails(tState)
	Mod.releasePlayerColor(tState)
end

-- 6. ESP Drawing: Esqueleto, Partes do Corpo, Item na Mao, Lista Negra (Vermelho) e Mini Barra
local function ensureLinePool(pool, neededCount, thickness, color)
	while #pool < neededCount do
		local ln = safeDrawingNew("Line", {
			Visible = false,
			Color = color,
			Thickness = thickness,
			Transparency = 0.95,
		})
		if not ln then
			break
		end
		table.insert(pool, ln)
	end
	for i = neededCount + 1, #pool do
		safeDrawingHide(pool[i])
	end
end

local function ensureSquarePool(pool, neededCount, thickness, color)
	while #pool < neededCount do
		local sq = safeDrawingNew("Square", {
			Visible = false,
			Color = color,
			Thickness = thickness,
			Filled = false,
			Transparency = 0.95,
		})
		if not sq then
			break
		end
		table.insert(pool, sq)
	end
	for i = neededCount + 1, #pool do
		safeDrawingHide(pool[i])
	end
end

local function hideLinePool(pool)
	if not pool then
		return
	end
	for i = 1, #pool do
		safeDrawingHide(pool[i])
	end
end

local function hideSquarePool(pool)
	if not pool then
		return
	end
	for i = 1, #pool do
		safeDrawingHide(pool[i])
	end
end

local function clearLinePool(pool)
	if not pool then
		return
	end
	for i = #pool, 1, -1 do
		safeDrawingRemove(pool[i])
		pool[i] = nil
	end
end

local function clearSquarePool(pool)
	if not pool then
		return
	end
	for i = #pool, 1, -1 do
		safeDrawingRemove(pool[i])
		pool[i] = nil
	end
end

function Mod.isBlacklisted(plr)
	return plr and runtime.blacklistedUsers[plr.UserId] == true
end

function Mod.isMiniBarEspActive(plr)
	return plr and runtime.miniBarEspUsers[plr.UserId] == true
end

function Mod.hasAnyEspActive()
	if state.espEnabled then
		return true
	end
	for uid, active in pairs(runtime.miniBarEspUsers) do
		if active and Players:GetPlayerByUserId(uid) then
			return true
		end
	end
	return false
end

function Mod.getEquippedToolParts(char)
	local parts = {}
	local activeToolName = nil
	if not char then
		return parts, activeToolName
	end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then
			activeToolName = child.Name
			for _, desc in ipairs(child:GetDescendants()) do
				if desc:IsA("BasePart") then
					table.insert(parts, desc)
				end
			end
		end
	end
	return parts, activeToolName
end

function Mod.getHandAnchorPart(char)
	if not char then
		return nil
	end
	return char:FindFirstChild("RightHand")
		or char:FindFirstChild("Right Arm")
		or char:FindFirstChild("LeftHand")
		or char:FindFirstChild("Left Arm")
end

function Mod.getOrCreateEspEntry(plr)
	local existing = runtime.espEntries[plr]
	if existing then
		return existing
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "EspOwnAura_" .. tostring(plr.UserId)
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillColor = CFG.DEFAULT_BOX_COLOR
	highlight.FillTransparency = 0.85
	highlight.OutlineColor = CFG.DEFAULT_BOX_COLOR
	highlight.OutlineTransparency = 0.1
	highlight.Enabled = false
	highlight.Parent = Mod.ensureEspAuraFolder()

	local corners = {}
	for i = 1, 8 do
		corners[i] = safeDrawingNew("Line", { Visible = false, Color = CFG.DEFAULT_BOX_COLOR, Thickness = 1.8, Transparency = 1 })
	end

	local entry = {
		fullBox = safeDrawingNew("Square", { Visible = false, Color = CFG.DEFAULT_BOX_COLOR, Thickness = 1.6, Filled = false, Transparency = 1 }),
		corners = corners,
		tracer = safeDrawingNew("Line", { Visible = false, Color = CFG.DEFAULT_LINE_COLOR, Thickness = 1.5, Transparency = 0.9 }),
		nameText = safeDrawingNew("Text", { Visible = false, Color = Color3.fromRGB(255, 255, 255), Size = 15, Center = true, Outline = true, Text = plr.Name }),
		distText = safeDrawingNew("Text", { Visible = false, Color = Color3.fromRGB(130, 225, 255), Size = 16, Center = true, Outline = true, Text = "" }),
		handText = safeDrawingNew("Text", { Visible = false, Color = CFG.TOOL_ESP_COLOR, Size = 13, Center = true, Outline = true, Text = "" }),
		skeletonLines = {},
		bodyPartBoxes = {},
		toolLines = {},
		toolBoxes = {},
		aura = highlight,
	}
	runtime.espEntries[plr] = entry
	return entry
end

function Mod.hideEspEntry(entry)
	if not entry then
		return
	end
	safeDrawingHide(entry.fullBox)
	if entry.corners then
		for i = 1, 8 do
			safeDrawingHide(entry.corners[i])
		end
	end
	safeDrawingHide(entry.tracer)
	safeDrawingHide(entry.nameText)
	safeDrawingHide(entry.distText)
	safeDrawingHide(entry.handText)
	hideLinePool(entry.skeletonLines)
	hideSquarePool(entry.bodyPartBoxes)
	hideLinePool(entry.toolLines)
	hideSquarePool(entry.toolBoxes)
	if entry.aura then
		entry.aura.Enabled = false
	end
end

function Mod.clearEspEntry(entry)
	if not entry then
		return
	end
	safeDrawingRemove(entry.fullBox)
	if entry.corners then
		for i = 1, 8 do
			safeDrawingRemove(entry.corners[i])
			entry.corners[i] = nil
		end
	end
	safeDrawingRemove(entry.tracer)
	safeDrawingRemove(entry.nameText)
	safeDrawingRemove(entry.distText)
	safeDrawingRemove(entry.handText)
	clearLinePool(entry.skeletonLines)
	clearSquarePool(entry.bodyPartBoxes)
	clearLinePool(entry.toolLines)
	clearSquarePool(entry.toolBoxes)
	if entry.aura then
		entry.aura:Destroy()
		entry.aura = nil
	end
end

function Mod.clearAllEsp()
	for plr, entry in pairs(runtime.espEntries) do
		Mod.clearEspEntry(entry)
		runtime.espEntries[plr] = nil
	end
	if runtime.espAuraFolder then
		runtime.espAuraFolder:Destroy()
		runtime.espAuraFolder = nil
	end
end

function Mod.updateCornerBox(corners, x, y, w, h, color)
	if not corners or #corners < 8 then
		return
	end
	local seg = math.clamp(math.min(w, h) * 0.24, 5, 18)
	local pts = {
		{ Vector2.new(x, y), Vector2.new(x + seg, y) },
		{ Vector2.new(x, y), Vector2.new(x, y + seg) },
		{ Vector2.new(x + w, y), Vector2.new(x + w - seg, y) },
		{ Vector2.new(x + w, y), Vector2.new(x + w, y + seg) },
		{ Vector2.new(x, y + h), Vector2.new(x + seg, y + h) },
		{ Vector2.new(x, y + h), Vector2.new(x, y + h - seg) },
		{ Vector2.new(x + w, y + h), Vector2.new(x + w - seg, y + h) },
		{ Vector2.new(x + w, y + h), Vector2.new(x + w, y + h - seg) },
	}
	for i = 1, 8 do
		local cLine = corners[i]
		if cLine then
			cLine.From = pts[i][1]
			cLine.To = pts[i][2]
			cLine.Color = color
			cLine.Visible = true
		end
	end
end

local function projectPartToScreenBox(part)
	local cam = getActiveCamera()
	if not part or not part:IsA("BasePart") or not cam then
		return nil
	end
	local half = part.Size * 0.5
	local cf = part.CFrame
	local minX, minY = math.huge, math.huge
	local maxX, maxY = -math.huge, -math.huge
	local anyValid = false

	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			for sz = -1, 1, 2 do
				local worldPt = cf:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
				local sp, onScreen = cam:WorldToViewportPoint(worldPt)
				if onScreen and sp.Z > 0.25 then
					anyValid = true
					if sp.X < minX then minX = sp.X end
					if sp.Y < minY then minY = sp.Y end
					if sp.X > maxX then maxX = sp.X end
					if sp.Y > maxY then maxY = sp.Y end
				end
			end
		end
	end

	if not anyValid or maxX <= minX or maxY <= minY then
		return nil
	end
	return minX, minY, maxX - minX, maxY - minY
end

function Mod.getEspFlagsForTarget(plr, isSelf, isMiniOnly)
	if isMiniOnly then
		return state.miniBarEspConfig
	end
	if isSelf or state.espOthersUseMyEsp then
		return {
			box2D = state.espBox2D,
			line = state.espLine,
			name = state.espName,
			distance = state.espDistance,
			aura = state.espAura,
			skeleton = state.espSkeleton,
			bodyParts = state.espBodyParts,
			showHandTool = state.espShowHandTool,
		}
	end
	return {
		box2D = state.othersEspBox2D,
		line = state.othersEspLine,
		name = state.othersEspName,
		distance = state.othersEspDistance,
		aura = state.othersEspAura,
		skeleton = state.othersEspSkeleton,
		bodyParts = state.othersEspBodyParts,
		showHandTool = state.othersEspShowHandTool,
	}
end

function Mod.renderSkeletonAndHand(entry, char, hum, color, flags)
	local cam = getActiveCamera()
	if not flags.skeleton or not char or not cam then
		hideLinePool(entry.skeletonLines)
		return
	end
	local isR6 = (hum and hum.RigType == Enum.HumanoidRigType.R6) or (char:FindFirstChild("Torso") ~= nil and char:FindFirstChild("UpperTorso") == nil)
	local links = if isR6 then CFG.SKELETON_LINKS_R6 else CFG.SKELETON_LINKS_R15
	local toolParts = {}
	if flags.showHandTool then
		toolParts = Mod.getEquippedToolParts(char)
	end
	local handPart = Mod.getHandAnchorPart(char)

	local maxNeeded = #links + #toolParts + 2
	ensureLinePool(entry.skeletonLines, maxNeeded, 1.8, color)

	local idx = 0
	for _, pair in ipairs(links) do
		local pA = char:FindFirstChild(pair[1])
		local pB = char:FindFirstChild(pair[2])
		if pA and pA:IsA("BasePart") and pB and pB:IsA("BasePart") then
			local spA, visA = cam:WorldToViewportPoint(pA.Position)
			local spB, visB = cam:WorldToViewportPoint(pB.Position)
			if visA and visB and spA.Z > 0.25 and spB.Z > 0.25 then
				idx += 1
				local ln = entry.skeletonLines[idx]
				if ln then
					ln.From = Vector2.new(spA.X, spA.Y)
					ln.To = Vector2.new(spB.X, spB.Y)
					ln.Color = color
					ln.Visible = true
				end
			end
		end
	end

	if flags.showHandTool and #toolParts > 0 then
		local firstToolPart = toolParts[1]
		if handPart and handPart:IsA("BasePart") and firstToolPart then
			local spH, visH = cam:WorldToViewportPoint(handPart.Position)
			local spT, visT = cam:WorldToViewportPoint(firstToolPart.Position)
			if visH and visT and spH.Z > 0.25 and spT.Z > 0.25 then
				idx += 1
				local ln = entry.skeletonLines[idx]
				if ln then
					ln.From = Vector2.new(spH.X, spH.Y)
					ln.To = Vector2.new(spT.X, spT.Y)
					ln.Color = CFG.TOOL_ESP_COLOR
					ln.Visible = true
				end
			end
		end
		for i = 1, #toolParts - 1 do
			local aPart = toolParts[i]
			local bPart = toolParts[i + 1]
			local spA, visA = cam:WorldToViewportPoint(aPart.Position)
			local spB, visB = cam:WorldToViewportPoint(bPart.Position)
			if visA and visB and spA.Z > 0.25 and spB.Z > 0.25 then
				idx += 1
				local ln = entry.skeletonLines[idx]
				if ln then
					ln.From = Vector2.new(spA.X, spA.Y)
					ln.To = Vector2.new(spB.X, spB.Y)
					ln.Color = CFG.TOOL_ESP_COLOR
					ln.Visible = true
				end
			end
		end
	end

	for i = idx + 1, #entry.skeletonLines do
		safeDrawingHide(entry.skeletonLines[i])
	end
end

function Mod.renderBodyPartsAndHand(entry, char, color, flags)
	if not flags.bodyParts or not char then
		hideSquarePool(entry.bodyPartBoxes)
		hideSquarePool(entry.toolBoxes)
		safeDrawingHide(entry.handText)
		return
	end

	local validBoxes = {}
	for _, partName in ipairs(CFG.BODY_PART_NAMES) do
		local part = char:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			local x, y, w, h = projectPartToScreenBox(part)
			if x then
				table.insert(validBoxes, { x = x, y = y, w = w, h = h, col = color })
			end
		end
	end

	ensureSquarePool(entry.bodyPartBoxes, #validBoxes, 1.35, color)
	for i = 1, #validBoxes do
		local boxData = validBoxes[i]
		local sq = entry.bodyPartBoxes[i]
		if sq then
			sq.Position = Vector2.new(boxData.x, boxData.y)
			sq.Size = Vector2.new(boxData.w, boxData.h)
			sq.Color = boxData.col
			sq.Visible = true
		end
	end

	local toolParts, toolName = {}, nil
	if flags.showHandTool then
		toolParts, toolName = Mod.getEquippedToolParts(char)
	end

	local toolBoxes = {}
	local topMostX, topMostY = math.huge, math.huge
	for _, tPart in ipairs(toolParts) do
		local x, y, w, h = projectPartToScreenBox(tPart)
		if x then
			table.insert(toolBoxes, { x = x, y = y, w = w, h = h })
			local cx = x + w * 0.5
			if y < topMostY then
				topMostY = y
				topMostX = cx
			end
		end
	end

	ensureSquarePool(entry.toolBoxes, #toolBoxes, 1.5, CFG.TOOL_ESP_COLOR)
	for i = 1, #toolBoxes do
		local tb = toolBoxes[i]
		local sq = entry.toolBoxes[i]
		if sq then
			sq.Position = Vector2.new(tb.x, tb.y)
			sq.Size = Vector2.new(tb.w, tb.h)
			sq.Color = CFG.TOOL_ESP_COLOR
			sq.Visible = true
		end
	end

	if entry.handText then
		if toolName and topMostX < math.huge then
			entry.handText.Text = "[" .. toolName .. "]"
			entry.handText.Position = Vector2.new(topMostX, topMostY - 16)
			entry.handText.Color = CFG.TOOL_ESP_COLOR
			entry.handText.Visible = true
		else
			safeDrawingHide(entry.handText)
		end
	end
end

function Mod.shouldIncludePlayerInEsp(plr)
	if not plr or plr.Parent ~= Players then
		return false
	end
	if runtime.hiddenEspPlayers[plr] then
		return false
	end
	if Mod.isMiniBarEspActive(plr) then
		return true
	end
	if not state.espEnabled then
		return false
	end
	if plr == localPlayer then
		return state.espSelfInGeneral == true
	end
	return true
end

function Mod.resolvePlayerEspColor(plr, isSelf, exposed, isMiniOnly)
	if Mod.isBlacklisted(plr) then
		return CFG.BLACKLIST_RED_COLOR
	end
	if isMiniOnly then
		return CFG.MINI_BAR_ESP_COLOR
	end
	if isSelf then
		return CFG.SELF_ESP_COLOR
	end
	if state.espOthersUseMyEsp then
		return CFG.SELF_ESP_COLOR
	end
	if exposed then
		return CFG.EXPOSED_GREEN_COLOR
	end
	return CFG.DEFAULT_BOX_COLOR
end

function Mod.updateDrawingEsp()
	local cam = getActiveCamera()
	if not Mod.hasAnyEspActive() or not cam then
		for _, entry in pairs(runtime.espEntries) do
			Mod.hideEspEntry(entry)
		end
		return
	end
	for plr, entry in pairs(runtime.espEntries) do
		if plr.Parent ~= Players or not Mod.shouldIncludePlayerInEsp(plr) then
			Mod.hideEspEntry(entry)
		end
	end
	local myRoot = localPlayer.Character and (localPlayer.Character:FindFirstChild("HumanoidRootPart") or localPlayer.Character:FindFirstChild("Head"))
	local refPos = if (myRoot and myRoot:IsA("BasePart")) then myRoot.Position else cam.CFrame.Position
	local vp = cam.ViewportSize
	local boxStyle = CFG.BOX_STYLES[state.boxStyleIndex] or "Cantos"
	local originMode = CFG.LINE_ORIGINS[state.lineOriginIndex] or "Baixo"
	local lineFrom = if originMode == "Cima" then Vector2.new(vp.X * 0.5, vp.Y * 0.08) elseif originMode == "Meio" then Vector2.new(vp.X * 0.5, vp.Y * 0.5) else Vector2.new(vp.X * 0.5, vp.Y * 0.92)

	for _, plr in ipairs(Players:GetPlayers()) do
		if Mod.shouldIncludePlayerInEsp(plr) then
			local isSelf = (plr == localPlayer)
			local isMiniOnly = Mod.isMiniBarEspActive(plr) and (not state.espEnabled or (isSelf and not state.espSelfInGeneral))
			local isBlacklisted = Mod.isBlacklisted(plr)
			local entry = Mod.getOrCreateEspEntry(plr)
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
			local distStuds = if (root and root:IsA("BasePart")) then (root.Position - refPos).Magnitude else math.huge
			local withinMaxDist = isMiniOnly or isBlacklisted or isSelf or (distStuds <= state.espMaxDistance)

			if char and hum and hum.Health > 0 and root and root:IsA("BasePart") and withinMaxDist then
				local flags = Mod.getEspFlagsForTarget(plr, isSelf, isMiniOnly)
				local exposed = (not isSelf) and (not isBlacklisted) and state.espExposedGreen and Mod.isTargetExposed(char, root)
				local activeColor = Mod.resolvePlayerEspColor(plr, isSelf, exposed, isMiniOnly)

				if entry.aura then
					if flags.aura and not isSelf then
						entry.aura.Parent = Mod.ensureEspAuraFolder()
						entry.aura.Adornee = char
						entry.aura.FillColor = activeColor
						entry.aura.OutlineColor = activeColor
						entry.aura.Enabled = true
					else
						entry.aura.Enabled = false
					end
				end

				Mod.renderSkeletonAndHand(entry, char, hum, activeColor, flags)
				Mod.renderBodyPartsAndHand(entry, char, activeColor, flags)

				local screenPos, onScreen = cam:WorldToViewportPoint(root.Position)
				if onScreen and screenPos.Z > 2 then
					local depthScale = math.clamp(1250 / math.max(screenPos.Z, 4), 16, 105)
					local boxW = depthScale * 0.72
					local boxH = depthScale * 1.18
					local topLeftX = screenPos.X - boxW * 0.5
					local topLeftY = screenPos.Y - boxH * 0.5

					if flags.box2D then
						if boxStyle == "Cantos" then
							safeDrawingHide(entry.fullBox)
							Mod.updateCornerBox(entry.corners, topLeftX, topLeftY, boxW, boxH, activeColor)
						else
							for i = 1, 8 do
								safeDrawingHide(entry.corners[i])
							end
							if entry.fullBox then
								entry.fullBox.Size = Vector2.new(boxW, boxH)
								entry.fullBox.Position = Vector2.new(topLeftX, topLeftY)
								entry.fullBox.Color = activeColor
								entry.fullBox.Visible = true
							end
						end
					else
						safeDrawingHide(entry.fullBox)
						for i = 1, 8 do
							safeDrawingHide(entry.corners[i])
						end
					end

					if flags.line and entry.tracer and not isSelf then
						entry.tracer.From = lineFrom
						entry.tracer.To = Vector2.new(screenPos.X, topLeftY + boxH * 0.5)
						entry.tracer.Color = if isBlacklisted then CFG.BLACKLIST_RED_COLOR elseif isMiniOnly then CFG.MINI_BAR_ESP_COLOR elseif state.espOthersUseMyEsp then CFG.SELF_ESP_COLOR elseif exposed then CFG.EXPOSED_GREEN_COLOR else CFG.DEFAULT_LINE_COLOR
						entry.tracer.Visible = true
					else
						safeDrawingHide(entry.tracer)
					end

					if entry.nameText then
						if flags.name or isBlacklisted then
							local baseLabel = if isSelf then (plr.DisplayName .. " [EU]") else plr.DisplayName
							if isBlacklisted then
								baseLabel = "[LISTA NEGRA] " .. baseLabel
							end
							entry.nameText.Text = baseLabel
							entry.nameText.Position = Vector2.new(screenPos.X, topLeftY - 18)
							entry.nameText.Color = activeColor
							entry.nameText.Visible = true
						else
							safeDrawingHide(entry.nameText)
						end
					end

					if entry.distText then
						if flags.distance then
							entry.distText.Text = tostring(math.floor(distStuds)) .. "m"
							entry.distText.Position = Vector2.new(screenPos.X, topLeftY + boxH + 4)
							entry.distText.Color = activeColor
							entry.distText.Visible = true
						else
							safeDrawingHide(entry.distText)
						end
					end
				else
					safeDrawingHide(entry.fullBox)
					for i = 1, 8 do
						safeDrawingHide(entry.corners[i])
					end
					safeDrawingHide(entry.tracer)
					safeDrawingHide(entry.nameText)
					safeDrawingHide(entry.distText)
				end
			else
				Mod.hideEspEntry(entry)
			end
		end
	end
end

-- 7. FPS/MS e Janela Espec (estilo cartao com avatar, @username, distancia, mini barra ESP e lista negra)
do
	UI.statsGui = Instance.new("ScreenGui")
	UI.statsGui.Name = "SemiAdminFPSMS"
	UI.statsGui.ResetOnSpawn = false
	UI.statsGui.DisplayOrder = 20
	UI.statsGui.Parent = playerGui

	local statsFrame = Instance.new("Frame")
	statsFrame.Size = UDim2.fromOffset(152, 34)
	statsFrame.Position = UDim2.new(0.5, -76, 0.04, 0)
	statsFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	statsFrame.BackgroundTransparency = 0.12
	statsFrame.BorderSizePixel = 0
	statsFrame.Active = true
	statsFrame.Draggable = true
	statsFrame.Parent = UI.statsGui
	Instance.new("UICorner", statsFrame).CornerRadius = UDim.new(0, 7)

	local statsStroke = Instance.new("UIStroke")
	statsStroke.Color = Color3.fromRGB(85, 115, 210)
	statsStroke.Thickness = 1.2
	statsStroke.Parent = statsFrame

	UI.statsLabel = Instance.new("TextLabel")
	UI.statsLabel.Size = UDim2.fromScale(1, 1)
	UI.statsLabel.BackgroundTransparency = 1
	UI.statsLabel.Text = "FPS: 60 | MS: 16"
	UI.statsLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
	UI.statsLabel.Font = Enum.Font.GothamBold
	UI.statsLabel.TextSize = 13
	UI.statsLabel.Parent = statsFrame

	UI.specGui = Instance.new("ScreenGui")
	UI.specGui.Name = "SemiAdminSpecSeparate"
	UI.specGui.ResetOnSpawn = false
	UI.specGui.DisplayOrder = 22
	UI.specGui.Enabled = false
	UI.specGui.Parent = playerGui

	local specFrame = Instance.new("Frame")
	specFrame.Size = UDim2.fromOffset(330, 386)
	specFrame.Position = UDim2.new(0.5, -165, 0.12, 0)
	specFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
	specFrame.BorderSizePixel = 0
	specFrame.Active = true
	specFrame.Draggable = true
	specFrame.Parent = UI.specGui
	Instance.new("UICorner", specFrame).CornerRadius = UDim.new(0, 8)
	local specStroke = Instance.new("UIStroke")
	specStroke.Color = Color3.fromRGB(55, 62, 82)
	specStroke.Thickness = 1.2
	specStroke.Parent = specFrame

	local specTitle = Instance.new("TextLabel")
	specTitle.Size = UDim2.new(1, -42, 0, 24)
	specTitle.Position = UDim2.fromOffset(10, 4)
	specTitle.BackgroundTransparency = 1
	specTitle.Text = "Players • Espec (Sem Limite)"
	specTitle.TextColor3 = Color3.fromRGB(245, 247, 255)
	specTitle.TextXAlignment = Enum.TextXAlignment.Left
	specTitle.Font = Enum.Font.GothamBold
	specTitle.TextSize = 13
	specTitle.Parent = specFrame

	UI.closeSpecBtn = Instance.new("TextButton")
	UI.closeSpecBtn.Size = UDim2.fromOffset(24, 22)
	UI.closeSpecBtn.Position = UDim2.new(1, -32, 0, 5)
	UI.closeSpecBtn.BackgroundColor3 = Color3.fromRGB(165, 45, 55)
	UI.closeSpecBtn.Text = "X"
	UI.closeSpecBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.closeSpecBtn.Font = Enum.Font.GothamBold
	UI.closeSpecBtn.TextSize = 11
	UI.closeSpecBtn.BorderSizePixel = 0
	UI.closeSpecBtn.Parent = specFrame
	Instance.new("UICorner", UI.closeSpecBtn).CornerRadius = UDim.new(0, 5)

	-- Barra de busca + limpar + ordenacao
	UI.searchBox = Instance.new("TextBox")
	UI.searchBox.Size = UDim2.new(1, -138, 0, 26)
	UI.searchBox.Position = UDim2.fromOffset(10, 32)
	UI.searchBox.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
	UI.searchBox.TextColor3 = Color3.fromRGB(245, 247, 255)
	UI.searchBox.PlaceholderText = "Buscar nome, @user ou ID..."
	UI.searchBox.PlaceholderColor3 = Color3.fromRGB(135, 145, 168)
	UI.searchBox.Text = ""
	UI.searchBox.ClearTextOnFocus = false
	UI.searchBox.Font = Enum.Font.Gotham
	UI.searchBox.TextSize = 11
	UI.searchBox.BorderSizePixel = 0
	UI.searchBox.Parent = specFrame
	Instance.new("UICorner", UI.searchBox).CornerRadius = UDim.new(0, 6)

	UI.clearSearchBtn = Instance.new("TextButton")
	UI.clearSearchBtn.Size = UDim2.fromOffset(24, 26)
	UI.clearSearchBtn.Position = UDim2.new(1, -124, 0, 32)
	UI.clearSearchBtn.BackgroundColor3 = Color3.fromRGB(40, 45, 58)
	UI.clearSearchBtn.Text = "⌫"
	UI.clearSearchBtn.TextColor3 = Color3.fromRGB(220, 230, 250)
	UI.clearSearchBtn.Font = Enum.Font.GothamBold
	UI.clearSearchBtn.TextSize = 11
	UI.clearSearchBtn.BorderSizePixel = 0
	UI.clearSearchBtn.Parent = specFrame
	Instance.new("UICorner", UI.clearSearchBtn).CornerRadius = UDim.new(0, 6)

	UI.sortDistBtn = Instance.new("TextButton")
	UI.sortDistBtn.Size = UDim2.fromOffset(92, 26)
	UI.sortDistBtn.Position = UDim2.new(1, -96, 0, 32)
	UI.sortDistBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
	UI.sortDistBtn.Text = "Ordem: A-Z"
	UI.sortDistBtn.TextColor3 = Color3.fromRGB(225, 235, 255)
	UI.sortDistBtn.Font = Enum.Font.GothamBold
	UI.sortDistBtn.TextSize = 10
	UI.sortDistBtn.BorderSizePixel = 0
	UI.sortDistBtn.Parent = specFrame
	Instance.new("UICorner", UI.sortDistBtn).CornerRadius = UDim.new(0, 6)

	-- Cabecalho compacto do alvo selecionado
	local summaryCard = Instance.new("Frame")
	summaryCard.Size = UDim2.new(1, -20, 0, 74)
	summaryCard.Position = UDim2.fromOffset(10, 64)
	summaryCard.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
	summaryCard.BorderSizePixel = 0
	summaryCard.Parent = specFrame
	Instance.new("UICorner", summaryCard).CornerRadius = UDim.new(0, 7)

	UI.avatarImg = Instance.new("ImageLabel")
	UI.avatarImg.Size = UDim2.fromOffset(58, 58)
	UI.avatarImg.Position = UDim2.fromOffset(8, 8)
	UI.avatarImg.BackgroundColor3 = Color3.fromRGB(34, 38, 50)
	UI.avatarImg.BorderSizePixel = 0
	UI.avatarImg.Image = ""
	UI.avatarImg.Parent = summaryCard
	Instance.new("UICorner", UI.avatarImg).CornerRadius = UDim.new(1, 0)

	UI.infoNameLabel = Instance.new("TextLabel")
	UI.infoNameLabel.Size = UDim2.new(1, -76, 0, 18)
	UI.infoNameLabel.Position = UDim2.fromOffset(74, 7)
	UI.infoNameLabel.BackgroundTransparency = 1
	UI.infoNameLabel.Text = "Alvo: Nenhum"
	UI.infoNameLabel.TextColor3 = Color3.fromRGB(245, 247, 255)
	UI.infoNameLabel.TextXAlignment = Enum.TextXAlignment.Left
	UI.infoNameLabel.Font = Enum.Font.GothamBold
	UI.infoNameLabel.TextSize = 12
	UI.infoNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	UI.infoNameLabel.Parent = summaryCard

	UI.infoHpLabel = Instance.new("TextLabel")
	UI.infoHpLabel.Size = UDim2.new(1, -76, 0, 16)
	UI.infoHpLabel.Position = UDim2.fromOffset(74, 27)
	UI.infoHpLabel.BackgroundTransparency = 1
	UI.infoHpLabel.Text = "Vida: - | Dist: -"
	UI.infoHpLabel.TextColor3 = Color3.fromRGB(120, 230, 150)
	UI.infoHpLabel.TextXAlignment = Enum.TextXAlignment.Left
	UI.infoHpLabel.Font = Enum.Font.GothamBold
	UI.infoHpLabel.TextSize = 11
	UI.infoHpLabel.TextTruncate = Enum.TextTruncate.AtEnd
	UI.infoHpLabel.Parent = summaryCard

	UI.infoMetaLabel = Instance.new("TextLabel")
	UI.infoMetaLabel.Size = UDim2.new(1, -76, 0, 16)
	UI.infoMetaLabel.Position = UDim2.fromOffset(74, 46)
	UI.infoMetaLabel.BackgroundTransparency = 1
	UI.infoMetaLabel.Text = "ID: - | Conta: - | Status: -"
	UI.infoMetaLabel.TextColor3 = Color3.fromRGB(175, 190, 220)
	UI.infoMetaLabel.TextXAlignment = Enum.TextXAlignment.Left
	UI.infoMetaLabel.Font = Enum.Font.Gotham
	UI.infoMetaLabel.TextSize = 10
	UI.infoMetaLabel.TextTruncate = Enum.TextTruncate.AtEnd
	UI.infoMetaLabel.Parent = summaryCard

	-- Barra de navegacao e acoes do alvo
	UI.prevBtn = Instance.new("TextButton")
	UI.prevBtn.Size = UDim2.fromOffset(66, 26)
	UI.prevBtn.Position = UDim2.fromOffset(10, 144)
	UI.prevBtn.BackgroundColor3 = Color3.fromRGB(38, 43, 56)
	UI.prevBtn.Text = "< Ant"
	UI.prevBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.prevBtn.Font = Enum.Font.GothamBold
	UI.prevBtn.TextSize = 11
	UI.prevBtn.BorderSizePixel = 0
	UI.prevBtn.Parent = specFrame
	Instance.new("UICorner", UI.prevBtn).CornerRadius = UDim.new(0, 6)

	UI.nextBtn = Instance.new("TextButton")
	UI.nextBtn.Size = UDim2.fromOffset(66, 26)
	UI.nextBtn.Position = UDim2.fromOffset(80, 144)
	UI.nextBtn.BackgroundColor3 = Color3.fromRGB(38, 43, 56)
	UI.nextBtn.Text = "Prox >"
	UI.nextBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.nextBtn.Font = Enum.Font.GothamBold
	UI.nextBtn.TextSize = 11
	UI.nextBtn.BorderSizePixel = 0
	UI.nextBtn.Parent = specFrame
	Instance.new("UICorner", UI.nextBtn).CornerRadius = UDim.new(0, 6)

	UI.tpToTargetBtn = Instance.new("TextButton")
	UI.tpToTargetBtn.Size = UDim2.fromOffset(92, 26)
	UI.tpToTargetBtn.Position = UDim2.fromOffset(150, 144)
	UI.tpToTargetBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 95)
	UI.tpToTargetBtn.Text = "IR ATE"
	UI.tpToTargetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.tpToTargetBtn.Font = Enum.Font.GothamBlack
	UI.tpToTargetBtn.TextSize = 10
	UI.tpToTargetBtn.BorderSizePixel = 0
	UI.tpToTargetBtn.Parent = specFrame
	Instance.new("UICorner", UI.tpToTargetBtn).CornerRadius = UDim.new(0, 6)

	UI.stopBtn = Instance.new("TextButton")
	UI.stopBtn.Size = UDim2.fromOffset(74, 26)
	UI.stopBtn.Position = UDim2.fromOffset(246, 144)
	UI.stopBtn.BackgroundColor3 = Color3.fromRGB(145, 48, 58)
	UI.stopBtn.Text = "Parar"
	UI.stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.stopBtn.Font = Enum.Font.GothamBold
	UI.stopBtn.TextSize = 11
	UI.stopBtn.BorderSizePixel = 0
	UI.stopBtn.Parent = specFrame
	Instance.new("UICorner", UI.stopBtn).CornerRadius = UDim.new(0, 6)

	UI.freeCamSpecBtn = Instance.new("TextButton")
	UI.freeCamSpecBtn.Size = UDim2.new(1, -20, 0, 24)
	UI.freeCamSpecBtn.Position = UDim2.fromOffset(10, 175)
	UI.freeCamSpecBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 165)
	UI.freeCamSpecBtn.Text = "CAMERA LIVRE: OFF"
	UI.freeCamSpecBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.freeCamSpecBtn.Font = Enum.Font.GothamBlack
	UI.freeCamSpecBtn.TextSize = 10
	UI.freeCamSpecBtn.BorderSizePixel = 0
	UI.freeCamSpecBtn.Parent = specFrame
	Instance.new("UICorner", UI.freeCamSpecBtn).CornerRadius = UDim.new(0, 6)

	-- Lista de cartoes de jogadores
	UI.playerListScroll = Instance.new("ScrollingFrame")
	UI.playerListScroll.Size = UDim2.new(1, -20, 0, 172)
	UI.playerListScroll.Position = UDim2.fromOffset(10, 204)
	UI.playerListScroll.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
	UI.playerListScroll.BorderSizePixel = 0
	UI.playerListScroll.ScrollBarThickness = 3
	UI.playerListScroll.CanvasSize = UDim2.fromOffset(0, 0)
	UI.playerListScroll.Parent = specFrame
	Instance.new("UICorner", UI.playerListScroll).CornerRadius = UDim.new(0, 7)

	local listLay = Instance.new("UIListLayout")
	listLay.Padding = UDim.new(0, 4)
	listLay.Parent = UI.playerListScroll

	local listPad = Instance.new("UIPadding")
	listPad.PaddingTop = UDim.new(0, 4)
	listPad.PaddingBottom = UDim.new(0, 4)
	listPad.PaddingLeft = UDim.new(0, 4)
	listPad.PaddingRight = UDim.new(0, 4)
	listPad.Parent = UI.playerListScroll

	-- Menu contextual (...) com ESP Mini Barra + Config Propria + Lista Negra + Puxar
	UI.rowMenuFrame = Instance.new("Frame")
	UI.rowMenuFrame.Size = UDim2.fromOffset(182, 206)
	UI.rowMenuFrame.Position = UDim2.fromOffset(132, 182)
	UI.rowMenuFrame.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
	UI.rowMenuFrame.BorderSizePixel = 0
	UI.rowMenuFrame.ZIndex = 15
	UI.rowMenuFrame.Visible = false
	UI.rowMenuFrame.Parent = specFrame
	Instance.new("UICorner", UI.rowMenuFrame).CornerRadius = UDim.new(0, 7)
	local mStroke = Instance.new("UIStroke")
	mStroke.Color = Color3.fromRGB(95, 125, 215)
	mStroke.Thickness = 1.3
	mStroke.Parent = UI.rowMenuFrame

	local mLay = Instance.new("UIListLayout")
	mLay.Padding = UDim.new(0, 3)
	mLay.Parent = UI.rowMenuFrame

	local mPad = Instance.new("UIPadding")
	mPad.PaddingTop = UDim.new(0, 5)
	mPad.PaddingBottom = UDim.new(0, 5)
	mPad.PaddingLeft = UDim.new(0, 5)
	mPad.PaddingRight = UDim.new(0, 5)
	mPad.Parent = UI.rowMenuFrame

	local function makeMenuItem(txt, color)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, 23)
		b.BackgroundColor3 = color or Color3.fromRGB(38, 44, 60)
		b.Text = txt
		b.TextColor3 = Color3.fromRGB(245, 248, 255)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.BorderSizePixel = 0
		b.ZIndex = 16
		b.Parent = UI.rowMenuFrame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, 6)
		p.Parent = b
		return b
	end

	UI.menuMiniEspBtn = makeMenuItem("✦ ESP Mini Barra: OFF", Color3.fromRGB(82, 68, 28))
	UI.menuMiniCfgBtn = makeMenuItem("⚙ Config ESP Mini Barra", Color3.fromRGB(45, 58, 86))
	UI.menuBlacklistBtn = makeMenuItem("⛔ Lista Negra (ESP Vermelho)", Color3.fromRGB(115, 32, 42))
	UI.menuCopyUserBtn = makeMenuItem("@ Copiar @username")
	UI.menuCopyIdBtn = makeMenuItem("# Copiar User ID")
	UI.menuToggleEspBtn = makeMenuItem("👁 Ocultar / Mostrar ESP")
	UI.menuPullBtn = makeMenuItem("⇄ Puxar (Seguro)", Color3.fromRGB(68, 56, 110))

	-- Painel proprio de configuracao do ESP da Mini Barra
	UI.miniEspCfgFrame = Instance.new("Frame")
	UI.miniEspCfgFrame.Size = UDim2.fromOffset(186, 226)
	UI.miniEspCfgFrame.Position = UDim2.fromOffset(128, 174)
	UI.miniEspCfgFrame.BackgroundColor3 = Color3.fromRGB(24, 28, 39)
	UI.miniEspCfgFrame.BorderSizePixel = 0
	UI.miniEspCfgFrame.ZIndex = 20
	UI.miniEspCfgFrame.Visible = false
	UI.miniEspCfgFrame.Parent = specFrame
	Instance.new("UICorner", UI.miniEspCfgFrame).CornerRadius = UDim.new(0, 7)
	local cfgStroke = Instance.new("UIStroke")
	cfgStroke.Color = Color3.fromRGB(255, 185, 45)
	cfgStroke.Thickness = 1.3
	cfgStroke.Parent = UI.miniEspCfgFrame

	local cfgTitle = Instance.new("TextLabel")
	cfgTitle.Size = UDim2.new(1, -28, 0, 20)
	cfgTitle.Position = UDim2.fromOffset(6, 4)
	cfgTitle.BackgroundTransparency = 1
	cfgTitle.Text = "Config ESP Mini Barra"
	cfgTitle.TextColor3 = Color3.fromRGB(255, 210, 110)
	cfgTitle.TextXAlignment = Enum.TextXAlignment.Left
	cfgTitle.Font = Enum.Font.GothamBold
	cfgTitle.TextSize = 10
	cfgTitle.ZIndex = 21
	cfgTitle.Parent = UI.miniEspCfgFrame

	UI.closeMiniCfgBtn = Instance.new("TextButton")
	UI.closeMiniCfgBtn.Size = UDim2.fromOffset(20, 20)
	UI.closeMiniCfgBtn.Position = UDim2.new(1, -24, 0, 4)
	UI.closeMiniCfgBtn.BackgroundColor3 = Color3.fromRGB(155, 45, 55)
	UI.closeMiniCfgBtn.Text = "X"
	UI.closeMiniCfgBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	UI.closeMiniCfgBtn.Font = Enum.Font.GothamBold
	UI.closeMiniCfgBtn.TextSize = 10
	UI.closeMiniCfgBtn.BorderSizePixel = 0
	UI.closeMiniCfgBtn.ZIndex = 21
	UI.closeMiniCfgBtn.Parent = UI.miniEspCfgFrame
	Instance.new("UICorner", UI.closeMiniCfgBtn).CornerRadius = UDim.new(0, 4)

	local cfgList = Instance.new("ScrollingFrame")
	cfgList.Size = UDim2.new(1, -10, 1, -30)
	cfgList.Position = UDim2.fromOffset(5, 26)
	cfgList.BackgroundTransparency = 1
	cfgList.ScrollBarThickness = 2
	cfgList.CanvasSize = UDim2.fromOffset(0, 216)
	cfgList.ZIndex = 21
	cfgList.Parent = UI.miniEspCfgFrame

	local cLay = Instance.new("UIListLayout")
	cLay.Padding = UDim.new(0, 3)
	cLay.Parent = cfgList

	local miniOptDefs = {
		{ key = "box2D", label = "Caixa 2D" },
		{ key = "line", label = "Linha" },
		{ key = "skeleton", label = "Esqueleto" },
		{ key = "bodyParts", label = "Partes Corpo" },
		{ key = "showHandTool", label = "Item na Mao" },
		{ key = "aura", label = "Aura" },
		{ key = "name", label = "Nome" },
		{ key = "distance", label = "Distancia" },
	}

	for _, opt in ipairs(miniOptDefs) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, 24)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.BorderSizePixel = 0
		b.ZIndex = 22
		b.Parent = cfgList
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, 6)
		p.Parent = b

		local function refreshOptBtn()
			local on = state.miniBarEspConfig[opt.key] == true
			b.Text = opt.label .. ": " .. (if on then "ON" else "OFF")
			b.BackgroundColor3 = if on then Color3.fromRGB(52, 86, 62) else Color3.fromRGB(40, 44, 56)
			b.TextColor3 = if on then Color3.fromRGB(185, 255, 205) else Color3.fromRGB(190, 198, 215)
		end
		refreshOptBtn()

		b.MouseButton1Click:Connect(function()
			state.miniBarEspConfig[opt.key] = not (state.miniBarEspConfig[opt.key] == true)
			refreshOptBtn()
			Mod.updateDrawingEsp()
		end)
	end
end

-- 8. Espec (instantaneo em longa distancia), Cartoes, Camera Livre e Invisibilidade
function Mod.refreshFreeCamVisual()
	if state.freeCamEnabled then
		UI.freeCamSpecBtn.Text = "CAMERA LIVRE: ON"
		UI.freeCamSpecBtn.BackgroundColor3 = Color3.fromRGB(30, 175, 125)
	else
		UI.freeCamSpecBtn.Text = "CAMERA LIVRE: OFF"
		UI.freeCamSpecBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 165)
	end
end

function Mod.restoreNormalCamera()
	local cam = getActiveCamera()
	if not cam then
		return
	end
	state.spectateLongRangeMode = false
	cam.CameraType = Enum.CameraType.Custom
	if state.spectateEnabled and state.spectateTarget and state.spectateTarget.Parent == Players then
		local tChar = state.spectateTarget.Character
		local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
		local tRoot = tChar and (tChar:FindFirstChild("HumanoidRootPart") or tChar:FindFirstChild("Head"))
		if tHum then
			cam.CameraSubject = tHum
		elseif tRoot then
			cam.CameraSubject = tRoot
		end
	else
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			cam.CameraSubject = hum
		end
	end
end

function Mod.updateSpectateStats()
	local target = state.spectateTarget
	if not target or target.Parent ~= Players then
		UI.infoNameLabel.Text = "Alvo: Nenhum (" .. tostring(#Players:GetPlayers()) .. " no servidor)"
		UI.infoHpLabel.Text = "Vida: - | Dist: -"
		UI.infoMetaLabel.Text = "ID: - | Conta: - | Status: -"
		UI.avatarImg.Image = ""
		return
	end
	local blTag = if Mod.isBlacklisted(target) then " [LISTA NEGRA]" else ""
	UI.infoNameLabel.Text = string.format("%s (@%s)%s", target.DisplayName, target.Name, blTag)
	local hum = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
	local distVal = Mod.getPlayerDistanceStuds(target)
	local distStr = if distVal then (tostring(distVal) .. " st" .. (if state.spectateLongRangeMode then " [Direto]" else "")) else "Buscando..."
	if hum then
		UI.infoHpLabel.Text = string.format("Vida: %d/%d | %s", math.max(0, math.floor(hum.Health)), math.floor(hum.MaxHealth), distStr)
	else
		UI.infoHpLabel.Text = "Vida: Sem hum | " .. distStr
	end
	local statusStr = if not target.Character then "NoChar" elseif hum and hum.Health > 0 then "Vivo" else "Morto"
	UI.infoMetaLabel.Text = string.format("ID: %d | Conta: %dd | %s", target.UserId, math.max(0, tonumber(target.AccountAge) or 0), statusStr)
end

function Mod.syncSpectateCamera(target, now)
	local cam = getActiveCamera()
	if not cam or not target or target.Parent ~= Players then
		return
	end
	local char = target.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	local targetPos = Mod.getTargetAnchorPos(target)
	local myPos = Mod.getTargetAnchorPos(localPlayer) or cam.CFrame.Position
	local distFromMe = if (myPos and targetPos) then (targetPos - myPos).Magnitude else math.huge

	if targetPos and distFromMe >= 80 and (now - runtime.lastSpectateStreamAt) >= 0.14 then
		runtime.lastSpectateStreamAt = now
		Mod.requestAreaStreamNear(targetPos, now, 0.14, 18)
	end

	local hasActiveSubject = (char ~= nil and char.Parent ~= nil and (hum ~= nil or root ~= nil) and distFromMe < 650)
	if hasActiveSubject then
		state.spectateLongRangeMode = false
		if cam.CameraType ~= Enum.CameraType.Custom then
			cam.CameraType = Enum.CameraType.Custom
		end
		local desiredSubject = hum or root
		if desiredSubject and cam.CameraSubject ~= desiredSubject then
			cam.CameraSubject = desiredSubject
		end
	elseif targetPos then
		-- Renderiza e acompanha imediatamente em qualquer distancia (ex: 1000+ studs)
		state.spectateLongRangeMode = true
		if cam.CameraType ~= Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Scriptable
		end
		local focusPos = targetPos + Vector3.new(0, state.spectateCamHeight, 0)
		local rotCf = CFrame.fromOrientation(state.spectatePitch, state.spectateYaw, 0)
		local backVec = rotCf.LookVector * (-state.spectateCamDist)
		cam.CFrame = CFrame.lookAt(focusPos + backVec, focusPos)
	end
end

function Mod.setFreeCamEnabled(enabled)
	local cam = getActiveCamera()
	local nextState = if enabled then true else false
	if state.freeCamEnabled == nextState then
		Mod.refreshFreeCamVisual()
		return
	end
	state.freeCamEnabled = nextState
	if state.freeCamEnabled then
		state.spectateEnabled = false
		state.spectateTarget = nil
		state.spectateLongRangeMode = false
		state.spectateEnforceUntil = 0
		Mod.updateSpectateStats()
		Mod.applyFreeCamCharacterPause(true)
		local startPos = if cam then cam.CFrame.Position else Vector3.zero
		state.freeCamPos = startPos
		state.lastStreamRequestPos = nil
		state.lastStreamRequestAt = 0
		state.streamRequestInFlight = false
		local lookVec = if cam then cam.CFrame.LookVector else Vector3.new(0, 0, -1)
		state.freeCamYaw = math.atan2(-lookVec.X, -lookVec.Z)
		state.freeCamPitch = math.asin(math.clamp(lookVec.Y, -0.99, 0.99))
		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.new(startPos) * CFrame.fromOrientation(state.freeCamPitch, state.freeCamYaw, 0)
		end
		Mod.requestFreeCamAreaStream(startPos, os.clock(), true)
	else
		state.freeCamPos = nil
		state.lastStreamRequestPos = nil
		state.streamRequestInFlight = false
		Mod.applyFreeCamCharacterPause(false)
		Mod.restoreNormalCamera()
	end
	Mod.refreshFreeCamVisual()
end

UI.freeCamSpecBtn.MouseButton1Click:Connect(function()
	Mod.setFreeCamEnabled(not state.freeCamEnabled)
end)

UI.tpToTargetBtn.MouseButton1Click:Connect(function()
	if state.spectateTarget and state.spectateTarget.Parent == Players then
		Mod.teleportToPlayer(state.spectateTarget)
		Mod.updateSpectateStats()
		Mod.refreshPlayerRecommendations()
	end
end)

function Mod.getFilteredPlayers()
	local qLower = string.lower(state.searchFilter:match("^%s*(.-)%s*$") or "")
	local matched = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then
			if qLower == ""
				or string.find(string.lower(p.Name), qLower, 1, true)
				or string.find(string.lower(p.DisplayName), qLower, 1, true)
				or string.find(tostring(p.UserId), qLower, 1, true)
			then
				table.insert(matched, p)
			end
		end
	end
	if state.sortByDistance then
		table.sort(matched, function(a, b)
			local da = Mod.getPlayerDistanceStuds(a) or math.huge
			local db = Mod.getPlayerDistanceStuds(b) or math.huge
			if da == db then
				return string.lower(a.Name) < string.lower(b.Name)
			end
			return da < db
		end)
	else
		table.sort(matched, function(a, b)
			return string.lower(a.DisplayName) < string.lower(b.DisplayName)
		end)
	end
	return matched
end

function Mod.stopSpectate()
	state.spectateEnabled = false
	state.spectateTarget = nil
	state.spectateLongRangeMode = false
	state.spectateEnforceUntil = 0
	if not state.freeCamEnabled then
		Mod.restoreNormalCamera()
	end
	Mod.updateSpectateStats()
end

function Mod.selectTargetInstant(target)
	if not target or target == localPlayer or target.Parent ~= Players then
		Mod.stopSpectate()
		return
	end
	if state.freeCamEnabled then
		Mod.setFreeCamEnabled(false)
	end
	Mod.refreshKnownPlayerAnchors()
	state.spectateTarget = target
	state.spectateEnabled = true
	state.spectateEnforceUntil = os.clock() + 1.5
	local targetPos = Mod.getTargetAnchorPos(target)
	if targetPos then
		Mod.requestAreaStreamNear(targetPos, os.clock(), 0, 0)
	end
	Mod.syncSpectateCamera(target, os.clock())
	Mod.updateSpectateStats()
	local cached = runtime.thumbnailCache[target.UserId]
	if cached then
		UI.avatarImg.Image = cached
	else
		task.spawn(function()
			local ok, img = pcall(function()
				return Players:GetUserThumbnailAsync(target.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if ok and type(img) == "string" then
				runtime.thumbnailCache[target.UserId] = img
				if state.spectateTarget == target then
					UI.avatarImg.Image = img
				end
			end
		end)
	end
end

function Mod.cycleTarget(delta)
	local pool = Mod.getFilteredPlayers()
	if #pool == 0 then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= localPlayer then
				table.insert(pool, p)
			end
		end
	end
	if #pool == 0 then
		Mod.stopSpectate()
		return
	end
	local idx = 0
	for i, p in ipairs(pool) do
		if p == state.spectateTarget then
			idx = i
			break
		end
	end
	local nextIdx = idx + delta
	if nextIdx < 1 then
		nextIdx = #pool
	elseif nextIdx > #pool then
		nextIdx = 1
	end
	Mod.selectTargetInstant(pool[nextIdx])
end

function Mod.openPlayerContextMenu(plr, yPos)
	state.menuTargetPlayer = plr
	UI.miniEspCfgFrame.Visible = false
	if not plr or plr.Parent ~= Players then
		UI.rowMenuFrame.Visible = false
		return
	end
	local miniOn = Mod.isMiniBarEspActive(plr)
	UI.menuMiniEspBtn.Text = if miniOn then "✦ ESP Mini Barra: ON" else "✦ ESP Mini Barra: OFF"
	UI.menuMiniEspBtn.BackgroundColor3 = if miniOn then Color3.fromRGB(165, 115, 20) else Color3.fromRGB(82, 68, 28)

	local blOn = Mod.isBlacklisted(plr)
	UI.menuBlacklistBtn.Text = if blOn then "⛔ Remover Lista Negra" else "⛔ Lista Negra (ESP Vermelho)"
	UI.menuBlacklistBtn.BackgroundColor3 = if blOn then Color3.fromRGB(185, 35, 50) else Color3.fromRGB(115, 32, 42)

	local isHidden = runtime.hiddenEspPlayers[plr] == true
	UI.menuToggleEspBtn.Text = if isHidden then "👁 Mostrar no ESP" else "👁 Ocultar no ESP"

	local clampedY = math.clamp(yPos, 150, 190)
	UI.rowMenuFrame.Position = UDim2.fromOffset(132, clampedY)
	UI.rowMenuFrame.Visible = true
end

function Mod.refreshPlayerRecommendations()
	for _, child in ipairs(UI.playerListScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local list = Mod.getFilteredPlayers()
	local h = 0
	for _, p in ipairs(list) do
		local isSelected = (p == state.spectateTarget)
		local isHiddenEsp = (runtime.hiddenEspPlayers[p] == true)
		local isBlacklisted = Mod.isBlacklisted(p)
		local isMiniEsp = Mod.isMiniBarEspActive(p)
		local distVal = Mod.getPlayerDistanceStuds(p)
		local distText = if distVal then (tostring(distVal) .. " st") else "—"

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 38)
		card.BackgroundColor3 = if isBlacklisted then Color3.fromRGB(68, 24, 32) elseif isSelected then Color3.fromRGB(45, 62, 108) else Color3.fromRGB(30, 34, 46)
		card.BorderSizePixel = 0
		card.Parent = UI.playerListScroll
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)

		local av = Instance.new("ImageLabel")
		av.Size = UDim2.fromOffset(28, 28)
		av.Position = UDim2.fromOffset(5, 5)
		av.BackgroundColor3 = Color3.fromRGB(42, 47, 62)
		av.BorderSizePixel = 0
		av.Image = runtime.thumbnailCache[p.UserId] or ""
		av.Parent = card
		Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)

		if not runtime.thumbnailCache[p.UserId] then
			task.spawn(function()
				local ok, img = pcall(function()
					return Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				if ok and type(img) == "string" then
					runtime.thumbnailCache[p.UserId] = img
					if av and av.Parent then
						av.Image = img
					end
				end
			end)
		end

		local badgeSuffix = ""
		if isBlacklisted then
			badgeSuffix = badgeSuffix .. " [NEGRA]"
		end
		if isMiniEsp then
			badgeSuffix = badgeSuffix .. " [ESP]"
		end
		if isHiddenEsp then
			badgeSuffix = badgeSuffix .. " [OFF]"
		end

		local dispLbl = Instance.new("TextLabel")
		dispLbl.Size = UDim2.new(1, -138, 0, 15)
		dispLbl.Position = UDim2.fromOffset(38, 4)
		dispLbl.BackgroundTransparency = 1
		dispLbl.Text = p.DisplayName .. badgeSuffix
		dispLbl.TextColor3 = if isBlacklisted then Color3.fromRGB(255, 110, 125) elseif isHiddenEsp then Color3.fromRGB(165, 172, 192) else Color3.fromRGB(246, 248, 255)
		dispLbl.TextXAlignment = Enum.TextXAlignment.Left
		dispLbl.Font = Enum.Font.GothamBold
		dispLbl.TextSize = 11
		dispLbl.TextTruncate = Enum.TextTruncate.AtEnd
		dispLbl.Parent = card

		local userLbl = Instance.new("TextLabel")
		userLbl.Size = UDim2.new(1, -138, 0, 13)
		userLbl.Position = UDim2.fromOffset(38, 20)
		userLbl.BackgroundTransparency = 1
		userLbl.Text = "@" .. p.Name
		userLbl.TextColor3 = Color3.fromRGB(145, 160, 190)
		userLbl.TextXAlignment = Enum.TextXAlignment.Left
		userLbl.Font = Enum.Font.Gotham
		userLbl.TextSize = 10
		userLbl.TextTruncate = Enum.TextTruncate.AtEnd
		userLbl.Parent = card

		local distLbl = Instance.new("TextLabel")
		distLbl.Size = UDim2.fromOffset(42, 30)
		distLbl.Position = UDim2.new(1, -98, 0, 4)
		distLbl.BackgroundTransparency = 1
		distLbl.Text = distText
		distLbl.TextColor3 = Color3.fromRGB(130, 215, 255)
		distLbl.TextXAlignment = Enum.TextXAlignment.Right
		distLbl.Font = Enum.Font.GothamBold
		distLbl.TextSize = 10
		distLbl.Parent = card

		local specBtn = Instance.new("TextButton")
		specBtn.Size = UDim2.fromOffset(24, 24)
		specBtn.Position = UDim2.new(1, -52, 0, 7)
		specBtn.BackgroundColor3 = if isSelected then Color3.fromRGB(35, 175, 125) else Color3.fromRGB(62, 92, 175)
		specBtn.Text = if isSelected then "◉" else "◎"
		specBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		specBtn.Font = Enum.Font.GothamBold
		specBtn.TextSize = 12
		specBtn.BorderSizePixel = 0
		specBtn.Parent = card
		Instance.new("UICorner", specBtn).CornerRadius = UDim.new(0, 5)
		specBtn.MouseButton1Click:Connect(function()
			UI.rowMenuFrame.Visible = false
			UI.miniEspCfgFrame.Visible = false
			Mod.selectTargetInstant(p)
			Mod.refreshPlayerRecommendations()
		end)

		local moreBtn = Instance.new("TextButton")
		moreBtn.Size = UDim2.fromOffset(22, 24)
		moreBtn.Position = UDim2.new(1, -25, 0, 7)
		moreBtn.BackgroundColor3 = Color3.fromRGB(42, 47, 62)
		moreBtn.Text = "•••"
		moreBtn.TextColor3 = Color3.fromRGB(225, 232, 248)
		moreBtn.Font = Enum.Font.GothamBold
		moreBtn.TextSize = 9
		moreBtn.BorderSizePixel = 0
		moreBtn.Parent = card
		Instance.new("UICorner", moreBtn).CornerRadius = UDim.new(0, 5)
		moreBtn.MouseButton1Click:Connect(function()
			if state.menuTargetPlayer == p and (UI.rowMenuFrame.Visible or UI.miniEspCfgFrame.Visible) then
				UI.rowMenuFrame.Visible = false
				UI.miniEspCfgFrame.Visible = false
			else
				Mod.openPlayerContextMenu(p, card.AbsolutePosition.Y - UI.playerListScroll.Parent.AbsolutePosition.Y)
			end
		end)

		h += 42
	end
	UI.playerListScroll.CanvasSize = UDim2.fromOffset(0, h + 8)
end

local function recordPropOnce(inst, propName, val)
	if not runtime.savedInvisProps[inst] then
		runtime.savedInvisProps[inst] = {}
	end
	if runtime.savedInvisProps[inst][propName] == nil then
		runtime.savedInvisProps[inst][propName] = val
	end
end

function Mod.hideSingleInvisTarget(desc)
	if not desc or not desc.Parent then
		return
	end
	pcall(function()
		if desc:IsA("BasePart") then
			recordPropOnce(desc, "Transparency", desc.Transparency)
			desc.Transparency = 1
			if desc:IsA("MeshPart") then
				recordPropOnce(desc, "TextureID", desc.TextureID)
				desc.TextureID = ""
			end
		elseif desc:IsA("Decal") or desc:IsA("Texture") then
			recordPropOnce(desc, "Transparency", desc.Transparency)
			desc.Transparency = 1
		elseif desc:IsA("SpecialMesh") then
			recordPropOnce(desc, "TextureId", desc.TextureId)
			desc.TextureId = ""
		elseif desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Trail") or desc:IsA("Fire") or desc:IsA("Smoke") or desc:IsA("Sparkles") or desc:IsA("Light") or desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") then
			recordPropOnce(desc, "Enabled", desc.Enabled)
			desc.Enabled = false
		end
	end)
end

function Mod.applyInvisibilityToContainer(container)
	if not container then
		return
	end
	Mod.hideSingleInvisTarget(container)
	for _, desc in ipairs(container:GetDescendants()) do
		Mod.hideSingleInvisTarget(desc)
	end
end

function Mod.setInvisible(enabled)
	state.invisibleEnabled = if enabled then true else false
	for _, c in ipairs(runtime.invisWatchConns) do
		c:Disconnect()
	end
	table.clear(runtime.invisWatchConns)

	if state.invisibleEnabled then
		local char = localPlayer.Character
		if char then
			Mod.applyInvisibilityToContainer(char)
			table.insert(runtime.invisWatchConns, char.DescendantAdded:Connect(function(desc)
				if state.invisibleEnabled then
					Mod.hideSingleInvisTarget(desc)
					task.defer(function()
						if state.invisibleEnabled and desc and desc.Parent then
							Mod.hideSingleInvisTarget(desc)
						end
					end)
				end
			end))
		end
		local bp = localPlayer:FindFirstChildOfClass("Backpack")
		if bp then
			Mod.applyInvisibilityToContainer(bp)
			table.insert(runtime.invisWatchConns, bp.DescendantAdded:Connect(function(desc)
				if state.invisibleEnabled then
					Mod.hideSingleInvisTarget(desc)
				end
			end))
		end
	else
		for inst, props in pairs(runtime.savedInvisProps) do
			if inst and inst.Parent then
				for propName, oldVal in pairs(props) do
					pcall(function()
						inst[propName] = oldVal
					end)
				end
			end
		end
		table.clear(runtime.savedInvisProps)
	end
end

-- 9. Janela Principal Velvet UI
do
	local Window = Velvet:CreateWindow({
		Title = "Semi-Admin",
		SubTitle = "Fly • Speed Power • Jump Power • Shift Lock",
		ToggleKey = Enum.KeyCode.RightShift,
		ToggleText = "Semi-ADM",
		Theme = "Midnight",
	})

	local MoveSection = Window:AddTab("Geral", "shield"):AddSection("Movimentacao & Servidor Publico")
	local EspTab = Window:AddTab("ESP", "eye")
	local EspToggleSection = EspTab:AddSection("Meu Boneco (ESP)")
	local EspOthersSection = EspTab:AddSection("Outros Jogadores (ESP)")
	local EspScopeSection = EspTab:AddSection("Escopo & Sincronizacao")
	local EspStyleSection = EspTab:AddSection("Estilo Caixa, Linha & Alcance")
	local TrailSection = Window:AddTab("Trilha", "sparkles"):AddSection("Trilha 3D (Mundo)")
	local SpecControlSection = Window:AddTab("Espec", "user"):AddSection("Espectador, Camera Livre & FPS/MS")

	safeAddToggle(MoveSection, "FlyArmToggle", {
		Text = "Modo Fly", Default = false,
		Callback = function(v)
			if v then
				state.flyArmed = true
				state.flyActive = false
				state.glideActive = false
				state.hoverLockActive = false
				state.hoverTargetY = nil
				Mod.resetFlyVerticalAnalog()
				Mod.refreshFlyFloatVisual()
			else
				Mod.disarmFly()
			end
		end,
	})
	safeAddButton(MoveSection, {
		Text = "Botoes Flutuantes (Speed / Pular / Alavanca)",
		Callback = function()
			state.powerButtonsFloatVisible = not state.powerButtonsFloatVisible
			Mod.refreshFlyFloatVisual()
		end,
	})
	safeAddToggle(MoveSection, "KeepFlyingOnGroundToggle", {
		Text = "Nao Parar ao Encostar no Chao", Default = false,
		Callback = function(v)
			state.keepFlyingOnGround = if v then true else false
			Mod.refreshFlyFloatVisual()
		end,
	})
	safeAddToggle(MoveSection, "ShiftLockToggle", {
		Text = "Shift Lock", Default = false,
		Callback = function(v)
			state.shiftLockEnabled = if v then true else false
			local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum and not state.freeCamEnabled then
				hum.AutoRotate = true
			end
			Mod.refreshShiftLockFloatVisual()
		end,
	})
	safeAddButton(MoveSection, {
		Text = "Botao Flutuante Shift Lock",
		Callback = function()
			state.shiftLockFloatVisible = not state.shiftLockFloatVisible
			Mod.refreshShiftLockFloatVisual()
		end,
	})
	safeAddSlider(MoveSection, "FlySpeed", { Text = "Velocidade do Voo", Min = 12, Max = 90, Default = 32, Rounding = 0, Step = 8, Callback = function(v) state.flySpeed = v end })
	safeAddSlider(MoveSection, "GlideFallSpeed", { Text = "Velocidade Planagem", Min = 1, Max = 10, Default = 2, Rounding = 0, Step = 1, Callback = function(v) state.glideFallSpeed = v end })
	safeAddToggle(MoveSection, "NoclipToggle", { Text = "Noclip", Default = false, Callback = function(v) state.noclipEnabled = v end })
	safeAddToggle(MoveSection, "NoPlayerCollideToggle", { Text = "Sem Colisao com Jogadores", Default = false, Callback = function(v) state.noPlayerCollideEnabled = if v then true else false end })
	safeAddToggle(MoveSection, "InvisToggle", { Text = "Invisibilidade", Default = false, Callback = function(v) Mod.setInvisible(v) end })
	safeAddToggle(MoveSection, "StealthModToggle", {
		Text = "Modo Furtivo ADM (Invis + Noclip)", Default = false,
		Callback = function(v)
			local on = if v then true else false
			state.stealthModEnabled = on
			state.noclipEnabled = on
			state.noPlayerCollideEnabled = on
			Mod.setInvisible(on)
		end,
	})
	safeAddButton(MoveSection, {
		Text = "Limpar Efeitos Visuais / Particulas",
		Callback = function()
			Mod.cleanupLocalVisualEffects()
		end,
	})
	safeAddButton(MoveSection, {
		Text = "Destravar / Restaurar Estado Geral",
		Callback = function()
			Mod.resetAllPlayerStatesSafely()
		end,
	})

	-- Controles do seu boneco
	safeAddToggle(EspToggleSection, "EspEnable", { Text = "Ativar ESP Geral", Default = false, Callback = function(v) state.espEnabled = v; if not Mod.hasAnyEspActive() then Mod.clearAllEsp() end end })
	safeAddToggle(EspToggleSection, "EspSkeleton", { Text = "Meu: Esqueleto", Default = true, Callback = function(v) state.espSkeleton = if v then true else false end })
	safeAddToggle(EspToggleSection, "EspBodyParts", { Text = "Meu: Partes do Corpo", Default = true, Callback = function(v) state.espBodyParts = if v then true else false end })
	safeAddToggle(EspToggleSection, "EspShowHandTool", { Text = "Meu: Item na Mao", Default = true, Callback = function(v) state.espShowHandTool = if v then true else false end })
	safeAddToggle(EspToggleSection, "EspBox2D", { Text = "Meu: Caixa 2D", Default = true, Callback = function(v) state.espBox2D = v end })
	safeAddToggle(EspToggleSection, "EspAuraOwn", { Text = "Meu: Aura", Default = true, Callback = function(v) state.espAura = v end })
	safeAddToggle(EspToggleSection, "EspLine", { Text = "Meu: Linha", Default = true, Callback = function(v) state.espLine = v end })
	safeAddToggle(EspToggleSection, "EspName", { Text = "Meu: Nome", Default = true, Callback = function(v) state.espName = v end })
	safeAddToggle(EspToggleSection, "EspDistance", { Text = "Meu: Distancia", Default = true, Callback = function(v) state.espDistance = v end })

	-- Controles independentes dos outros jogadores (quando "Outros Usam Meu ESP" esta OFF)
	safeAddToggle(EspOthersSection, "OthersEspSkeleton", { Text = "Outros: Esqueleto", Default = true, Callback = function(v) state.othersEspSkeleton = if v then true else false end })
	safeAddToggle(EspOthersSection, "OthersEspBodyParts", { Text = "Outros: Partes do Corpo", Default = true, Callback = function(v) state.othersEspBodyParts = if v then true else false end })
	safeAddToggle(EspOthersSection, "OthersEspShowHandTool", { Text = "Outros: Item na Mao", Default = true, Callback = function(v) state.othersEspShowHandTool = if v then true else false end })
	safeAddToggle(EspOthersSection, "OthersEspBox2D", { Text = "Outros: Caixa 2D", Default = true, Callback = function(v) state.othersEspBox2D = v end })
	safeAddToggle(EspOthersSection, "OthersEspAura", { Text = "Outros: Aura", Default = true, Callback = function(v) state.othersEspAura = v end })
	safeAddToggle(EspOthersSection, "OthersEspLine", { Text = "Outros: Linha", Default = true, Callback = function(v) state.othersEspLine = v end })
	safeAddToggle(EspOthersSection, "OthersEspName", { Text = "Outros: Nome", Default = true, Callback = function(v) state.othersEspName = v end })
	safeAddToggle(EspOthersSection, "OthersEspDistance", { Text = "Outros: Distancia", Default = true, Callback = function(v) state.othersEspDistance = v end })

	safeAddToggle(EspScopeSection, "EspSelfInGeneral", { Text = "Mostrar Meu Boneco no ESP", Default = true, Callback = function(v) state.espSelfInGeneral = if v then true else false end })
	safeAddToggle(EspScopeSection, "EspOthersUseMyEsp", { Text = "Outros Usam Meu ESP", Default = false, Callback = function(v) state.espOthersUseMyEsp = if v then true else false end })

	safeAddToggle(EspStyleSection, "EspExposedGreen", { Text = "Verde Quando Exposto", Default = true, Callback = function(v) state.espExposedGreen = v end })
	safeAddSlider(EspStyleSection, "EspMaxDist", { Text = "Distancia Maxima ESP", Min = 100, Max = 5000, Default = 5000, Rounding = 0, Step = 500, Callback = function(v) state.espMaxDistance = v end })
	safeAddButton(EspStyleSection, { Text = "Borda Caixa: " .. CFG.BOX_STYLES[state.boxStyleIndex], Callback = function() state.boxStyleIndex = (state.boxStyleIndex % #CFG.BOX_STYLES) + 1 end })
	safeAddButton(EspStyleSection, { Text = "Linha: " .. CFG.LINE_ORIGINS[state.lineOriginIndex], Callback = function() state.lineOriginIndex = (state.lineOriginIndex % #CFG.LINE_ORIGINS) + 1 end })

	safeAddToggle(TrailSection, "TrailEnable", { Text = "Trilha 3D (Mundo)", Default = false, Callback = function(v) Mod.setTrailEnabled(v) end })
	safeAddToggle(TrailSection, "OnlyLocalToggle", {
		Text = "Trilha So Meu Personagem", Default = false,
		Callback = function(v)
			state.onlyLocalPlayer = v
			for _, tState in pairs(runtime.playerStates) do
				if state.onlyLocalPlayer and tState.player ~= localPlayer then
					Mod.clearPlayerTrails(tState)
				end
			end
		end,
	})
	safeAddButton(TrailSection, { Text = "Estilo Trilha: " .. CFG.TRAIL_STYLES[state.styleIndex], Callback = function() state.styleIndex = (state.styleIndex % #CFG.TRAIL_STYLES) + 1; Mod.resetAllTrailsKeepAlive() end })
	safeAddButton(TrailSection, { Text = "Limpar Trilhas", Callback = function() Mod.resetAllTrailsKeepAlive() end })

	safeAddButton(SpecControlSection, {
		Text = "Abrir / Fechar Janela Espec",
		Callback = function()
			state.spectateWindowOpen = not state.spectateWindowOpen
			UI.specGui.Enabled = state.spectateWindowOpen
			UI.rowMenuFrame.Visible = false
			UI.miniEspCfgFrame.Visible = false
			Mod.refreshKnownPlayerAnchors()
			Mod.refreshPlayerRecommendations()
			Mod.updateSpectateStats()
			Mod.refreshFreeCamVisual()
		end,
	})
	safeAddButton(SpecControlSection, { Text = "Alternar Camera Livre", Callback = function() Mod.setFreeCamEnabled(not state.freeCamEnabled) end })
	safeAddSlider(SpecControlSection, "FreeCamSpeedSlider", { Text = "Velocidade Camera Livre", Min = 15, Max = 160, Default = 52, Rounding = 0, Step = 12, Callback = function(v) state.freeCamSpeed = v end })
	safeAddToggle(SpecControlSection, "FpsMsToggle", { Text = "Contador FPS e MS", Default = true, Callback = function(v) state.fpsMsWindowOpen = v; UI.statsGui.Enabled = v end })
end

-- Eventos Espec
UI.closeSpecBtn.MouseButton1Click:Connect(function()
	state.spectateWindowOpen = false
	UI.specGui.Enabled = false
	UI.rowMenuFrame.Visible = false
	UI.miniEspCfgFrame.Visible = false
end)
UI.clearSearchBtn.MouseButton1Click:Connect(function()
	UI.searchBox.Text = ""
	state.searchFilter = ""
	UI.rowMenuFrame.Visible = false
	UI.miniEspCfgFrame.Visible = false
	Mod.refreshPlayerRecommendations()
end)
UI.sortDistBtn.MouseButton1Click:Connect(function()
	state.sortByDistance = not state.sortByDistance
	UI.sortDistBtn.Text = if state.sortByDistance then "Ordem: Perto" else "Ordem: A-Z"
	UI.rowMenuFrame.Visible = false
	UI.miniEspCfgFrame.Visible = false
	Mod.refreshPlayerRecommendations()
end)
UI.searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	state.searchFilter = UI.searchBox.Text
	UI.rowMenuFrame.Visible = false
	UI.miniEspCfgFrame.Visible = false
	Mod.refreshPlayerRecommendations()
end)
UI.prevBtn.MouseButton1Click:Connect(function()
	UI.rowMenuFrame.Visible = false
	UI.miniEspCfgFrame.Visible = false
	Mod.cycleTarget(-1)
	Mod.refreshPlayerRecommendations()
end)
UI.nextBtn.MouseButton1Click:Connect(function()
	UI.rowMenuFrame.Visible = false
	UI.miniEspCfgFrame.Visible = false
	Mod.cycleTarget(1)
	Mod.refreshPlayerRecommendations()
end)
UI.stopBtn.MouseButton1Click:Connect(function()
	UI.rowMenuFrame.Visible = false
	UI.miniEspCfgFrame.Visible = false
	Mod.stopSpectate()
	Mod.refreshPlayerRecommendations()
end)

UI.menuMiniEspBtn.MouseButton1Click:Connect(function()
	local plr = state.menuTargetPlayer
	UI.rowMenuFrame.Visible = false
	if plr and plr.Parent == Players then
		runtime.miniBarEspUsers[plr.UserId] = not (runtime.miniBarEspUsers[plr.UserId] == true)
		Mod.refreshPlayerRecommendations()
		Mod.updateDrawingEsp()
	end
end)
UI.menuMiniCfgBtn.MouseButton1Click:Connect(function()
	UI.rowMenuFrame.Visible = false
	UI.miniEspCfgFrame.Visible = not UI.miniEspCfgFrame.Visible
end)
UI.closeMiniCfgBtn.MouseButton1Click:Connect(function()
	UI.miniEspCfgFrame.Visible = false
end)
UI.menuBlacklistBtn.MouseButton1Click:Connect(function()
	local plr = state.menuTargetPlayer
	UI.rowMenuFrame.Visible = false
	if plr and plr.Parent == Players then
		local nextBl = not (runtime.blacklistedUsers[plr.UserId] == true)
		runtime.blacklistedUsers[plr.UserId] = nextBl
		if nextBl then
			runtime.miniBarEspUsers[plr.UserId] = true
		end
		Mod.refreshPlayerRecommendations()
		Mod.updateSpectateStats()
		Mod.updateDrawingEsp()
	end
end)
UI.menuCopyUserBtn.MouseButton1Click:Connect(function()
	local plr = state.menuTargetPlayer
	UI.rowMenuFrame.Visible = false
	if plr then
		safeClipboardSet("@" .. plr.Name)
	end
end)
UI.menuCopyIdBtn.MouseButton1Click:Connect(function()
	local plr = state.menuTargetPlayer
	UI.rowMenuFrame.Visible = false
	if plr then
		safeClipboardSet(tostring(plr.UserId))
	end
end)
UI.menuToggleEspBtn.MouseButton1Click:Connect(function()
	local plr = state.menuTargetPlayer
	UI.rowMenuFrame.Visible = false
	if plr then
		runtime.hiddenEspPlayers[plr] = not (runtime.hiddenEspPlayers[plr] == true)
		Mod.refreshPlayerRecommendations()
		Mod.updateDrawingEsp()
	end
end)
UI.menuPullBtn.MouseButton1Click:Connect(function()
	local plr = state.menuTargetPlayer
	UI.rowMenuFrame.Visible = false
	if plr and plr.Parent == Players then
		local ok, msg = Mod.tryPullPlayer(plr)
		UI.infoMetaLabel.Text = (if ok then "Puxar: " else "Aviso: ") .. tostring(msg)
	end
end)

-- 10. Loops e inicializacao
for _, plr in ipairs(Players:GetPlayers()) do
	Mod.trackPlayerTrail(plr)
end
Mod.refreshKnownPlayerAnchors()

if localPlayer.Character then
	task.spawn(Mod.bindLocalCharacterFly, localPlayer.Character)
	if state.invisibleEnabled then
		Mod.setInvisible(true)
	end
end

table.insert(runtime.connections, Players.PlayerAdded:Connect(function(p)
	Mod.trackPlayerTrail(p)
	Mod.refreshKnownPlayerAnchors()
	if state.spectateWindowOpen then
		Mod.refreshPlayerRecommendations()
	end
end))

table.insert(runtime.connections, Players.PlayerRemoving:Connect(function(removed)
	runtime.hiddenEspPlayers[removed] = nil
	runtime.miniBarEspUsers[removed.UserId] = nil
	runtime.lastKnownPositions[removed.UserId] = nil
	if state.menuTargetPlayer == removed then
		state.menuTargetPlayer = nil
		UI.rowMenuFrame.Visible = false
		UI.miniEspCfgFrame.Visible = false
	end
	Mod.untrackPlayerTrail(removed)
	if runtime.espEntries[removed] then
		Mod.clearEspEntry(runtime.espEntries[removed])
		runtime.espEntries[removed] = nil
	end
	if state.spectateTarget == removed then
		Mod.cycleTarget(1)
	end
	if state.spectateWindowOpen then
		Mod.refreshPlayerRecommendations()
	end
end))

table.insert(runtime.connections, localPlayer.CharacterAdded:Connect(function(char)
	state.flyActive = false
	state.glideActive = false
	state.hoverLockActive = false
	state.hoverTargetY = nil
	state.savedFreeCamWalkSpeed = nil
	state.savedFreeCamJumpPower = nil
	Mod.resetFlyVerticalAnalog()
	Mod.refreshFlyFloatVisual()
	task.spawn(Mod.bindLocalCharacterFly, char)
	if state.invisibleEnabled then
		Mod.setInvisible(true)
		task.delay(0.35, function()
			if state.invisibleEnabled and localPlayer.Character == char then
				Mod.applyInvisibilityToContainer(char)
			end
		end)
	end
	if not state.spectateEnabled and not state.freeCamEnabled then
		Mod.stopSpectate()
	end
end))

table.insert(runtime.connections, RunService.Stepped:Connect(function()
	if state.noclipEnabled and localPlayer.Character then
		for _, part in ipairs(localPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
	if state.noPlayerCollideEnabled then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= localPlayer and plr.Character then
				for _, part in ipairs(plr.Character:GetDescendants()) do
					if part:IsA("BasePart") and part.CanCollide then
						part.CanCollide = false
					end
				end
			end
		end
	end
end))

table.insert(runtime.connections, RunService.RenderStepped:Connect(function(dt)
	local cam = getActiveCamera()
	runtime.fpsFrames += 1
	local now = os.clock()
	local frameMs = math.clamp(dt * 1000, 1, 500)
	runtime.smoothedMs = runtime.smoothedMs + (frameMs - runtime.smoothedMs) * 0.25

	if (now - runtime.fpsLastSample) >= 0.15 then
		runtime.currentFps = math.max(1, math.round(runtime.fpsFrames / (now - runtime.fpsLastSample)))
		runtime.fpsFrames = 0
		runtime.fpsLastSample = now
	end

	if (now - runtime.lastAnchorScanAt) >= 0.08 then
		runtime.lastAnchorScanAt = now
		Mod.refreshKnownPlayerAnchors()
	end

	if state.fpsMsWindowOpen and (now - runtime.lastStatsTick) >= 0.15 then
		runtime.lastStatsTick = now
		UI.statsLabel.Text = string.format("FPS: %d | MS: %d", runtime.currentFps, math.round(runtime.smoothedMs))
	end

	local char = localPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local stepDt = math.min(dt, 0.05)

	if state.freeCamEnabled and cam then
		if cam.CameraType ~= Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Scriptable
		end
		if state.freeCamPos == nil then
			state.freeCamPos = cam.CFrame.Position
		end
		if hum and hum.WalkSpeed ~= 0 then
			hum.WalkSpeed = 0
		end
		local rotCf = CFrame.fromOrientation(state.freeCamPitch, state.freeCamYaw, 0)
		local forward, right = rotCf.LookVector, rotCf.RightVector
		local moveForward, moveRight, moveUp = 0, 0, 0
		if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then moveForward += 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then moveForward -= 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then moveRight += 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then moveRight -= 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then moveUp += 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then moveUp -= 1 end

		if moveForward == 0 and moveRight == 0 and hum and hum.MoveDirection.Magnitude > 0.01 then
			local flatFwd = Vector3.new(forward.X, 0, forward.Z)
			local flatRight = Vector3.new(right.X, 0, right.Z)
			if flatFwd.Magnitude > 0.001 then flatFwd = flatFwd.Unit end
			if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit end
			moveForward = hum.MoveDirection:Dot(flatFwd)
			moveRight = hum.MoveDirection:Dot(flatRight)
		end

		local disp = (forward * moveForward) + (right * moveRight) + (Vector3.yAxis * moveUp)
		if disp.Magnitude > 1 then disp = disp.Unit end
		state.freeCamPos += disp * state.freeCamSpeed * stepDt
		cam.CFrame = CFrame.new(state.freeCamPos) * rotCf
		Mod.requestFreeCamAreaStream(state.freeCamPos, now, disp.Magnitude <= 0.01)
	else
		if state.speedPowerEnabled and hum and hum.WalkSpeed ~= state.speedPowerValue then
			hum.WalkSpeed = state.speedPowerValue
		end
		if state.flyArmed and state.flyActive and root and root:IsA("BasePart") and hum then
			if not state.keepFlyingOnGround and state.flyVerticalAxis <= 0.03 then
				local floorPos, _, foundFloor = Mod.probeFloorBelow(root.Position)
				if foundFloor and floorPos and (root.Position.Y - floorPos.Y) <= ((hum.HipHeight > 0 and hum.HipHeight + 1.15) or 3.15) then
					Mod.setFlyFlightState(false)
					return
				end
			end
			if not state.glideActive and hum:GetState() ~= Enum.HumanoidStateType.Physics then
				pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
			end
			local rawMove = hum.MoveDirection
			local horizDir = Vector3.new(rawMove.X, 0, rawMove.Z)
			if horizDir.Magnitude > 1 then horizDir = horizDir.Unit end
			local vertInput = state.flyVerticalAxis
			if not state.glideActive then
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertInput = 1 elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vertInput = -1 end
			end
			local nextX = root.Position.X + (horizDir.X * state.flySpeed * stepDt)
			local nextZ = root.Position.Z + (horizDir.Z * state.flySpeed * stepDt)
			local nextY = root.Position.Y
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero

			if state.glideActive then
				local speedRatio = math.clamp(horizDir.Magnitude, 0, 1)
				nextY = root.Position.Y - ((state.glideFallSpeed * math.max(0.25, 1 - 0.55 * speedRatio)) * stepDt)
			elseif state.hoverLockActive then
				if state.hoverTargetY == nil then state.hoverTargetY = root.Position.Y end
				if math.abs(vertInput) > 0.03 then state.hoverTargetY += vertInput * state.flySpeed * stepDt end
				nextY = state.hoverTargetY
			else
				state.hoverTargetY = nil
				if math.abs(vertInput) > 0.03 then nextY = root.Position.Y + (vertInput * state.flySpeed * stepDt) end
			end

			local nextPos = Vector3.new(nextX, nextY, nextZ)
			if state.shiftLockEnabled and cam then
				local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
				root.CFrame = if flatLook.Magnitude > 0.001 then CFrame.lookAt(nextPos, nextPos + flatLook.Unit) else CFrame.new(nextPos)
			elseif horizDir.Magnitude > 0.01 then
				root.CFrame = CFrame.lookAt(nextPos, nextPos + horizDir)
			else
				local flatCur = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
				root.CFrame = if flatCur.Magnitude > 0.001 then CFrame.lookAt(nextPos, nextPos + flatCur.Unit) else CFrame.new(nextPos)
			end
		elseif state.shiftLockEnabled and root and root:IsA("BasePart") and hum and hum.Health > 0 then
			Mod.alignCharacterToCameraYaw(root, hum)
		end

		if state.spectateEnabled and cam then
			local target = state.spectateTarget
			if not target or target.Parent ~= Players then
				Mod.cycleTarget(1)
				Mod.refreshPlayerRecommendations()
			else
				Mod.syncSpectateCamera(target, now)
				if state.spectateWindowOpen then
					Mod.updateSpectateStats()
				end
			end
		end
	end

	if (now - runtime.lastEspTick) >= state.espInterval then
		runtime.lastEspTick = now
		Mod.updateDrawingEsp()
	end
end))

table.insert(runtime.connections, RunService.Heartbeat:Connect(function()
	if not state.trailEnabled then
		return
	end
	local now = os.clock()
	if (now - runtime.lastTrailTick) < state.tickInterval then
		return
	end
	runtime.lastTrailTick = now

	for plr, tState in pairs(runtime.playerStates) do
		if state.onlyLocalPlayer and plr ~= localPlayer then
			Mod.clearPlayerTrails(tState)
			continue
		end
		if plr.Parent == Players and tState.alive and tState.char and tState.char.Parent and tState.root and tState.root.Parent then
			local hum = tState.char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local pos = tState.root.Position
				if not tState.lastGroundAnchor then tState.lastGroundAnchor = pos end
				local grounded, floorPos, floorNormal = Mod.isGroundedNow(tState.root, hum)
				if not grounded then
					if not tState.inJumpCycle then
						tState.inJumpCycle = true
						local startFloor, _, okFloor = Mod.probeFloorBelow(tState.lastGroundAnchor)
						local startPos = if okFloor and startFloor then (startFloor + Vector3.new(0, 0.12, 0)) else tState.lastGroundAnchor
						Mod.emitLiveAirSpan(tState, startPos, pos)
						tState.lastAirPoint = pos
					else
						local prevAir = tState.lastAirPoint or pos
						if (pos - prevAir).Magnitude >= state.airStepMinDist then
							Mod.emitLiveAirSpan(tState, prevAir, pos)
							tState.lastAirPoint = pos
						end
					end
				else
					if tState.inJumpCycle then
						local landPos = if floorPos then (floorPos + Vector3.new(0, 0.12, 0)) else pos
						if tState.lastAirPoint then
							Mod.emitLiveAirSpan(tState, tState.lastAirPoint, landPos)
						end
						tState.inJumpCycle = false
						tState.lastAirPoint = nil
						tState.lastGroundAnchor = pos
					else
						local delta = pos - tState.lastGroundAnchor
						local threshold = if CFG.TRAIL_STYLES[state.styleIndex] == "Passos MM2" then state.stepStride else state.lineMinDist
						if delta.Magnitude >= threshold then
							Mod.emitGroundSpan(tState, tState.root, tState.lastGroundAnchor, pos, floorPos, floorNormal)
							tState.lastGroundAnchor = pos
						end
					end
				end
			end
		end
	end
end))

env.__THS_SEMI_ADMIN_STOP = function()
	local cam = getActiveCamera()
	state.freeCamEnabled = false
	Mod.applyFreeCamCharacterPause(false)
	Mod.disarmFly()
	Mod.setInvisible(false)
	state.speedPowerEnabled = false
	state.shiftLockEnabled = false
	state.trailEnabled = false
	state.espEnabled = false
	table.clear(runtime.miniBarEspUsers)
	table.clear(runtime.blacklistedUsers)
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			cam.CameraSubject = hum
		end
	end
	local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		if state.baseWalkSpeed ~= nil then hum.WalkSpeed = state.baseWalkSpeed end
		if state.baseJumpPower ~= nil then hum.JumpPower = state.baseJumpPower end
	end
	for _, c in ipairs(runtime.charHookConns) do c:Disconnect() end
	table.clear(runtime.charHookConns)
	for _, c in ipairs(runtime.connections) do c:Disconnect() end
	table.clear(runtime.connections)
	for plr in pairs(runtime.playerStates) do Mod.untrackPlayerTrail(plr) end
	table.clear(runtime.usedColorKeys)
	runtime.usedColorKeys[Mod.colorToKey(CFG.LOCAL_TRAIL_COLOR)] = "LOCAL_RESERVED"
	Mod.clearAllWorldTrails()
	Mod.clearAllEsp()
	for _, g in ipairs({ UI.flyFloatGui, UI.powerButtonsGui, UI.shiftLockFloatGui, UI.statsGui, UI.specGui }) do
		if g then g:Destroy() end
	end
	env.__THS_SEMI_ADMIN_STOP = nil
end
